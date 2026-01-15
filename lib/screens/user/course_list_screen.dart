import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/services/enrollment_service.dart';
import 'package:khursus_online/services/user_service.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  List<Course> _courses = [];
  Set<String> _enrolledCourseIds = {};
  bool _isLoading = true;
  final Color primaryColor = const Color(0xFF484B9F);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final courses = await CourseService.getCourses();
      final userData = await UserService.getProfile();
      
      Set<String> enrolledIds = {};
      if (userData.success && userData.data != null) {
        final userId = userData.data['id'].toString();
        final enrollments = await EnrollmentService.getUserEnrollments(userId);
        enrolledIds = enrollments.map((e) => e.courseId).toSet();
      }

      if (mounted) {
        setState(() {
          _courses = courses;
          _enrolledCourseIds = enrolledIds;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading data: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _enroll(String courseId) async {
    final userData = await UserService.getProfile();
    if (!userData.success || userData.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    final userId = userData.data['id'].toString();
    final success = await EnrollmentService.enrollCourse(userId, courseId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enrolled successfully!"),
          backgroundColor: Colors.green,
        ),
      );
      _loadData(); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enrollment failed or already enrolled"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: _courses.isEmpty
          ? Center(
              child: Text(
                "No courses available",
                style: GoogleFonts.poppins(),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _courses.length,
              itemBuilder: (context, index) {
                final course = _courses[index];
                final isEnrolled = _enrolledCourseIds.contains(course.id);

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
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                course.title,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Free",
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          course.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isEnrolled ? null : () => _enroll(course.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isEnrolled ? Colors.green : primaryColor,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.green.withOpacity(0.6),
                              disabledForegroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (isEnrolled) ...[
                                  const Icon(Icons.check_circle_outline, size: 18),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  isEnrolled ? "Enrolled" : "Enroll Now",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
