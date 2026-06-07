// lib/models/cafe_model.dart
// Model cafe disesuaikan dengan skema DB PostgreSQL

class CafeModel {
  final int id;
  final String name;
  final String address;
  final String district;
  final int kecamatanId;
  final double latitude;
  final double longitude;
  final String categoryName;
  final int? categoryId;
  final String color;
  final String priceLabel;
  final int rentangHargaId;
  final String? phone;
  final String? instagram;
  final String? gmapsUrl;
  final double avgRating;
  final int reviewCount;
  final String status;
  final String jamBuka;
  final String jamTutup;
  final List<String> facilities;
  final String description;
  final String? photoUrl;
  final int? addedBy;

  const CafeModel({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.kecamatanId,
    required this.latitude,
    required this.longitude,
    required this.categoryName,
    this.categoryId,
    required this.color,
    required this.priceLabel,
    required this.rentangHargaId,
    this.phone,
    this.instagram,
    this.gmapsUrl,
    required this.avgRating,
    required this.reviewCount,
    required this.status,
    required this.jamBuka,
    required this.jamTutup,
    required this.facilities,
    required this.description,
    this.photoUrl,
    this.addedBy,
  });

  bool get isOpen => status == 'aktif';
  String get hours => '$jamBuka – $jamTutup';

  factory CafeModel.fromJson(Map<String, dynamic> json) {
    return CafeModel(
      id: json['id'] as int,
      name: json['nama_cafe'] as String,
      address: json['alamat'] as String,
      district: json['kecamatan'] as String? ?? '',
      kecamatanId: json['kecamatan_id'] as int? ?? 0,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      categoryName: json['kategori'] as String? ?? '',
      categoryId: json['category_id'] as int?,
      color: _colorFromKategori(json['kategori'] as String? ?? ''),
      priceLabel: json['rentang_harga'] as String? ?? '',
      rentangHargaId: json['rentang_harga_id'] as int? ?? 1,
      phone: json['no_telepon'] as String?,
      instagram: json['instagram'] as String?,
      gmapsUrl: json['gmaps_url'] as String?,
      avgRating: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['jumlah_review'] as int? ?? 0,
      status: json['status'] as String? ?? 'pending',
      jamBuka: json['jam_buka'] as String? ?? '08:00',
      jamTutup: json['jam_tutup'] as String? ?? '22:00',
      facilities: List<String>.from(json['fasilitas'] as List? ?? []),
      description: json['deskripsi'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      addedBy: json['added_by'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'nama_cafe': name,
        'alamat': address,
        'kecamatan_id': kecamatanId,
        'latitude': latitude,
        'longitude': longitude,
        'no_telepon': phone ?? '',
        'jam_buka': jamBuka,
        'jam_tutup': jamTutup,
        'deskripsi': description,
        'rentang_harga_id': rentangHargaId,
        'status': status,
        'category_id': categoryId,
      };

  static String _colorFromKategori(String kategori) {
    switch (kategori) {
      case 'Specialty Coffee': return '#c8963e';
      case 'Kafe Kekinian':    return '#9b59b6';
      case 'Kafe Klasik':      return '#2d6a4f';
      case 'Kafe Study':       return '#1a5276';
      case 'Kafe Outdoor':     return '#1a6b3c';
      default:                 return '#c8963e';
    }
  }

  CafeModel copyWith({
    String? name, String? address, String? district,
    double? latitude, double? longitude, String? categoryName,
    String? priceLabel, String? phone, String? instagram,
    String? status, String? jamBuka, String? jamTutup,
    List<String>? facilities, String? description, String? photoUrl,
  }) {
    return CafeModel(
      id: id, kecamatanId: kecamatanId, rentangHargaId: rentangHargaId,
      color: color, avgRating: avgRating, reviewCount: reviewCount,
      addedBy: addedBy, gmapsUrl: gmapsUrl, categoryId: categoryId,
      name: name ?? this.name,
      address: address ?? this.address,
      district: district ?? this.district,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      categoryName: categoryName ?? this.categoryName,
      priceLabel: priceLabel ?? this.priceLabel,
      phone: phone ?? this.phone,
      instagram: instagram ?? this.instagram,
      status: status ?? this.status,
      jamBuka: jamBuka ?? this.jamBuka,
      jamTutup: jamTutup ?? this.jamTutup,
      facilities: facilities ?? this.facilities,
      description: description ?? this.description,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
