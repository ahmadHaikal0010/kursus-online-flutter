class ModelUser {
  final bool success;
  final String message;
  final String? token;
  final String? role;
  final dynamic data;
  final String? id; // Field penting untuk Enrollment

  ModelUser({
    required this.success,
    required this.message,
    this.token,
    this.role,
    this.data,
    this.id,
  });

  factory ModelUser.fromJson(Map<String, dynamic> json, int statusCode) {
    // 1. LOGIKA EKSTRAKSI ID (Sudah Benar)
    String? parsedId;
    
    // Cek di dalam object 'data'
    if (json['data'] != null && json['data'] is Map) {
      parsedId = json['data']['id']?.toString() ?? json['data']['_id']?.toString();
    }
    
    // Cek di dalam object 'user'
    if (parsedId == null && json['user'] != null && json['user'] is Map) {
      parsedId = json['user']['id']?.toString() ?? json['user']['_id']?.toString();
    }

    // Cek di root JSON
    if (parsedId == null) {
      parsedId = json['id']?.toString() ?? json['userId']?.toString();
    }

    // 2. LOGIKA EKSTRAKSI ROLE (Tambahan agar lebih aman)
    String? parsedRole = json['role']; // Cek root
    if (parsedRole == null && json['data'] != null && json['data'] is Map) {
      parsedRole = json['data']['role']; // Cek dalam data
    }
    if (parsedRole == null && json['user'] != null && json['user'] is Map) {
      parsedRole = json['user']['role']; // Cek dalam user
    }

    return ModelUser(
      success: statusCode >= 200 && statusCode < 300,
      message: json['message'] ?? 'Terjadi kesalahan',
      token: json['token'],
      role: parsedRole, // Gunakan hasil pencarian role yang aman
      data: json['data'],
      id: parsedId, // Masukkan hasil ekstraksi ID
    );
  }
}