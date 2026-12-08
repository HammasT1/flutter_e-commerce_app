import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/core/widgets/app_animation.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/favorites_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/order_success_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

Finder animation(AppAnimation a) =>
    find.byWidgetPredicate((w) => w is AppAnimationView && w.animation == a);

Future<OrderBloc> blocWithOneOrder() async {
  final orders = OrderBloc()
    ..add(
      PlaceOrder(
        items: const [
          OrderItem(
            product: Product(
              id: 1,
              title: 'Wireless Headphones',
              price: 79.99,
              image: 'assets/images/products/product_1.jpg',
            ),
            quantity: 1,
          ),
        ],
        total: 79.99,
        customerName: 'Test Customer',
        address: '1 Test Street',
        phone: '0000000',
      ),
    );
  await orders.stream.first;
  return orders;
}

void main() {
  setUpAll(loadRealFonts);

  group('animation files', () {
    for (final a in AppAnimation.values) {
      test('${a.file} is a valid Lottie file', () async {
        final composition = await LottieComposition.fromBytes(
          await File(a.asset).readAsBytes(),
        );
        expect(composition.bounds.width, 200);
        expect(composition.bounds.height, 200);
        expect(composition.duration, greaterThan(Duration.zero));
      });
    }
  });

  testWidgets('empty cart shows the cart animation', (tester) async {
    await pumpApp(tester, page: const CartPage());
    expect(animation(AppAnimation.emptyCart), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('empty favorites shows the heart animation', (tester) async {
    await pumpApp(tester, page: const FavoritesPage());
    expect(animation(AppAnimation.emptyFavorites), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('search with no results shows the search animation', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(const Duration(milliseconds: 300));
    expect(animation(AppAnimation.noResults), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('order success plays the success animation once', (tester) async {
    final orders = await tester.runAsync(blocWithOneOrder);
    await pumpApp(tester, page: const OrderSuccessPage(), orders: orders);

    expect(animation(AppAnimation.orderSuccess), findsOneWidget);
    expect(AppAnimation.orderSuccess.loop, isFalse);
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('with animations turned off, shows the finished still frame', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final orders = await tester.runAsync(blocWithOneOrder);
    await pumpApp(tester, page: const OrderSuccessPage(), orders: orders);

    final lottie = tester.widget<LottieBuilder>(find.byType(LottieBuilder));
    expect(lottie.controller, isA<AlwaysStoppedAnimation<double>>());
    expect(lottie.controller!.value, 1.0);
    await settleTimers(tester);
  });
}
