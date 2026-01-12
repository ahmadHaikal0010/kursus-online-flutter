import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:khursus_online/models/ModelUser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  
  static const String baseUrl = 'http://10.0.2.2:8080';

  // REGISTER
  static Future<ModelUser> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );
      return ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
    } catch (e) {
      return ModelUser(success: false, message: 'Error: $e');
    }
  }

  // LOGIN
  static Future<ModelUser> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final result = ModelUser.fromJson(jsonDecode(response.body), response.statusCode);
      
      if (result.success && result.token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', result.token!);
        
        if (result.role != null) {
          await prefs.setString('role', result.role!);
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
  static Future<ModelUser> updateProfile(String name, String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password 
        })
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