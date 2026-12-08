import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_palette.dart';
import '../bloc/favorites_bloc.dart';
import '../widgets/fly_to_cart.dart';
import 'cart_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'search_page.dart';

enum ShellTab { home, search, cart, favorites, profile }

/// The app's main screen: five tabs with a floating bottom navigation bar.
///
/// Tabs stay alive while hidden, so the search text, scroll positions and
/// so on are kept when switching back.
class MainShell extends StatefulWidget {
  final ShellTab initialTab;

  const MainShell({super.key, this.initialTab = ShellTab.home});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  /// The shell on screen, if any. Lets screens opened on top of it (such as
  /// product details) switch tabs.
  static MainShellState? current;

  late ShellTab _tab = widget.initialTab;

  ShellTab get tab => _tab;

  void goTo(ShellTab tab) {
    if (tab != _tab) setState(() => _tab = tab);
  }

  @override
  void initState() {
    super.initState();
    current = this;
  }

  @override
  void dispose() {
    if (current == this) current = null;
    super.dispose();
  }

  Widget _page(ShellTab tab) {
    switch (tab) {
      case ShellTab.home:
        return const HomePage();
      case ShellTab.search:
        return const SearchPage();
      case ShellTab.cart:
        return const CartPage();
      case ShellTab.favorites:
        return const FavoritesPage();
      case ShellTab.profile:
        return const ProfilePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Android back on another tab goes to Home first, then leaves the app.
    return PopScope(
      canPop: _tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goTo(ShellTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            for (final tab in ShellTab.values)
              _TabFadeIn(active: tab == _tab, child: _page(tab)),
          ],
        ),
        bottomNavigationBar: _NavBar(current: _tab, onSelect: goTo),
      ),
    );
  }
}

/// Switches to the Home tab, closing any screens opened on top of the shell.
/// Outside the shell (e.g. in tests), just goes back.
void showHomeTab(BuildContext context) {
  final shell = MainShellState.current;
  if (shell == null) {
    Navigator.of(context).maybePop();
    return;
  }
  Navigator.of(context).popUntil((route) => route.isFirst);
  shell.goTo(ShellTab.home);
}

/// Shows the cart: the Cart tab when the shell is on screen, otherwise a
/// cart page on top.
void openCart(BuildContext context) {
  final shell = MainShellState.current;
  if (shell == null) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CartPage()));
    return;
  }
  Navigator.of(context).popUntil((route) => route.isFirst);
  shell.goTo(ShellTab.cart);
}

/// Fades and slightly zooms a tab in when it becomes the selected one.
class _TabFadeIn extends StatefulWidget {
  final bool active;
  final Widget child;

  const _TabFadeIn({required this.active, required this.child});

  @override
  State<_TabFadeIn> createState() => _TabFadeInState();
}

class _TabFadeInState extends State<_TabFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scale = Tween(
    begin: 0.97,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void didUpdateWidget(_TabFadeIn old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      _controller.forward(from: still ? 1 : 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

class _NavBar extends StatelessWidget {
  final ShellTab current;
  final ValueChanged<ShellTab> onSelect;

  const _NavBar({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            _NavItem(
              label: 'Home',
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              selected: current == ShellTab.home,
              onTap: () => onSelect(ShellTab.home),
            ),
            _NavItem(
              label: 'Search',
              icon: Icons.search_rounded,
              selectedIcon: Icons.manage_search_rounded,
              selected: current == ShellTab.search,
              onTap: () => onSelect(ShellTab.search),
            ),
            _NavItem(
              label: 'Cart',
              selected: current == ShellTab.cart,
              onTap: () => onSelect(ShellTab.cart),
              // The fly-to-cart animation lands here.
              iconBuilder: (color) =>
                  CartIconButton(iconColor: color, interactive: false),
            ),
            _NavItem(
              label: 'Favorites',
              icon: Icons.favorite_border_rounded,
              selectedIcon: Icons.favorite_rounded,
              selected: current == ShellTab.favorites,
              onTap: () => onSelect(ShellTab.favorites),
              badge: BlocBuilder<FavoritesBloc, FavoritesState>(
                buildWhen: (a, b) => a.totalFavorites != b.totalFavorites,
                builder: (context, state) =>
                    _CountBadge(count: state.totalFavorites),
              ),
            ),
            _NavItem(
              label: 'Profile',
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              selected: current == ShellTab.profile,
              onTap: () => onSelect(ShellTab.profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? selectedIcon;
  final Widget Function(Color color)? iconBuilder;
  final Widget? badge;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon,
    this.iconBuilder,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final iconColor = selected ? Colors.white : palette.iconMuted;
    const duration = Duration(milliseconds: 320);

    final Widget iconWidget =
        iconBuilder?.call(iconColor) ??
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            selected ? selectedIcon : icon,
            key: ValueKey(selected),
            color: iconColor,
            size: 24,
          ),
        );

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Tooltip(
          message: label,
          child: InkResponse(
            onTap: onTap,
            radius: 32,
            highlightShape: BoxShape.circle,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gradient pill behind the selected icon; pops in.
                AnimatedScale(
                  scale: selected ? 1.0 : 0.92,
                  duration: duration,
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    width: selected ? 54 : 40,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.brandGradient : null,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.45,
                                ),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : const [],
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        iconWidget,
                        if (badge != null)
                          Positioned(right: 2, top: -4, child: badge!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  // Based on the theme's label style so it uses the app font.
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.primary : palette.textSubtle,
                  ),
                  child: Text(label, maxLines: 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
        child: child,
      ),
      child: count == 0
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(count),
              padding: const EdgeInsets.all(3),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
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
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
            ),
    );
  }
}
