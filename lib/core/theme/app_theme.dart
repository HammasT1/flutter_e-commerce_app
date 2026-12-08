import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_palette.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => build(Brightness.light);

  static ThemeData get dark => build(Brightness.dark);

  /// [fontFamily] defaults to the platform font (Roboto on Android).
  static ThemeData build(Brightness brightness, {String? fontFamily}) {
    final palette = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        brightness: brightness,
        surface: palette.surface,
      ),
      extensions: [palette],
      // Screens are transparent: the aurora backdrop sits behind them.
      scaffoldBackgroundColor: Colors.transparent,
      dividerColor: palette.border,
      pageTransitionsTheme: _pageTransitions(palette),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        textStyle: TextStyle(color: palette.textPrimary),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: palette.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: palette.textSecondary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: palette.iconMuted),
      ),
    );

    return base.copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          elevation: 4,
          shadowColor: AppColors.primary.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          // Based on the theme's label style so buttons use the app font.
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  /// Zoom-through (Material shared axis, scaled) between screens: the old
  /// screen fades out while zooming slightly, the new one fades and zooms in.
  ///
  /// iPhone and Mac keep the native transition so the swipe-from-edge back
  /// gesture still works.
  static PageTransitionsTheme _pageTransitions(AppPalette palette) {
    final zoomThrough = SharedAxisPageTransitionsBuilder(
      transitionType: SharedAxisTransitionType.scaled,
      // Transparent so the aurora backdrop stays visible mid-transition.
      fillColor: Colors.transparent,
    );
    return PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform:
              platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
              ? const CupertinoPageTransitionsBuilder()
              : zoomThrough,
      },
    );
  }
}
