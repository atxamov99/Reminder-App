import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://aphotic-verbally-nikia.ngrok-free.dev';

  static const Duration _timeout = Duration(seconds: 10);

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  // REMINDERS
  static Future<List<dynamic>> getReminders() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/reminders'),
      headers: _headers,
    ).timeout(_timeout);
    final data = jsonDecode(res.body);
    return data is List ? data : data['reminders'] ?? [];
  }

  static Future<Map<String, dynamic>> createReminder(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/reminders'),
      headers: _headers,
      body: jsonEncode(body),
    ).timeout(_timeout);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = "Server xatosi: ${res.statusCode}";
      try {
        final err = jsonDecode(res.body);
        if (err is Map && err['message'] != null) msg = err['message'].toString();
      } catch (_) {}
      throw Exception(msg);
    }
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> toggleComplete(String id, bool isCompleted) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/reminders/$id'),
      headers: _headers,
      body: jsonEncode({'isCompleted': isCompleted}),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateReminder(String id, Map<String, dynamic> body) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/reminders/$id'),
      headers: _headers,
      body: jsonEncode(body),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<void> deleteReminder(String id) async {
    await http.delete(
      Uri.parse('$baseUrl/api/reminders/$id'),
      headers: _headers,
    ).timeout(_timeout);
  }
}
