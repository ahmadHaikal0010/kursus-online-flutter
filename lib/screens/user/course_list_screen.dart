import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Wajib ada untuk ambil ID user
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/models/EnrollmentModel.dart';
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/services/enrollment_service.dart'; // Pastikan ini sudah dibuat

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  List<Course> _courses = [];
  Set<String> _enrolledCourseIds = {};
  bool _isLoading = true;
  
  // Menandai course mana yang sedang loading (spinner di tombol)
  String? _enrollingCourseId; 
  
  // Menyimpan ID User yang sedang login
  String? _currentUserId; 

  final Color primaryColor = const Color(0xFF484B9F);

  @override
  void initState() {
    super.initState();
    _loadUserData(); // 1. Ambil data user dari HP
    _fetchCourses(); // 2. Ambil data course dari Server Node.js
  }

  // === AMBIL ID USER DARI SESI LOGIN ===
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Mengambil ID yang disimpan saat login di UserService.dart
      _currentUserId = prefs.getString('user_id');
      print("Current User ID: $_currentUserId"); // Debugging di Console
    });
  }

  // === AMBIL DATA KURSUS (GET) ===
  Future<void> _fetchCourses() async {
    setState(() => _isLoading = true);
    try {
      final courses = await CourseService.getCourses();
      setState(() {
        _courses = courses;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching courses: $e")),
      );
    }
  }

  // === PROSES ENROLL (POST) ===
  Future<void> _handleEnrollment(String courseId) async {
    // Validasi 1: Cek apakah user sudah login (ID ada)
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Session expired or Invalid ID. Please Login again."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _enrollingCourseId = courseId; // Nyalakan loading di tombol spesifik
    });

    try {
      // Panggil API Python (FastAPI)
      await EnrollmentService.createEnrollment(_currentUserId!, courseId);

      if (!mounted) return;

      // Sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Successfully enrolled!", style: GoogleFonts.poppins()),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      // Di sini bisa ditambahkan navigasi ke halaman 'My Courses' jika mau

    } catch (e) {
      if (!mounted) return;
      
      // Gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed: ${e.toString().replaceAll('Exception: ', '')}"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enrollingCourseId = null; // Matikan loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tampilan Loading Awal
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _fetchCourses();
              _loadUserData();
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _fetchCourses();
          await _loadUserData();
        },
        child: _courses.isEmpty
            ? Center(
                child: Text(
                  "No courses available yet.",
                  style: GoogleFonts.poppins(),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _courses.length,
                itemBuilder: (context, index) {
                  final course = _courses[index];
                  
                  // Cek apakah tombol di kartu ini sedang loading
                  final isEnrollingThis = _enrollingCourseId == course.id;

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
                          // Judul & Badge Free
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
                              const SizedBox(width: 8),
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
                          
                          // Deskripsi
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
                          
                          // Tombol Enroll
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              // Logic Disable Tombol:
                              // 1. Jika tombol ini sedang loading
                              // 2. ATAU jika ada tombol course LAIN yang sedang loading
                              // 3. ATAU jika ID user belum berhasil diambil
                              onPressed: (isEnrollingThis || _enrollingCourseId != null || _currentUserId == null) 
                                  ? null 
                                  : () => _handleEnrollment(course.id),
                              
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                // Warna saat disabled (loading/error user id)
                                disabledBackgroundColor: primaryColor.withOpacity(0.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: isEnrollingThis
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "Enroll Now",
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}