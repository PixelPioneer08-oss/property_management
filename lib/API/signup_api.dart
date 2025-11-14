import 'dart:convert';
import 'package:http/http.dart' as http;

class SignUpApi {
  static Future<Map<String, dynamic>> signUp(
      String email, String password) async {
    final String url = 'https://dvsoft.in/visitbook/signup_api.php';
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print("API Response: ${response.body}");

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> responseData = json.decode(response.body);
          return responseData;
        } catch (e) {
          print("JSON Decode Error: $e");
          return {'status': 'error', 'message': 'Invalid response format'};
        }
      } else {
        return {'status': 'error', 'message': 'Signup failed or server issue'};
      }
    } catch (error) {
      print("Network Error: $error");
      return {'status': 'error', 'message': 'Failed to connect: $error'};
    }
  }
}
