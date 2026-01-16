import 'package:flutter/material.dart';
import 'dart:math'; // Import untuk warna random avatar
import 'package:khursus_online/models/ReviewModel.dart';
import 'package:khursus_online/services/review_services.dart';

class CourseReviewsScreen extends StatefulWidget {
  final String courseId;
  final String currentUserId;

  const CourseReviewsScreen({
    Key? key,
    required this.courseId,
    required this.currentUserId,
  }) : super(key: key);

  @override
  _CourseReviewsScreenState createState() => _CourseReviewsScreenState();
}

class _CourseReviewsScreenState extends State<CourseReviewsScreen> {
  late Future<List<Review>> _reviewsFuture;

  // Warna custom untuk UI
  final Color primaryColor = const Color(0xFF4A90E2);
  final Color cardBackgroundColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _refreshReviews();
  }

  void _refreshReviews() {
    setState(() {
      _reviewsFuture = ReviewService.getReviews(widget.courseId);
    });
  }

  // Helper untuk mendapatkan warna random berdasarkan huruf awal/ID
  Color _getAvatarColor(String id) {
    final colors = [Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.teal];
    return colors[id.hashCode % colors.length];
  }

  void _showReviewDialog({Review? review}) {
    final isEdit = review != null;
    final commentController = TextEditingController(text: isEdit ? review.comment : '');
    int rating = isEdit ? review.rating : 5;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                isEdit ? "Edit Ulasan" : "Bagikan Pengalaman Anda",
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Beri penilaian untuk kursus ini",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setStateDialog(() => rating = index + 1);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Icon(
                            index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 36, // Ukuran bintang lebih besar
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: commentController,
                    decoration: InputDecoration(
                      hintText: "Ceritakan apa yang Anda suka...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: EdgeInsets.all(16),
                    ),
                    maxLines: 4,
                  ),
                ],
              ),
              actionsPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  child: Text("Batal"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () async {
                    if (commentController.text.isEmpty) return;
                    Navigator.pop(context);

                    try {
                      if (isEdit) {
                        await ReviewService.updateReview(
                          review.id,
                          rating,
                          commentController.text,
                        );
                      } else {
                        final newReview = Review(
                          id: '',
                          courseId: widget.courseId,
                          userId: widget.currentUserId,
                          rating: rating,
                          comment: commentController.text,
                          createdAt: '',
                        );
                        await ReviewService.addReview(newReview);
                      }
                      _refreshReviews();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Ulasan berhasil disimpan!"),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: Text("Kirim", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteReview(String reviewId) async {
    try {
      await ReviewService.deleteReview(reviewId);
      _refreshReviews();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ulasan dihapus")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal hapus: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Background abu-abu muda yang bersih
      appBar: AppBar(
        title: Text("Ulasan Kursus", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        onPressed: () => _showReviewDialog(),
        icon: Icon(Icons.edit, color: Colors.white),
        label: Text("Tulis Ulasan", style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder<List<Review>>(
        future: _reviewsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                  SizedBox(height: 10),
                  Text("Terjadi kesalahan memuat data."),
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
                  SizedBox(height: 16),
                  Text(
                    "Belum ada ulasan.",
                    style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
                  ),
                  Text(
                    "Jadilah yang pertama memberikan ulasan!",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            );
          }

          final reviews = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final review = reviews[index];
              final isMyReview = review.userId == widget.currentUserId;

              return Container(
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cardBackgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: _getAvatarColor(review.userId),
                            radius: 20,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isMyReview ? "Saya" : "User #${review.userId.substring(0, min(6, review.userId.length))}...", 
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.black87
                                      ),
                                    ),
                                    if (isMyReview)
                                      SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: PopupMenuButton<String>(
                                          padding: EdgeInsets.zero,
                                          icon: Icon(Icons.more_horiz, color: Colors.grey),
                                          onSelected: (value) {
                                            if (value == 'edit') _showReviewDialog(review: review);
                                            if (value == 'delete') _deleteReview(review.id);
                                          },
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Row(children: [Icon(Icons.edit, size: 18, color: Colors.blue), SizedBox(width: 8), Text("Edit")]),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text("Hapus")]),
                                            ),
                                          ],
                                        ),
                                      )
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Row(
                                      children: List.generate(5, (starIndex) {
                                        return Icon(
                                          starIndex < review.rating ? Icons.star_rounded : Icons.star_border_rounded,
                                          color: Colors.amber,
                                          size: 16,
                                        );
                                      }),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      review.createdAt,
                                      style: TextStyle(color: Colors.grey[400], fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 12),
                      Divider(height: 1, color: Colors.grey[100]),
                      SizedBox(height: 12),
                      
                      // Isi Komentar
                      Text(
                        review.comment,
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}