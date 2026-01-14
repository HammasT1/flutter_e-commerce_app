import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ecommerce_app/main.dart';
import '../../domain/usecases/get_products.dart' as domain;

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  final domain.GetProducts getProducts;

  ShopBloc(this.getProducts) : super(ShopLoading()) {
    on<LoadProducts>((event, emit) async {
      emit(ShopLoading());
      final result = await getProducts.execute();
      result.fold(
        (error) => emit(ShopError(error.toString())),
        (products) => emit(ShopLoaded(products)),
      );
    });
  }
}
