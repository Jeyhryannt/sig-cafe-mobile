// lib/services/postgres_service.dart
// Koneksi langsung ke PostgreSQL
// CATATAN: Untuk produksi mobile, pakai ApiService via REST API
// Ini untuk testing aja, kalo udah jalan file ini bisa dihapus atau jadi komentar aja

import 'package:postgres/postgres.dart';

class PostgresService {
  static final PostgresService _instance = PostgresService._internal();
  factory PostgresService() => _instance;
  PostgresService._internal();

  Connection? _conn;

  /// Buka koneksi ke PostgreSQL
  /// Ganti nilai sesuai konfigurasi database kamu
  Future<void> connect({
    String host = 'localhost',
    int port = 5432,
    String database = 'db_cafe_medan', // ← Ganti sesuai database kamu
    String username = 'postgres',
    String password = 'password',
  }) async {
    _conn = await Connection.open(
      Endpoint(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
  }

  /// Tutup koneksi
  Future<void> close() async {
    await _conn?.close();
    _conn = null;
  }

  bool get isConnected => _conn != null;

  // ─── ambil semua cafe ───────────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchAllCafes() async {
    _ensureConnected();
    final result = await _conn!.execute('''
      SELECT
        c.id,
        c.nama_cafe,
        c.alamat,
        k.nama AS kecamatan,           -- ← disesuaikan: nama_kecamatan → nama
        c.kecamatan_id,
        ST_Y(c.lokasi::geometry) AS latitude,
        ST_X(c.lokasi::geometry) AS longitude,
        c.no_telepon,
        c.jam_buka,
        c.jam_tutup,
        c.deskripsi,
        rh.label AS rentang_harga,
        c.rentang_harga_id,
        c.status,
        COALESCE(AVG(r.rating), 0)::numeric(3,1) AS rating_avg,
        COUNT(r.id) AS jumlah_review,
        c.added_by,
        c.created_at
      FROM cafes c
      LEFT JOIN kecamatan k ON k.id = c.kecamatan_id
      LEFT JOIN rentang_harga rh ON rh.id = c.rentang_harga_id
      LEFT JOIN reviews r ON r.cafe_id = c.id
      WHERE c.status = 'aktif'
      GROUP BY 
        c.id, c.nama_cafe, c.alamat, k.nama, c.kecamatan_id,
        c.no_telepon, c.jam_buka, c.jam_tutup, c.deskripsi,
        rh.label, c.rentang_harga_id, c.status, c.added_by, c.created_at
      ORDER BY rating_avg DESC
    ''');
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── ambil cafe berdasarkan ID ───────────────────────────────
  Future<Map<String, dynamic>?> fetchCafeById(int cafeId) async {
    _ensureConnected();
    final result = await _conn!.execute(
      '''
      SELECT
        c.id,
        c.nama_cafe,
        c.alamat,
        k.nama AS kecamatan,
        c.kecamatan_id,
        ST_Y(c.lokasi::geometry) AS latitude,
        ST_X(c.lokasi::geometry) AS longitude,
        c.no_telepon,
        c.jam_buka,
        c.jam_tutup,
        c.deskripsi,
        rh.label AS rentang_harga,
        c.rentang_harga_id,
        c.status,
        c.added_by,
        c.created_at
      FROM cafes c
      LEFT JOIN kecamatan k ON k.id = c.kecamatan_id
      LEFT JOIN rentang_harga rh ON rh.id = c.rentang_harga_id
      WHERE c.id = \$1
      ''',
      parameters: [cafeId],
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  // ─── Nearby (PostGIS) ──────────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchNearbyCafes({
    required double lat,
    required double lng,
    double radiusKm = 5.0,
    int limit = 8,
  }) async {
    _ensureConnected();
    final result = await _conn!.execute(
      '''
      SELECT
        c.id,
        c.nama_cafe,
        c.alamat,
        k.nama AS kecamatan,
        ST_Y(c.lokasi::geometry) AS latitude,
        ST_X(c.lokasi::geometry) AS longitude,
        ST_Distance(
          c.lokasi::geography,
          ST_SetSRID(ST_MakePoint(\$2, \$1), 4326)::geography
        ) / 1000.0 AS distance_km,
        COALESCE(AVG(r.rating), 0)::numeric(3,1) AS rating_avg
      FROM cafes c
      LEFT JOIN kecamatan k ON k.id = c.kecamatan_id
      LEFT JOIN reviews r ON r.cafe_id = c.id
      WHERE
        c.status = 'aktif' AND
        ST_DWithin(
          c.lokasi::geography,
          ST_SetSRID(ST_MakePoint(\$2, \$1), 4326)::geography,
          \$3 * 1000
        )
      GROUP BY c.id, c.nama_cafe, c.alamat, k.nama, c.lokasi
      ORDER BY distance_km ASC
      LIMIT \$4
      ''',
      parameters: [lat, lng, radiusKm, limit],
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── Recommended (berdasarkan rating tertinggi) ────────────
  Future<List<Map<String, dynamic>>> fetchRecommendedCafes({
    int limit = 8,
  }) async {
    _ensureConnected();
    final result = await _conn!.execute(
      '''
      SELECT
        c.id,
        c.nama_cafe,
        c.alamat,
        k.nama AS kecamatan,
        ST_Y(c.lokasi::geometry) AS latitude,
        ST_X(c.lokasi::geometry) AS longitude,
        COALESCE(AVG(r.rating), 0)::numeric(3,1) AS rating_avg,
        COUNT(r.id) AS jumlah_review
      FROM cafes c
      LEFT JOIN kecamatan k ON k.id = c.kecamatan_id
      LEFT JOIN reviews r ON r.cafe_id = c.id
      WHERE c.status = 'aktif'
      GROUP BY c.id, c.nama_cafe, c.alamat, k.nama, c.lokasi
      ORDER BY rating_avg DESC, jumlah_review DESC
      LIMIT \$1
      ''',
      parameters: [limit],
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── Search ────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> searchCafes(String query) async {
    _ensureConnected();
    final q = '%${query.toLowerCase()}%';
    final result = await _conn!.execute(
      '''
      SELECT 
        c.id, 
        c.nama_cafe, 
        c.alamat, 
        k.nama AS kecamatan,
        ST_Y(c.lokasi::geometry) AS latitude,
        ST_X(c.lokasi::geometry) AS longitude,
        COALESCE(AVG(r.rating), 0)::numeric(3,1) AS rating_avg
      FROM cafes c
      LEFT JOIN kecamatan k ON k.id = c.kecamatan_id
      LEFT JOIN reviews r ON r.cafe_id = c.id
      WHERE
        c.status = 'aktif' AND (
          LOWER(c.nama_cafe) LIKE \$1 OR
          LOWER(c.alamat)    LIKE \$1 OR
          LOWER(k.nama)      LIKE \$1
        )
      GROUP BY c.id, c.nama_cafe, c.alamat, k.nama, c.lokasi
      ORDER BY c.nama_cafe ASC
      ''',
      parameters: [q],
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── ambil semua kecamatan ─────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchAllKecamatan() async {
    _ensureConnected();
    final result = await _conn!.execute('''
      SELECT id, nama FROM kecamatan ORDER BY nama
    ''');
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── ambil semua rentang harga ─────────────────────────────
  Future<List<Map<String, dynamic>>> fetchAllRentangHarga() async {
    _ensureConnected();
    final result = await _conn!.execute('''
      SELECT id, label FROM rentang_harga ORDER BY id
    ''');
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── ambil semua fasilitas ─────────────────────────────────
  Future<List<Map<String, dynamic>>> fetchAllFasilitas() async {
    _ensureConnected();
    final result = await _conn!.execute('''
      SELECT id, nama FROM fasilitas ORDER BY nama
    ''');
    return result.map((row) => row.toColumnMap()).toList();
  }

  // ─── ambil fasilitas berdasarkan cafe ──────────────────────
  Future<List<String>> fetchFasilitasByCafeId(int cafeId) async {
    _ensureConnected();
    final result = await _conn!.execute(
      '''
      SELECT f.nama 
      FROM cafe_fasilitas cf
      JOIN fasilitas f ON cf.fasilitas_id = f.id
      WHERE cf.cafe_id = \$1
      ''',
      parameters: [cafeId],
    );
    return result.map((row) => row[0] as String).toList();
  }

  // ─── ambil rating dan review ───────────────────────────────
  Future<List<Map<String, dynamic>>> fetchReviewsByCafeId(int cafeId) async {
    _ensureConnected();
    final result = await _conn!.execute(
      '''
      SELECT 
        r.id,
        r.rating,
        r.komentar,
        r.created_at,
        u.username
      FROM reviews r
      JOIN users u ON r.user_id = u.id
      WHERE r.cafe_id = \$1
      ORDER BY r.created_at DESC
      ''',
      parameters: [cafeId],
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  void _ensureConnected() {
    if (_conn == null) {
      throw StateError(
        'PostgresService: belum terhubung. Panggil connect() terlebih dahulu.',
      );
    }
  }
}
