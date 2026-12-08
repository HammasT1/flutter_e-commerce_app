import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/main_shell.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/widgets/fly_to_cart.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const watch = Product(
  id: 2,
  title: 'Smart Watch',
  price: 199.99,
  image: 'assets/images/products/product_2.jpg',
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

  testWidgets('Home: product flies to the Cart tab and the badge updates', (
    tester,
  ) async {
    final cart = CartBloc();
    await pumpApp(tester, page: const MainShell(), cart: cart);
    expect(badge('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded).first);
    await frames(tester, 3);

    expect(flyingThumbnail, findsOneWidget, reason: 'mid-flight');
    expect(badge('1'), findsNothing, reason: 'counts up only on landing');
    expect(cart.state.totalItems, 1, reason: 'cart itself updates at once');

    await frames(tester, 10);
    expect(flyingThumbnail, findsNothing, reason: 'removed after landing');
    expect(badge('1'), findsOneWidget, reason: 'nav bar badge after landing');
    expect(cart.state.totalItems, 1);
    await settleTimers(tester);
  });

  testWidgets('Home: the "added to cart" snackbar hides by itself', (
    tester,
  ) async {
    await pumpApp(tester, page: const MainShell());
    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded).first);
    await tester.pump();
    expect(find.textContaining('added to cart'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);

    // 2 s on screen plus the slide-out.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('added to cart'), findsNothing);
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

  testWidgets('Favorites tab: flies to the Cart tab, which opens the cart', (
    tester,
  ) async {
    final favorites = FavoritesBloc()..add(ToggleFavorite(watch));
    await pumpApp(tester, page: const MainShell(), favorites: favorites);
    await tester.tap(find.byTooltip('Favorites'));
    await frames(tester, 4);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded));
    await frames(tester, 3);
    expect(flyingThumbnail, findsOneWidget);
    await frames(tester, 10);

    await tester.tap(find.byTooltip('Cart'));
    await frames(tester, 10);
    expect(find.byType(CartPage), findsOneWidget);
    expect(find.text('Smart Watch'), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('no flight when the phone has animations turned off', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final cart = CartBloc();
    await pumpApp(tester, page: const MainShell(), cart: cart);

    await tester.tap(find.byIcon(Icons.add_shopping_cart_rounded).first);
    await frames(tester, 3);

    expect(flyingThumbnail, findsNothing);
    expect(cart.state.totalItems, 1);
    await settleTimers(tester);
  });
}
