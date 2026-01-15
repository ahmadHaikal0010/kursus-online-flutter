class Enrollment {
  final String id;
  final String userId;
  final String courseId;
  final String enrolledAt;

  Enrollment({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.enrolledAt,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      courseId: json['course_id'].toString(),
      enrolledAt: json['enrolled_at'] ?? '',
    );
  }
}
