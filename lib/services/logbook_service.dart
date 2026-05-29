import 'dart:convert';
import 'dart:io';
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

  Future<bool> createLogbook({
    required int userId,
    required String title,
    required String content,
    File? imageFile,
  }) async {
    final headers = await _headers();

    String? imageUrl;

    // Si hay imagen, convertirla a base64
    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      final base64 = base64Encode(bytes);
      final ext = imageFile.path.split('.').last.toLowerCase();
      imageUrl = 'data:image/$ext;base64,$base64';
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.logbooks}/user/$userId'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'content': content,
        ?'imageUrl': imageUrl,
      }),
    );
    return response.statusCode == 201;
  }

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
