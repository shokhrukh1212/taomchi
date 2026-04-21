import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/providers/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refreshData(WidgetRef ref) async {
    ref.invalidate(categoriesProvider);
    ref.invalidate(recipesByCategoryProvider);
    await ref.read(categoriesProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'MBP',
          style: AppTypography.h1.copyWith(
            fontSize: 28,
            color: AppColors.primary,
          ),
        ),
        centerTitle: false,
      ),
      body: RefreshIndicator.noSpinner(
        onRefresh: () => _refreshData(ref),
        child: categoriesAsync.when(
          loading: () => const _HomeLoadingState(),
          error: (error, stackTrace) =>
              _HomeErrorState(onRetry: () => _refreshData(ref)),
          data: (categories) {
            if (categories.isEmpty) {
              return const _HomeEmptyState();
            }

            return _HomeCategoryList(categories: categories);
          },
        ),
      ),
    );
  }
}

class _HomeCategoryList extends StatelessWidget {
  const _HomeCategoryList({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xxl,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        return CategoryCarousel(
          category: category,
          onRecipeTap: (recipe) => context.push('/home/recipe/${recipe.id}'),
        );
      },
    );
  }
}

class _HomeLoadingState extends StatelessWidget {
  const _HomeLoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xxl,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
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
                child: Shimmer.fromColors(
                  baseColor: AppColors.disabled.withValues(alpha: 0.3),
                  highlightColor: AppColors.background,
                  period: AppAnimations.shimmerCycle,
                  child: Container(
                    width: 120,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusBadge,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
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
            ],
          ),
        );
      },
    );
  }
}

class _HomeErrorState extends StatelessWidget {
  const _HomeErrorState({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge),
      children: [
        const SizedBox(height: 120),
        Icon(Icons.error_outline, size: 48, color: AppColors.error),
        const SizedBox(height: AppSpacing.lg),
        Text(
          "Ma'lumotlarni yuklashda xatolik",
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: ElevatedButton(
            onPressed: onRetry,
            child: const Text('Qayta urinish'),
          ),
        ),
      ],
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge),
      children: [
        const SizedBox(height: 120),
        Icon(
          Icons.menu_book_outlined,
          size: 48,
          color: AppColors.onSurfaceVariant,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          "Hali retseptlar yo'q",
          textAlign: TextAlign.center,
          style: AppTypography.body,
        ),
      ],
    );
  }
}
