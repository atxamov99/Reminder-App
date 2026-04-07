import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.0.160:5000'; // Wi-Fi IP
  // Ngrok: https://aphotic-verbally-nikia.ngrok-free.dev (eskirgan)
  // Android emulator uchun: http://10.0.2.2:5000
  // iOS simulator uchun: http://localhost:5000

  static const Duration _timeout = Duration(seconds: 10);

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // AUTH
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: await _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  // REMINDERS
  static Future<List<dynamic>> getReminders() async {
    final res = await http.get(
      Uri.parse('$baseUrl/reminders'),
      headers: await _headers(auth: true),
    ).timeout(_timeout);
    final data = jsonDecode(res.body);
    return data is List ? data : data['reminders'] ?? [];
  }

  static Future<Map<String, dynamic>> createReminder(Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/reminders'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> toggleComplete(String id, bool isCompleted) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/reminders/$id'),
      headers: await _headers(auth: true),
      body: jsonEncode({'isCompleted': isCompleted}),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateReminder(String id, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/reminders/$id'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    ).timeout(_timeout);
    return jsonDecode(res.body);
  }

  static Future<void> deleteReminder(String id) async {
    await http.delete(
      Uri.parse('$baseUrl/reminders/$id'),
      headers: await _headers(auth: true),
    ).timeout(_timeout);
  }
}
