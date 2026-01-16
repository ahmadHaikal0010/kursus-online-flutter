import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/ReviewModel.dart';
import 'package:shared_preferences/shared_preferences.dart'; // TAMBAHAN PENTING
// Sesuaikan path model kamu

class ReviewService {
  // IP Backend (Pastikan IP ini benar dan server jalan)
  static const String baseUrl = "http://192.168.18.176:3003";

  // --- Helper untuk Mengambil Header + Token ---
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    // 'token' adalah key saat kamu menyimpan token login.
    // Jika kamu menyimpannya dengan nama lain (misal 'auth_token'), sesuaikan di sini.
    final token = prefs.getString('token') ?? '';

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token", // Mengirim Token ke Backend
    };
  }

  // 1. GET Reviews (Biasanya public, tidak butuh token, tapi tidak masalah jika ada)
  static Future<List<Review>> getReviews(String courseId) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/reviews/$courseId"));

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        if (body == null) return [];
        if (body is List) {
          return body.map((e) => Review.fromJson(e)).toList();
        }
        return [];
      } else {
        // Jangan throw error agar UI tidak crash, return kosong saja
        print("Gagal load review: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error koneksi review: $e");
      return [];
    }
  }

  // 2. POST Add Review (BUTUH TOKEN)
  static Future<void> addReview(Review review) async {
    final headers = await _getHeaders(); // Ambil header + token

    final response = await http.post(
      Uri.parse("$baseUrl/reviews"),
      headers: headers, // Gunakan header yang ada tokennya
      body: jsonEncode(review.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      // Decode error message dari backend agar muncul di SnackBar
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal menambahkan review");
    }
  }

  // 3. PUT Update Review (BUTUH TOKEN)
  static Future<void> updateReview(
    String id,
    int rating,
    String comment,
  ) async {
    final headers = await _getHeaders();

    final response = await http.put(
      Uri.parse("$baseUrl/reviews/$id"),
      headers: headers,
      body: jsonEncode({
        "rating": rating,
        "comment": comment,
        "course_id": "",
        "user_id": "",
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? "Gagal update review");
    }
  }

  // 4. DELETE Review (BUTUH TOKEN)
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

  // ADMIN: GET All Reviews (Semua Data)
  static Future<List<Review>> getAllReviewsForAdmin() async {
    try {
      final headers = await _getHeaders();

      // Panggil endpoint Admin yang sudah dibuat di Golang
      final response = await http.get(
        Uri.parse("$baseUrl/admin/reviews"),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);

        // Handle jika data null atau kosong
        if (body == null) return [];

        if (body is List) {
          return body.map((e) => Review.fromJson(e)).toList();
        }
        return [];
      } else {
        throw Exception(
          "Gagal mengambil data admin (Status: ${response.statusCode})",
        );
      }
    } catch (e) {
      print("Error Admin Fetch: $e");
      rethrow; // Lempar error agar UI bisa menampilkan pesan
    }
  }
}
