class Review {
  final String id;
  final String courseId;
  final String userId;
  final int rating;
  final String comment;
  final String createdAt;

  Review({
    required this.id,
    required this.courseId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      // Redis mengembalikan angka sebagai String, jadi perlu diparse
      rating: int.tryParse(json['rating'].toString()) ?? 0,
      comment: json['comment']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "course_id": courseId,
      "user_id": userId,
      "rating": rating,
      "comment": comment,
    };
  }
}