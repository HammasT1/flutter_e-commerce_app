import 'package:dartz/dartz.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/shop_repository.dart';
import '../models/product_model.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl();

  @override
  Future<Either<Exception, List<Product>>> getProducts() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Return local products with asset images
      final list = [
        const ProductModel(
          id: 1,
          title: 'Wireless Headphones',
          price: 79.99,
          image: 'assets/images/products/product_1.png',
        ),
        const ProductModel(
          id: 2,
          title: 'Smart Watch',
          price: 199.99,
          image: 'assets/images/products/product_2.png',
        ),
        const ProductModel(
          id: 3,
          title: 'Laptop Stand',
          price: 49.99,
          image: 'assets/images/products/product_3.png',
        ),
        const ProductModel(
          id: 4,
          title: 'USB-C Cable',
          price: 19.99,
          image: 'assets/images/products/product_4.png',
        ),
        const ProductModel(
          id: 5,
          title: 'Phone Case',
          price: 24.99,
          image: 'assets/images/products/product_5.png',
        ),
        const ProductModel(
          id: 6,
          title: 'Portable Charger',
          price: 39.99,
          image: 'assets/images/products/product_6.png',
        ),
      ];

      return Right(list);
    } catch (e) {
      return Left(Exception("Failed to load products"));
    }
  }
}
