import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/favorites_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/widgets/fly_to_cart.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const watch = Product(
  id: 2,
  title: 'Smart Watch',
  price: 199.99,
  image: 'assets/images/products/product_2.png',
);

final flyingThumbnail = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_FlyingThumbnail',
);

Finder badge(String count) => find.descendant(
  of: find.byType(CartIconButton),
  matching: find.text(count),
);

Future<void> frames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('Home: product flies to the cart and the badge updates', (
    tester,
  ) async {
    final cart = CartBloc();
    await pumpApp(tester, cart: cart);
    expect(badge('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded).first);
    await frames(tester, 3);

    expect(flyingThumbnail, findsOneWidget, reason: 'mid-flight');
    expect(badge('1'), findsNothing, reason: 'counts up only on landing');
    expect(cart.state.totalItems, 1, reason: 'cart itself updates at once');

    await frames(tester, 10);
    expect(flyingThumbnail, findsNothing, reason: 'removed after landing');
    expect(cart.state.totalItems, 1);
    await settleTimers(tester);
  });

  testWidgets('Details: has a cart icon and Add to Cart flies to it', (
    tester,
  ) async {
    await pumpApp(tester, page: const ProductDetailsPage(product: watch));
    expect(find.byType(CartIconButton), findsOneWidget);

    await tester.tap(find.text('Add to Cart'));
    await frames(tester, 3);
    expect(flyingThumbnail, findsOneWidget);

    await frames(tester, 10);
    expect(flyingThumbnail, findsNothing);
    expect(badge('1'), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('Favorites: has a cart icon that opens the cart', (tester) async {
    final favorites = FavoritesBloc()..add(ToggleFavorite(watch));
    await pumpApp(tester, page: const FavoritesPage(), favorites: favorites);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded));
    await frames(tester, 3);
    expect(flyingThumbnail, findsOneWidget);
    await frames(tester, 10);

    await tester.tap(find.byTooltip('Cart'));
    await frames(tester, 10);
    expect(find.byType(CartPage), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('no flight when the phone has animations turned off', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final cart = CartBloc();
    await pumpApp(tester, cart: cart);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded).first);
    await frames(tester, 3);

    expect(flyingThumbnail, findsNothing);
    expect(cart.state.totalItems, 1);
    await settleTimers(tester);
  });
}
