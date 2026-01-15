import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/EnrollmentModel.dart';

class EnrollmentService {
  static const String baseUrl = 'http://192.168.1.3:3002/api/enrollments';

  static Future<bool> createEnrollment(String userId, String courseId) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'course_id': courseId}),
      );

      if (response.statusCode == 200) {
        return true; 
      } else {
        
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Failed to enroll');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
  

  static Future<List<Enrollment>> getEnrollmentsByUser(String userId) async {
    try {
     
      final response = await http.get(Uri.parse('$baseUrl/user/$userId'));

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);  
        return jsonResponse.map((data) => Enrollment.fromJson(data)).toList();
      } else {
        throw Exception('Failed to load enrollments');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
  // ... kode sebelumnya ...

  // GET ALL ENROLLMENTS (ADMIN)
  static Future<List<Enrollment>> getAllEnrollments() async {
    try {
      // Panggil ke root url (baseUrl) tanpa parameter user id
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Enrollment.fromJson(data)).toList();
      } else {
        throw Exception('Failed to load all enrollments');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
}
