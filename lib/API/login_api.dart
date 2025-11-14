import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginApi {
  // Function to handle login API request
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final String url =
        'https://manailluu.com/api/login_api.php?email=$email&password=$password';
    try {
      final response = await http.get(Uri.parse(url));

      print("API Response: ${response.body}");

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> responseData = json.decode(response.body);

          // Check if the response contains 'status' and 'data'
          if (responseData['status'] == 'success' &&
              responseData.containsKey('data') &&
              responseData['data'].isNotEmpty) {
            // Extract admin_id from the first element in the 'data' list
            String adminId = responseData['data'][0]['admin_id'].toString();
            await _storeAdminId(adminId); // Save the admin_id
            return responseData;  // Return the entire response data
          } else {
            return {'status': 'error', 'message': 'Admin ID not found'};
          }
        } catch (e) {
          print("JSON Decode Error: $e");
          return {'status': 'error', 'message': 'Invalid response format'};
        }
      } else {
        return {
          'status': 'error',
          'message': 'Invalid credentials or server issue'
        };
      }
    } catch (error) {
      print("Network Error: $error");
      return {'status': 'error', 'message': 'Failed to connect: $error'};
    }
  }

  // Helper function to store admin_id in SharedPreferences
  static Future<void> _storeAdminId(String adminId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_id', adminId); // Save the admin_id in SharedPreferences
    print("Stored admin_id: $adminId");
  }

  // Helper function to retrieve the stored admin_id (if needed)
  static Future<String?> getAdminId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('admin_id');
  }

  // Helper function to remove admin_id from SharedPreferences (if needed)
  static Future<void> clearAdminId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_id');
  }
}
