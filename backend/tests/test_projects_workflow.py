import base64
from pathlib import Path
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.api.v1.projects import get_model_router
from app.db.database import init_db
from app.main import create_app
from app.providers.model_router import RouterResult


class FakeModelRouter:
    async def generate_structured_analysis(
        self, system_prompt: str, user_prompt: str
    ) -> RouterResult:
        if "updating a project's requirements specification" in system_prompt:
            payload: dict[str, Any] = {
                "clarity_score": 92,
                "ai_summary": "Client confirmed Stripe and email notifications. Ready for build.",
                "confirmed_requirements": [
                    {
                        "title": "Stripe Hosted Checkout",
                        "detail": "Use Stripe Hosted Checkout for card payments.",
                        "category": "Payments",
                        "evidence": "Client selected Yes on Stripe Hosted Checkout",
                    }
                ],
                "unclear_items": [],
                "missing_items": [],
                "developer_suggestions": [
                    {
                        "title": "Configure Stripe Webhook Secret",
                        "recommendation": "Verify webhook signatures in production.",
                        "priority": "high",
                    }
                ],
                "brief_sections": {
                    "overview": "E-commerce portal with Stripe Hosted Checkout.",
                    "scope_included": ["Stripe Hosted Checkout", "Order Tracking"],
                    "out_of_scope": ["SMS Notifications"],
                    "deliverables": ["Web App", "Admin Panel"],
                    "risks_and_assumptions": ["US tax flat rate"],
                },
            }
        elif "converting a developer's rough notes" in system_prompt:
            payload = {
                "questions": [
                    {
                        "question_text": "Do you approve this checkout wireframe?",
                        "question_type": "approval",
                        "options": [],
                        "developer_note": "Please review layout before coding.",
                        "is_required": True,
                    }
                ]
            }
        else:
            payload = {
                "clarity_score": 68,
                "ai_summary": "Core e-commerce scope is clear; payment and design details need confirmation.",
                "confirmed_requirements": [
                    {
                        "title": "Online Storefront",
                        "detail": "Build an online store for custom sneakers.",
                        "category": "Platform",
                        "evidence": "online store for custom sneakers",
                    }
                ],
                "unclear_items": [
                    {
                        "title": "Payment Gateway",
                        "reason": "Provider not specified.",
                        "suggested_question": "Which payment gateway do you prefer?",
                    }
                ],
                "missing_items": [],
                "developer_suggestions": [
                    {
                        "title": "Use Responsive Grid",
                        "recommendation": "Optimize product gallery for mobile.",
                        "priority": "medium",
                    }
                ],
                "suggested_questions": [
                    {
                        "question_text": "Which payment gateway do you prefer?",
                        "question_type": "single_choice",
                        "options": ["Stripe", "Razorpay", "PayPal"],
                        "developer_note": "Required for checkout integration.",
                        "is_required": True,
                    },
                    {
                        "question_text": "Do you need user accounts for order history?",
                        "question_type": "yes_no",
                        "options": [],
                        "developer_note": "",
                        "is_required": True,
                    },
                ],
                "brief_sections": {
                    "overview": "Custom sneakers online store.",
                    "scope_included": ["Product catalog"],
                    "out_of_scope": [],
                    "deliverables": ["Web storefront"],
                    "risks_and_assumptions": ["Payment provider pending"],
                },
            }

        return RouterResult(
            payload=payload,
            provider_name="fake",
            model_name="fake-model",
            degraded=False,
        )


@pytest.fixture()
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    db_file = tmp_path / "test_briefready.db"
    monkeypatch.setenv("BRIEFREADY_DB_PATH", str(db_file))
    init_db()
    app = create_app()
    app.dependency_overrides[get_model_router] = lambda: FakeModelRouter()
    return TestClient(app)


def test_full_project_and_client_submission_workflow(client: TestClient) -> None:
    # 1. Create project
    create_resp = client.post(
        "/api/v1/projects",
        json={
            "name": "SneakerDrop Store",
            "project_type": "E-Commerce",
            "client_name": "Alex Rivera",
            "client_email": "alex@sneakerdrop.com",
            "client_company": "SneakerDrop LLC",
            "deadline": "2026-02-15",
            "budget": "$5,000",
            "client_request": "We need an online store for custom sneakers with fast checkout.",
            "special_notes": "Focus on mobile speed.",
        },
    )
    assert create_resp.status_code == 201
    project = create_resp.json()
    project_id = project["id"]
    share_token = project["share_token"]
    assert project["link_status"] == "draft"

    # 2. Analyze with AI
    analyze_resp = client.post(f"/api/v1/projects/{project_id}/analyze", json={})
    assert analyze_resp.status_code == 200
    analyzed = analyze_resp.json()
    assert analyzed["clarity_score"] == 68
    assert len(analyzed["questions"]) == 2
    assert analyzed["analysis"]["confirmed_requirements"][0]["title"] == "Online Storefront"

    # 3. Generate AI question from developer prompt
    ai_q_resp = client.post(
        f"/api/v1/projects/{project_id}/ai-questions",
        json={"prompt": "Ask client to approve checkout wireframe"},
    )
    assert ai_q_resp.status_code == 200
    questions = ai_q_resp.json()
    assert len(questions) == 3
    assert questions[-1]["question_type"] == "approval"

    # 4. Upload base64 reference image & attach to approval question
    png_bytes = b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR"
    upload_resp = client.post(
        "/api/v1/uploads/image-base64",
        json={
            "filename": "wireframe.png",
            "data_base64": base64.b64encode(png_bytes).decode("ascii"),
        },
    )
    assert upload_resp.status_code == 200
    image_url = upload_resp.json()["url"]
    assert image_url.startswith("/uploads/")

    approval_q_id = questions[-1]["id"]
    patch_q = client.patch(
        f"/api/v1/projects/{project_id}/questions/{approval_q_id}",
        json={"image_url": image_url, "image_caption": "Checkout v1"},
    )
    assert patch_q.status_code == 200
    assert patch_q.json()["image_url"] == image_url

    # 5. Mark link shared & fetch client form by share_token
    share_resp = client.post(f"/api/v1/projects/{project_id}/share")
    assert share_resp.status_code == 200
    assert share_resp.json()["link_status"] == "shared"

    form_resp = client.get(f"/api/v1/client/{share_token}")
    assert form_resp.status_code == 200
    form_data = form_resp.json()
    assert form_data["project_name"] == "SneakerDrop Store"
    assert len(form_data["questions"]) == 3

    # 6. Client submits form answers -> triggers AI re-analysis
    answers = [
        {"question_id": questions[0]["id"], "answer": "Stripe"},
        {"question_id": questions[1]["id"], "answer": True},
        {
            "question_id": approval_q_id,
            "answer": "Approved",
            "agreed": True,
            "comment": "Looks great!",
        },
    ]
    submit_resp = client.post(
        f"/api/v1/client/{share_token}/submit",
        json={"answers": answers},
    )
    assert submit_resp.status_code == 200
    final_project = submit_resp.json()
    assert final_project["link_status"] == "analyzed"
    assert final_project["submitted_at"] is not None
    assert final_project["clarity_score"] == 92
    assert final_project["questions"][2]["client_agreed"] is True
    assert final_project["questions"][2]["client_comment"] == "Looks great!"

    # 7. Developer adds a follow-up question -> form automatically reactivates
    followup_resp = client.post(
        f"/api/v1/projects/{project_id}/questions",
        json={
            "question_text": "Should we enable Apple Pay as well?",
            "question_type": "yes_no",
            "is_required": True,
        },
    )
    assert followup_resp.status_code == 201
    reopened = client.get(f"/api/v1/projects/{project_id}").json()
    assert reopened["link_status"] == "shared"

    # 8. Manual reactivate endpoint works too
    reactivate_resp = client.post(f"/api/v1/projects/{project_id}/reactivate")
    assert reactivate_resp.status_code == 200
    assert reactivate_resp.json()["link_status"] == "shared"



def test_minimal_project_extracts_metadata_and_asks_missing_questions(
    client: TestClient,
) -> None:

    create_resp = client.post(
        "/api/v1/projects",
        json={
            "name": "PulseFit App",
            "client_request": "We need a mobile app for gym members to book trainers. Contact me at alex@pulsefit.co.",
        },
    )
    assert create_resp.status_code == 201
    created = create_resp.json()
    assert created["project_type"] == "Auto-detect"
    assert created["client_name"] == ""

    analyze_resp = client.post(f"/api/v1/projects/{created['id']}/analyze")
    assert analyze_resp.status_code == 200
    analyzed = analyze_resp.json()
    assert analyzed["project_type"] == "Mobile App"
    assert analyzed["client_email"] == "alex@pulsefit.co"

    question_texts = " ".join(q["question_text"].lower() for q in analyzed["questions"])
    assert "budget" in question_texts
    assert "deadline" in question_texts or "timeline" in question_texts
