import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/theme.dart';

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final cardWidth = width ?? AppDimensions.recipeCardWidth;
    final cardHeight = height ?? AppDimensions.recipeCardHeight;

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Shimmer.fromColors(
          baseColor: AppColors.disabled.withValues(alpha: 0.3),
          highlightColor: AppColors.background,
          period: AppAnimations.shimmerCycle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: AppDimensions.cardImageRatio,
                child: Container(color: AppColors.surface),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: cardWidth * 0.8,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusBadge,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        width: cardWidth * 0.58,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusBadge,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusBadge,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 44,
                            height: 20,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusChip,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
