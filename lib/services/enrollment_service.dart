import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EnrollmentService {
  static const String baseUrl = 'http://192.168.18.176:3002/api/enrollments';

  static Future<bool> enrollCourse(String userId, String courseId) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'course_id': courseId,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error enrolling: $e');
      return false;
    }
  }

  static Future<List<Enrollment>> getUserEnrollments(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/user/$userId'));
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((e) => Enrollment.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching enrollments: $e');
      return [];
    }
  }

  // Tambahkan fungsi untuk admin jika backend mendukung (biasanya tanpa parameter user_id)
  // Untuk sementara kita gunakan endpoint user_id jika admin ingin melihat user tertentu
  static Future<List<Enrollment>> getAllEnrollments() async {
    try {
      // Jika backend FastAPI belum memiliki GET / (all), ini mungkin akan error
      // Namun biasanya standar REST menyediakan GET /api/enrollments untuk admin
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((e) => Enrollment.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching all enrollments: $e');
      return [];
    }
  }
}
