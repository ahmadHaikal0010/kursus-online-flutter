import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/services/enrollment_service.dart';

class AdminEnrollmentScreen extends StatefulWidget {
  const AdminEnrollmentScreen({super.key});

  @override
  State<AdminEnrollmentScreen> createState() => _AdminEnrollmentScreenState();
}

class _AdminEnrollmentScreenState extends State<AdminEnrollmentScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _adminData = []; // List gabungan Enrollment + Course

  @override
  void initState() {
    super.initState();
    _fetchAllEnrollments();
  }

  Future<void> _fetchAllEnrollments() async {
    setState(() => _isLoading = true);
    try {
      // 1. Ambil SEMUA data enrollment dari Python
      List<Enrollment> allEnrollments = await EnrollmentService.getAllEnrollments();

      List<Map<String, dynamic>> temp = [];

      // 2. Looping untuk ambil Detail Judul Course dari Node.js
      // (Tips: Di aplikasi real production, ini sebaiknya pakai Pagination agar tidak berat)
      for (var item in allEnrollments) {
        try {
          // Ambil detail course
          Course course = await CourseService.getCourseById(item.courseId);
          
          temp.add({
            'enrollment': item,
            'courseTitle': course.title, // Judul Kursus
            'userId': item.userId,       // ID User
          });
        } catch (e) {
          // Jika course sudah dihapus tapi masih ada di history enroll
          temp.add({
            'enrollment': item,
            'courseTitle': "Unknown Course (Deleted)",
            'userId': item.userId,
          });
        }
      }

      if (mounted) {
        setState(() {
          _adminData = temp;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _adminData.isEmpty
              ? Center(child: Text("No enrollments found.", style: GoogleFonts.poppins()))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _adminData.length,
                  itemBuilder: (context, index) {
                    final data = _adminData[index];
                    final Enrollment enrollment = data['enrollment'];
                    final String courseTitle = data['courseTitle'];
                    final String userId = data['userId'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.redAccent.withOpacity(0.2),
                          child: const Icon(Icons.person, color: Colors.redAccent),
                        ),
                        title: Text(
                          courseTitle, // Judul Kursus
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("User ID: $userId"),
                            Text(
                              "Date: ${enrollment.enrolledAt}",
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.check_circle, color: Colors.green),
                      ),
                    );
                  },
                ),
    );
  }
}