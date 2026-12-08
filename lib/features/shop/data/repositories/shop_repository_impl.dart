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
          oldPrice: 99.99,
          image: 'assets/images/products/product_1.jpg',
          category: 'Audio',
          brand: 'SoundCore',
          rating: 4.6,
          reviewCount: 1284,
          stock: 32,
          description:
              'Over-ear wireless headphones with active noise cancellation '
              'and up to 40 hours of battery life. Soft memory-foam ear cushions '
              'keep you comfortable on long trips, and the built-in microphone '
              'gives clear calls.',
        ),
        const ProductModel(
          id: 2,
          title: 'Smart Watch',
          price: 199.99,
          oldPrice: 249.99,
          image: 'assets/images/products/product_2.jpg',
          category: 'Wearables',
          brand: 'Pulse',
          rating: 4.4,
          reviewCount: 862,
          stock: 4,
          description:
              'Track your heart rate, sleep, steps and workouts from your wrist. '
              'The bright AMOLED display is easy to read outdoors, and the watch '
              'is water-resistant to 50 metres. Get call and message alerts '
              'without reaching for your phone.',
        ),
        const ProductModel(
          id: 3,
          title: 'Laptop Stand',
          price: 49.99,
          image: 'assets/images/products/product_3.jpg',
          category: 'Accessories',
          brand: 'Ergo',
          rating: 4.8,
          reviewCount: 2140,
          stock: 58,
          description:
              'Aluminium laptop stand that raises your screen to eye level for '
              'better posture. Six height settings, folds flat for travel, and '
              'fits laptops from 10 to 17 inches.',
        ),
        const ProductModel(
          id: 4,
          title: 'USB-C Cable',
          price: 19.99,
          oldPrice: 24.99,
          image: 'assets/images/products/product_4.jpg',
          category: 'Accessories',
          brand: 'Voltix',
          rating: 4.3,
          reviewCount: 3512,
          stock: 120,
          description:
              '2-metre braided USB-C to USB-C cable with 100 W fast charging and '
              '10 Gbps data transfer. The nylon braid is tested to survive more '
              'than 20,000 bends.',
        ),
        const ProductModel(
          id: 5,
          title: 'Phone Case',
          price: 24.99,
          image: 'assets/images/products/product_5.jpg',
          category: 'Accessories',
          brand: 'Armor',
          rating: 4.1,
          reviewCount: 640,
          stock: 15,
          description:
              'Slim shock-absorbing phone case with raised edges to protect the '
              'screen and camera. The grippy matte finish resists fingerprints '
              'and works with wireless charging.',
        ),
        const ProductModel(
          id: 6,
          title: 'Portable Charger',
          price: 39.99,
          oldPrice: 49.99,
          image: 'assets/images/products/product_6.jpg',
          category: 'Power',
          brand: 'Voltix',
          rating: 4.5,
          reviewCount: 1957,
          stock: 21,
          description:
              '20,000 mAh power bank that charges a phone up to four times. '
              'Two USB-C ports and one USB-A port let you charge three devices '
              'at once, with 22.5 W fast charging.',
        ),
      ];

      return Right(list);
    } catch (e) {
      return Left(Exception("Failed to load products"));
    }
  }
}
