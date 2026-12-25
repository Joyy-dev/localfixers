class Validators {
  Validators._();

  static String? requiredField(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your email address';
    }
    if (!value.contains('@')) {
      return 'Enter a valid Email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password';
    }
    if (value.length <= 7) {
      return 'Enter at least 8 characters';
    }
    return null;
  }
}
