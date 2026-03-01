import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mbp/core/theme/theme.dart';
import 'package:mbp/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mbp/features/splash/presentation/splash_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'first launch goes from splash to onboarding after animation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final testApp = _createTestApp(initialLocation: '/');

      await tester.pumpWidget(testApp.app);
      await tester.pump(AppAnimations.splashDuration);
      await tester.pumpAndSettle();

      expect(find.text('MBP ga xush kelibsiz!'), findsOneWidget);
      expect(find.text("O'tkazib yuborish"), findsOneWidget);
      expect(testApp.router.canPop(), isFalse);
    },
  );

  testWidgets(
    'repeat launch skips onboarding and goes straight to home',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'has_seen_onboarding': true,
      });
      final testApp = _createTestApp(initialLocation: '/');

      await tester.pumpWidget(testApp.app);
      await tester.pump(AppAnimations.splashDuration);
      await tester.pumpAndSettle();

      expect(find.text('Test Home'), findsOneWidget);
      expect(find.text('MBP ga xush kelibsiz!'), findsNothing);
      expect(testApp.router.canPop(), isFalse);
    },
  );

  testWidgets(
    'skip button completes onboarding and stores the preference',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final testApp = _createTestApp(initialLocation: '/onboarding');

      await tester.pumpWidget(testApp.app);
      await tester.tap(find.text("O'tkazib yuborish"));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();

      expect(find.text('Test Home'), findsOneWidget);
      expect(prefs.getBool('has_seen_onboarding'), isTrue);
      expect(testApp.router.canPop(), isFalse);
    },
  );

  testWidgets(
    'last page shows start button and completes onboarding',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final testApp = _createTestApp(initialLocation: '/onboarding');

      await tester.pumpWidget(testApp.app);

      await tester.tap(find.text('Keyingisi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keyingisi'));
      await tester.pumpAndSettle();

      expect(find.text('Boshlash'), findsOneWidget);
      expect(find.text("O'tkazib yuborish"), findsNothing);

      await tester.tap(find.text('Boshlash'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();

      expect(find.text('Test Home'), findsOneWidget);
      expect(prefs.getBool('has_seen_onboarding'), isTrue);
      expect(testApp.router.canPop(), isFalse);
    },
  );
}

({Widget app, GoRouter router}) _createTestApp({
  required String initialLocation,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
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
        builder: (context, state) => const _TestHomeScreen(),
      ),
    ],
  );

  return (
    app: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
    ),
    router: router,
  );
}

class _TestHomeScreen extends StatelessWidget {
  const _TestHomeScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Test Home'),
      ),
    );
  }
}
