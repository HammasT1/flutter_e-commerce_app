import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_palette.dart';
import '../bloc/cart_bloc.dart';
import '../pages/main_shell.dart';

/// Cart icon with an item-count badge. Opens the cart when tapped, and
/// bounces when a product lands in it (see [flyToCart]).
///
/// Put one on any screen that has an "Add to cart" button so the product
/// has somewhere to fly to.
class CartIconButton extends StatefulWidget {
  final Color iconColor;

  /// When false, shows just the icon and badge, and the parent handles taps
  /// (used in the bottom navigation bar).
  final bool interactive;

  const CartIconButton({
    super.key,
    this.iconColor = Colors.white,
    this.interactive = true,
  });

  @override
  State<CartIconButton> createState() => CartIconButtonState();
}

class CartIconButtonState extends State<CartIconButton>
    with SingleTickerProviderStateMixin {
  /// Every cart icon currently on screen, across all open routes.
  static final _instances = <CartIconButtonState>{};

  final _iconKey = GlobalKey();

  /// Items that are still flying here. The badge leaves them out until they
  /// land, so the number goes up at the moment of impact.
  int _inFlight = 0;

  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  // Squash-and-stretch: dip on impact, overshoot, settle with a wobble.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.82,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 15,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.82,
        end: 1.28,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 25,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.28,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 60,
    ),
  ]).animate(_bounce);

  // A small shake to the side while it bounces.
  late final Animation<double> _tilt = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.18), weight: 20),
    TweenSequenceItem(tween: Tween(begin: -0.18, end: 0.12), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.12, end: -0.05), weight: 25),
    TweenSequenceItem(tween: Tween(begin: -0.05, end: 0.0), weight: 30),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  /// The cart icon on the screen the user is looking at, if any.
  static CartIconButtonState? onCurrentScreen() {
    for (final state in _instances) {
      if (state.mounted &&
          (ModalRoute.of(state.context)?.isCurrent ?? true) &&
          // Skip icons on hidden tabs.
          TickerMode.valuesOf(state.context).enabled) {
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

  void _startFlight() {
    if (mounted) setState(() => _inFlight++);
  }

  void _land() {
    if (!mounted) return;
    setState(() => _inFlight = math.max(0, _inFlight - 1));
    bounce();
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
        final count = math.max(0, cartState.totalItems - _inFlight);
        final icon = AnimatedBuilder(
          animation: _bounce,
          builder: (_, child) => Transform.rotate(
            angle: _tilt.value,
            child: Transform.scale(scale: _scale.value, child: child),
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            key: _iconKey,
            size: 24,
            color: widget.iconColor,
          ),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (widget.interactive)
              IconButton(
                tooltip: 'Cart',
                onPressed: () => openCart(context),
                icon: icon,
              )
            else
              Padding(padding: const EdgeInsets.all(4), child: icon),
            if (count > 0)
              Positioned(
                right: widget.interactive ? 6 : -6,
                top: widget.interactive ? 6 : -6,
                child: IgnorePointer(
                  child: ScaleTransition(
                    scale: _scale,
                    // Pops the number in whenever it changes.
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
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
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.5),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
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
/// icon on the current screen. The icon bounces and the badge counts up the
/// moment it lands.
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
  target._startFlight();

  late final OverlayEntry entry;
  var landed = false;
  entry = OverlayEntry(
    builder: (_) => _FlyingThumbnail(
      image: image,
      from: from,
      to: to,
      onLanded: () {
        landed = true;
        target._land();
      },
      onDone: () {
        if (!landed) target._land();
        entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

/// Timeline of one flight, as fractions of [_FlyingThumbnailState._total].
class _Timeline {
  static const liftEnd = 0.17; // pops off the product
  static const landAt = 0.80; // reaches the cart icon
  static const rippleStart = 0.76; // impact ripple overlaps the landing
}

class _FlyingThumbnail extends StatefulWidget {
  final String image;
  final Rect from;
  final Rect to;
  final VoidCallback onLanded;
  final VoidCallback onDone;

  const _FlyingThumbnail({
    required this.image,
    required this.from,
    required this.to,
    required this.onLanded,
    required this.onDone,
  });

  @override
  State<_FlyingThumbnail> createState() => _FlyingThumbnailState();
}

class _FlyingThumbnailState extends State<_FlyingThumbnail>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 1150);

  /// Thumbnail diameter at full size. It is drawn once at this size and only
  /// scaled after that, which keeps every frame cheap.
  late final double _diameter = widget.from.shortestSide.clamp(56.0, 110.0);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  );

  bool _landed = false;

  late final Offset _start = widget.from.center;
  late final Offset _end = widget.to.center;

  // Cubic path: thrown up and toward the cart, then dropping in from above.
  late final double _rise = ((_end - _start).distance * 0.28).clamp(
    70.0,
    170.0,
  );
  late final Offset _c1 = Offset(
    _start.dx + (_end.dx - _start.dx) * 0.15,
    _start.dy - _rise,
  );
  late final Offset _c2 = Offset(_end.dx, _end.dy - 90);

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_checkLanding)
      ..forward().whenComplete(widget.onDone);
  }

  void _checkLanding() {
    if (!_landed && _controller.value >= _Timeline.landAt) {
      _landed = true;
      widget.onLanded();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _bezier(double t) {
    final u = 1 - t;
    return _start * (u * u * u) +
        _c1 * (3 * u * u * t) +
        _c2 * (3 * u * t * t) +
        _end * (t * t * t);
  }

  Offset _velocity(double t) {
    final u = 1 - t;
    return (_c1 - _start) * (3 * u * u) +
        (_c2 - _c1) * (6 * u * t) +
        (_end - _c2) * (3 * t * t);
  }

  /// Progress along the path: starts with some speed from the throw,
  /// then accelerates like it is falling into the cart.
  static const _flightCurve = Cubic(0.33, 0.1, 0.72, 0.6);

  /// Where the thumbnail is and how big, at [v] (0..1 of the whole timeline).
  ({Offset center, double scale, double angle, double opacity}) _frame(
    double v,
  ) {
    if (v <= _Timeline.liftEnd) {
      // Lift: springs up off the product and rises a little.
      final t = v / _Timeline.liftEnd;
      final pop = Curves.easeOutBack.transform(t);
      return (
        center: _start - Offset(0, 14 * Curves.easeOut.transform(t)),
        scale: 0.55 + 0.55 * pop, // 0.55 -> ~1.1
        angle: 0,
        opacity: Curves.easeOut.transform(t.clamp(0, 1)),
      );
    }
    final t = ((v - _Timeline.liftEnd) / (_Timeline.landAt - _Timeline.liftEnd))
        .clamp(0.0, 1.0);
    final p = _flightCurve.transform(t);
    final lifted = Offset(0, -14 * (1 - p));
    // Stays big early, shrinks fast near the cart.
    final shrink = Curves.easeInCubic.transform(t);
    final endScale = 20 / _diameter;
    final scale = 1.1 + (endScale - 1.1) * shrink;
    // Tilt with the direction of travel, straightening as it lands.
    final vel = _velocity(p);
    final angle = (vel.dx / (vel.distance + 1)) * 0.35 * (1 - t);
    return (
      center: _bezier(p) + lifted,
      scale: scale,
      angle: angle,
      opacity: t < 0.88 ? 1.0 : 1 - (t - 0.88) / 0.12,
    );
  }

  Widget _place(
    Widget child,
    Offset center,
    double scale,
    double angle,
    double opacity,
  ) {
    return Positioned(
      left: center.dx - _diameter / 2,
      top: center.dy - _diameter / 2,
      width: _diameter,
      height: _diameter,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: angle,
          child: Transform.scale(scale: scale, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Built once; every frame only moves, scales and fades it.
    final thumbnail = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            widget.image,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.primary,
              child: Icon(Icons.shopping_bag_outlined, color: Colors.white),
            ),
          ),
        ),
      ),
    );
    final ghost = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.5),
      ),
    );

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final v = _controller.value;
          final children = <Widget>[];

          // Soft trail behind it while it is moving fast.
          if (v > _Timeline.liftEnd + 0.04 && v < _Timeline.landAt) {
            for (var i = 3; i >= 1; i--) {
              final back = math.max(_Timeline.liftEnd, v - i * 0.022);
              final f = _frame(back);
              children.add(
                _place(
                  ghost,
                  f.center,
                  f.scale * 0.9,
                  0,
                  (0.22 / i) * f.opacity,
                ),
              );
            }
          }

          // The thumbnail itself.
          if (v < _Timeline.landAt) {
            final f = _frame(v);
            children.add(
              _place(thumbnail, f.center, f.scale, f.angle, f.opacity),
            );
          }

          // Impact ripple spreading out from the cart icon.
          if (v >= _Timeline.rippleStart) {
            final r = Curves.easeOut.transform(
              (v - _Timeline.rippleStart) / (1 - _Timeline.rippleStart),
            );
            const size = 44.0;
            children.add(
              Positioned(
                left: _end.dx - size / 2,
                top: _end.dy - size / 2,
                width: size,
                height: size,
                child: Transform.scale(
                  scale: 0.5 + 1.3 * r,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 1 - r),
                        width: 3 * (1 - r) + 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return Stack(children: children);
        },
      ),
    );
  }
}
