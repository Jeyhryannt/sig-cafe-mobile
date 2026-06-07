import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'postgres_services.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final PostgresService _db = PostgresService();

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  String? _token;
  UserModel? _currentUser;

  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null;

  // ============================================================
  // KONEKSI DATABASE (panggil dari SplashScreen)
  // ============================================================
  Future<bool> connectToDatabase({
    String host = 'localhost',
    int port = 5432,
    String database = 'db_cafe_medan',
    String username = 'postgres',
    String password = 'password',
  }) async {
    try {
      await _db.connect(
        host: host,
        port: port,
        database: database,
        username: username,
        password: password,
      );
      return true;
    } catch (e) {
      debugPrint('[AuthService] DB Connection error: $e');
      return false;
    }
  }

  // ============================================================
  // CEK LOGIN (dipanggil dari SplashScreen)
  // ============================================================
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      _currentUser = UserModel.fromJson(jsonDecode(userJson));
    }
    return _token != null;
  }

  // ============================================================
  // REGISTER (ke database PostgreSQL)
  // ============================================================
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final success = await _db.register(username, email, password);

      if (success) {
        debugPrint('[AuthService] Register berhasil: $email');
        return {
          'success': true,
          'message': 'Registrasi berhasil, silakan login',
        };
      } else {
        return {
          'success': false,
          'message': 'Email atau username sudah terdaftar',
        };
      }
    } catch (e) {
      debugPrint('[AuthService] Register error: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // ============================================================
  // LOGIN (ke database PostgreSQL)
  // ============================================================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final userData = await _db.login(email, password);

      if (userData == null) {
        return {'success': false, 'message': 'Email atau password salah'};
      }

      // Buat token dummy
      _token =
          'db_token_${userData['id']}_${DateTime.now().millisecondsSinceEpoch}';
      _currentUser = UserModel(
        id: userData['id'] as int,
        username: userData['username'] as String,
        email: userData['email'] as String,
        roleId: userData['role_id'] as int? ?? 2,
        role: userData['role_id'] == 1 ? 'admin' : 'user',
        createdAt: DateTime.now(),
      );

      // Simpan sesi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, _token!);
      await prefs.setString(_userKey, jsonEncode(_currentUser!.toJson()));

      debugPrint('[AuthService] Login berhasil: ${_currentUser!.username}');
      return {'success': true, 'user': _currentUser};
    } catch (e) {
      debugPrint('[AuthService] Login error: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================
  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ============================================================
  // TUTUP KONEKSI
  // ============================================================
  Future<void> closeConnection() async {
    await _db.close();
  }

  // Header untuk request yang butuh auth
  Map<String, String> get authHeaders => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };
}
