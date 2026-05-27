import 'user.dart';

class Logbook {
  final int id;
  final String title;
  final String content;
  final User user;

  Logbook({
    required this.id,
    required this.title,
    required this.content,
    required this.user,
  });

  factory Logbook.fromJson(Map<String, dynamic> json) {
    return Logbook(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      user: User.fromJson(json['user']),
    );
  }
}
