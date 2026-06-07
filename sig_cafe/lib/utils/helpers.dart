// lib/utils/helpers.dart

import 'package:flutter/material.dart';

/// Parse hex color string ke Color Flutter
Color parseColor(String hex) {
  try {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  } catch (_) {
    return const Color(0xFFc8963e);
  }
}

/// Format angka ke format Rupiah singkat
String formatRupiah(int n) {
  if (n >= 1000000) return 'Rp ${(n / 1000000).toStringAsFixed(1)}jt';
  if (n >= 1000) return 'Rp ${(n / 1000).toStringAsFixed(0)}rb';
  return 'Rp $n';
}

/// Format harga range
String formatPriceRange(int min, int max) {
  return '${formatRupiah(min)} – ${formatRupiah(max)}';
}
