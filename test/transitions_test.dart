import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/core/theme/app_palette.dart';
import 'package:flutter_ecommerce_app/core/theme/app_theme.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const watch = Product(
  id: 2,
  title: 'Smart Watch',
  price: 199.99,
  image: 'assets/images/products/product_2.png',
);

void main() {
  setUpAll(loadRealFonts);

  group('theme', () {
    for (final (name, theme, palette) in [
      ('light', AppTheme.light, AppPalette.light),
      ('dark', AppTheme.dark, AppPalette.dark),
    ]) {
      test('$name: Android uses zoom-through over the aurora backdrop', () {
        final builder =
            theme.pageTransitionsTheme.builders[TargetPlatform.android];
        expect(builder, isA<SharedAxisPageTransitionsBuilder>());
        builder as SharedAxisPageTransitionsBuilder;
        expect(builder.transitionType, SharedAxisTransitionType.scaled);
        // Transparent, so the aurora backdrop shows during transitions.
        expect(builder.fillColor, Colors.transparent);
        expect(theme.scaffoldBackgroundColor, Colors.transparent);
        expect(palette.background, isNot(Colors.transparent));
      });
    }

    test('iPhone keeps the native swipe-back transition', () {
      expect(
        AppTheme.light.pageTransitionsTheme.builders[TargetPlatform.iOS],
        isA<CupertinoPageTransitionsBuilder>(),
      );
    });
  });

  testWidgets('opening the cart zooms through', (tester) async {
    // A product page opened on its own (outside the tab shell) opens the
    // cart as a new screen.
    await pumpApp(tester, page: const ProductDetailsPage(product: watch));

    await tester.tap(find.byTooltip('Cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Mid-transition: both screens are wrapped in the shared-axis animation.
    expect(find.byType(SharedAxisTransition), findsWidgets);

    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(CartPage), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('Clear Cart dialog fades and scales in', (tester) async {
    final cart = CartBloc()..add(AddToCart(watch));
    await pumpApp(tester, page: const CartPage(), cart: cart);

    await tester.tap(find.byTooltip('Clear Cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(FadeScaleTransition), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Clear Cart?'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(cart.state.items, isEmpty);
    await settleTimers(tester);
  });
}
