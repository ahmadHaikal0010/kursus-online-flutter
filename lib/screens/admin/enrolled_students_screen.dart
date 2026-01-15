import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/services/enrollment_service.dart';
import 'package:khursus_online/services/course_service.dart';

class EnrolledStudentsScreen extends StatefulWidget {
  const EnrolledStudentsScreen({super.key});

  @override
  State<EnrolledStudentsScreen> createState() => _EnrolledStudentsScreenState();
}

class _EnrolledStudentsScreenState extends State<EnrolledStudentsScreen> {
  List<Course> _courses = [];
  List<Enrollment> _allEnrollments = [];
  bool _isLoading = true;
  final Color primaryColor = const Color(0xFF484B9F);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final courses = await CourseService.getCourses();
      
      // Karena backend FastAPI Anda hanya menyediakan endpoint per-user,
      // Kita perlu mensimulasikan "All Enrollments" jika endpoint /api/enrollments belum ada.
      // Namun jika Anda sudah menambahkan endpoint GET / di FastAPI, ini akan bekerja.
      final enrollments = await EnrollmentService.getAllEnrollments();

      print("DEBUG: Fetched ${courses.length} courses");
      print("DEBUG: Fetched ${enrollments.length} total enrollments");

      if (mounted) {
        setState(() {
          _courses = courses;
          _allEnrollments = enrollments;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching admin data: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showStudentDetails(Course course, List<Enrollment> courseEnrollments) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Enrolled Students",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  course.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Divider(height: 30),
                Expanded(
                  child: courseEnrollments.isEmpty
                      ? Center(
                          child: Text(
                            "No students enrolled yet",
                            style: GoogleFonts.poppins(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: courseEnrollments.length,
                          itemBuilder: (context, index) {
                            final enrollment = courseEnrollments[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: primaryColor.withOpacity(0.1),
                                child: Text(
                                  "${index + 1}",
                                  style: TextStyle(color: primaryColor, fontSize: 12),
                                ),
                              ),
                              title: Text(
                                "User ID: ${enrollment.userId}",
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                              subtitle: Text(
                                "Enrolled at: ${enrollment.enrolledAt.toString().split(' ')[0]}",
                                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                              ),
                              trailing: const Icon(Icons.verified_user, color: Colors.green, size: 16),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F9),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        child: _courses.isEmpty
            ? ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                  Center(child: Text("No courses available", style: GoogleFonts.poppins())),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _courses.length,
                itemBuilder: (context, index) {
                  final course = _courses[index];
                  // Filter enrollment berdasarkan ID Kursus
                  // Pastikan perbandingan ID aman (string vs string)
                  final courseEnrollments = _allEnrollments
                      .where((e) => e.courseId.toString() == course.id.toString())
                      .toList();

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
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
                        child: Icon(Icons.book, color: primaryColor),
                      ),
                      title: Text(
                        course.title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.people, size: 14, color: primaryColor),
                            const SizedBox(width: 4),
                            Text(
                              "${courseEnrollments.length} Students Enrolled",
                              style: GoogleFonts.poppins(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showStudentDetails(course, courseEnrollments),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
