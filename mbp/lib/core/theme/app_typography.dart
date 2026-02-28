import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const _height = 1.4;

  /// 34pt bold — page titles
  static const h1 = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.bold,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 24pt bold — section headers (categories on home)
  static const h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 20pt w600 — subsection headers
  static const h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 18pt w600 — recipe detail sections ("Masalliqlar")
  static const sectionHeader = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 17pt normal — primary body text, kitchen-readable
  static const body = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.normal,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 17pt w500 — button labels
  static const bodyMedium = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 16pt w600 — card recipe name
  static const bodySemibold = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: _height,
    color: AppColors.onSurface,
  );

  /// 15pt normal — secondary text
  static const bodySecondary = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    height: _height,
    color: AppColors.onSurfaceVariant,
  );

  /// 13pt normal — captions
  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.normal,
    height: _height,
    color: AppColors.onSurfaceVariant,
  );

  /// 11pt w500 — bottom nav tab labels
  static const tabLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: _height,
    color: AppColors.onSurfaceVariant,
  );
}
