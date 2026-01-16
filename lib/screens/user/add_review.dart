import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  List<Map<String, dynamic>> courses = [];
  String? selectedCourseId;
  final _commentController = TextEditingController();
  int _rating = 5;
  bool loadingCourses = true;
  bool submitting = false;

  final String courseServiceUrl = "http://192.168.18.176:3000/api/courses";
  final String reviewServiceUrl = "http://192.168.18.176:3003/reviews";

  @override
  void initState() {
    super.initState();
    fetchCourses();
  }

  Future<void> fetchCourses() async {
    try {
      final res = await http.get(Uri.parse(courseServiceUrl));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = body is List ? body : body['courses'] ?? [];

        setState(() {
          courses = List<Map<String, dynamic>>.from(data);
          if (courses.isNotEmpty) {
            selectedCourseId =
                (courses[0]['_id'] ?? courses[0]['id'] ?? '').toString();
          }
          loadingCourses = false;
        });
      } else {
        throw Exception("Failed to load courses: ${res.statusCode}");
      }
    } catch (e) {
      setState(() => loadingCourses = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching courses: $e")),
      );
    }
  }

  Future<void> submitReview() async {
    if (selectedCourseId == null || _commentController.text.isEmpty) return;
    setState(() => submitting = true);

    final body = {
      "course_id": selectedCourseId,
      "user_id": "1",
      "rating": _rating,
      "comment": _commentController.text,
    };

    try {
      final res = await http.post(
        Uri.parse(reviewServiceUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Review submitted!")),
        );
        _commentController.clear();
        setState(() => _rating = 5);
      } else {
        throw Exception("Failed to submit review: ${res.statusCode}");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Course Reviews")),
      body: loadingCourses
          ? const Center(child: CircularProgressIndicator())
          : courses.isEmpty
              ? const Center(child: Text("Tidak ada data kursus tersedia"))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      DropdownButton<String>(
                        value: selectedCourseId,
                        items: courses.map((course) {
                          final id = (course['_id'] ?? course['id'])?.toString();
                          final title =
                              (course['title'] ?? 'Tanpa Judul').toString();
                          return DropdownMenuItem(
                            value: id,
                            child: Text(title),
                          );
                        }).where((item) => item.value != null).toList(),
                        onChanged: (value) {
                          setState(() => selectedCourseId = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _commentController,
                        decoration: const InputDecoration(
                          labelText: "Komentar",
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text("Rating:"),
                          Expanded(
                            child: Slider(
                              value: _rating.toDouble(),
                              min: 1,
                              max: 5,
                              divisions: 4,
                              label: _rating.toString(),
                              onChanged: (val) =>
                                  setState(() => _rating = val.toInt()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: submitting ? null : submitReview,
                        icon: const Icon(Icons.send),
                        label: submitting
                            ? const CircularProgressIndicator()
                            : const Text("Kirim Review"),
                      ),
                    ],
                  ),
                ),
    );
  }
}
