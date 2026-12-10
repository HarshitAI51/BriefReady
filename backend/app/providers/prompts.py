import json
from app.pipeline.preprocess import PreprocessedInput
from app.schemas.enums import ProjectType, QuestionCategory

EXTRACTION_SYSTEM_PROMPT = """You are BriefReady's requirement extraction engine.
Your job is to analyze an unstructured client message and return ONLY valid JSON.
Do NOT generate a final project brief. Do NOT invent facts or quotes.

Rules:
1. Every extracted requirement with status "confirmed" or "unclear" MUST include an "evidence_quote" that is an EXACT substring copied verbatim from the original client message.
2. If a requirement from the checklist is completely absent from the message, set status to "missing" and "evidence_quote" to "".
3. Identify ambiguous or subjective terms (e.g., "modern", "ASAP", "nice", "scalable").
4. Propose candidate clarification questions for unresolved decisions or unclear/missing requirements.
5. For each question, score scope_impact, dependency_impact, timeline_impact, and risk_impact from 0 to 10.
6. Use only these question categories: project_scope, design, functionality, content, technical, timeline, budget, responsibilities, other.

Required JSON schema:
{
  "requirements": [
    {
      "title": "short requirement title",
      "description": "brief explanation",
      "status": "confirmed | unclear | missing",
      "evidence_quote": "exact verbatim substring from original text or empty string",
      "ambiguous_terms": ["term1"],
      "category_hint": "scope | feature | design | timeline | budget | technical | general"
    }
  ],
  "unresolved_decisions": ["decision 1", "decision 2"],
  "candidate_questions": [
    {
      "text": "clear question for the client",
      "category": "one of the 7 allowed categories",
      "scope_impact": 0-10,
      "dependency_impact": 0-10,
      "timeline_impact": 0-10,
      "risk_impact": 0-10,
      "reason": "why this question matters",
      "related_requirement_titles": ["short requirement title"]
    }
  ]
}"""


def build_extraction_user_prompt(
    preprocessed: PreprocessedInput,
    project_type: ProjectType,
    checklist: list[str],
) -> str:
    payload = {
        "project_type": project_type.value,
        "original_message": preprocessed.original_text,
        "sentences": preprocessed.sentences,
        "detected_signals": {
            "dates": preprocessed.dates,
            "currencies": preprocessed.currencies,
            "deadlines": preprocessed.deadlines,
            "vague_phrases": preprocessed.vague_phrases,
        },
        "domain_checklist": checklist,
        "allowed_question_categories": [c.value for c in QuestionCategory],
    }
    return (
        "Analyze the following client message using the domain checklist and return JSON matching the required schema.\n\n"
        + json.dumps(payload, indent=2)
    )
