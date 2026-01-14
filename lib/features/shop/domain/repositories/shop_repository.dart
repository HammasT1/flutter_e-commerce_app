import 'package:dartz/dartz.dart';
import '../entities/product.dart';

abstract class ShopRepository {
  Future<Either<Exception, List<Product>>> getProducts();
}
