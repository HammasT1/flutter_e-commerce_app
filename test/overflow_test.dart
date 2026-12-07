// Renders every screen at common phone sizes and fails if any layout
// overflows (the yellow/black striped "RenderFlex overflowed" error).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/usecases/get_products.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';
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
  'Details': () => const ProductDetailsPage(product: sampleProduct),
  'Cart': () => const CartPage(),
  'Favorites': () => const FavoritesPage(),
  'Checkout': () => const CheckoutPage(),
  'Order success': () => const OrderSuccessPage(),
};

Widget wrap(Widget page) {
  final cart = CartBloc()..add(AddToCart(sampleProduct));
  final favorites = FavoritesBloc()..add(ToggleFavorite(sampleProduct));
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            ShopBloc(GetProducts(ShopRepositoryImpl()))..add(LoadProducts()),
      ),
      BlocProvider.value(value: cart),
      BlocProvider.value(value: favorites),
      BlocProvider(create: (_) => OrderBloc()),
    ],
    child: MaterialApp(home: page),
  );
}

/// Tests use a placeholder font where every letter is a full square, which
/// makes text far wider than on a phone. Load the real Roboto font shipped
/// with the Flutter SDK so text is measured like on an Android device.
Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    final file = File('$dir/Roboto-$w.ttf');
    if (file.existsSync()) {
      roboto.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await roboto.load();
  final iconsFile = File('$dir/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(iconsFile.readAsBytesSync())));
    await icons.load();
  }
}

void main() {
  setUpAll(loadRealFonts);

  for (final size in sizes.entries) {
    for (final page in pages.entries) {
      testWidgets('${page.key} has no overflow on ${size.key}', (
        tester,
      ) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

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

        await tester.pumpWidget(wrap(page.value()));
        // Let the fake 1 s product load and entrance animations finish.
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        FlutterError.onError = original;
        expect(overflows, isEmpty, reason: overflows.join('\n'));
      });
    }
  }
}
