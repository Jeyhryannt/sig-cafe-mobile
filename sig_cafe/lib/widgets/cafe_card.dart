// lib/widgets/cafe_card.dart
// Card cafe reusable — digunakan di HomeScreen, ListScreen, dan NearbyScreen

import 'package:flutter/material.dart';
import '../models/cafe_model.dart';
import '../constants/app_constants.dart';
import '../utils/helpers.dart';

class CafeCard extends StatelessWidget {
  final CafeModel cafe;
  final VoidCallback onTap;
  final bool compact;
  final String? distance; // jarak dari user, contoh "1.2 km"

  const CafeCard({
    super.key,
    required this.cafe,
    required this.onTap,
    this.compact = false,
    this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: compact ? _buildCompact() : _buildFull(),
        ),
      ),
    );
  }

  Widget _buildFull() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildVisualHeader(height: 140),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cafe.name,
                style: AppTextStyles.cardTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              _buildLocation(),
              if (distance != null) ...[
                const SizedBox(height: 4),
                _buildDistanceBadge(),
              ],
              const SizedBox(height: 10),
              _buildFacilityTags(),
              const SizedBox(height: 10),
              _buildFooter(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompact() {
    return Row(
      children: [
        _buildVisualHeader(height: 90, width: 90),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  cafe.name,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                _buildLocation(),
                if (distance != null) ...[
                  const SizedBox(height: 2),
                  _buildDistanceBadge(),
                ],
                const SizedBox(height: 6),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualHeader({double height = 140, double? width}) {
    return Container(
      height: height,
      width: width,
      color: parseColor(cafe.color),
      child: Stack(
        children: [
          if (cafe.photoUrl != null && cafe.photoUrl!.isNotEmpty)
            Positioned.fill(
              child: Image.network(
                cafe.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    CustomPaint(painter: _PatternPainter()),
              ),
            )
          else
            Positioned.fill(child: CustomPaint(painter: _PatternPainter())),

          Positioned(
            bottom: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                cafe.categoryName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: cafe.isOpen ? AppColors.success : AppColors.error,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                cafe.isOpen ? 'Buka' : 'Tutup',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            '${cafe.address}, ${cafe.district}',
            style: AppTextStyles.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceBadge() {
    return Row(
      children: [
        const Icon(Icons.near_me, size: 11, color: AppColors.accent),
        const SizedBox(width: 3),
        Text(
          distance!,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFacilityTags() {
    final shown = cafe.facilities.take(3).toList();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: shown
          .map(
            (f) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                f,
                style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.star, color: Color(0xFFf59e0b), size: 14),
            const SizedBox(width: 3),
            Text(
              '${cafe.avgRating}',
              style: AppTextStyles.mono.copyWith(fontSize: 12),
            ),
            Text(
              ' (${cafe.reviewCount})',
              style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
            ),
          ],
        ),
        Text(
          cafe.priceLabel,
          style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.07)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const step = 20.0;
    for (double i = 0; i < size.width + size.height; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(0, i), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
