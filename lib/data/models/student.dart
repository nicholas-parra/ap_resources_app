class Student {
  Student({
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

  factory Student.fromMap(
    String uid,
    Map<String, dynamic> map,
  ) {
    return Student(
      uid: uid,
      email: map['email'] as String,
      username: map['username'] as String,
      firstName: map['firstName'] as String?,
      lastName: map['lastName'] as String?,
      age: map['age'] as int?,
      bio: map['bio'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'age': age,
      'bio': bio,
      'avatarUrl': avatarUrl,
    };
  }
}