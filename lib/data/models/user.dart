class User {
  const User({
    required this.uid, // PK
    required this.email, // alternative for PK
    required this.username,
    this.firstName,
    this.lastName,
    this.age,
    this.bio,
    this.avatarUrl
  });

  final String uid;
  final String email;
  final String username;
  final String? firstName;
  final String? lastName;
  final int? age;
  final String? bio;
  final String? avatarUrl;
}