import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/ReviewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewService {
  static const String baseUrl = "http://10.174.197.253:3003";

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  // UPDATE: Menggunakan endpoint baru r.GET("/reviews/course/:course_id")
  static Future<List<Review>> getReviews(String courseId) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reviews/course/$courseId"));

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        if (body == null) return [];
        if (body is List) {
          return body.map((e) => Review.fromJson(e)).toList();
        }
      }
      return [];
    } catch (e) {
      print("Error koneksi review: $e");
      return [];
    }
  }

  // UPDATE: Menggunakan endpoint r.GET("/reviews/user/:user_id")
  static Future<List<Review>> getUserReviews(String userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/reviews/user/$userId"),
      );

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        if (body is List) {
          return body.map((e) => Review.fromJson(e)).toList();
        }
      }
      return [];
    } catch (e) {
      print("Error getUserReviews: $e");
      return [];
    }
  }

  static Future<void> addReview(Review review) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse("$baseUrl/reviews"),
      headers: headers,
      body: jsonEncode(review.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal menambahkan review");
    }
  }

  static Future<void> updateReview(String id, int rating, String comment) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse("$baseUrl/reviews/$id"),
      headers: headers,
      body: jsonEncode({
        "rating": rating,
        "comment": comment,
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal update review");
    }
  }

  static Future<void> deleteReview(String id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse("$baseUrl/reviews/$id"),
      headers: headers,
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal menghapus review");
    }
  }

  static Future<List<Review>> getAllReviewsForAdmin() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse("$baseUrl/admin/reviews"),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        if (body is List) {
          return body.map((e) => Review.fromJson(e)).toList();
        }
        return [];
      } else {
        throw Exception("Gagal (Status: ${response.statusCode})");
      }
    } catch (e) {
      rethrow;
    }
  }
}
