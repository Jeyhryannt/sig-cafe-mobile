// lib/screens/home_screen.dart
// Beranda — hero stats, nearby, recommended, cafe unggulan, grid kecamatan

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../services/cafe_provider.dart';
import '../widgets/cafe_card.dart';
import '../widgets/search_bar_widget.dart';
import 'detail_screen.dart';
import 'list_screen.dart';
import 'main_nav_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<CafeProvider>();
      if (p.allCafes.isEmpty) p.loadCafes();
      p.initLocation(); // init GPS untuk nearby
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<CafeProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.allCafes.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          return CustomScrollView(
            slivers: [
              // --- App Bar / Hero ---
              SliverToBoxAdapter(child: _buildHero(provider)),

              // --- Search bar sticky ---
              SliverPersistentHeader(
                pinned: true,
                delegate: _SearchHeaderDelegate(),
              ),

              // --- Nearby Cafes ---
              if (provider.nearbyCafes.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildEyebrow('Dekat Kamu'),
                        const SizedBox(height: 4),
                        const Text(
                          'Cafe Terdekat',
                          style: AppTextStyles.sectionTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cafe dalam radius 5 km dari lokasimu.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 290,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: provider.nearbyCafes.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (ctx, i) {
                        final cafe = provider.nearbyCafes[i];
                        return SizedBox(
                          width: 240,
                          child: CafeCard(
                            cafe: cafe,
                            distance: provider.distanceTo(cafe),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(cafeId: cafe.id),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              // --- Recommended ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEyebrow('Rekomendasi'),
                      const SizedBox(height: 4),
                      const Text(
                        'Cocok Untukmu',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilihan berdasarkan rating & ulasan terpercaya.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 290,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.recommendedCafes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (ctx, i) {
                      final cafe = provider.recommendedCafes[i];
                      return SizedBox(
                        width: 240,
                        child: CafeCard(
                          cafe: cafe,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(cafeId: cafe.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // --- Cafe Unggulan ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEyebrow('Pilihan Terbaik'),
                      const SizedBox(height: 4),
                      const Text(
                        'Cafe Unggulan Medan',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cafe dengan rating tertinggi dari pengguna.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 290,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.topCafes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (ctx, i) {
                      final cafe = provider.topCafes[i];
                      return SizedBox(
                        width: 240,
                        child: CafeCard(
                          cafe: cafe,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(cafeId: cafe.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Tombol lihat semua
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: OutlinedButton(
                    onPressed: () {
                      // Navigasi ke tab Daftar (index 1) tanpa push baru
                      mainNavKey.currentState?.navigateTo(1);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Lihat Semua Cafe',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // --- Kecamatan Grid ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 32, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEyebrow('Jelajahi Area'),
                      const SizedBox(height: 4),
                      const Text(
                        'Cafe per Kecamatan',
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 16),
                      _buildKecamatanGrid(provider.cafePerKecamatan),
                    ],
                  ),
                ),
              ),

              // --- CTA Banner ---
              SliverToBoxAdapter(child: _buildCtaBanner()),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHero(CafeProvider provider) {
    final stats = provider.stats;
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              children: [
                const TextSpan(text: 'KopiMap'),
                TextSpan(
                  text: '.',
                  style: TextStyle(color: AppColors.accent),
                ),
                const TextSpan(text: 'Medan'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Peta Cafe Kopi\nKota Medan',
            style: AppTextStyles.heroTitle.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan, jelajahi, dan bandingkan cafe kopi di seluruh Kota Medan melalui peta interaktif berbasis GIS.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                _buildStat('Total Cafe', '${stats['total']}'),
                _buildStatDivider(),
                _buildStat('Kecamatan', '${stats['kecamatan']}'),
                _buildStatDivider(),
                _buildStat('Avg Rating', '${stats['avg_rating']}'),
                _buildStatDivider(),
                _buildStat('Buka Kini', '${stats['open_now']}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.45),
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withOpacity(0.1),
    );
  }

  Widget _buildEyebrow(String text) {
    return Row(
      children: [
        Container(width: 24, height: 1, color: AppColors.accent),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildKecamatanGrid(Map<String, int> data) {
    final entries = data.entries.toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 3,
      ),
      itemCount: entries.length,
      itemBuilder: (ctx, i) {
        final e = entries[i];
        return GestureDetector(
          onTap: () {
            mainNavKey.currentState?.navigateTo(1);
            // Delay sedikit agar tab sudah aktif dulu
            Future.delayed(const Duration(milliseconds: 100), () {
              context.read<CafeProvider>().setSearch(e.key);
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  e.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${e.value} cafe',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCtaBanner() {
    return Container(
      color: AppColors.primary,
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        children: [
          const Text(
            'Mulai Jelajahi Peta Sekarang',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Temukan tempat ngopi terbaik di Kota Medan.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Navigasi ke tab Peta (index 2) — tetap ada bottom nav
              mainNavKey.currentState?.navigateTo(2);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Buka Peta',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// Persistent header untuk search bar
class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 62;
  @override
  double get maxExtent => 62;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SearchBarWidget(
        onChanged: (q) => context.read<CafeProvider>().setSearch(q),
        hintText: 'Cari nama cafe, kecamatan, kategori...',
      ),
    );
  }

  @override
  bool shouldRebuild(_) => false;
}
