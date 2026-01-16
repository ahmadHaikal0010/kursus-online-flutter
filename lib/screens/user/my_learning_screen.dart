import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/screens/user/list_review.dart';
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/services/enrollment_service.dart';
import 'package:khursus_online/services/user_service.dart';

class MyLearningScreen extends StatefulWidget {
  const MyLearningScreen({super.key});

  @override
  State<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends State<MyLearningScreen> {
  List<Course> _enrolledCourses = [];
  bool _isLoading = true;
  String? _currentUserId;

  // Warna Tema
  final Color primaryColor = const Color(0xFF484B9F);
  final Color scaffoldBgColor = const Color(0xFFF5F7FA);

  @override
  void initState() {
    super.initState();
    _fetchMyCourses();
  }

  Future<void> _fetchMyCourses() async {
    setState(() => _isLoading = true);
    try {
      final userData = await UserService.getProfile();
      if (userData.success && userData.data != null) {
        final userId = userData.data['id'].toString();
        final enrollments = await EnrollmentService.getUserEnrollments(userId);

        final allCourses = await CourseService.getCourses();

        final List<Course> matched = [];
        for (var enrollment in enrollments) {
          final course = allCourses.firstWhere(
            (c) => c.id == enrollment.courseId,
            orElse: () => Course(id: '', title: 'Unknown', description: ''),
          );
          if (course.id.isNotEmpty) {
            matched.add(course);
          }
        }

        setState(() {
          _enrolledCourses = matched;
          _currentUserId = userId;
        });
      }
    } catch (e) {
      print("Error loading my courses: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Navigasi ke Halaman Review
  void _openReviews(String courseId) {
    if (_currentUserId == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseReviewsScreen(
          courseId: courseId,
          currentUserId: _currentUserId!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBgColor,

      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : RefreshIndicator(
              color: primaryColor,
              onRefresh: _fetchMyCourses,
              child: _enrolledCourses.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      itemCount: _enrolledCourses.length,
                      itemBuilder: (context, index) {
                        final course = _enrolledCourses[index];
                        return _buildCourseCard(course);
                      },
                    ),
            ),
    );
  }

  // Widget untuk tampilan kosong
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.school_outlined,
                size: 80,
                color: primaryColor.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Belum ada kursus aktif",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Mulai perjalanan belajar Anda sekarang!",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Card Kursus Baru
  // Widget Card Kursus Baru
  Widget _buildCourseCard(Course course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            spreadRadius: 2,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bagian Atas: Icon & Judul
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail Placeholder
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor.withOpacity(0.8), primaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      course.title.isNotEmpty
                          ? course.title[0].toUpperCase()
                          : 'C',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Informasi Teks
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "Sedang Dipelajari",
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.green[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        course.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Garis Pemisah
          Divider(height: 1, thickness: 1, color: Colors.grey[100]),

          // Bagian Bawah: Tombol Aksi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Tombol Review
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openReviews(course.id),
                    icon: Icon(
                      Icons.star_outline_rounded,
                      size: 18,
                      color: Colors.amber[700],
                    ),
                    label: Text(
                      "Ulasan",
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[800],
                      side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                // Tombol Lanjut dihapus, jadi Row hanya ada satu tombol
              ],
            ),
          ),
        ],
      ),
    );
  }
}
