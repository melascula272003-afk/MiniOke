import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LoadingShimmer {
  LoadingShimmer._();

  static Widget songTile() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Material(
        color: const Color(0xFF141722),
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3345),
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 20,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D3345),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D3345),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3345),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget songCard() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        height: 208,
        decoration: BoxDecoration(
          color: const Color(0xFF2D3345),
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }

  static Widget coverArt({double size = 100}) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF2D3345),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static Widget rankBadge() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFF2D3345),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static Widget textLine({double width = double.infinity, double height = 16}) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF2D3345),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  static Widget circular({double size = 40}) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFF2D3345),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  static Widget leaderboardTile() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2330),
      highlightColor: const Color(0xFF2D3345),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF141722),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2D3345)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 44),
            const SizedBox(width: 12),
            LoadingShimmer.rankBadge(),
            const SizedBox(width: 12),
            LoadingShimmer.circular(size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoadingShimmer.textLine(width: 120, height: 16),
                  const SizedBox(height: 4),
                  LoadingShimmer.textLine(width: 80, height: 12),
                ],
              ),
            ),
            LoadingShimmer.textLine(width: 60, height: 16),
          ],
        ),
      ),
    );
  }
}
