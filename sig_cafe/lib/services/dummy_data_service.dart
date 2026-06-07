// lib/services/dummy_data_service.dart
// Data dummy sementara — ganti dengan ApiService setelah backend siap

import '../models/cafe_model.dart';
import '../models/review_model.dart';

class DummyDataService {
  static final DummyDataService _instance = DummyDataService._internal();
  factory DummyDataService() => _instance;
  DummyDataService._internal();

  static final List<CafeModel> _cafes = [
    const CafeModel(
      id: 1, name: 'Rumah Kopi Siantar', address: 'Jl. Sekip No. 12',
      district: 'Medan Baru', kecamatanId: 2,
      latitude: 3.5952, longitude: 98.6722,
      categoryName: 'Specialty Coffee', color: '#c8963e',
      priceLabel: 'sedang', rentangHargaId: 2,
      phone: '+62-61-XXX-0001', instagram: '@rumahkopisiantar',
      avgRating: 4.8, reviewCount: 124, status: 'aktif',
      jamBuka: '08:00', jamTutup: '23:00',
      facilities: ['WiFi', 'AC', 'Parkir', 'Toilet', 'Colokan'],
      description: 'Cafe specialty bergaya vintage dengan koleksi biji kopi single origin Sumatera Utara.',
    ),
    const CafeModel(
      id: 2, name: 'Kopi Tiam Ong', address: 'Jl. Nibung Raya No. 7',
      district: 'Medan Petisah', kecamatanId: 3,
      latitude: 3.5840, longitude: 98.6650,
      categoryName: 'Kafe Klasik', color: '#2d6a4f',
      priceLabel: 'murah', rentangHargaId: 1,
      phone: '+62-61-XXX-0002', instagram: '@kopitiaong',
      avgRating: 4.6, reviewCount: 89, status: 'aktif',
      jamBuka: '06:00', jamTutup: '14:00',
      facilities: ['Parkir', 'Toilet', 'Outdoor Area'],
      description: 'Kopi tiam otentik bergaya Hokkian, langganan warga Petisah sejak 1985.',
    ),
    const CafeModel(
      id: 3, name: 'Kedai Kopi MMBC', address: 'Jl. Djamin Ginting No. 5',
      district: 'Medan Selayang', kecamatanId: 14,
      latitude: 3.5478, longitude: 98.6785,
      categoryName: 'Kafe Study', color: '#1a5276',
      priceLabel: 'sedang', rentangHargaId: 2,
      phone: '+62-61-XXX-0003', instagram: '@mmbc_coffee',
      avgRating: 4.7, reviewCount: 156, status: 'aktif',
      jamBuka: '09:00', jamTutup: '00:00',
      facilities: ['WiFi', 'AC', 'Parkir', 'Outdoor Area', 'Colokan'],
      description: 'Cold brew Mandailing dan arabika Gayo dengan suasana taman yang tenang.',
    ),
    const CafeModel(
      id: 4, name: 'Liberica Coffee', address: 'Jl. Sunggal No. 45',
      district: 'Medan Sunggal', kecamatanId: 13,
      latitude: 3.6012, longitude: 98.6340,
      categoryName: 'Specialty Coffee', color: '#c8963e',
      priceLabel: 'sedang', rentangHargaId: 2,
      phone: '+62-61-XXX-0004', instagram: '@libericacoffee.mdn',
      avgRating: 4.5, reviewCount: 98, status: 'aktif',
      jamBuka: '00:00', jamTutup: '00:00',
      facilities: ['WiFi', 'AC', 'Parkir', 'Live Music', 'Colokan'],
      description: 'Satu-satunya cafe specialty 24 jam di Medan.',
    ),
    const CafeModel(
      id: 5, name: 'Warkop Melayu Nek Ti', address: 'Jl. Kampung Baru No. 3',
      district: 'Medan Maimun', kecamatanId: 21,
      latitude: 3.5850, longitude: 98.6870,
      categoryName: 'Kafe Klasik', color: '#2d6a4f',
      priceLabel: 'murah', rentangHargaId: 1,
      phone: '+62-61-XXX-0005', instagram: '@warkopnekti',
      avgRating: 4.4, reviewCount: 67, status: 'aktif',
      jamBuka: '07:00', jamTutup: '01:00',
      facilities: ['Parkir', 'Outdoor Area'],
      description: 'Warung kopi legendaris dengan teh tarik dan roti bakar khas Melayu Deli.',
    ),
    const CafeModel(
      id: 6, name: 'Tajir Kopi', address: 'Jl. Imam Bonjol No. 21',
      district: 'Medan Polonia', kecamatanId: 20,
      latitude: 3.5700, longitude: 98.6800,
      categoryName: 'Kafe Kekinian', color: '#9b59b6',
      priceLabel: 'mahal', rentangHargaId: 3,
      phone: '+62-61-XXX-0007', instagram: '@tajirkopi',
      avgRating: 4.6, reviewCount: 112, status: 'aktif',
      jamBuka: '10:00', jamTutup: '23:30',
      facilities: ['WiFi', 'AC', 'Parkir', 'Outdoor Area', 'Live Music'],
      description: 'Specialty coffee modern dengan interior minimalis. Live acoustic music setiap malam.',
    ),
  ];

  static final List<ReviewModel> _reviews = [
    const ReviewModel(id: 1, cafeId: 1, userId: 1,
      name: 'Rina Hasibuan', date: '18 Apr 2026', rating: 5,
      text: 'Kopi V60-nya sangat baik. Barista menjelaskan proses seduh dengan detail.'),
    const ReviewModel(id: 2, cafeId: 1, userId: 2,
      name: 'Dodi Situmorang', date: '12 Apr 2026', rating: 5,
      text: 'Cold brew Mandailing-nya kuat tapi halus di tenggorokan.'),
    const ReviewModel(id: 3, cafeId: 2, userId: 3,
      name: 'Bram Nasution', date: '29 Mar 2026', rating: 5,
      text: 'Kopi tiam paling autentik di Medan. Kopi susunya mantap.'),
  ];

  Future<List<CafeModel>> fetchCafes() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.from(_cafes);
  }

  Future<CafeModel?> fetchCafeById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try { return _cafes.firstWhere((c) => c.id == id); } catch (_) { return null; }
  }

  Future<List<ReviewModel>> fetchReviewsByCafeId(int cafeId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _reviews.where((r) => r.cafeId == cafeId).toList();
  }

  Future<CafeModel> addCafe(CafeModel cafe) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final newCafe = CafeModel(
      id: _cafes.length + 1,
      name: cafe.name, address: cafe.address,
      district: cafe.district, kecamatanId: cafe.kecamatanId,
      latitude: cafe.latitude, longitude: cafe.longitude,
      categoryName: cafe.categoryName, color: cafe.color,
      priceLabel: cafe.priceLabel, rentangHargaId: cafe.rentangHargaId,
      phone: cafe.phone, instagram: cafe.instagram,
      avgRating: 0.0, reviewCount: 0, status: 'pending',
      jamBuka: cafe.jamBuka, jamTutup: cafe.jamTutup,
      facilities: cafe.facilities, description: cafe.description,
      photoUrl: cafe.photoUrl,
    );
    _cafes.add(newCafe);
    return newCafe;
  }

  Map<String, dynamic> getStats() {
    final kecamatan = _cafes.map((c) => c.district).toSet();
    final avgRating = _cafes.fold(0.0, (s, c) => s + c.avgRating) / _cafes.length;
    return {
      'total': _cafes.length,
      'kecamatan': kecamatan.length,
      'avg_rating': avgRating.toStringAsFixed(1),
      'open_now': _cafes.where((c) => c.isOpen).length,
    };
  }

  Map<String, int> getCafePerKecamatan() {
    final map = <String, int>{};
    for (final c in _cafes) { map[c.district] = (map[c.district] ?? 0) + 1; }
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
    return sorted;
  }

  List<CafeModel> getTopCafes({int limit = 6}) {
    final sorted = List<CafeModel>.from(_cafes)
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return sorted.take(limit).toList();
  }
}
