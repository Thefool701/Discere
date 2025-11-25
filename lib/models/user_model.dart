class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String bio;
  final String photoUrl;
  final String subject;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.bio = '',
    this.photoUrl = '',
    this.subject = '',
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      bio: map['bio'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      subject: map['subject'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'role': role,
    'bio': bio,
    'photoUrl': photoUrl,
    'subject': subject,
  };
}
