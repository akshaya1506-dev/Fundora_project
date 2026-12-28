/// Centralized input validators for authentication and community forms.
class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _upperCase = RegExp(r'[A-Z]');
  static final RegExp _lowerCase = RegExp(r'[a-z]');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _special = RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=/\\]');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (trimmed.length > 80) return 'Name is too long';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address';
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validateCommunityName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your community name';
    if (trimmed.length < 3) {
      return 'Community name must be at least 3 characters';
    }
    if (trimmed.length > 100) return 'Community name is too long';
    return null;
  }

  /// Strict password policy for new registrations.
  static String? validateNewPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please create a password';
    if (raw.length < 8) return 'Password must be at least 8 characters';
    if (!_upperCase.hasMatch(raw)) {
      return 'Include at least one uppercase letter';
    }
    if (!_lowerCase.hasMatch(raw)) {
      return 'Include at least one lowercase letter';
    }
    if (!_digit.hasMatch(raw)) return 'Include at least one number';
    if (!_special.hasMatch(raw)) {
      return 'Include at least one special character';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please enter your password';
    if (raw.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please confirm your password';
    if (raw != password) return 'Passwords do not match';
    return null;
  }

  static bool hasMinLength(String value) => value.length >= 8;
  static bool hasUpperAndLower(String value) =>
      _upperCase.hasMatch(value) && _lowerCase.hasMatch(value);
  static bool hasNumber(String value) => _digit.hasMatch(value);
  static bool hasSpecial(String value) => _special.hasMatch(value);
}
