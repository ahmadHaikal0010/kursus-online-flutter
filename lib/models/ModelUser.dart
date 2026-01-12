class ModelUser {
  final bool success;
  final String message;
  final String? token;
  final String? role; 
  final dynamic data;

  ModelUser({
    required this.success,
    required this.message,
    this.token,
    this.role,
    this.data,
  });

  factory ModelUser.fromJson(Map<String, dynamic> json, int statusCode) {
    return ModelUser(
      success: statusCode >= 200 && statusCode < 300,
      message: json['message'] ?? 'Terjadi kesalahan',
      token: json['token'],
      role: json['role'], 
      data: json['data'],
    );
  }
}