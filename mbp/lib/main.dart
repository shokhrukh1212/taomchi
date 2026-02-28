import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/supabase_config.dart';
import 'core/providers/providers.dart';
import 'core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initSupabase();
  runApp(const ProviderScope(child: MbpApp()));
}

class MbpApp extends StatelessWidget {
  const MbpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MBP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _ConnectionTestScreen(),
    );
  }
}

/// Temporary screen to verify Supabase + Riverpod + Theme stack.
/// Will be replaced by the actual app shell in Phase 4.
class _ConnectionTestScreen extends ConsumerWidget {
  const _ConnectionTestScreen();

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
                    ...categories.map((c) => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(c.nameUz, style: AppTypography.bodySecondary),
                        )),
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
