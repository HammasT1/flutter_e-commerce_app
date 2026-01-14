import 'package:dartz/dartz.dart';
import '../entities/product.dart';
import '../repositories/shop_repository.dart';

class GetProducts {
  final ShopRepository repository;
  GetProducts(this.repository);

  Future<Either<Exception, List<Product>>> execute() {
    return repository.getProducts();
  }
}
