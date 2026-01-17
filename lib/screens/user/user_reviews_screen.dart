import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khursus_online/models/ReviewModel.dart';
import 'package:khursus_online/models/CourseModel.dart';
import 'package:khursus_online/services/review_services.dart';
import 'package:khursus_online/services/user_service.dart';
import 'package:khursus_online/services/course_service.dart';

class UserReviewsScreen extends StatefulWidget {
  const UserReviewsScreen({super.key});

  @override
  State<UserReviewsScreen> createState() => _UserReviewsScreenState();
}

class _UserReviewsScreenState extends State<UserReviewsScreen> {
  List<Review> _myReviews = [];
  Map<String, String> _courseTitles = {};
  bool _isLoading = true;
  final Color primaryColor = const Color(0xFF484B9F);

  @override
  void initState() {
    super.initState();
    _fetchMyReviews();
  }

  Future<void> _fetchMyReviews() async {
    setState(() => _isLoading = true);
    try {
      final userData = await UserService.getProfile();
      if (userData.success && userData.data != null) {
        final userId = userData.data['id'].toString();
        final reviews = await ReviewService.getUserReviews(userId);
        
        // Fetch courses for titles
        final courses = await CourseService.getCourses();
        final Map<String, String> titles = {
          for (var c in courses) c.id : c.title
        };

        setState(() {
          _myReviews = reviews;
          _courseTitles = titles;
        });
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _deleteReview(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Review?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ReviewService.deleteReview(id);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Review deleted")));
        _fetchMyReviews();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F9),
      body: RefreshIndicator(
        onRefresh: _fetchMyReviews,
        child: _myReviews.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text("You haven't written any reviews yet.", style: GoogleFonts.poppins(color: Colors.grey[600])),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _myReviews.length,
                itemBuilder: (context, index) {
                  final review = _myReviews[index];
                  final courseTitle = _courseTitles[review.courseId] ?? "Unknown Course";

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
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
                                  courseTitle,
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                onPressed: () => _deleteReview(review.id),
                              )
                            ],
                          ),
                          Row(
                            children: List.generate(5, (i) => Icon(
                              Icons.star,
                              size: 18,
                              color: i < review.rating ? Colors.orange : Colors.grey[300],
                            )),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            review.comment,
                            style: GoogleFonts.poppins(color: Colors.grey[700], fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            review.createdAt.split('T')[0],
                            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 11),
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
