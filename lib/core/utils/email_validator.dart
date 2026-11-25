/// Format-only e-mail check; normalization is the caller's responsibility.
abstract final class EmailValidator {
  static final RegExp _pattern = RegExp(r'^[^@\s]+@[^@\s.]+(?:\.[^@\s.]+)+$');

  static bool isValid(String email) => _pattern.hasMatch(email.trim());
}
