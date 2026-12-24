class CargoValidators {
  static String normalizeTrackingCode(String value) {
    return value.trim().toUpperCase();
  }

  static String? validateTrackingCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Трак кодоо оруулна уу';
    }

    final code = normalizeTrackingCode(value);

    if (!RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(code)) {
      return '8-20 тэмдэгттэй латин үсэг, тоо ашиглана уу';
    }

    return null;
  }

  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Барааны тайлбараа оруулна уу';
    }

    return null;
  }

  static String? validateWeight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Жингээ оруулна уу';
    }

    final weight = double.tryParse(value);

    if (weight == null || weight <= 0 || weight > 1000) {
      return 'Жин 0-ээс их, 1000 кг хүртэл байна';
    }

    return null;
  }
}