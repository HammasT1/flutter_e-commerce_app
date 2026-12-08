import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_ecommerce_app/core/theme/app_theme.dart';
import 'package:flutter_ecommerce_app/core/theme/theme_cubit.dart';

import 'package:flutter_ecommerce_app/main.dart';
import 'package:flutter_ecommerce_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/usecases/get_products.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/pages/home_page.dart';
import 'package:flutter_ecommerce_app/core/widgets/aurora_background.dart';

/// Creates a [ThemeCubit] backed by in-memory storage.
Future<ThemeCubit> createThemeCubit([
  Map<String, Object> saved = const {},
]) async {
  SharedPreferences.setMockInitialValues(saved);
  return ThemeCubit(await SharedPreferences.getInstance());
}

/// Pumps [page] (Home by default) with all blocs, on a phone screen
/// ([size], 412x915 by default), and waits for the fake 1 s product load and
/// card entrance animations.
Future<void> pumpApp(
  WidgetTester tester, {
  Widget page = const HomePage(),
  CartBloc? cart,
  FavoritesBloc? favorites,
  OrderBloc? orders,
  ThemeCubit? theme,
  RecentlyViewedCubit? recent,
  Size size = const Size(412, 915),
}) async {
  final themeCubit =
      theme ?? await tester.runAsync(createThemeCubit) as ThemeCubit;
  final recentCubit =
      recent ??
      RecentlyViewedCubit(
        (await tester.runAsync(SharedPreferences.getInstance))!,
      );
  tester.view.physicalSize = size;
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
        BlocProvider.value(value: orders ?? OrderBloc()),
        BlocProvider.value(value: themeCubit),
        BlocProvider.value(value: recentCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (_, mode) => MaterialApp(
          // Name Roboto explicitly: in tests an unnamed font falls back to a
          // placeholder where every letter is a square, unlike on a phone.
          theme: AppTheme.build(Brightness.light, fontFamily: 'Roboto'),
          darkTheme: AppTheme.build(Brightness.dark, fontFamily: 'Roboto'),
          themeMode: mode,
          builder: (context, child) => AuroraBackground(child: child!),
          home: page,
        ),
      ),
    ),
  );
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Let staggered card entrance timers finish before the test ends.
Future<void> settleTimers(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 2));
