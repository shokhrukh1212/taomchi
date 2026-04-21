import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/providers.dart';
import '../../core/theme/theme.dart';
import '../models/models.dart';
import 'recipe_card.dart';
import 'skeleton_card.dart';

class CategoryCarousel extends ConsumerWidget {
  const CategoryCarousel({super.key, required this.category, this.onRecipeTap});

  final Category category;
  final void Function(Recipe recipe)? onRecipeTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipesAsync = ref.watch(recipesByCategoryProvider(category.id));

    return recipesAsync.when(
      loading: () => _CategorySection(
        title: category.nameUz,
        child: SizedBox(
          height: AppDimensions.recipeCardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenEdge,
            ),
            itemCount: 3,
            separatorBuilder: (context, index) {
              return const SizedBox(width: AppSpacing.cardGap);
            },
            itemBuilder: (context, index) => const SkeletonCard(),
          ),
        ),
      ),
      error: (error, stackTrace) => _CategorySection(
        title: category.nameUz,
        child: SizedBox(
          height: AppDimensions.recipeCardHeight,
          child: Center(
            child: Text(
              'Yuklash xatosi',
              style: AppTypography.bodySecondary.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ),
      ),
      data: (recipes) {
        if (recipes.isEmpty) {
          return const SizedBox.shrink();
        }

        return _CategorySection(
          title: category.nameUz,
          child: SizedBox(
            height: AppDimensions.recipeCardHeight,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppAnimations.cardFadeIn,
              curve: AppAnimations.curveIntro,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset((1 - value) * 24, 0),
                    child: child,
                  ),
                );
              },
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenEdge,
                ),
                itemCount: recipes.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(width: AppSpacing.cardGap);
                },
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return RecipeCard(
                    recipe: recipe,
                    onTap: onRecipeTap == null
                        ? null
                        : () => onRecipeTap!(recipe),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenEdge,
              0,
              AppSpacing.screenEdge,
              AppSpacing.lg,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppAnimations.categoryTitleFade,
              curve: AppAnimations.curveIntro,
              builder: (context, value, sectionTitle) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset((1 - value) * -16, 0),
                    child: sectionTitle,
                  ),
                );
              },
              child: Text(title, style: AppTypography.h2),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
