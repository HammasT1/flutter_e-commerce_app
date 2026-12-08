import 'package:flutter/material.dart';

/// Brand colors ("Midnight Aurora"). These stay the same in light and
/// dark mode.
class AppColors {
  AppColors._();

  /// Violet. Main brand color: buttons, icons, links.
  static const primary = Color(0xFF7C3AED);

  /// Cyan. Where brand gradients end (violet -> cyan).
  static const primaryEnd = Color(0xFF06B6D4);

  /// Glowing pink. Favorites, badges, sale tags.
  static const accent = Color(0xFFF472B6);

  /// Deeper pink, where pink gradients end.
  static const accentDeep = Color(0xFFDB2777);

  static const success = Color(0xFF10B981);
  static const successDeep = Color(0xFF059669);
  static const star = Color(0xFFFBBF24);

  /// The signature violet -> cyan gradient.
  static const brandGradient = LinearGradient(
    colors: [primary, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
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

  /// Soft lavender-white.
  static const light = AppPalette(
    background: Color(0xFFF6F5FF),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF0EDFF),
    border: Color(0xFFE6E1FA),
    textPrimary: Color(0xFF1E1B4B),
    textSecondary: Color(0xFF4C4A6B),
    textSubtle: Color(0xFF6B6890),
    textHint: Color(0xFF9A97B8),
    iconMuted: Color(0xFFA5A2C4),
  );

  /// Deep indigo night.
  static const dark = AppPalette(
    background: Color(0xFF0B0B1E),
    surface: Color(0xFF15152E),
    surfaceAlt: Color(0xFF1D1D3D),
    border: Color(0xFF2A2A50),
    textPrimary: Color(0xFFF5F3FF),
    textSecondary: Color(0xFFC9C5E8),
    textSubtle: Color(0xFFA19DC7),
    textHint: Color(0xFF7F7BA6),
    iconMuted: Color(0xFF7F7BA6),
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
