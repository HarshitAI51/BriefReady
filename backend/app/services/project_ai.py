import json
import re
from typing import Any

from app.logging.logger import get_logger
from app.providers.model_router import ModelRouter
from app.schemas.project import ProjectDetailOut, QuestionCreate
from app.utils.exceptions import ProviderError

logger = get_logger(__name__)

ANALYSIS_SYSTEM_PROMPT = """You are a senior software solutions architect helping a freelance developer analyze a client's project request.
Return ONLY valid JSON matching this exact structure:
{
  "clarity_score": <integer 0-100>,
  "ai_summary": "<2-3 sentence executive summary of what is clear vs what needs clarification>",
  "extracted_metadata": {
    "project_type": "<one of: SaaS / Web App | Mobile App | E-Commerce | AI / Automation | API / Backend | Design / Branding | Website | Other>",
    "client_name": "<client person name if explicitly mentioned in message, else empty string>",
    "client_company": "<company or brand name if mentioned in message, else empty string>",
    "client_email": "<email address if mentioned in message, else empty string>",
    "deadline": "<target date or timeline if mentioned in message, else empty string>",
    "budget": "<budget or price range if mentioned in message, else empty string>"
  },
  "confirmed_requirements": [
    {"title": "<short title>", "detail": "<clear requirement>", "category": "<Platform|Auth|Payments|UI/UX|Data|Integrations|Timeline|General>", "evidence": "<exact short quote from client request>"}
  ],
  "unclear_items": [
    {"title": "<short title>", "reason": "<why it is ambiguous>", "suggested_question": "<clear question for client>"}
  ],
  "missing_items": [
    {"title": "<short title>", "impact": "<why developer needs this>", "suggested_question": "<clear question for client>"}
  ],
  "developer_suggestions": [
    {"title": "<short title>", "recommendation": "<practical technical or scope advice from developer perspective>", "priority": "high|medium|low"}
  ],
  "suggested_questions": [
    {
      "question_text": "<client-friendly question>",
      "question_type": "yes_no|single_choice|multi_choice|text|approval",
      "options": ["<option 1>", "<option 2>"],
      "developer_note": "<brief helpful context shown to client>",
      "is_required": true
    }
  ],
  "brief_sections": {
    "overview": "<clear project overview>",
    "scope_included": ["<item 1>"],
    "out_of_scope": ["<item 1>"],
    "deliverables": ["<item 1>"],
    "risks_and_assumptions": ["<item 1>"]
  }
}
Rules:
- Extract any client name, company, email, project type, budget, and deadline ONLY if present in the client request. Do NOT invent them.
- If budget is NOT mentioned in the client request, include a suggested_question asking for the client's budget range.
- If deadline/timeline is NOT mentioned in the client request, include a suggested_question asking for the target launch date or timeline.
- Generate 4 to 8 high-impact suggested_questions using a mix of yes_no, single_choice, multi_choice, and text types so the client can answer quickly like a polished form.
- For yes_no, text, and approval types, options must be [].
- For single_choice and multi_choice, provide 2 to 5 concise options.
- Ground confirmed_requirements in the client's actual words.
"""

QUESTION_GEN_SYSTEM_PROMPT = """You are a helpful product manager converting a developer's rough notes into a clean, client-friendly questionnaire.
Return ONLY valid JSON matching:
{
  "questions": [
    {
      "question_text": "<polite, jargon-free question for the client>",
      "question_type": "yes_no|single_choice|multi_choice|text|approval",
      "options": ["<option 1>", "<option 2>"],
      "developer_note": "<short 1-line explanation of why this matters>",
      "is_required": true
    }
  ]
}
Rules:
- Choose the best question_type for fast client answers (use yes_no for binary choices, single_choice for mutually exclusive options, multi_choice for multiple selections, approval if developer asks client to approve/agree on something or a visual reference, text for open-ended details).
- Keep options empty [] for yes_no, text, and approval.
"""

REANALYSIS_SYSTEM_PROMPT = """You are a senior software solutions architect updating a project's requirements specification after the client submitted answers to clarification questions.
Return ONLY valid JSON matching this exact structure:
{
  "clarity_score": <integer 0-100>,
  "ai_summary": "<2-3 sentence updated summary reflecting what the client confirmed>",
  "confirmed_requirements": [
    {"title": "<short title>", "detail": "<clear, actionable requirement incorporating client answer>", "category": "<Platform|Auth|Payments|UI/UX|Data|Integrations|Timeline|General>", "evidence": "<quote from client request or client form answer>"}
  ],
  "unclear_items": [
    {"title": "<any remaining unclear item>", "reason": "<why still unclear>", "suggested_question": "<follow-up if needed>"}
  ],
  "missing_items": [
    {"title": "<any remaining missing item>", "impact": "<impact>", "suggested_question": "<follow-up if needed>"}
  ],
  "developer_suggestions": [
    {"title": "<short title>", "recommendation": "<updated technical/implementation recommendation based on client answers>", "priority": "high|medium|low"}
  ],
  "brief_sections": {
    "overview": "<clear, client-approved project overview>",
    "scope_included": ["<confirmed scope item>"],
    "out_of_scope": ["<explicitly excluded item>"],
    "deliverables": ["<concrete deliverable>"],
    "risks_and_assumptions": ["<remaining risk or assumption>"]
  }
}
"""


def _coerce_question_type(raw_type: str) -> str:
    valid = {"yes_no", "single_choice", "multi_choice", "text", "approval"}
    t = str(raw_type or "text").strip().lower()
    return t if t in valid else "text"


def _parse_suggested_questions(raw_list: Any) -> list[QuestionCreate]:
    if not isinstance(raw_list, list):
        return []
    result: list[QuestionCreate] = []
    for item in raw_list:
        if not isinstance(item, dict):
            continue
        q_text = str(item.get("question_text") or "").strip()
        if len(q_text) < 3:
            continue
        q_type = _coerce_question_type(str(item.get("question_type") or "text"))
        raw_opts = item.get("options") or []
        options = [str(o).strip() for o in raw_opts if str(o).strip()] if isinstance(raw_opts, list) else []
        if q_type in ("yes_no", "text", "approval"):
            options = []
        elif not options:
            q_type = "text"

        result.append(
            QuestionCreate(
                question_text=q_text,
                question_type=q_type,  # type: ignore[arg-type]
                options=options[:6],
                is_required=bool(item.get("is_required", True)),
                developer_note=str(item.get("developer_note") or "").strip(),
                ai_generated=True,
            )
        )
    return result


def _extract_heuristic_metadata(project: ProjectDetailOut) -> dict[str, str]:
    text = project.client_request
    lowered = text.lower()

    email_match = re.search(r"[\w.+-]+@[\w-]+\.[\w.-]+", text)
    budget_match = re.search(
        r"(?:[$€£¥₹]\s?\d+(?:,\d{3})*(?:\.\d+)?|\b\d+(?:,\d{3})*\s?(?:usd|eur|gbp|inr|dollars?)\b)",
        text,
        re.IGNORECASE,
    )
    deadline_match = re.search(
        r"\b(?:\d{4}-\d{2}-\d{2}|\d{1,2}[/-]\d{1,2}(?:[/-]\d{2,4})?|"
        r"(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{1,2}(?:,\s*\d{4})?|"
        r"in\s+\d+\s+(?:days?|weeks?|months?))\b",
        text,
        re.IGNORECASE,
    )

    project_type = project.project_type
    if not project_type or project_type.lower() == "auto-detect":
        if any(k in lowered for k in ("mobile app", "ios", "android", "flutter")):
            project_type = "Mobile App"
        elif any(k in lowered for k in ("e-commerce", "ecommerce", "shop", "store", "checkout", "product")):
            project_type = "E-Commerce"
        elif any(k in lowered for k in ("ai", "chatbot", "automation", "llm", "agent")):
            project_type = "AI / Automation"
        elif any(k in lowered for k in ("logo", "brand", "figma", "ui/ux", "design")):
            project_type = "Design / Branding"
        elif any(k in lowered for k in ("api", "backend", "microservice")):
            project_type = "API / Backend"
        else:
            project_type = "SaaS / Web App"

    return {
        "project_type": project_type,
        "client_name": project.client_name or "",
        "client_company": project.client_company or "",
        "client_email": project.client_email
        or (email_match.group(0).rstrip(".,;:!?") if email_match else ""),
        "deadline": project.deadline or (deadline_match.group(0) if deadline_match else ""),
        "budget": project.budget or (budget_match.group(0) if budget_match else ""),
    }


def _ensure_missing_metadata_questions(
    questions: list[QuestionCreate],
    project: ProjectDetailOut,
    extracted_metadata: dict[str, str],
) -> list[QuestionCreate]:
    existing_text = " ".join(q.question_text.lower() for q in questions)
    result = list(questions)

    effective_deadline = project.deadline.strip() or extracted_metadata.get("deadline", "").strip()
    if not effective_deadline and not any(
        w in existing_text for w in ("deadline", "timeline", "launch date", "when do you need")
    ):
        result.append(
            QuestionCreate(
                question_text="What is your target deadline or expected launch timeline?",
                question_type="text",
                options=[],
                is_required=True,
                developer_note="Not specified in the initial message; helps plan milestones.",
                ai_generated=True,
            )
        )

    effective_budget = project.budget.strip() or extracted_metadata.get("budget", "").strip()
    if not effective_budget and not any(
        w in existing_text for w in ("budget", "cost", "price", "investment")
    ):
        result.append(
            QuestionCreate(
                question_text="What is your estimated budget range for this project?",
                question_type="single_choice",
                options=[
                    "Under $1,000",
                    "$1,000 - $3,000",
                    "$3,000 - $8,000",
                    "$8,000+",
                    "Flexible / Need estimate",
                ],
                is_required=True,
                developer_note="Helps us recommend the right scope and architecture.",
                ai_generated=True,
            )
        )

    effective_client = project.client_name.strip() or extracted_metadata.get("client_name", "").strip()
    if not effective_client and not any(
        w in existing_text for w in ("your name", "company name", "contact")
    ):
        result.append(
            QuestionCreate(
                question_text="Could you confirm your name, company/brand name, and best contact email?",
                question_type="text",
                options=[],
                is_required=True,
                developer_note="Needed so we can personalize the final project brief.",
                ai_generated=True,
            )
        )

    return result


def _fallback_initial_analysis(project: ProjectDetailOut) -> dict[str, Any]:
    snippet = project.client_request.strip()[:140]
    extracted_meta = _extract_heuristic_metadata(project)
    return {
        "clarity_score": 52,
        "ai_summary": f"Initial request for {project.name} captured. Core goal is identified, but technical scope, user roles, and edge cases need client confirmation.",
        "extracted_metadata": extracted_meta,
        "confirmed_requirements": [
            {
                "title": f"{project.project_type} Core Scope",
                "detail": snippet + ("..." if len(project.client_request) > 140 else ""),
                "category": "General",
                "evidence": snippet,
            }
        ],
        "unclear_items": [
            {
                "title": "User Roles & Access Control",
                "reason": "Specific user types and permissions are not detailed in the request.",
                "suggested_question": "Which user roles (e.g. Admin, Staff, Customer) need access?",
            },
            {
                "title": "Design & Branding Assets",
                "reason": "Unclear whether UI designs or brand guidelines already exist.",
                "suggested_question": "Do you already have Figma designs or brand guidelines?",
            },
        ],
        "missing_items": [
            {
                "title": "Third-Party Integrations",
                "impact": "External APIs (payments, email, analytics) impact timeline and cost.",
                "suggested_question": "Which third-party services need to be integrated?",
            },
            {
                "title": "Hosting & Deployment Preference",
                "impact": "Determines infrastructure setup and ongoing client costs.",
                "suggested_question": "Do you have a preferred hosting provider or cloud account?",
            },
        ],
        "developer_suggestions": [
            {
                "title": "Lock MVP Scope Before Sprint 1",
                "recommendation": "Use the client form to confirm must-have vs nice-to-have features to protect the target deadline.",
                "priority": "high",
            },
            {
                "title": "Confirm Acceptance Criteria",
                "recommendation": "Attach a quick wireframe or reference screenshot for client sign-off.",
                "priority": "medium",
            },
        ],
        "suggested_questions": [
            {
                "question_text": "Do you already have UI designs (Figma) or brand assets ready?",
                "question_type": "single_choice",
                "options": ["Yes, full Figma designs ready", "Only logo & brand colors", "Need you to design from scratch"],
                "developer_note": "Helps us estimate UI/UX design effort.",
                "is_required": True,
            },
            {
                "question_text": "Which user roles should be supported in the first version?",
                "question_type": "multi_choice",
                "options": ["End Users / Customers", "Team Staff / Operators", "Super Admin"],
                "developer_note": "Select all that apply.",
                "is_required": True,
            },
            {
                "question_text": "Do you need online payments or subscriptions at launch?",
                "question_type": "yes_no",
                "options": [],
                "developer_note": "E.g. Stripe, Razorpay, or PayPal.",
                "is_required": True,
            },
            {
                "question_text": "Are there any specific websites, apps, or competitors you want us to reference?",
                "question_type": "text",
                "options": [],
                "developer_note": "Links or names help us align on look and feel.",
                "is_required": False,
            },
        ],
        "brief_sections": {
            "overview": f"{project.name}: {snippet}",
            "scope_included": [f"Core {extracted_meta['project_type']} workflow described by client"],
            "out_of_scope": ["To be finalized after client form submission"],
            "deliverables": ["Working application", "Deployment & handoff documentation"],
            "risks_and_assumptions": ["Pending client answers on integrations and roles"],
        },
    }


async def analyze_project_request(
    project: ProjectDetailOut, model_router: ModelRouter
) -> tuple[int, str, dict[str, Any], list[QuestionCreate], dict[str, str]]:
    user_prompt = (
        f"Project Name: {project.name}\n"
        f"Project Type: {project.project_type}\n"
        f"Client: {project.client_name} ({project.client_company})\n"
        f"Target Deadline: {project.deadline or 'Not specified'}\n"
        f"Budget: {project.budget or 'Not specified'}\n"
        f"Developer Special Notes: {project.special_notes or 'None'}\n\n"
        f"Client Request:\n{project.client_request}"
    )

    try:
        result = await model_router.generate_structured_analysis(
            ANALYSIS_SYSTEM_PROMPT, user_prompt
        )
        payload = result.payload
    except ProviderError as exc:
        logger.warning("Using fallback analysis due to provider error: %s", exc.message)
        payload = _fallback_initial_analysis(project)

    clarity_score = max(0, min(100, int(payload.get("clarity_score") or 55)))
    ai_summary = str(payload.get("ai_summary") or "").strip()

    raw_meta = payload.get("extracted_metadata")
    heuristic_meta = _extract_heuristic_metadata(project)
    extracted_metadata: dict[str, str] = {
        "project_type": (
            str(raw_meta.get("project_type") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["project_type"],
        "client_name": (
            str(raw_meta.get("client_name") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["client_name"],
        "client_company": (
            str(raw_meta.get("client_company") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["client_company"],
        "client_email": (
            str(raw_meta.get("client_email") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["client_email"],
        "deadline": (
            str(raw_meta.get("deadline") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["deadline"],
        "budget": (
            str(raw_meta.get("budget") or "").strip()
            if isinstance(raw_meta, dict)
            else ""
        )
        or heuristic_meta["budget"],
    }

    suggested_questions = _ensure_missing_metadata_questions(
        _parse_suggested_questions(payload.get("suggested_questions")),
        project,
        extracted_metadata,
    )

    analysis = {
        "confirmed_requirements": payload.get("confirmed_requirements") or [],
        "unclear_items": payload.get("unclear_items") or [],
        "missing_items": payload.get("missing_items") or [],
        "developer_suggestions": payload.get("developer_suggestions") or [],
        "brief_sections": payload.get("brief_sections") or {},
        "extracted_metadata": extracted_metadata,
    }
    return clarity_score, ai_summary, analysis, suggested_questions, extracted_metadata


async def generate_questions_from_prompt(
    project: ProjectDetailOut, developer_prompt: str, model_router: ModelRouter
) -> list[QuestionCreate]:
    user_prompt = (
        f"Project Name: {project.name} ({project.project_type})\n"
        f"Client: {project.client_name}\n"
        f"Original Client Request: {project.client_request[:1500]}\n\n"
        f"Developer's instruction for new client questions:\n{developer_prompt}"
    )

    try:
        result = await model_router.generate_structured_analysis(
            QUESTION_GEN_SYSTEM_PROMPT, user_prompt
        )
        questions = _parse_suggested_questions(result.payload.get("questions"))
        if questions:
            return questions
    except ProviderError as exc:
        logger.warning("Using fallback question generation: %s", exc.message)

    return [
        QuestionCreate(
            question_text=developer_prompt.strip().rstrip("?") + "?",
            question_type="text",
            options=[],
            is_required=True,
            developer_note="Requested by developer for project clarification.",
            ai_generated=True,
        )
    ]


async def reanalyze_with_client_answers(
    project: ProjectDetailOut, model_router: ModelRouter
) -> tuple[int, str, dict[str, Any]]:
    qa_lines: list[str] = []
    for idx, q in enumerate(project.questions, start=1):
        ans_str = json.dumps(q.client_answer) if q.client_answer is not None else "No answer"
        agree_str = (
            "Agreed/Approved"
            if q.client_agreed is True
            else ("Requested Changes" if q.client_agreed is False else "N/A")
        )
        qa_lines.append(
            f"Q{idx} [{q.question_type}]: {q.question_text}\n"
            f"  Client Answer: {ans_str}\n"
            f"  Agreement Status: {agree_str}\n"
            f"  Client Comment: {q.client_comment or 'None'}"
        )

    user_prompt = (
        f"Project Name: {project.name} ({project.project_type})\n"
        f"Client: {project.client_name} ({project.client_company})\n"
        f"Deadline: {project.deadline or 'Not specified'}\n"
        f"Budget: {project.budget or 'Not specified'}\n"
        f"Developer Notes: {project.special_notes or 'None'}\n\n"
        f"Original Client Request:\n{project.client_request}\n\n"
        f"Client Form Responses:\n" + ("\n\n".join(qa_lines) if qa_lines else "No questions answered.")
    )

    try:
        result = await model_router.generate_structured_analysis(
            REANALYSIS_SYSTEM_PROMPT, user_prompt
        )
        payload = result.payload
        clarity_score = max(0, min(100, int(payload.get("clarity_score") or 85)))
        ai_summary = str(payload.get("ai_summary") or "").strip()
        analysis = {
            "confirmed_requirements": payload.get("confirmed_requirements") or [],
            "unclear_items": payload.get("unclear_items") or [],
            "missing_items": payload.get("missing_items") or [],
            "developer_suggestions": payload.get("developer_suggestions") or [],
            "brief_sections": payload.get("brief_sections") or {},
        }
        return clarity_score, ai_summary, analysis
    except ProviderError as exc:
        logger.warning("Using fallback post-submission analysis: %s", exc.message)
        existing_confirmed = list(project.analysis.get("confirmed_requirements") or [])
        for q in project.questions:
            if q.answered_at:
                existing_confirmed.append(
                    {
                        "title": q.question_text[:60],
                        "detail": f"Client answered: {q.client_answer if q.client_answer is not None else ''} {q.client_comment}".strip(),
                        "category": "Client Confirmed",
                        "evidence": str(q.client_answer or q.client_comment or "Confirmed via form"),
                    }
                )
        updated_analysis = dict(project.analysis)
        updated_analysis["confirmed_requirements"] = existing_confirmed
        updated_analysis["unclear_items"] = []
        return 88, f"Client {project.client_name} submitted all clarifications. Requirements are now confirmed and ready for development.", updated_analysis
