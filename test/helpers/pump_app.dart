import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/usecases/get_products.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';

/// Pumps [page] (Home by default) with all blocs, on a 412x915 phone screen,
/// and waits for the fake 1 s product load and card entrance animations.
Future<void> pumpApp(
  WidgetTester tester, {
  Widget page = const HomePage(),
  CartBloc? cart,
  FavoritesBloc? favorites,
}) async {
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
        BlocProvider.value(value: cart ?? CartBloc()),
        BlocProvider.value(value: favorites ?? FavoritesBloc()),
        BlocProvider(create: (_) => OrderBloc()),
      ],
      child: MaterialApp(home: page),
    ),
  );
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Let staggered card entrance timers finish before the test ends.
Future<void> settleTimers(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 2));
