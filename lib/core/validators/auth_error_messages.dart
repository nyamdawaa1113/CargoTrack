class AuthErrorMessages {
  static String fromCode(String code) {
    return switch (code) {
      'email-already-in-use' =>
      'Энэ утасны дугаар бүртгэлтэй байна.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
      'Утасны дугаар эсвэл нууц үг буруу байна.',
      'weak-password' =>
      'Нууц үг хэт богино байна.',
      'network-request-failed' =>
      'Интернэт холболтоо шалгана уу.',
      'too-many-requests' =>
      'Хэт олон удаа оролдлоо. Дараа дахин оролдоно уу.',
      _ => 'Алдаа гарлаа: $code',
    };
  }
}