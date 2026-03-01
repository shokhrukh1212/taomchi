import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.restaurant_menu,
      title: "MBP ga xush kelibsiz!",
      description: "Eng mazali o'zbek retseptlarini kashf eting",
    ),
    _OnboardingPageData(
      icon: Icons.kitchen,
      title: "Nima pishirsam?",
      description:
          "Uyingizdagi masalliqlar bilan nima tayyorlash mumkinligini bilib oling",
    ),
    _OnboardingPageData(
      icon: Icons.favorite_outline,
      title: "Sevimlilaringizni saqlang",
      description: "Yoqqan retseptlarni bir joyga yig'ing",
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (!mounted) return;
    context.go('/home');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button — top-right, hidden on last page.
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  right: AppSpacing.lg,
                ),
                child: _isLastPage
                    ? const SizedBox(height: AppDimensions.touchTargetMin)
                    : TextButton(
                        onPressed: _completeOnboarding,
                        child: Text(
                          "O'tkazib yuborish",
                          style: AppTypography.bodySecondary.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
              ),
            ),

            // PageView — 3 pages.
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: _pages
                    .map((data) => _OnboardingPage(data: data))
                    .toList(),
              ),
            ),

            // Dot indicators.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => _DotIndicator(isActive: index == _currentPage),
                ),
              ),
            ),

            // Bottom button.
            Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.xxl,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: _isLastPage
                    ? ElevatedButton(
                        onPressed: _completeOnboarding,
                        child: const Text('Boshlash'),
                      )
                    : OutlinedButton(
                        onPressed: () {
                          _pageController.nextPage(
                            duration: AppAnimations.onboardingSwipe,
                            curve: AppAnimations.curveIntro,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill,
                            ),
                          ),
                        ),
                        child: Text(
                          'Keyingisi',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -- Data class for page content ------------------------------------------

class _OnboardingPageData {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

// -- Single onboarding page -----------------------------------------------

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        children: [
          const Spacer(flex: 2),

          // Placeholder illustration area (~40-50% implied by spacers).
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppDimensions.radiusChip),
            ),
            child: Icon(
              data.icon,
              size: 80,
              color: AppColors.primary,
            ),
          ),

          const Spacer(),

          // Title.
          Text(
            data.title,
            style: AppTypography.h2,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.lg),

          // Description.
          Text(
            data.description,
            style: AppTypography.body.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),

          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

// -- Dot indicator --------------------------------------------------------

class _DotIndicator extends StatelessWidget {
  final bool isActive;

  const _DotIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppAnimations.heartToggle,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.disabled,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
