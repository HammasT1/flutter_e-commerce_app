import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/favorites_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const watch = Product(
  id: 2,
  title: 'Smart Watch',
  price: 199.99,
  image: 'assets/images/products/product_2.jpg',
  description: 'Track your heart rate, sleep, steps and workouts.',
);

/// Waits for the page transition and Hero flight to finish.
Future<void> finishTransition(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ProductDetailsPage? openDetailsPage(WidgetTester tester) {
  final found = find.byType(ProductDetailsPage);
  return found.evaluate().isEmpty
      ? null
      : tester.widget<ProductDetailsPage>(found);
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('tapping a Home card opens its details', (tester) async {
    await pumpApp(tester);

    // Sorted by name, so Laptop Stand is the first card.
    await tester.tap(find.text('Laptop Stand'));
    await finishTransition(tester);

    expect(openDetailsPage(tester)?.product.title, 'Laptop Stand');
    expect(openDetailsPage(tester)?.heroTag, 'home-product-3');
    await settleTimers(tester);
  });

  testWidgets('favorite button on a card does not open details', (
    tester,
  ) async {
    final favorites = FavoritesBloc();
    await pumpApp(tester, favorites: favorites);

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await finishTransition(tester);

    expect(openDetailsPage(tester), isNull);
    expect(favorites.state.favorites, hasLength(1));
    await settleTimers(tester);
  });

  testWidgets('tapping a Cart item opens its details', (tester) async {
    final cart = CartBloc()..add(AddToCart(watch));
    await pumpApp(tester, page: const CartPage(), cart: cart);

    await tester.tap(find.text('Smart Watch'));
    await finishTransition(tester);

    expect(openDetailsPage(tester)?.product.id, 2);
    expect(openDetailsPage(tester)?.heroTag, 'cart-product-2');
    await settleTimers(tester);
  });

  testWidgets('tapping a Favorites card opens its details', (tester) async {
    final favorites = FavoritesBloc()..add(ToggleFavorite(watch));
    await pumpApp(tester, page: const FavoritesPage(), favorites: favorites);

    await tester.tap(find.text('Smart Watch'));
    await finishTransition(tester);

    expect(openDetailsPage(tester)?.product.id, 2);
    expect(openDetailsPage(tester)?.heroTag, 'favorites-product-2');
    await settleTimers(tester);
  });
}
