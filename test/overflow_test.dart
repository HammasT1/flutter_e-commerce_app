// Renders every screen at common phone sizes and fails if any layout
// overflows (the yellow/black striped "RenderFlex overflowed" error).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_fonts.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/main_shell.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/profile_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/search_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/cart_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/favorites_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/checkout_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/order_success_page.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/product_details_page.dart';

const sizes = <String, Size>{
  'small (320x568)': Size(320, 568),
  'compact (360x640)': Size(360, 640),
  'pixel (412x915)': Size(412, 915),
};

const sampleProduct = Product(
  id: 2,
  title: 'Smart Watch',
  price: 199.99,
  oldPrice: 249.99,
  image: 'assets/images/products/product_2.png',
  category: 'Wearables',
  brand: 'Pulse',
  rating: 4.4,
  reviewCount: 862,
  stock: 4,
  description: 'Track your heart rate, sleep, steps and workouts.',
);

final pages = <String, Widget Function()>{
  'Home': () => const HomePage(),
  'Shell (tabs)': () => const MainShell(),
  'Search': () => const SearchPage(),
  'Profile': () => const ProfilePage(),
  'Details': () => const ProductDetailsPage(product: sampleProduct),
  'Cart': () => const CartPage(),
  'Favorites': () => const FavoritesPage(),
  'Checkout': () => const CheckoutPage(),
  'Order success': () => const OrderSuccessPage(),
};

void main() {
  setUpAll(loadRealFonts);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in sizes.entries) {
      for (final page in pages.entries) {
        final name = '${page.key} has no overflow on ${size.key}, ${mode.name}';
        testWidgets(name, (tester) async {
          final overflows = <String>[];
          final original = FlutterError.onError;
          FlutterError.onError = (details) {
            final text = details.exceptionAsString();
            if (text.contains('overflowed')) {
              final where = RegExp(
                r'lib/[\w/]+\.dart:\d+',
              ).firstMatch(details.toString())?.group(0);
              overflows.add('${text.split('\n').first} at $where');
            } else {
              original?.call(details);
            }
          };

          final theme = await tester.runAsync(
            () => createThemeCubit({'theme_mode': mode.name}),
          );
          await pumpApp(
            tester,
            page: page.value(),
            size: size.value,
            theme: theme,
            cart: CartBloc()..add(AddToCart(sampleProduct)),
            favorites: FavoritesBloc()..add(ToggleFavorite(sampleProduct)),
          );

          FlutterError.onError = original;
          expect(overflows, isEmpty, reason: overflows.join('\n'));
          await settleTimers(tester);
        });
      }
    }
  }
}
