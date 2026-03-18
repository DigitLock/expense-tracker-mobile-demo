import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  String? _token;
  String? _email;

  String? get token => _token;
  String? get email => _email;
  bool get isAuthenticated => _token != null;

  Future<void> login({
    required String baseUrl,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/api/v1/auth/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['error'] ?? 'Login failed (${response.statusCode})');
    }

    final body = jsonDecode(response.body);
    _token = body['data']['token'];
    _email = email;
  }

  void logout() {
    _token = null;
    _email = null;
  }
}
