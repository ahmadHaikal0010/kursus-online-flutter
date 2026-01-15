import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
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
  final Color primaryColor = const Color(0xFF484B9F);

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
        
        // Fetch all courses to match IDs (simple way since backend doesn't join)
        final allCourses = await CourseService.getCourses();
        
        final List<Course> matched = [];
        for (var enrollment in enrollments) {
          final course = allCourses.firstWhere(
            (c) => c.id == enrollment.courseId,
            orElse: () => Course(id: '', title: 'Unknown Course', description: ''),
          );
          if (course.id.isNotEmpty) {
            matched.add(course);
          }
        }
        
        setState(() {
          _enrolledCourses = matched;
        });
      }
    } catch (e) {
      print("Error loading my courses: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _fetchMyCourses,
      child: _enrolledCourses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    "You haven't enrolled in any courses yet.",
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _enrolledCourses.length,
              itemBuilder: (context, index) {
                final course = _enrolledCourses[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.play_circle_fill, color: primaryColor),
                    ),
                    title: Text(
                      course.title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "Continue learning",
                      style: GoogleFonts.poppins(fontSize: 12, color: primaryColor),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Navigate to course content
                    },
                  ),
                );
              },
            ),
    );
  }
}
