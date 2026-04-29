import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ratnakokshi_application/models/diksharthi_model.dart';

class DiksharthiService {
  static Future<List<dynamic>> fetchDiksharthi() async {
    final url = Uri.parse(
      "https://karyakarta.ratnakukshi.org/api/get-diksharthi",
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Handle different possible API response structures
        if (data is List) {
          // Direct array response
          return data;
        } else if (data is Map<String, dynamic>) {
          // Check for common response patterns
          if (data.containsKey('data') && data['data'] is List) {
            return data['data'];
          } else if (data.containsKey('diksharthi') &&
              data['diksharthi'] is List) {
            return data['diksharthi'];
          } else if (data.containsKey('records') && data['records'] is List) {
            return data['records'];
          } else if (data.containsKey('result') && data['result'] is List) {
            return data['result'];
          } else {
            // If no known structure, return the whole map as single item
            return [data];
          }
        } else {
          // Unknown format
          return [];
        }
      } else {
        print('API Error: Status ${response.statusCode}');
        print('Response: ${response.body}');
        return [];
      }
    } catch (e) {
      print('API Exception: $e');
      return [];
    }
  }

  static Future<bool> createDiksharthi(Map<String, dynamic> formData) async {
    final url = Uri.parse(
      "https://karyakarta.ratnakukshi.org/api/create-diksharthi",
    );

    try {
      // Convert form data to URL-encoded string
      final body = formData.entries
          .map((entry) {
            return '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value.toString())}';
          })
          .join('&');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Create API Response: $data');

        // Check if the response indicates success
        if (data is Map<String, dynamic>) {
          if (data['success'] == true || data['status'] == 'success') {
            return true;
          } else if (data['message'] != null) {
            print('Create API Error: ${data['message']}');
          }
        }
        return false;
      } else {
        print('Create API Error: Status ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Create API Exception: $e');
      return false;
    }
  }

  static Future<bool> updateDiksharthi(
    String id,
    Map<String, dynamic> formData,
  ) async {
    final url = Uri.parse(
      "https://karyakarta.ratnakukshi.org/api/update-diksharthi/$id",
    );

    try {
      // Convert form data to URL-encoded string
      final body = formData.entries
          .map((entry) {
            return '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value.toString())}';
          })
          .join('&');

      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Update API Response: $data');

        // Check if the response indicates success
        if (data is Map<String, dynamic>) {
          if (data['success'] == true || data['status'] == 'success') {
            return true;
          } else if (data['message'] != null) {
            print('Update API Error: ${data['message']}');
          }
        }
        return false;
      } else {
        print('Update API Error: Status ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Update API Exception: $e');
      return false;
    }
  }
}
