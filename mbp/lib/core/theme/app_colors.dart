import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary palette
  static const background = Color(0xFFFDF5E6);
  static const primary = Color(0xFFE07A5F);
  static const secondary = Color(0xFFF2CC8F);
  static const accent = Color(0xFF42A67F);
  static const highlight = Color(0xFF40E0D0);

  // Text colors
  static const onSurface = Color(0xFF333333);
  static const onSurfaceVariant = Color(0xFF666666);

  // Semantic colors
  static const error = Color(0xFFE63946);
  static const errorAlt = Color(0xFFFF9500);
  static const success = Color(0xFF4CAF50);

  // Component-specific
  static const disabled = Color(0xFFCCCCCC);
  static const difficultyPill = Color(0xFFE07470);
  static const ingredientChipBg = Color(0xFFE7F4E4);

  // Surface (for cards, modals)
  static const surface = Color(0xFFFFFFFF);
}
