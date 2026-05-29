import 'user.dart';

class Logbook {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final DateTime? createdAt;
  final int commentCount;
  final int likes;
  final int dislikes;
  final User user;

  Logbook({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    this.createdAt,
    this.commentCount = 0,
    this.likes = 0,
    this.dislikes = 0,
    required this.user,
  });

  factory Logbook.fromJson(Map<String, dynamic> json) {
    return Logbook(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['imageUrl'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      commentCount: json['commentCount'] ?? 0,
      likes: json['likes'] ?? 0,
      dislikes: json['dislikes'] ?? 0,
      user: User.fromJson(json['user']),
    );
  }
}
