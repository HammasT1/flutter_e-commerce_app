import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/core/theme/theme_cubit.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/favorites_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/main_shell.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/profile_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/search_page.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

Future<void> frames(WidgetTester tester, [int count = 6]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip(label));
  await frames(tester);
}

ShellTab currentTab(WidgetTester tester) =>
    tester.state<MainShellState>(find.byType(MainShell)).tab;

void main() {
  setUpAll(loadRealFonts);

  testWidgets('has five tabs and starts on Home', (tester) async {
    await pumpApp(tester, page: const MainShell());
    for (final label in ['Home', 'Search', 'Cart', 'Favorites', 'Profile']) {
      expect(find.byTooltip(label), findsOneWidget, reason: label);
    }
    expect(find.byType(HomePage), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('tapping a tab shows its screen', (tester) async {
    await pumpApp(tester, page: const MainShell());
    for (final (label, page) in [
      ('Search', SearchPage),
      ('Cart', CartPage),
      ('Favorites', FavoritesPage),
      ('Profile', ProfilePage),
      ('Home', HomePage),
    ]) {
      await openTab(tester, label);
      expect(find.byType(page), findsOneWidget, reason: label);
    }
    await settleTimers(tester);
  });

  testWidgets('Android back on another tab returns to Home', (tester) async {
    await pumpApp(tester, page: const MainShell());
    await openTab(tester, 'Profile');
    expect(currentTab(tester), ShellTab.profile);

    await tester.binding.handlePopRoute();
    await frames(tester);
    expect(currentTab(tester), ShellTab.home);
    await settleTimers(tester);
  });

  testWidgets('Cart tab has no back arrow; Continue Shopping goes Home', (
    tester,
  ) async {
    await pumpApp(tester, page: const MainShell());
    await openTab(tester, 'Cart');

    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    await tester.tap(find.text('Continue Shopping'));
    await frames(tester);
    expect(currentTab(tester), ShellTab.home);
    await settleTimers(tester);
  });

  testWidgets('cart icon on a product page switches to the Cart tab', (
    tester,
  ) async {
    await pumpApp(tester, page: const MainShell());
    await tester.tap(find.text('Laptop Stand'));
    await frames(tester);
    expect(find.byType(ProductDetailsPage), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ProductDetailsPage),
        matching: find.byTooltip('Cart'),
      ),
    );
    await frames(tester);

    expect(find.byType(ProductDetailsPage), findsNothing);
    expect(currentTab(tester), ShellTab.cart);
    await settleTimers(tester);
  });

  testWidgets('Search: finds by brand and opens the product', (tester) async {
    await pumpApp(tester, page: const MainShell());
    await openTab(tester, 'Search');

    expect(find.text('Browse categories'), findsOneWidget);
    await tester.enterText(find.byType(TextField).hitTestable(), 'voltix');
    await frames(tester, 3);
    expect(find.text('2 results'), findsOneWidget);

    await tester.tap(find.text('Portable Charger').hitTestable());
    await frames(tester);
    expect(
      tester
          .widget<ProductDetailsPage>(find.byType(ProductDetailsPage))
          .product
          .title,
      'Portable Charger',
    );
    await settleTimers(tester);
  });

  testWidgets('Search: tapping a category searches it', (tester) async {
    await pumpApp(tester, page: const MainShell());
    await openTab(tester, 'Search');

    await tester.tap(find.text('Accessories').hitTestable());
    await frames(tester, 3);
    expect(find.text('3 results'), findsOneWidget);
    await settleTimers(tester);
  });

  testWidgets('Profile: dark mode switch changes and saves the theme', (
    tester,
  ) async {
    final theme =
        await tester.runAsync(() => createThemeCubit({'theme_mode': 'light'}))
            as ThemeCubit;
    await pumpApp(tester, page: const MainShell(), theme: theme);
    await openTab(tester, 'Profile');

    await tester.tap(find.byType(Switch));
    await frames(tester);
    expect(theme.state, ThemeMode.dark);
    await settleTimers(tester);
  });
}
