import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/theme.dart';
import '../models/models.dart';

class RecipeCard extends StatefulWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    this.onTap,
    this.width,
    this.height,
  });

  final Recipe recipe;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _isPressed == value) {
      return;
    }

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width ?? AppDimensions.recipeCardWidth;
    final height = widget.height ?? AppDimensions.recipeCardHeight;
    final difficultyStyle = _difficultyStyle(widget.recipe.difficulty);

    return Semantics(
      button: widget.onTap != null,
      label: widget.recipe.titleUz,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
        onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
        onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
        child: AnimatedScale(
          scale: _isPressed ? AppAnimations.scalePress : 1,
          duration: AppAnimations.microPress,
          curve: AppAnimations.curveIntro,
          child: SizedBox(
            width: width,
            height: height,
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: AppDimensions.cardImageRatio,
                    child: _RecipeCardImage(recipe: widget.recipe),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.recipe.titleUz,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySemibold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_outlined,
                                size: AppDimensions.iconSm,
                                color: AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  _durationLabel(widget.recipe),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: difficultyStyle.backgroundColor,
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusBadge,
                                  ),
                                ),
                                child: Text(
                                  difficultyStyle.label,
                                  style: AppTypography.caption.copyWith(
                                    color: difficultyStyle.textColor,
                                    fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }
}

class _RecipeCardImage extends StatelessWidget {
  const _RecipeCardImage({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final imageUrl = recipe.imageUrl;

    if (imageUrl == null || imageUrl.isEmpty) {
      return _RecipeImageFallback(title: recipe.titleUz);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => const _RecipeCardImagePlaceholder(),
      errorWidget: (context, url, error) {
        return _RecipeImageFallback(title: recipe.titleUz);
      },
    );
  }
}

class _RecipeCardImagePlaceholder extends StatelessWidget {
  const _RecipeCardImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.disabled.withValues(alpha: 0.35),
      highlightColor: AppColors.background,
      period: AppAnimations.shimmerCycle,
      child: Container(color: AppColors.surface),
    );
  }
}

class _RecipeImageFallback extends StatelessWidget {
  const _RecipeImageFallback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final initial = title.trim().isEmpty ? 'R' : title.trim()[0].toUpperCase();

    return Container(
      color: AppColors.secondary.withValues(alpha: 0.28),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.85),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: AppTypography.h3.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Icon(
            Icons.restaurant_menu,
            size: AppDimensions.iconMd,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

String _durationLabel(Recipe recipe) {
  final duration =
      recipe.totalTimeMin ?? recipe.cookTimeMin ?? recipe.prepTimeMin;

  if (duration == null || duration <= 0) {
    return 'Vaqti noma\'lum';
  }

  return '$duration daqiqa';
}

_DifficultyStyle _difficultyStyle(String difficulty) {
  switch (difficulty) {
    case 'o_rta':
      return _DifficultyStyle(
        label: "O'rta",
        backgroundColor: AppColors.secondary.withValues(alpha: 0.55),
        textColor: AppColors.onSurface,
      );
    case 'qiyin':
      return _DifficultyStyle(
        label: 'Qiyin',
        backgroundColor: AppColors.primary.withValues(alpha: 0.16),
        textColor: AppColors.primary,
      );
    case 'oson':
    default:
      return _DifficultyStyle(
        label: 'Oson',
        backgroundColor: AppColors.accent.withValues(alpha: 0.14),
        textColor: AppColors.accent,
      );
  }
}

class _DifficultyStyle {
  const _DifficultyStyle({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
}
