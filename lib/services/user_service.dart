import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/ModelUser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static const String baseUrl = 'http://192.168.1.3:8080';

  static Future<ModelUser> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      return ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  static Future<ModelUser> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final result = ModelUser.fromJson(
        jsonDecode(response.body),
        response.statusCode,
      );

      if (result.success) {
        final prefs = await SharedPreferences.getInstance();

        if (result.token != null) {
          await prefs.setString('token', result.token!);
        }

        if (result.role != null) {
          await prefs.setString('role', result.role!);
        }

        if (result.id != null) {
          await prefs.setString('user_id', result.id!);
          print("Login Sukses. ID Disimpan: ${result.id}");
        } else {
          print(
            "Warning: Login sukses tapi ID user tidak ditemukan di response.",
          );
        }
      }
      return result;
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  // GET PROFILE
  static Future<ModelUser> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  // ADMIN DASHBOARD DATA
  static Future<ModelUser> getAdminData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/admin-dashboard'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  // UPDATE PROFILE
  static Future<ModelUser> updateProfile(
    String name,
    String email,
    String password,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      return ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
