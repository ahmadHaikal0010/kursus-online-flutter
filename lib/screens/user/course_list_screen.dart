import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/screens/user/list_review.dart'; 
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
  
  // --- Variabel User ID ---
  String? _currentUserId;
  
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
      String? userId;

      if (userData.success && userData.data != null) {
        userId = userData.data['id'].toString();
        final enrollments = await EnrollmentService.getUserEnrollments(userId);
        enrolledIds = enrollments.map((e) => e.courseId).toSet();
      }

      if (mounted) {
        setState(() {
          _courses = courses;
          _enrolledCourseIds = enrolledIds;
          _currentUserId = userId;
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

  void _openReviews(String courseId) {
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan login untuk melihat ulasan")),
      );
      return;
    }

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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Background lebih modern (abu muda)
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _courses.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off_rounded, size: 80, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      "No courses available",
                      style: GoogleFonts.poppins(color: Colors.grey[600]),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                itemCount: _courses.length,
                separatorBuilder: (context, index) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  final course = _courses[index];
                  final isEnrolled = _enrolledCourseIds.contains(course.id);

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF484B9F).withOpacity(0.08),
                          spreadRadius: 0,
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // BAGIAN ATAS: Info Utama
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Placeholder Gambar / Ikon Kursus
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [primaryColor.withOpacity(0.8), primaryColor],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.school_rounded, color: Colors.white, size: 30),
                              ),
                              const SizedBox(width: 16),
                              
                              // 2. Judul & Tag
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Badge FREE
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE0F7FA),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            "Free",
                                            style: GoogleFonts.poppins(
                                              color: const Color(0xFF006064),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                        // Icon Ulasan Kecil (Opsional)
                                        InkWell(
                                          onTap: () => _openReviews(course.id),
                                          borderRadius: BorderRadius.circular(20),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child: Icon(Icons.star_rounded, size: 20, color: Colors.amber[400]),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      course.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: const Color(0xFF2D3142),
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Deskripsi
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            course.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF9093A3),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                        
                        // BAGIAN BAWAH: Tombol Aksi
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Row(
                            children: [
                              // Tombol Lihat Ulasan (Secondary)
                              Expanded(
                                flex: 2,
                                child: OutlinedButton.icon(
                                  onPressed: () => _openReviews(course.id),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.grey[700],
                                    side: BorderSide(color: Colors.grey[300]!),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: Icon(Icons.comment_outlined, size: 16, color: Colors.grey[600]),
                                  label: Text(
                                    "Review",
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              
                              // Tombol Enroll (Primary)
                              Expanded(
                                flex: 3,
                                child: ElevatedButton(
                                  onPressed: isEnrolled ? null : () => _enroll(course.id),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isEnrolled ? Colors.green[500] : primaryColor,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: Colors.green[50],
                                    disabledForegroundColor: Colors.green[700],
                                    elevation: isEnrolled ? 0 : 4,
                                    shadowColor: primaryColor.withOpacity(0.4),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isEnrolled 
                                    ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.check_circle, size: 18),
                                          const SizedBox(width: 6),
                                          Text("Enrolled", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                                        ],
                                      )
                                    : Text("Enroll Now", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}