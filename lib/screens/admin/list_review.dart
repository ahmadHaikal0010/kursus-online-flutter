import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/ReviewModel.dart';
import 'package:khursus_online/services/review_services.dart';
// TAMBAHAN: Import Service & Model Course untuk ambil Judul
import 'package:khursus_online/services/course_service.dart';
import 'package:khursus_online/models/CourseModel.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  late Future<List<Review>> _allReviewsFuture;
  
  // Variable untuk menyimpan Judul Kursus (Key: ID Kursus, Value: Judul)
  Map<String, String> _courseTitles = {};

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _allReviewsFuture = ReviewService.getAllReviewsForAdmin();
    });
    // Panggil fungsi untuk ambil judul kursus secara terpisah
    _fetchCourseTitles();
  }

  // Fungsi Tambahan: Ambil data kursus agar bisa menampilkan Judul
  Future<void> _fetchCourseTitles() async {
    try {
      // Kita ambil semua course
      List<Course> courses = await CourseService.getCourses();
      
      // Kita masukkan ke dalam Map agar mudah dicari
      Map<String, String> tempMap = {};
      for (var course in courses) {
        tempMap[course.id] = course.title;
      }

      if (mounted) {
        setState(() {
          _courseTitles = tempMap;
        });
      }
    } catch (e) {
      print("Gagal mengambil nama kursus: $e");
    }
  }

  void _deleteReview(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Hapus Review?"),
        content: const Text("Tindakan ini akan menghapus ulasan secara permanen."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        await ReviewService.deleteReview(id);
        _refreshData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Review berhasil dihapus"),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          "Kelola Semua Ulasan",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1F2937)),
      ),
      body: FutureBuilder<List<Review>>(
        future: _allReviewsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text("Gagal memuat data", style: GoogleFonts.poppins()),
                  TextButton(
                    onPressed: _refreshData,
                    child: const Text("Coba Lagi"),
                  )
                ],
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    "Belum ada ulasan masuk.",
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final reviews = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async => _refreshData(),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: reviews.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final review = reviews[index];
                
                // --- LOGIKA MENGAMBIL JUDUL ---
                // Cek apakah ID Kursus ada di Map judul yang kita ambil tadi
                // Jika ada, pakai judulnya. Jika belum loading/tidak ada, pakai ID-nya.
                final String courseDisplayName = _courseTitles[review.courseId] ?? "Course ID: ${review.courseId}";

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- HEADER: JUDUL KURSUS & Tombol Hapus ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // TAMPILAN JUDUL KURSUS
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFC7D2FE)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.class_, size: 14, color: Color(0xFF4F46E5)),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        courseDisplayName, // <--- SUDAH JADI JUDUL
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF4338CA),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => _deleteReview(review.id),
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: Colors.red[400],
                              tooltip: "Hapus Review",
                              splashRadius: 20,
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        
                        const Divider(height: 24, thickness: 1, color: Color(0xFFF3F4F6)),

                        // --- USER INFO & RATING ---
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFE5E7EB),
                              ),
                              child: const CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.white,
                                child: Icon(Icons.person, size: 20, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // --- KEMBALI KE ID USER ---
                                Text(
                                  "User #${review.userId}", // <--- TAMPILKAN ID USER LAGI
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: const Color(0xFF111827),
                                  ),
                                ),
                                Row(
                                  children: List.generate(5, (starIndex) {
                                    return Icon(
                                      starIndex < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                                      color: Colors.amber[400],
                                      size: 16,
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // --- KOMENTAR ---
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            review.comment.isEmpty ? "Tidak ada komentar." : review.comment,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: const Color(0xFF374151),
                              height: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // --- FOOTER: TANGGAL ---
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            review.createdAt.isNotEmpty 
                                ? review.createdAt.split('T')[0] 
                                : "-",
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF9CA3AF),
                              fontStyle: FontStyle.italic,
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
        },
      ),
    );
  }
}