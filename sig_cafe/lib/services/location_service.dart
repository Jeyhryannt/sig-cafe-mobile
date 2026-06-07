// lib/services/location_service.dart
// Service GPS menggunakan package geolocator

import 'package:geolocator/geolocator.dart';
import '../constants/app_constants.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _currentPosition;

  Position? get currentPosition => _currentPosition;

  /// Cek dan minta permission GPS, lalu ambil posisi user
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Cek apakah GPS aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null; // GPS mati, tampilkan pesan ke user
    }

    // Cek permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return _currentPosition;
    } catch (e) {
      return null;
    }
  }

  /// Hitung jarak antara user dan cafe (dalam km)
  double? distanceToCafe(double cafeLat, double cafeLng) {
    if (_currentPosition == null) return null;

    final distanceInMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      cafeLat,
      cafeLng,
    );

    return distanceInMeters / 1000; // konversi ke km
  }

  /// Format jarak ke string yang user-friendly
  String formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).toStringAsFixed(0)} m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  // Koordinat default Medan jika GPS tidak tersedia
  double get defaultLat => AppConstants.medanLat;
  double get defaultLng => AppConstants.medanLng;
}
