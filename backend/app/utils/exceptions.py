class BriefReadyError(Exception):
    """Base domain exception for BriefReady."""

    def __init__(self, message: str, status_code: int = 400) -> None:
        super().__init__(message)
        self.message = message
        self.status_code = status_code


class InputValidationError(BriefReadyError):
    """Raised when client input fails length or content validation."""

    def __init__(self, message: str) -> None:
        super().__init__(message, status_code=422)


class ProviderError(BriefReadyError):
    """Raised when AI providers fail or return invalid output."""

    def __init__(self, message: str) -> None:
        super().__init__(message, status_code=502)
