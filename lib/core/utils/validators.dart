class Validators {
  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredField(value, 'Email');
    if (required != null) {
      return required;
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final required = requiredField(value, 'Password');
    if (required != null) {
      return required;
    }
    if (value!.trim().length < 6) {
      return 'Password should be at least 6 characters.';
    }
    return null;
  }

  static String? bangladeshPhone(String? value, {bool allowHotline = false}) {
    final required = requiredField(value, 'Phone number');
    if (required != null) {
      return required;
    }
    final raw = value!.replaceAll(' ', '');
    final phoneRegex = RegExp(r'^(\+88)?01[3-9]\d{8}$');
    if (allowHotline && raw == '999') {
      return null;
    }
    if (!phoneRegex.hasMatch(raw)) {
      return 'Use a Bangladesh-style number such as +8801712345678.';
    }
    return null;
  }
}
