// lib/services/api_service.dart
// HTTP client untuk backend REST API (Node/Django/FastAPI di atas PostgreSQL)
// Ganti BASE_URL sesuai server kamu

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cafe_model.dart';
import '../models/review_model.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api';
  // 10.0.2.2 = localhost emulator Android
  // Ganti dengan IP/domain server saat deploy

  static const Duration _timeout = Duration(seconds: 15);

  // ─── Cafes ────────────────────────────────────────────────
  Future<List<CafeModel>> fetchCafes() async {
    final res = await http.get(Uri.parse('$_baseUrl/cafes')).timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => CafeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CafeModel> fetchCafeById(int id) async {
    final res = await http
        .get(Uri.parse('$_baseUrl/cafes/$id'))
        .timeout(_timeout);
    _checkStatus(res);
    return CafeModel.fromJson(
      jsonDecode(res.body)['data'] as Map<String, dynamic>,
    );
  }

  // ─── Nearby ───────────────────────────────────────────────
  // GET /api/cafes/nearby?lat=3.59&lng=98.67&radius=5&limit=8
  Future<List<CafeModel>> fetchNearbyCafes({
    required double lat,
    required double lng,
    double radiusKm = 5.0,
    int limit = 8,
  }) async {
    final uri = Uri.parse('$_baseUrl/cafes/nearby').replace(
      queryParameters: {
        'lat': lat.toString(),
        'lng': lng.toString(),
        'radius': radiusKm.toString(),
        'limit': limit.toString(),
      },
    );
    final res = await http.get(uri).timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => CafeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Alias untuk profile_screen.dart yang memanggil getNearbyCafes()
  Future<List<CafeModel>> getNearbyCafes({
    required double lat,
    required double lng,
    double radiusKm = 2.0,
    int limit = 8,
  }) => fetchNearbyCafes(lat: lat, lng: lng, radiusKm: radiusKm, limit: limit);

  // ─── Recommended ──────────────────────────────────────────
  // GET /api/cafes/recommended?limit=8
  Future<List<CafeModel>> fetchRecommendedCafes({int limit = 8}) async {
    final uri = Uri.parse(
      '$_baseUrl/cafes/recommended',
    ).replace(queryParameters: {'limit': limit.toString()});
    final res = await http.get(uri).timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => CafeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Search ───────────────────────────────────────────────
  // GET /api/cafes/search?q=keyword
  Future<List<CafeModel>> searchCafes(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/cafes/search',
    ).replace(queryParameters: {'q': query});
    final res = await http.get(uri).timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => CafeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Reviews ──────────────────────────────────────────────
  Future<List<ReviewModel>> fetchReviewsByCafeId(int cafeId) async {
    final res = await http
        .get(Uri.parse('$_baseUrl/cafes/$cafeId/reviews'))
        .timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Add Cafe ─────────────────────────────────────────────
  // POST /api/cafes
  Future<CafeModel> addCafe(CafeModel cafe, {String? token}) async {
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final res = await http
        .post(
          Uri.parse('$_baseUrl/cafes'),
          headers: headers,
          body: jsonEncode(cafe.toJson()),
        )
        .timeout(_timeout);
    _checkStatus(res);
    return CafeModel.fromJson(
      jsonDecode(res.body)['data'] as Map<String, dynamic>,
    );
  }

  // ─── User Stats (untuk ProfileScreen) ─────────────────────
  // GET /api/user/me/stats
  Future<Map<String, dynamic>> getUserStats({String? token}) async {
    final headers = {if (token != null) 'Authorization': 'Bearer $token'};
    final res = await http
        .get(Uri.parse('$_baseUrl/user/me/stats'), headers: headers)
        .timeout(_timeout);
    _checkStatus(res);
    return jsonDecode(res.body)['data'] as Map<String, dynamic>;
  }

  // ─── Cafe milik user (untuk ProfileScreen) ─────────────────
  // GET /api/user/me/cafes
  Future<List<CafeModel>> getMyCafes({String? token}) async {
    final headers = {if (token != null) 'Authorization': 'Bearer $token'};
    final res = await http
        .get(Uri.parse('$_baseUrl/user/me/cafes'), headers: headers)
        .timeout(_timeout);
    _checkStatus(res);
    final List data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => CafeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─── Auth ──────────────────────────────────────────────────
  // POST /api/auth/login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(_timeout);
    _checkStatus(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // POST /api/auth/register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        )
        .timeout(_timeout);
    _checkStatus(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // POST /api/auth/logout
  Future<void> logout({String? token}) async {
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    await http
        .post(Uri.parse('$_baseUrl/auth/logout'), headers: headers)
        .timeout(_timeout);
  }

  // ─── Helper ───────────────────────────────────────────────
  void _checkStatus(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
