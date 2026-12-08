import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const stand = Product(
  id: 3,
  title: 'Laptop Stand',
  price: 49.99,
  image: 'assets/images/products/product_3.jpg',
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('cart summary has no empty space above the totals', (
    tester,
  ) async {
    final cart = CartBloc()..add(AddToCart(stand));
    await pumpApp(tester, page: const CartPage(), cart: cart);

    // The summary panel is the rounded box holding "Subtotal".
    final panel = find.ancestor(
      of: find.text('Subtotal'),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).borderRadius ==
                const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
      ),
    );
    final gap =
        tester.getTopLeft(find.text('Subtotal')).dy -
        tester.getTopLeft(panel).dy;
    expect(gap, lessThan(40), reason: '24 px padding, no app bar inset');
    await settleTimers(tester);
  });
}
