import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/logbook.dart';
import 'auth_service.dart';

class LogbookService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Obtener todas las publicaciones
  Future<List<Logbook>> getAllLogbooks({int page = 0, int size = 20}) async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('${ApiConfig.logbooks}?page=$page&size=$size'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List content = data['content'];
      return content.map((json) => Logbook.fromJson(json)).toList();
    }
    return [];
  }

  // Crear publicación
  Future<bool> createLogbook({
    required int userId,
    required String title,
    required String content,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('${ApiConfig.logbooks}/user/$userId'),
      headers: headers,
      body: jsonEncode({'title': title, 'content': content}),
    );
    return response.statusCode == 201;
  }

  // Eliminar publicación
  Future<bool> deleteLogbook({
    required int logbookId,
    required int userId,
  }) async {
    final headers = await _headers();
    final response = await http.delete(
      Uri.parse('${ApiConfig.logbooks}/$logbookId/user/$userId'),
      headers: headers,
    );
    return response.statusCode == 204;
  }
}
