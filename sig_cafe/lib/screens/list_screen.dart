// lib/screens/list_screen.dart
// Daftar semua cafe dengan filter kategori + search

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../services/cafe_provider.dart';
import '../widgets/cafe_card.dart';
import '../widgets/category_filter.dart';
import '../widgets/search_bar_widget.dart';
import 'detail_screen.dart';

class ListScreen extends StatefulWidget {
  final String? filterKecamatan;
  const ListScreen({super.key, this.filterKecamatan});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<CafeProvider>();
      if (p.allCafes.isEmpty) p.loadCafes();
      if (widget.filterKecamatan != null) {
        p.setSearch(widget.filterKecamatan!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Daftar Cafe',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
        // Tombol clear filter jika ada filterKecamatan
        actions: widget.filterKecamatan != null
            ? [
                TextButton(
                  onPressed: () => context.read<CafeProvider>().setSearch(''),
                  child: const Text(
                    'Reset',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ]
            : null,
      ),
      body: Consumer<CafeProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Search bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SearchBarWidget(
                  onChanged: provider.setSearch,
                  hintText: 'Cari nama cafe, alamat...',
                  initialValue: provider.searchQuery,
                ),
              ),

              // Category filter
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: CategoryFilter(
                  selected: provider.selectedCategory,
                  onSelected: provider.setCategory,
                ),
              ),

              Container(height: 1, color: AppColors.border),

              // Hasil / label
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      '${provider.cafes.length} cafe ditemukan',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      )
                    : provider.cafes.isEmpty
                    ? _buildEmpty()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: provider.cafes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 0),
                        itemBuilder: (ctx, i) {
                          final cafe = provider.cafes[i];
                          return CafeCard(
                            cafe: cafe,
                            compact: true,
                            distance: provider.distanceTo(cafe),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(cafeId: cafe.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: AppColors.textMuted.withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          const Text(
            'Cafe tidak ditemukan',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba kata kunci lain',
            style: TextStyle(
              color: AppColors.textMuted.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
