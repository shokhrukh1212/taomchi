import 'package:flutter/animation.dart';

abstract final class AppAnimations {
  // Micro-interactions (<= 150ms)
  static const microPress = Duration(milliseconds: 100);
  static const microChip = Duration(milliseconds: 100);
  static const microCheck = Duration(milliseconds: 150);
  static const microStepComplete = Duration(milliseconds: 150);
  static const microSearchFade = Duration(milliseconds: 150);
  static const microButtonEnable = Duration(milliseconds: 150);

  // Screen transitions (~300ms)
  static const pageTransition = Duration(milliseconds: 300);
  static const onboardingSwipe = Duration(milliseconds: 300);
  static const contentFadeIn = Duration(milliseconds: 250);

  // Special
  static const heartToggle = Duration(milliseconds: 200);
  static const cardFadeIn = Duration(milliseconds: 200);
  static const categoryTitleFade = Duration(milliseconds: 150);
  static const shimmerCycle = Duration(milliseconds: 900);
  static const splashDuration = Duration(milliseconds: 1500);
  static const snackbarUndo = Duration(seconds: 4);

  // Curves
  static const curveIntro = Curves.easeOut;
  static const curveExit = Curves.easeIn;

  // Scales
  static const scalePress = 0.96;
  static const scaleHeartExpand = 1.2;
  static const scaleSplashStart = 0.8;
}
