import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class ReactionService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>?> like({
    required int logbookId,
    required int userId,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/reactions/logbook/$logbookId/user/$userId/like'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  Future<Map<String, dynamic>?> dislike({
    required int logbookId,
    required int userId,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/reactions/logbook/$logbookId/user/$userId/dislike'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }
}
