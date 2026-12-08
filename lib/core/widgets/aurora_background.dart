import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// The "Midnight Aurora" backdrop: soft violet, cyan and pink glows over the
/// page background. It sits behind every screen (see `MaterialApp.builder`
/// in main.dart), so screens leave their own background transparent.
///
/// It is static and drawn once, so it costs nothing while scrolling.
class AuroraBackground extends StatelessWidget {
  final Widget child;

  const AuroraBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    return ColoredBox(
      color: context.palette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  final h = box.maxHeight;
                  return Stack(
                    children: [
                      // Violet, top left, behind the header.
                      _Glow(
                        left: -0.45 * w,
                        top: -0.15 * h,
                        size: 1.3 * w,
                        color: AppColors.primary,
                        strength: dark ? 0.30 : 0.32,
                      ),
                      // Cyan, right side.
                      _Glow(
                        left: 0.35 * w,
                        top: 0.12 * h,
                        size: 1.1 * w,
                        color: AppColors.primaryEnd,
                        strength: dark ? 0.20 : 0.26,
                      ),
                      // Pink, bottom left.
                      _Glow(
                        left: -0.3 * w,
                        top: h - 0.75 * w,
                        size: 1.3 * w,
                        color: AppColors.accent,
                        strength: dark ? 0.16 : 0.20,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double left;
  final double top;
  final double size;
  final Color color;
  final double strength;

  const _Glow({
    required this.left,
    required this.top,
    required this.size,
    required this.color,
    required this.strength,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: strength),
              color.withValues(alpha: strength * 0.45),
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
      ),
    );
  }
}
