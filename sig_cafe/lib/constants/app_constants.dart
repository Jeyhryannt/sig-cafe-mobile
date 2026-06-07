// lib/constants/app_constants.dart

import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1a1a1a);
  static const Color accent = Color(0xFFc8963e);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8F4EF);
  static const Color border = Color(0xFFE8E0D5);
  static const Color textPrimary = Color(0xFF1a1a1a);
  static const Color textMuted = Color(0xFF8B7355);
  static const Color success = Color(0xFF2d6a4f);
  static const Color error = Color(0xFFc0392b);
  static const Color cardBg = Color(0xFFFFFFFF);
}

class AppTextStyles {
  static const TextStyle heroTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    height: 1.1,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );
  static const TextStyle mono = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );
}

class AppConstants {
  // ⚠️ Ganti dengan IP backend teman kamu
  // Emulator Android: http://10.0.2.2:3000/api
  // Device fisik: http://192.168.x.x:3000/api
  static const String apiBaseUrl = 'http://192.168.1.11:3000/api';

  static const double medanLat = 3.5952;
  static const double medanLng = 98.6722;
  static const double defaultZoom = 13.0;

  static const List<String> categories = [
    'Semua',
    'Specialty Coffee',
    'Kafe Kekinian',
    'Kafe Klasik',
    'Kafe Study',
    'Kafe Outdoor',
  ];

  static const List<String> allFacilities = [
    'WiFi',
    'AC',
    'Parkir',
    'Colokan',
    'Toilet',
    'Musholla',
    'Live Music',
    'Outdoor Area',
  ];

  static const List<String> rentangHarga = ['murah', 'sedang', 'mahal'];

  static const List<String> kecamatanMedan = [
    'Medan Kota',
    'Medan Baru',
    'Medan Petisah',
    'Medan Barat',
    'Medan Timur',
    'Medan Perjuangan',
    'Medan Tembung',
    'Medan Deli',
    'Medan Labuhan',
    'Medan Marelan',
    'Medan Belawan',
    'Medan Helvetia',
    'Medan Sunggal',
    'Medan Selayang',
    'Medan Tuntungan',
    'Medan Johor',
    'Medan Amplas',
    'Medan Denai',
    'Medan Area',
    'Medan Polonia',
    'Medan Maimun',
  ];
}
