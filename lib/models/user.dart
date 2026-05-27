class User {
  final int id;
  final String email;
  final String username;
  final String experienceLevel;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.experienceLevel,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      experienceLevel: json['experienceLevel'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'username': username,
    'experienceLevel': experienceLevel,
  };
}
