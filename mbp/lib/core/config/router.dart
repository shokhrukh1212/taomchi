import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../providers/providers.dart';
import '../theme/theme.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const _TempHomeScreen(),
    ),
  ],
);

/// Temporary home screen — will be replaced by the navigation shell in Phase 4.
/// Keeps the Phase 2 category list so we can verify the full stack still works.
class _TempHomeScreen extends ConsumerWidget {
  const _TempHomeScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'MBP',
                style: AppTypography.h1.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.xl),
              categoriesAsync.when(
                loading: () => const CircularProgressIndicator(
                  color: AppColors.primary,
                ),
                error: (error, _) => Text(
                  'Connection failed: $error',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.error),
                ),
                data: (categories) => Column(
                  children: [
                    Text(
                      'Connected! ${categories.length} categories loaded.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ...categories.map(
                      (c) => Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          c.nameUz,
                          style: AppTypography.bodySecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
