import base64
from pathlib import Path
from typing import Any

import pytest
from fastapi.testclient import TestClient

from app.api.v1.projects import get_model_router
from app.db.database import init_db
from app.main import create_app
from app.providers.model_router import RouterResult
from app.utils.exceptions import ProviderError


class FakeModelRouter:
    async def generate_structured_analysis(
        self, system_prompt: str, user_prompt: str
    ) -> RouterResult:
        if "breaking down a confirmed software or creative project brief" in system_prompt:
            payload: dict[str, Any] = {
                "milestones": [
                    {
                        "title": "Phase 1: Storefront & Catalog Setup",
                        "description": "Set up Next.js/Flutter storefront and sneaker product model.",
                        "estimated_days": 3.0,
                        "tasks": ["Configure project repository", "Build product catalog grid"],
                    },
                    {
                        "title": "Phase 2: Stripe Checkout & Order Flow",
                        "description": "Integrate Stripe Hosted Checkout and order confirmation emails.",
                        "estimated_days": 4.0,
                        "tasks": ["Integrate Stripe Checkout", "Verify webhook events"],
                    },
                ]
            }
        elif "updating a project's requirements specification" in system_prompt:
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


def test_editable_brief_question_reorder_milestones_and_export(client: TestClient) -> None:
    create_resp = client.post(
        "/api/v1/projects",
        json={
            "name": "Acme SaaS Dashboard",
            "project_type": "SaaS / Web App",
            "client_name": "Dana Lee",
            "client_company": "Acme Corp",
            "deadline": "2026-03-01",
            "budget": "$8,000",
            "client_request": "Need an analytics SaaS web app with Stripe billing and team invites.",
        },
    )
    assert create_resp.status_code == 201
    project = create_resp.json()
    project_id = project["id"]

    # Analyze first
    analyzed = client.post(f"/api/v1/projects/{project_id}/analyze").json()
    assert len(analyzed["questions"]) >= 2

    # Add a 3rd custom question, then reorder [last, first]
    q3 = client.post(
        f"/api/v1/projects/{project_id}/questions",
        json={"question_text": "Should SSO be included?", "question_type": "yes_no"},
    ).json()
    q_ids = [q["id"] for q in analyzed["questions"]]
    reorder_resp = client.post(
        f"/api/v1/projects/{project_id}/questions/reorder",
        json={"question_ids": [q3["id"], q_ids[0]]},
    )
    assert reorder_resp.status_code == 200
    reordered = reorder_resp.json()
    assert reordered[0]["id"] == q3["id"]
    assert reordered[1]["id"] == q_ids[0]
    assert len(reordered) == len(q_ids) + 1

    # Edit brief sections while preserving confirmed_requirements
    brief_resp = client.patch(
        f"/api/v1/projects/{project_id}/brief",
        json={
            "overview": "Custom edited SaaS dashboard overview.",
            "scope_included": ["Analytics dashboard", "Stripe billing", "Team invites"],
            "out_of_scope": ["Native mobile apps"],
            "deliverables": ["Production web app", "API docs"],
            "risks_and_assumptions": ["Client provides Stripe keys"],
        },
    )
    assert brief_resp.status_code == 200
    updated_brief_project = brief_resp.json()
    assert (
        updated_brief_project["analysis"]["brief_sections"]["overview"]
        == "Custom edited SaaS dashboard overview."
    )
    assert len(updated_brief_project["analysis"]["confirmed_requirements"]) == 1

    # Generate AI milestones
    ms_resp = client.post(f"/api/v1/projects/{project_id}/milestones/generate")
    assert ms_resp.status_code == 200
    milestones = ms_resp.json()["analysis"]["milestones"]
    assert len(milestones) == 2
    assert milestones[0]["status"] == "planned"

    # Update milestone status & add custom milestone
    milestones[0]["status"] = "done"
    milestones.append(
        {
            "title": "Phase 3: QA & Launch",
            "description": "Final testing and production rollout.",
            "estimated_days": 2.0,
            "tasks": ["Run smoke tests"],
            "status": "in_progress",
        }
    )
    ms_patch = client.patch(
        f"/api/v1/projects/{project_id}/milestones",
        json={"milestones": milestones},
    )
    assert ms_patch.status_code == 200
    saved_ms = ms_patch.json()["analysis"]["milestones"]
    assert len(saved_ms) == 3
    assert saved_ms[0]["status"] == "done"
    assert saved_ms[2]["status"] == "in_progress"

    # Client submits form -> reanalysis should preserve milestones!
    share_token = updated_brief_project["share_token"]
    submit_resp = client.post(
        f"/api/v1/client/{share_token}/submit",
        json={"answers": [{"question_id": q3["id"], "answer": True}]},
    )
    assert submit_resp.status_code == 200
    after_submit = submit_resp.json()
    assert len(after_submit["analysis"]["milestones"]) == 3

    # Export Markdown brief
    export_resp = client.get(f"/api/v1/projects/{project_id}/export")
    assert export_resp.status_code == 200
    export_data = export_resp.json()
    assert export_data["filename"] == "acme-saas-dashboard-brief.md"
    md = export_data["markdown"]
    assert "# Acme SaaS Dashboard — Project Brief" in md
    assert "## Implementation Roadmap" in md
    assert "## Client Clarifications" in md
    assert "Should SSO be included?" in md


def test_milestones_fallback_when_provider_fails(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    class FailingRouter:
        async def generate_structured_analysis(
            self, system_prompt: str, user_prompt: str
        ) -> RouterResult:
            raise ProviderError("No API key configured")

    db_file = tmp_path / "fallback_ms.db"
    monkeypatch.setenv("BRIEFREADY_DB_PATH", str(db_file))
    init_db()
    app = create_app()
    app.dependency_overrides[get_model_router] = lambda: FailingRouter()
    tc = TestClient(app)

    created = tc.post(
        "/api/v1/projects",
        json={
            "name": "Offline Fallback App",
            "client_request": "Build a simple booking portal for clinic appointments.",
        },
    ).json()

    resp = tc.post(f"/api/v1/projects/{created['id']}/milestones/generate")
    assert resp.status_code == 200
    milestones = resp.json()["analysis"]["milestones"]
    assert len(milestones) == 3
    assert all(m["id"].startswith("ms_") for m in milestones)
