import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/CourseModel.dart';

class CourseService {
  static const String baseUrl = 'http://192.168.1.3:3000/api/courses';

  // GET ALL COURSES
  static Future<List<Course>> getCourses() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((e) => Course.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching courses: $e');
      return [];
    }
  }

  // CREATE COURSE
  static Future<bool> createCourse(String title, String description) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'title': title, 'description': description}),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // UPDATE COURSE
  static Future<bool> updateCourse(
    String id,
    String title,
    String description,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'title': title, 'description': description}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // DELETE COURSE
  static Future<bool> deleteCourse(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Course> getCourseById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 200) {
        
        return Course.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('Course not found');
      } else {
        throw Exception('Failed to load course detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error connecting to Course Service: $e');
    }
  }
}
