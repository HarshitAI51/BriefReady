class InputValidators {
  InputValidators._();

  static const int minLength = 20;
  static const int maxLength = 12000;

  static String? validateClientMessage(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please paste or enter a client message to analyze.';
    }
    if (trimmed.length < minLength) {
      return 'Message is too short (${trimmed.length}/$minLength characters minimum).';
    }
    if (trimmed.length > maxLength) {
      return 'Message exceeds maximum length ($maxLength characters).';
    }
    return null;
  }
}
