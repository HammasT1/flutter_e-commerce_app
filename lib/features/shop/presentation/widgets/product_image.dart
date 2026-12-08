import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';

/// A product photo filling its box edge to edge (cover fit).
///
/// The photos are square crops with the product near the centre, so they
/// can fill any card shape without leaving a frame around them. Round the
/// corners with [borderRadius]; the caller decides the size.
class ProductImage extends StatelessWidget {
  final String asset;
  final BorderRadius borderRadius;

  /// Icon shown if the photo fails to load.
  final IconData fallbackIcon;

  const ProductImage(
    this.asset, {
    super.key,
    this.borderRadius = BorderRadius.zero,
    this.fallbackIcon = Icons.shopping_bag_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [context.palette.background, context.palette.surfaceAlt],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(fallbackIcon, size: 40, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}
