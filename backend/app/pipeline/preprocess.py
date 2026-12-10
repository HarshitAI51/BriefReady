from dataclasses import dataclass, field

from app.utils.exceptions import InputValidationError
from app.utils.text_utils import detect_vague_phrases, extract_signals, split_sentences


@dataclass(frozen=True)
class PreprocessedInput:
    original_text: str
    sentences: list[str] = field(default_factory=list)
    dates: list[str] = field(default_factory=list)
    currencies: list[str] = field(default_factory=list)
    numbers: list[str] = field(default_factory=list)
    deadlines: list[str] = field(default_factory=list)
    vague_phrases: list[str] = field(default_factory=list)


def preprocess_input(
    raw_text: str,
    min_length: int = 10,
    max_length: int = 20000,
) -> PreprocessedInput:
    """Validate client message length and extract structural signals without mutating original_text."""
    stripped = raw_text.strip()
    if len(stripped) < min_length:
        raise InputValidationError(
            f"Client message is too short ({len(stripped)} chars). Minimum is {min_length} characters."
        )
    if len(stripped) > max_length:
        raise InputValidationError(
            f"Client message is too long ({len(stripped)} chars). Maximum is {max_length} characters."
        )

    signals = extract_signals(raw_text)
    return PreprocessedInput(
        original_text=raw_text,
        sentences=split_sentences(raw_text),
        dates=signals["dates"],
        currencies=signals["currencies"],
        numbers=signals["numbers"],
        deadlines=signals["deadlines"],
        vague_phrases=detect_vague_phrases(raw_text),
    )
