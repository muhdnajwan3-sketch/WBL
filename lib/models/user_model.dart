class AppUser {
  final String fullName;
  final String email;

  const AppUser({required this.fullName, required this.email});

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      fullName: map['full_name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
    );
  }
}
