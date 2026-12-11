import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/order_details_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/orders_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/profile_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

const headphones = Product(
  id: 1,
  title: 'Wireless Headphones',
  price: 80,
  oldPrice: 100,
  image: 'assets/images/products/product_1.jpg',
  brand: 'Sonic',
  stock: 12,
);

const watch = Product(
  id: 2,
  title: 'Smart Watch',
  price: 50,
  image: 'assets/images/products/product_2.jpg',
);

PlaceOrder placeOrder() => PlaceOrder(
  items: const [
    OrderItem(product: headphones, quantity: 2),
    OrderItem(product: watch, quantity: 1),
  ],
  total: 210,
  customerName: 'Test Customer',
  address: '1 Test Street, Lahore, 54000',
  phone: '0300 0000000',
);

Order orderPlacedAt(DateTime date) => Order(
  id: 'ORD1',
  items: const [OrderItem(product: headphones, quantity: 1)],
  total: 90,
  date: date,
  customerName: 'A',
  address: 'B',
  phone: 'C',
);

Future<SharedPreferences> prefs([Map<String, Object> saved = const {}]) {
  SharedPreferences.setMockInitialValues(saved);
  return SharedPreferences.getInstance();
}

Future<void> pumpFor(WidgetTester tester, [int frames = 15]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadRealFonts);

  group('Order', () {
    test('status moves forward with time', () {
      final placed = DateTime(2026, 1, 1, 12);
      final order = orderPlacedAt(placed);
      expect(order.statusAt(placed), OrderStatus.placed);
      expect(
        order.statusAt(placed.add(const Duration(minutes: 2))),
        OrderStatus.packed,
      );
      expect(
        order.statusAt(placed.add(const Duration(minutes: 10))),
        OrderStatus.shipped,
      );
      expect(
        order.statusAt(placed.add(const Duration(days: 3))),
        OrderStatus.delivered,
      );
    });

    test('splits the total into subtotal and shipping', () {
      final order = orderPlacedAt(DateTime(2026));
      expect(order.subtotal, 80);
      expect(order.shipping, 10);
    });
  });

  group('OrderBloc', () {
    test('saves orders and reads them back on the next launch', () async {
      final storage = await prefs();
      final bloc = OrderBloc(storage)..add(placeOrder());
      await bloc.stream.first;

      final reopened = OrderBloc(storage);
      final order = reopened.state.orders.single;
      expect(order.toJson(), bloc.state.orders.single.toJson());
      expect(order.itemCount, 3);
      expect(order.items.first.product.oldPrice, 100);
      expect(order.items.first.product.brand, 'Sonic');
    });

    test('keeps the newest order first', () async {
      final bloc = OrderBloc(await prefs())..add(placeOrder());
      await bloc.stream.first;
      await Future<void>.delayed(const Duration(milliseconds: 2));
      bloc.add(
        PlaceOrder(
          items: const [OrderItem(product: watch, quantity: 1)],
          total: 60,
          customerName: 'X',
          address: 'Y',
          phone: 'Z',
        ),
      );
      await bloc.stream.first;
      expect(bloc.state.orders.map((o) => o.total), [60, 210]);
    });

    test('starts empty when the saved data is damaged', () async {
      final bloc = OrderBloc(await prefs({OrderBloc.storageKey: '{oops'}));
      expect(bloc.state.orders, isEmpty);
    });
  });

  group('CartBloc', () {
    test('saves the cart and reads it back on the next launch', () async {
      final storage = await prefs();
      final cart = CartBloc(storage)
        ..add(AddToCart(headphones))
        ..add(AddToCart(headphones))
        ..add(AddToCart(watch));
      await cart.stream.take(3).last;

      final reopened = CartBloc(storage);
      expect(
        reopened.state.items.map((i) => i.toJson()),
        cart.state.items.map((i) => i.toJson()),
      );
      expect(reopened.state.totalItems, 3);
    });

    test('forgets the saved cart once it is cleared', () async {
      final storage = await prefs();
      final cart = CartBloc(storage)..add(AddToCart(watch));
      await cart.stream.first;
      cart.add(ClearCart());
      await cart.stream.first;
      expect(storage.getString(CartBloc.storageKey), isNull);
      expect(CartBloc(storage).state.items, isEmpty);
    });

    test('adding several items merges quantities', () async {
      final cart = CartBloc()..add(AddToCart(headphones));
      await cart.stream.first;
      cart.add(
        AddItemsToCart(const [
          CartItem(product: headphones, quantity: 2),
          CartItem(product: watch, quantity: 1),
        ]),
      );
      await cart.stream.first;
      expect(cart.state.items.map((i) => (i.product.id, i.quantity)), [
        (1, 3),
        (2, 1),
      ]);
    });
  });

  group('Orders page', () {
    testWidgets('shows an empty state with no orders', (tester) async {
      await pumpApp(tester, page: const OrdersPage());
      expect(find.text('No Orders Yet'), findsOneWidget);
      expect(find.text('Start Shopping'), findsOneWidget);
    });

    testWidgets('lists orders and opens one with its timeline', (tester) async {
      final orders = OrderBloc()..add(placeOrder());
      await tester.runAsync(() => orders.stream.first);
      await pumpApp(tester, page: const OrdersPage(), orders: orders);

      expect(find.text('\$210.00'), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);

      await tester.tap(find.text('\$210.00'));
      await pumpFor(tester);

      expect(find.byType(OrderDetailsPage), findsOneWidget);
      for (final s in OrderStatus.values) {
        expect(find.text(s.label), findsWidgets);
      }
      await tester.scrollUntilVisible(find.text('Payment'), 200);
      expect(find.text('Wireless Headphones'), findsOneWidget);
      expect(find.text('2 × \$80.00'), findsOneWidget);
      expect(find.text('\$160.00'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Buy Again puts the whole order in the cart', (tester) async {
      final cart = CartBloc();
      final order = orderPlacedAt(DateTime.now());
      await pumpApp(
        tester,
        page: OrderDetailsPage(order: order),
        cart: cart,
      );

      await tester.tap(find.text('Buy Again'));
      await pumpFor(tester);

      expect(cart.state.totalItems, 1);
      expect(find.text('Added 1 item to cart'), findsOneWidget);
    });

    testWidgets('fits a small phone in dark mode', (tester) async {
      final orders = OrderBloc()..add(placeOrder());
      await tester.runAsync(() => orders.stream.first);
      await pumpApp(
        tester,
        page: OrderDetailsPage(order: orders.state.orders.first),
        theme: await tester.runAsync(
          () => createThemeCubit({'theme_mode': 'dark'}),
        ),
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens from the Orders card on Profile', (tester) async {
      await pumpApp(tester, page: const ProfilePage());
      await tester.tap(find.text('Orders'));
      await pumpFor(tester);
      expect(find.byType(OrdersPage), findsOneWidget);
    });
  });

  test('saved orders are plain JSON', () async {
    final storage = await prefs();
    final bloc = OrderBloc(storage)..add(placeOrder());
    await bloc.stream.first;
    final saved = jsonDecode(storage.getString(OrderBloc.storageKey)!);
    expect(saved, isA<List<dynamic>>());
    expect((saved as List).single['items'], hasLength(2));
  });
}
