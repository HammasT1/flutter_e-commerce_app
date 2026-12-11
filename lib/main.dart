import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/bloc/order_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:equatable/equatable.dart';

// Import clean architecture layers
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/shop/domain/entities/product.dart';
import 'features/shop/domain/repositories/shop_repository.dart';
import 'features/shop/domain/usecases/get_products.dart';
import 'features/shop/data/repositories/shop_repository_impl.dart';
import 'features/shop/presentation/bloc/shop_bloc.dart';
import 'features/shop/presentation/bloc/cart_bloc.dart';
import 'features/shop/presentation/bloc/favorites_bloc.dart';
import 'features/shop/presentation/bloc/recently_viewed_cubit.dart';
import 'core/widgets/aurora_background.dart';
import 'features/shop/presentation/pages/main_shell.dart';

// Export for use in other files
export 'features/shop/presentation/bloc/shop_bloc.dart';
export 'features/shop/presentation/bloc/cart_bloc.dart';
export 'features/shop/presentation/bloc/favorites_bloc.dart';
export 'features/shop/presentation/bloc/order_bloc.dart';
export 'features/shop/presentation/bloc/recently_viewed_cubit.dart';
export 'features/shop/domain/entities/product.dart';

// ==========================================
// BLOC EVENTS & STATES
// ==========================================

// Events
abstract class ShopEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class LoadProducts extends ShopEvent {}

// States
abstract class ShopState extends Equatable {
  @override
  List<Object> get props => [];
}

class ShopLoading extends ShopState {}

class ShopLoaded extends ShopState {
  final List<Product> products;
  ShopLoaded(this.products);

  @override
  List<Object> get props => [products];
}

class ShopError extends ShopState {
  final String message;
  ShopError(this.message);

  @override
  List<Object> get props => [message];
}

// ==========================================
// DEPENDENCY INJECTION
// ==========================================

final sl = GetIt.instance;

Future<void> init() async {
  // Local storage
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Repository
  sl.registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl());

  // Use cases
  sl.registerLazySingleton(() => GetProducts(sl()));

  // Bloc
  sl.registerFactory(() => ShopBloc(sl()));
  sl.registerFactory(() => CartBloc(sl()));
  sl.registerFactory(() => FavoritesBloc());
  sl.registerFactory(() => OrderBloc(sl()));
  sl.registerLazySingleton(() => ThemeCubit(sl()));
  sl.registerLazySingleton(() => RecentlyViewedCubit(sl()));
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<ShopBloc>()..add(LoadProducts())),
        BlocProvider(create: (context) => sl<CartBloc>()),
        BlocProvider(create: (context) => sl<FavoritesBloc>()),
        BlocProvider(create: (context) => sl<OrderBloc>()),
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: sl<RecentlyViewedCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'E-Commerce Portfolio',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          builder: (context, child) => AuroraBackground(child: child!),
          home: const MainShell(),
        ),
      ),
    );
  }
}
