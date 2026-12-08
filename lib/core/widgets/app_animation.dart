import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// The app's Lottie animations (in assets/animations/).
enum AppAnimation {
  /// Green check with confetti. Plays once, then holds the last frame.
  orderSuccess('order_success.json', loop: false),

  /// Bobbing shopping cart.
  emptyCart('empty_cart.json'),

  /// Beating heart with small hearts floating up.
  emptyFavorites('empty_favorites.json'),

  /// Magnifying glass sweeping side to side.
  noResults('no_results.json');

  final String file;
  final bool loop;

  const AppAnimation(this.file, {this.loop = true});

  String get asset => 'assets/animations/$file';
}

/// Shows an [AppAnimation] at [size] x [size].
///
/// When the user has turned off animations in their phone's accessibility
/// settings, it shows a still frame instead: the finished state for
/// one-shot animations, the resting pose for loops.
class AppAnimationView extends StatelessWidget {
  final AppAnimation animation;
  final double size;

  const AppAnimationView(this.animation, {super.key, this.size = 180});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Lottie.asset(
      animation.asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: animation.loop,
      frameRate: FrameRate.max,
      controller: still
          ? AlwaysStoppedAnimation(animation.loop ? 0.0 : 1.0)
          : null,
      // If the file fails to load, keep the layout and show nothing.
      errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
    );
  }
}
