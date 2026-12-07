import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_fonts.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/usecases/get_products.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';

Future<void> pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ShopBloc(GetProducts(ShopRepositoryImpl()))..add(LoadProducts()),
        ),
        BlocProvider(create: (_) => CartBloc()),
        BlocProvider(create: (_) => FavoritesBloc()),
        BlocProvider(create: (_) => OrderBloc()),
      ],
      child: const MaterialApp(home: HomePage()),
    ),
  );
  // Fake network delay (1 s) plus card entrance animations.
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls the category row until [label]'s chip is built, then returns it.
Future<Finder> showChip(WidgetTester tester, String label) async {
  final finder = chip(label);
  if (finder.evaluate().isNotEmpty) return finder;
  await tester.dragUntilVisible(
    finder,
    find.byType(ListView).first,
    const Offset(-150, 0),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return finder;
}

/// Let staggered card entrance timers finish before the test ends.
Future<void> settleTimers(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 2));

Finder chip(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_CategoryChip',
  ),
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('shows a chip for each product category', (tester) async {
    await pumpHome(tester);
    expect(find.text('6 items available'), findsOneWidget);
    for (final label in ['Accessories', 'Audio', 'Power', 'Wearables']) {
      expect(await showChip(tester, label), findsOneWidget, reason: label);
    }
    await settleTimers(tester);
  });

  testWidgets('tapping a category shows only its products', (tester) async {
    await pumpHome(tester);

    await tester.tap(await showChip(tester, 'Accessories'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('3 items available'), findsOneWidget);
    expect(find.text('Laptop Stand'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsNothing);

    await tester.tap(await showChip(tester, 'All'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('6 items available'), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('search matches brand names', (tester) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), 'voltix');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('2 items available'), findsOneWidget);
    await settleTimers(tester);
  });
}
