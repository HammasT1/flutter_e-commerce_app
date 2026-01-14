import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ecommerce_app/features/shop/presentation/bloc/order_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:equatable/equatable.dart';

// Import clean architecture layers
import 'features/shop/domain/entities/product.dart';
import 'features/shop/domain/repositories/shop_repository.dart';
import 'features/shop/domain/usecases/get_products.dart';
import 'features/shop/data/repositories/shop_repository_impl.dart';
import 'features/shop/presentation/bloc/shop_bloc.dart';
import 'features/shop/presentation/bloc/cart_bloc.dart';
import 'features/shop/presentation/bloc/favorites_bloc.dart';
import 'features/shop/presentation/pages/home_page.dart';

// Export for use in other files
export 'features/shop/presentation/bloc/shop_bloc.dart';
export 'features/shop/presentation/bloc/cart_bloc.dart';
export 'features/shop/presentation/bloc/favorites_bloc.dart';
export 'features/shop/presentation/bloc/order_bloc.dart';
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

void init() {
  // Repository
  sl.registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl());

  // Use cases
  sl.registerLazySingleton(() => GetProducts(sl()));

  // Bloc
  sl.registerFactory(() => ShopBloc(sl()));
  sl.registerFactory(() => CartBloc());
  sl.registerFactory(() => FavoritesBloc());
  sl.registerFactory(() => OrderBloc());
}

void main() {
  init();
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
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'E-Commerce Portfolio',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            primary: const Color(0xFF6C63FF),
            secondary: const Color(0xFFFF6584),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.transparent,
            titleTextStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
          cardTheme: CardThemeData(
            elevation: 8,
            shadowColor: Colors.black.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            margin: EdgeInsets.zero,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              elevation: 4,
              shadowColor: const Color(0xFF6C63FF).withOpacity(0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          textTheme: const TextTheme(
            displayLarge: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
            ),
            bodyLarge: TextStyle(
              fontSize: 16,
              color: Color(0xFF4F5665),
              height: 1.5,
            ),
            bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
