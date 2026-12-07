import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_palette.dart';
import '../bloc/cart_bloc.dart';
import '../pages/cart_page.dart';

/// Cart icon with an item-count badge. Opens the cart when tapped, and
/// bounces when a product lands in it (see [flyToCart]).
///
/// Put one on any screen that has an "Add to cart" button so the product
/// has somewhere to fly to.
class CartIconButton extends StatefulWidget {
  final Color iconColor;

  const CartIconButton({super.key, this.iconColor = Colors.white});

  @override
  State<CartIconButton> createState() => CartIconButtonState();
}

class CartIconButtonState extends State<CartIconButton>
    with SingleTickerProviderStateMixin {
  /// Every cart icon currently on screen, across all open routes.
  static final _instances = <CartIconButtonState>{};

  final _iconKey = GlobalKey();

  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  // Quick squash-and-stretch: grow, undershoot, settle.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.35, end: 0.9), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.1), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 25),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  /// The cart icon on the screen the user is looking at, if any.
  static CartIconButtonState? onCurrentScreen() {
    for (final state in _instances) {
      if (state.mounted && (ModalRoute.of(state.context)?.isCurrent ?? true)) {
        return state;
      }
    }
    return null;
  }

  /// Where the icon is on screen, in global coordinates.
  Rect? get iconRect {
    final box = _iconKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void bounce() {
    if (mounted) _bounce.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    _instances.add(this);
  }

  @override
  void dispose() {
    _instances.remove(this);
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (a, b) => a.totalItems != b.totalItems,
      builder: (context, cartState) {
        final count = cartState.totalItems;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: 'Cart',
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const CartPage())),
              icon: ScaleTransition(
                scale: _scale,
                child: Icon(
                  Icons.shopping_cart_outlined,
                  key: _iconKey,
                  size: 24,
                  color: widget.iconColor,
                ),
              ),
            ),
            if (count > 0)
              Positioned(
                right: 6,
                top: 6,
                child: IgnorePointer(
                  child: ScaleTransition(
                    scale: _scale,
                    // Pops the number in whenever it changes.
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: CurvedAnimation(
                          parent: animation,
                          curve: Curves.elasticOut,
                        ),
                        child: child,
                      ),
                      child: Container(
                        key: ValueKey(count),
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Flies a round thumbnail of [image] from the widget at [source] to the cart
/// icon on the current screen, then bounces the icon.
///
/// If there is no cart icon on screen, or the user turned off animations in
/// their phone's accessibility settings, it only bounces the icon (if any).
void flyToCart(BuildContext source, String image) {
  final target = CartIconButtonState.onCurrentScreen();
  final to = target?.iconRect;
  final box = source.findRenderObject() as RenderBox?;
  if (target == null ||
      to == null ||
      box == null ||
      !box.attached ||
      MediaQuery.maybeDisableAnimationsOf(source) == true) {
    target?.bounce();
    return;
  }

  final from = box.localToGlobal(Offset.zero) & box.size;
  final overlay = Overlay.of(source, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _FlyingThumbnail(
      image: image,
      from: from,
      to: to,
      onLanded: () {
        entry.remove();
        target.bounce();
      },
    ),
  );
  overlay.insert(entry);
}

class _FlyingThumbnail extends StatefulWidget {
  final String image;
  final Rect from;
  final Rect to;
  final VoidCallback onLanded;

  const _FlyingThumbnail({
    required this.image,
    required this.from,
    required this.to,
    required this.onLanded,
  });

  @override
  State<_FlyingThumbnail> createState() => _FlyingThumbnailState();
}

class _FlyingThumbnailState extends State<_FlyingThumbnail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..forward().whenComplete(widget.onLanded);

  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Point on a curved path that arcs up above both ends.
  Offset _pointOnArc(double t) {
    final start = widget.from.center;
    final end = widget.to.center;
    final control = Offset(
      start.dx + (end.dx - start.dx) * 0.3,
      (start.dy < end.dy ? start.dy : end.dy) - 120,
    );
    final u = 1 - t;
    return start * (u * u) + control * (2 * u * t) + end * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    final startSize = widget.from.shortestSide.clamp(40.0, 120.0);
    const endSize = 18.0;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final t = _t.value;
          final size = startSize + (endSize - startSize) * t;
          final center = _pointOnArc(t);
          return Stack(
            children: [
              Positioned(
                left: center.dx - size / 2,
                top: center.dy - size / 2,
                width: size,
                height: size,
                child: Opacity(
                  // Fade slightly in the last moment as it "drops in".
                  opacity: t < 0.85 ? 1 : 1 - (t - 0.85) / 0.15 * 0.6,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2 + 1 * (1 - t),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 16 * (1 - t) + 4,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        widget.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
