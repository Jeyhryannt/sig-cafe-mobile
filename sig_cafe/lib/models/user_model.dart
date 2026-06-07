// lib/models/user_model.dart
// Sesuai tabel users + roles di PostgreSQL

class UserModel {
  final int id;
  final String username;
  final String email;
  final int roleId;
  final String role; // 'admin' atau 'user'
  final DateTime? createdAt;
  final int jumlahLokasi;    // total cafe yang ditambahkan user
  final int jumlahVisited;   // total cafe yang dikunjungi

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.roleId = 2,
    this.role = 'user',
    this.createdAt,
    this.jumlahLokasi = 0,
    this.jumlahVisited = 0,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      roleId: json['role_id'] as int? ?? 2,
      role: json['role'] as String? ?? 'user',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      jumlahLokasi: json['jumlah_lokasi'] as int? ?? 0,
      jumlahVisited: json['jumlah_visited'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'role_id': roleId,
        'role': role,
        'created_at': createdAt?.toIso8601String(),
      };
}
