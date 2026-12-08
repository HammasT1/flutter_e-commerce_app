import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/usecases/get_recommendations.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/widgets/product_shelf.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

Product product(int id, {String category = 'Other', double price = 10}) =>
    Product(
      id: id,
      title: 'P$id',
      price: price,
      category: category,
      image: 'assets/images/products/product_1.jpg',
    );

Future<RecentlyViewedCubit> recentCubit([
  Map<String, Object> saved = const {},
]) async {
  SharedPreferences.setMockInitialValues(saved);
  return RecentlyViewedCubit(await SharedPreferences.getInstance());
}

Future<List<Product>> catalog() async =>
    (await ShopRepositoryImpl().getProducts()).fold((_) => [], (p) => p);

Future<void> pumpFor(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Titles shown in the shelf called [title].
List<String> shelfTitles(WidgetTester tester, String title) {
  final shelf = find.ancestor(
    of: find.text(title),
    matching: find.byType(ProductShelf),
  );
  return tester
      .widget<ProductShelf>(shelf)
      .products
      .map((p) => p.title)
      .toList();
}

void main() {
  group('RecentlyViewedCubit', () {
    test('puts the newest first without duplicates', () async {
      final cubit = await recentCubit();
      cubit
        ..add(product(1))
        ..add(product(2))
        ..add(product(1));
      expect(cubit.state, [1, 2]);
    });

    test('keeps at most 10', () async {
      final cubit = await recentCubit();
      for (var i = 1; i <= 12; i++) {
        cubit.add(product(i));
      }
      expect(cubit.state, hasLength(RecentlyViewedCubit.maxItems));
      expect(cubit.state.first, 12);
      expect(cubit.state, isNot(contains(1)));
    });

    test('is remembered between launches, and clear forgets it', () async {
      final cubit = await recentCubit();
      cubit
        ..add(product(3))
        ..add(product(5));

      final prefs = await SharedPreferences.getInstance();
      expect(RecentlyViewedCubit(prefs).state, [5, 3]);

      cubit.clear();
      expect(cubit.state, isEmpty);
      expect(RecentlyViewedCubit(prefs).state, isEmpty);
    });

    test('resolve skips products no longer in the catalog', () {
      final ids = [4, 99, 1];
      expect(
        RecentlyViewedCubit.resolve(ids, [
          product(1),
          product(4),
        ]).map((p) => p.id),
        [4, 1],
      );
    });
  });

  group('getRecommendations', () {
    test('same category first, then closest price; never itself', () async {
      final all = await catalog();
      final stand = all.firstWhere((p) => p.title == 'Laptop Stand');

      final picks = getRecommendations(stand, all).map((p) => p.title);
      expect(picks, [
        // Accessories, closest price first.
        'Phone Case',
        'USB-C Cable',
        // Other categories, closest price first.
        'Portable Charger',
        'Wireless Headphones',
        'Smart Watch',
      ]);
    });

    test('respects the limit', () {
      final items = [for (var i = 1; i <= 10; i++) product(i)];
      expect(getRecommendations(items.first, items, limit: 3), hasLength(3));
    });
  });

  group('screens', () {
    setUpAll(loadRealFonts);

    testWidgets('Home shows no strip until a product is opened', (
      tester,
    ) async {
      await pumpApp(tester, recent: await tester.runAsync(recentCubit));
      expect(find.text('Recently viewed'), findsNothing);
      await settleTimers(tester);
    });

    testWidgets('opening a product adds it to the Home strip', (tester) async {
      final recent = (await tester.runAsync(recentCubit))!;
      await pumpApp(tester, recent: recent);

      await tester.tap(find.text('Laptop Stand'));
      await pumpFor(tester);
      expect(recent.state, [3]);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await pumpFor(tester);

      expect(find.text('Recently viewed'), findsOneWidget);
      expect(shelfTitles(tester, 'Recently viewed'), ['Laptop Stand']);
      await settleTimers(tester);
    });

    testWidgets('the strip opens details, and Clear hides it', (tester) async {
      final recent = (await tester.runAsync(
        () => recentCubit({
          RecentlyViewedCubit.storageKey: ['2', '6'],
        }),
      ))!;
      await pumpApp(tester, recent: recent);
      expect(shelfTitles(tester, 'Recently viewed'), [
        'Smart Watch',
        'Portable Charger',
      ]);

      final strip = find.ancestor(
        of: find.text('Recently viewed'),
        matching: find.byType(ProductShelf),
      );
      await tester.tap(
        find.descendant(of: strip, matching: find.text('Portable Charger')),
      );
      await pumpFor(tester);
      final details = tester.widget<ProductDetailsPage>(
        find.byType(ProductDetailsPage),
      );
      expect(details.product.title, 'Portable Charger');
      expect(details.heroTag, 'recent-product-6');

      await tester.tap(find.byIcon(Icons.arrow_back));
      await pumpFor(tester);
      // Moved to the front after being viewed.
      expect(recent.state, [6, 2]);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('Recently viewed'), findsNothing);
      expect(recent.state, isEmpty);
      await settleTimers(tester);
    });

    testWidgets('the strip hides while searching', (tester) async {
      final recent = (await tester.runAsync(
        () => recentCubit({
          RecentlyViewedCubit.storageKey: ['2'],
        }),
      ))!;
      await pumpApp(tester, recent: recent);
      expect(find.text('Recently viewed'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'watch');
      await tester.pump();
      expect(find.text('Recently viewed'), findsNothing);
      await settleTimers(tester);
    });

    testWidgets('details shows "You may also like", which opens a product', (
      tester,
    ) async {
      final all = (await tester.runAsync(catalog))!;
      final stand = all.firstWhere((p) => p.title == 'Laptop Stand');
      await pumpApp(tester, page: ProductDetailsPage(product: stand));

      expect(find.text('You may also like'), findsOneWidget);
      expect(shelfTitles(tester, 'You may also like').first, 'Phone Case');

      final shelf = find.ancestor(
        of: find.text('You may also like'),
        matching: find.byType(ProductShelf),
      );
      final card = find.descendant(
        of: shelf,
        matching: find.text('Phone Case'),
      );
      await tester.ensureVisible(card);
      await tester.pump();
      await tester.tap(card);
      await pumpFor(tester);

      final top = tester
          .widgetList<ProductDetailsPage>(find.byType(ProductDetailsPage))
          .last;
      expect(top.product.title, 'Phone Case');
      expect(top.heroTag, 'similar-product-5');
      await settleTimers(tester);
    });
  });
}
