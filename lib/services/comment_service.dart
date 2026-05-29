import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/comment.dart';
import 'auth_service.dart';

class CommentService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Comment>> getComments(int logbookId) async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/comments/logbook/$logbookId'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Comment.fromJson(json)).toList();
    }
    return [];
  }

  Future<Comment?> createComment({
    required int logbookId,
    required int userId,
    required String content,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/comments/logbook/$logbookId/user/$userId'),
      headers: headers,
      body: jsonEncode({'content': content}),
    );
    if (response.statusCode == 201) {
      return Comment.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<bool> deleteComment({
    required int commentId,
    required int userId,
  }) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/api/comments/$commentId/user/$userId'),
      headers: headers,
    );
    return response.statusCode == 204;
  }
}
