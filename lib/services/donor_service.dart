import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/model_donor.dart';

class DonorService {
  static Future<List<DonorModel>> fetchDonors() async {
    final response = await http.get(
      Uri.parse('https://uat.ratnakukshi.org/api/donor/list'),
    );

    print("STATUS 👉 ${response.statusCode}");
    print("BODY 👉 ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      /// 🔥 SAFE KEY HANDLING
      List list = data['data'] ?? data['donors'] ?? data ?? [];

      return list.map((e) => DonorModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load donors");
    }
  }
}
