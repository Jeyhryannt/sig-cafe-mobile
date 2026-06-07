import 'package:flutter/material.dart';
import '../models/cafe_model.dart';
import '../models/review_model.dart';
import '../services/location_service.dart';
import '../services/postgres_services.dart'; // ← Tambahkan ini

class CafeProvider extends ChangeNotifier {
  // ✅ Gunakan PostgresService, bukan DummyDataService
  final PostgresService _db = PostgresService();
  final LocationService _locationService = LocationService();

  List<CafeModel> _cafes = [];
  List<CafeModel> _filteredCafes = [];
  List<ReviewModel> _currentReviews = [];
  CafeModel? _selectedCafe;
  bool _isLoading = false;
  String? _error;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isDbConnected = false;

  List<CafeModel> get cafes => _filteredCafes;
  List<CafeModel> get allCafes => _cafes;
  List<ReviewModel> get currentReviews => _currentReviews;
  CafeModel? get selectedCafe => _selectedCafe;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isDbConnected => _isDbConnected;

  // ─── Koneksi ke database ───────────────────────────────────
  Future<void> connectToDatabase({
    String host = 'localhost',
    int port = 5432,
    String database = 'db_cafe_medan',
    String username = 'postgres',
    String password = 'password',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.connect(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      );
      _isDbConnected = true;
      await loadCafes(); // Langsung load data setelah koneksi
    } catch (e) {
      _error = 'Gagal koneksi ke database: $e';
      _isDbConnected = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Load semua cafe dari database ─────────────────────────
  Future<void> loadCafes() async {
    if (!_isDbConnected) {
      _error = 'Database belum terhubung';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cafesData = await _db.fetchAllCafes();
      _cafes = cafesData.map((json) => CafeModel.fromJson(json)).toList();
      _applyFilter();
    } catch (e) {
      _error = 'Gagal memuat data cafe: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Load detail cafe + review ─────────────────────────────
  Future<void> loadCafeDetail(int id) async {
    if (!_isDbConnected) return;

    _isLoading = true;
    notifyListeners();

    try {
      final cafeData = await _db.fetchCafeById(id);
      if (cafeData != null) {
        _selectedCafe = CafeModel.fromJson(cafeData);
      }

      final reviewsData = await _db.fetchReviewsByCafeId(id);
      _currentReviews = reviewsData
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } catch (e) {
      _error = 'Gagal memuat detail cafe: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Nearby cafes ──────────────────────────────────────────
  List<CafeModel> get nearbyCafes {
    if (_locationService.currentPosition == null) return [];
    final withDist =
        _cafes
            .map(
              (c) => MapEntry(
                c,
                _locationService.distanceToCafe(c.latitude, c.longitude),
              ),
            )
            .where((e) => e.value != null && e.value! <= 5.0)
            .toList()
          ..sort((a, b) => a.value!.compareTo(b.value!));
    return withDist.map((e) => e.key).take(8).toList();
  }

  // ─── Recommended cafes ─────────────────────────────────────
  List<CafeModel> get recommendedCafes {
    final scored = _cafes.map((c) {
      double score = c.avgRating * 2;
      if (c.reviewCount > 100)
        score += 1.5;
      else if (c.reviewCount > 50)
        score += 0.8;
      if (c.isOpen) score += 0.5;
      if (c.priceLabel == 'murah' || c.priceLabel == 'sedang') score += 0.3;
      return MapEntry(c, score);
    }).toList()..sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).take(8).toList();
  }

  // ─── Top cafes (by rating) ─────────────────────────────────
  List<CafeModel> get topCafes {
    final sorted = List<CafeModel>.from(_cafes)
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return sorted.take(10).toList();
  }

  // ─── Statistik ─────────────────────────────────────────────
  Map<String, dynamic> get stats {
    return {
      'total_cafes': _cafes.length,
      'avg_rating': _cafes.isEmpty
          ? 0
          : _cafes.map((c) => c.avgRating).reduce((a, b) => a + b) /
                _cafes.length,
      'total_reviews': _cafes.map((c) => c.reviewCount).reduce((a, b) => a + b),
    };
  }

  // ─── Cafe per kecamatan ────────────────────────────────────
  Map<String, int> get cafePerKecamatan {
    final Map<String, int> result = {};
    for (final cafe in _cafes) {
      result[cafe.district] = (result[cafe.district] ?? 0) + 1;
    }
    return result;
  }

  // ─── Filter ────────────────────────────────────────────────
  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    var result = List<CafeModel>.from(_cafes);

    if (_selectedCategory != 'Semua') {
      result = result
          .where((c) => c.categories.contains(_selectedCategory))
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where(
            (c) =>
                c.name.toLowerCase().contains(q) ||
                c.address.toLowerCase().contains(q) ||
                c.district.toLowerCase().contains(q) ||
                c.categories.any((cat) => cat.toLowerCase().contains(q)),
          )
          .toList();
    }

    _filteredCafes = result;
  }

  // ─── Tambah cafe ───────────────────────────────────────────
  Future<bool> addCafe(CafeModel cafe) async {
    if (!_isDbConnected) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final success = await _db.addCafe(cafe.toJson());
      if (success) {
        await loadCafes(); // Reload data
      }
      return success;
    } catch (e) {
      _error = 'Gagal menambah cafe: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Tambah review ─────────────────────────────────────────
  Future<bool> addReview(
    int cafeId,
    int userId,
    int rating,
    String komentar,
  ) async {
    if (!_isDbConnected) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final success = await _db.addReview(cafeId, userId, rating, komentar);
      if (success) {
        await loadCafeDetail(cafeId); // Reload detail
      }
      return success;
    } catch (e) {
      _error = 'Gagal menambah review: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Helper ────────────────────────────────────────────────
  String? distanceTo(CafeModel cafe) {
    final km = _locationService.distanceToCafe(cafe.latitude, cafe.longitude);
    if (km == null) return null;
    return _locationService.formatDistance(km);
  }

  Future<void> initLocation() async {
    await _locationService.getCurrentLocation();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── Close connection ──────────────────────────────────────
  Future<void> closeConnection() async {
    await _db.close();
    _isDbConnected = false;
  }
}
