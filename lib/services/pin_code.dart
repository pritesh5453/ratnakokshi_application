import 'dart:convert';
import 'package:http/http.dart' as http;

class PincodeService {
  static Future<Map<String, String>?> getPincodeDetails(String pincode) async {
    try {
      final response = await http.get(
        Uri.parse("https://api.postalpincode.in/pincode/$pincode"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data[0]['Status'] == 'Success') {
          final postOffice = data[0]['PostOffice'][0];

          return {
            "district": postOffice['District'] ?? '',
            "state": postOffice['State'] ?? '',
            "village": postOffice['Name'] ?? '',
            "taluka": postOffice['Block'] ?? '',
          };
        }
      }
    } catch (e) {
      print("Pincode API Error: $e");
    }

    return null;
  }
}
