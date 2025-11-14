import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class VisitbookService {
  static const String baseUrl = 'https://manailluu.com/api';

  static Future<Map<String, String>> fetchUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final adminId = prefs.getString('admin_id') ?? '';

    final response = await http
        .get(Uri.parse('$baseUrl/view_profile_by_id.php?admin_id=$adminId'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['status'] == 'success' && data['data'] != null) {
        final userData = data['data'][0];
        return {
          'name': userData['admin_fullname'] ?? 'Unknown',
          'email': userData['admin_email'] ?? 'Unknown',
          'rm': userData['rm'] ?? 'undefined',
          'branch': userData['branch'] ?? 'undefined',
        };
      }
    }

    return {
      'name': 'Unknown',
      'email': 'Unknown',
      'rm': 'undefined',
      'branch': 'undefined',
    };
  }

  static Future<Map<String, String>> fetchVisitBookStats() async {
    final response = await http.get(Uri.parse('$baseUrl/visit_book.php'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['status'] == 'success' && data['data'] != null) {
        final stats = data['data'][0];
        return {
          'totalLeads': stats['total_leads'].toString(),
          'notInterested': stats['not_interested'].toString(),
          'callBack': stats['call_back'].toString(),
          'interested': stats['interested'].toString(),
        };
      }
    }

    return {
      'totalLeads': '0',
      'notInterested': '0',
      'callBack': '0',
      'interested': '0',
    };
  }

  static Future<List<Map<String, String>>> fetchCalendarEvents(
      String date) async {
    final url = '$baseUrl/calender.php?visit_date=$date';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == 'success' && data['data'] != null) {
          return List<Map<String, String>>.from(data['data'].map((event) {
            return {
              'lead_id':
                  event['lead_id']?.toString() ?? '', // Storing the lead_id
              'title': event['customer_name']?.toString() ?? '',
              'eventType': event['status']?.toString() ?? '',
              'status': event['status']?.toString() ?? '',
              'visitdate': event['visit_date']?.toString() ?? '',
              'visittime': event['visit_time']?.toString() ?? '',
            };
          }));
        }
      }
    } catch (e) {
      print('Error fetching events: $e');
    }

    return [];
  }

  static Future<List<dynamic>> searchProperties(String query) async {
    if (query.isEmpty) return [];

    final response = await http
        .get(Uri.parse('$baseUrl/search_properties.php?search=$query'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['status'] == 'success' && data['data'] != null) {
        return data['data'];
      }
    }

    return [];
  }
}
