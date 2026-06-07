// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/cafe_provider.dart';
import '../services/location_service.dart';
import '../utils/helpers.dart';
import '../widgets/cafe_card.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiService();
  final _locationService = LocationService();

  Map<String, dynamic> _stats = {};
  List<CafeModel> _myCafes = [];
  List<CafeModel> _nearbyCafes = [];
  List<CafeModel> _recommended = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    await Future.wait([
      _loadStats(),
      _loadMyCafes(),
      _loadNearby(),
      _loadRecommended(),
    ]);
    setState(() => _loading = false);
  }

  Future<void> _loadStats() async {
    final s = await _api.getUserStats();
    if (mounted) setState(() => _stats = s);
  }

  Future<void> _loadMyCafes() async {
    final list = await _api.getMyCafes();
    if (mounted) setState(() => _myCafes = list);
  }

  Future<void> _loadNearby() async {
    final pos = await _locationService.getCurrentLocation();
    if (pos != null) {
      final list = await _api.getNearbyCafes(
        lat: pos.latitude, lng: pos.longitude, radiusKm: 2.0);
      if (mounted) setState(() => _nearbyCafes = list);
    }
  }

  Future<void> _loadRecommended() async {
    // Rekomendasi = cafe rating tertinggi
    final all = context.read<CafeProvider>().allCafes;
    final sorted = List<CafeModel>.from(all)
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    if (mounted) setState(() => _recommended = sorted.take(5).toList());
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService().logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadAll,
        color: AppColors.accent,
        child: CustomScrollView(
          slivers: [
            // --- Header Profil ---
            SliverToBoxAdapter(child: _buildHeader(user?.username ?? 'Pengguna', user?.email ?? '')),

            // --- Statistik ---
            SliverToBoxAdapter(child: _buildStats()),

            // --- Cafe Saya ---
            if (_myCafes.isNotEmpty) ...[
              SliverToBoxAdapter(child: _buildSectionTitle('📍 Lokasi yang Saya Tambahkan')),
              SliverToBoxAdapter(child: _buildHorizontalList(_myCafes)),
            ],

            // --- Rekomendasi ---
            if (_recommended.isNotEmpty) ...[
              SliverToBoxAdapter(child: _buildSectionTitle('⭐ Rekomendasi untuk Kamu')),
              SliverToBoxAdapter(child: _buildHorizontalList(_recommended)),
            ],

            // --- Nearby ---
            if (_nearbyCafes.isNotEmpty) ...[
              SliverToBoxAdapter(child: _buildSectionTitle('📡 Cafe Terdekat dari Lokasiku')),
              SliverToBoxAdapter(child: _buildHorizontalList(_nearbyCafes)),
            ] else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_off, color: AppColors.textMuted, size: 18),
                        const SizedBox(width: 10),
                        Expanded(child: Text(
                          'Aktifkan GPS untuk melihat cafe terdekat',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                        )),
                        TextButton(
                          onPressed: _loadNearby,
                          child: const Text('Coba lagi', style: TextStyle(color: AppColors.accent, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String username, String email) {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20, right: 20, bottom: 24,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: Center(
              child: Text(
                username.isNotEmpty ? username[0].toUpperCase() : 'U',
                style: const TextStyle(
                  color: AppColors.accent, fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(username, style: const TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(email, style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ],
            ),
          ),
          // Logout
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white70),
            tooltip: 'Keluar',
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final jumlahLokasi = _stats['jumlah_lokasi'] ?? _myCafes.length;
    final jumlahReview = _stats['jumlah_review'] ?? 0;
    final jumlahVisited = _stats['jumlah_visited'] ?? 0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
          blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          _buildStatItem('$jumlahLokasi', 'Lokasi\nDitambahkan', Icons.add_location_alt),
          _buildStatDivider(),
          _buildStatItem('$jumlahVisited', 'Cafe\nDikunjungi', Icons.coffee),
          _buildStatDivider(),
          _buildStatItem('$jumlahReview', 'Ulasan\nDiberikan', Icons.star_outline),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.accent, size: 22),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(
            color: AppColors.textMuted, fontSize: 10), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildStatDivider() =>
      Container(width: 1, height: 40, color: AppColors.border);

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(title, style: const TextStyle(
        fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    );
  }

  Widget _buildHorizontalList(List<CafeModel> cafes) {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: cafes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (ctx, i) {
          final cafe = cafes[i];
          return SizedBox(
            width: 220,
            child: CafeCard(
              cafe: cafe,
              onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => DetailScreen(cafeId: cafe.id))),
            ),
          );
        },
      ),
    );
  }
}
