import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginResult {
  final bool success;
  final String message;
  final dynamic data;

  LoginResult({required this.success, required this.message, this.data});
}

class LoginService {
  static Future<LoginResult> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final url = Uri.parse("https://karyakarta.ratnakukshi.org/api/user/login");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
          "role": role.toLowerCase(), // IMPORTANT 🔥
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return LoginResult(
          success: data["success"] ?? false,
          message: data["message"] ?? "Login successful",
          data: data,
        );
      } else {
        return LoginResult(
          success: false,
          message: data["message"] ?? "Login failed",
        );
      }
    } catch (e) {
      return LoginResult(success: false, message: "Server error");
    }
  }
}
