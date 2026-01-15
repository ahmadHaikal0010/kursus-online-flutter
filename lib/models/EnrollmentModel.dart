class Enrollment {
  final String id;
  final String userId;
  final String courseId;
  final DateTime enrolledAt;

  Enrollment({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.enrolledAt,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      // Sesuai dengan backend Python/FastAPI yang menggunakan UUID 'id'
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      enrolledAt: json['enrolled_at'] != null 
          ? DateTime.parse(json['enrolled_at']) 
          : DateTime.now(),
    );
  }
}
