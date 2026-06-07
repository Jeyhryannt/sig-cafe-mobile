// lib/models/review_model.dart
// Sesuai tabel reviews di PostgreSQL

class ReviewModel {
  final int id;
  final int cafeId;
  final int userId;
  final String name;      // username dari JOIN users
  final String date;      // created_at formatted
  final int rating;       // 1–5
  final String text;      // komentar

  const ReviewModel({
    required this.id,
    required this.cafeId,
    required this.userId,
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int,
      cafeId: json['cafe_id'] as int,
      userId: json['user_id'] as int,
      name: json['username'] as String? ?? 'Anonim',
      date: json['created_at'] as String? ?? '',
      rating: json['rating'] as int,
      text: json['komentar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'cafe_id': cafeId,
        'rating': rating,
        'komentar': text,
      };
}
