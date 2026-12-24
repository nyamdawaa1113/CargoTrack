enum UserRole {
  user,
  admin;

  String get value => name;

  static UserRole fromValue(String? value) {
    return UserRole.values.firstWhere(
          (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }
}