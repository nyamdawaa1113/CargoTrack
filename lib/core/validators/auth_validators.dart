class AuthValidators {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Нэрээ оруулна уу';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Утасны дугаараа оруулна уу';
    }

    if (!RegExp(r'^[6-9][0-9]{7}$').hasMatch(value.trim())) {
      return '8 оронтой, 6-9-өөр эхэлсэн дугаар оруулна уу';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Нууц үгээ оруулна уу';
    }

    if (value.length < 6) {
      return 'Нууц үг хамгийн багадаа 6 тэмдэгт байна';
    }

    return null;
  }
}