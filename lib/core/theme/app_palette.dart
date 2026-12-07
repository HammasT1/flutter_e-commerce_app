import 'package:flutter/material.dart';

/// Brand colors. These stay the same in light and dark mode.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF6C63FF);
  static const primaryDark = Color(0xFF5B54E8);
  static const accent = Color(0xFFFF6584);
  static const success = Color(0xFF10B981);
  static const star = Color(0xFFFFB800);
}

/// Colors that change between light and dark mode.
///
/// Read them in widgets with `context.palette.surface` etc.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Page background.
  final Color background;

  /// Cards, sheets, inputs and buttons that sit on the background.
  final Color surface;

  /// Slightly different surface, e.g. behind product images.
  final Color surfaceAlt;

  /// Thin borders around inputs.
  final Color border;

  /// Headings and product titles.
  final Color textPrimary;

  /// Body text such as descriptions.
  final Color textSecondary;

  /// Labels and secondary info such as "Price" or review counts.
  final Color textSubtle;

  /// Hints and the least important text.
  final Color textHint;

  /// Inactive icons, e.g. an empty favorite heart.
  final Color iconMuted;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSubtle,
    required this.textHint,
    required this.iconMuted,
  });

  /// Matches the app's original colors exactly.
  static const light = AppPalette(
    background: Color(0xFFF5F7FA),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF5F5F5),
    border: Color(0xFFEEEEEE),
    textPrimary: Color(0xFF2D3142),
    textSecondary: Color(0xFF4F5665),
    textSubtle: Color(0xFF757575),
    textHint: Color(0xFF9E9E9E),
    iconMuted: Color(0xFF9CA3AF),
  );

  static const dark = AppPalette(
    background: Color(0xFF0F0F17),
    surface: Color(0xFF1C1C28),
    surfaceAlt: Color(0xFF262635),
    border: Color(0xFF2E2E3E),
    textPrimary: Color(0xFFF2F2F7),
    textSecondary: Color(0xFFC4C6D0),
    textSubtle: Color(0xFFA3A6B4),
    textHint: Color(0xFF8A8D9B),
    iconMuted: Color(0xFF8A8D9B),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSubtle,
    Color? textHint,
    Color? iconMuted,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSubtle: textSubtle ?? this.textSubtle,
      textHint: textHint ?? this.textHint,
      iconMuted: iconMuted ?? this.iconMuted,
    );
  }

  /// Smoothly blends colors when the theme switches.
  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
