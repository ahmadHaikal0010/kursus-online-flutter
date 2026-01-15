import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/services/enrollment_service.dart';
import 'package:intl/intl.dart'; 

class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  bool _isLoading = true;
  // Kita buat list Map untuk menyimpan gabungan Data Course + Tanggal Enroll
  List<Map<String, dynamic>> _myEnrolledCourses = [];
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchMyEnrollments();
  }

  Future<void> _fetchMyEnrollments() async {
    setState(() => _isLoading = true);
    try {
      // 1. Ambil ID User dari Login Session
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');

      if (userId == null) {
        throw Exception("User ID not found. Please login again.");
      }

      print("Fetching enrollment for user: $userId"); // Debug

      // 2. Panggil API Python (Dapat ID Course & Tanggal)
      List<Enrollment> enrollments = await EnrollmentService.getEnrollmentsByUser(userId);

      List<Map<String, dynamic>> loadedData = [];

      // 3. Looping untuk ambil Detail Judul dari Node.js
      for (var enrollment in enrollments) {
        try {
          // Panggil API Node.js berdasarkan course_id dari enrollment
          Course courseDetail = await CourseService.getCourseById(enrollment.courseId);
          
          // Gabungkan data
          loadedData.add({
            'course': courseDetail, // Object Course (Title, Desc)
            'enrollment': enrollment, // Object Enrollment (Date, ID)
          });
        } catch (e) {
          print("Course ID ${enrollment.courseId} not found in Node.js");
          // Skip jika course sudah dihapus di Node.js tapi masih ada di SQL
        }
      }

      if (mounted) {
        setState(() {
          _myEnrolledCourses = loadedData;
          _isLoading = false;
        });
      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  // Helper untuk format tanggal (Opsional)
  String _formatDate(String dateStr) {
    try {
      DateTime dt = DateTime.parse(dateStr);
      // Butuh package: intl
      // return DateFormat('dd MMM yyyy').format(dt); 
      return "${dt.day}-${dt.month}-${dt.year}"; // Manual format tanpa package
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMsg != null
              ? Center(child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)))
              : _myEnrolledCourses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.school_outlined, size: 80, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text("You haven't enrolled in any courses yet.",
                              style: GoogleFonts.poppins(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _myEnrolledCourses.length,
                      itemBuilder: (context, index) {
                        final data = _myEnrolledCourses[index];
                        final Course course = data['course'];
                        final Enrollment enrollment = data['enrollment'];

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.blueAccent.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.menu_book, color: Colors.blueAccent),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            course.title,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            "Enrolled on: ${_formatDate(enrollment.enrolledAt)}",
                                            style: GoogleFonts.poppins(
                                              fontSize: 12, 
                                              color: Colors.grey
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  course.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(color: Colors.black54),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Mulai Belajar...")),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF484B9F),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10)
                                      )
                                    ),
                                    child: const Text("Continue Learning"),
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}