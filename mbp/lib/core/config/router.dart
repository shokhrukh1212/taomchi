import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/navigation/presentation/navigation_shell.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../theme/theme.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>();
final _searchNavigatorKey = GlobalKey<NavigatorState>();
final _ingredientNavigatorKey = GlobalKey<NavigatorState>();
final _favoritesNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return NavigationShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'recipe/:recipeId',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    return _RecipeDetailPlaceholderScreen(
                      recipeId: state.pathParameters['recipeId']!,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _searchNavigatorKey,
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) {
                return const _PlaceholderScreen(
                  title: 'Qidiruv',
                  phaseLabel: '6-bosqich',
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _ingredientNavigatorKey,
          routes: [
            GoRoute(
              path: '/ingredient',
              builder: (context, state) {
                return const _PlaceholderScreen(
                  title: 'Nima pishirsam?',
                  phaseLabel: '7-bosqich',
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _favoritesNavigatorKey,
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) {
                return const _PlaceholderScreen(
                  title: 'Sevimlilar',
                  phaseLabel: '8-bosqich',
                );
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, required this.phaseLabel});

  final String title;
  final String phaseLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.h2),
            const SizedBox(height: AppSpacing.xl),
            Text(
              '$phaseLabel uchun vaqtinchalik sahifa',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Pastki navigatsiya va holat saqlanishi allaqachon tayyor. '
              'Bu bo\'lim keyingi bosqichda to\'liq quriladi.',
              style: AppTypography.bodySecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeDetailPlaceholderScreen extends StatelessWidget {
  const _RecipeDetailPlaceholderScreen({required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Retsept')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Retsept tafsiloti', style: AppTypography.h2),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Bu ekran 5-bosqichda to\'liq implementatsiya qilinadi.',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
              ),
              child: Text(
                'Tanlangan retsept ID: $recipeId',
                style: AppTypography.bodySecondary.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
