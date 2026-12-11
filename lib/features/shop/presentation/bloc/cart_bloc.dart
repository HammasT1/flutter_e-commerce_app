import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/product_model.dart';
import '../../domain/entities/product.dart';

// Cart Events
abstract class CartEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class AddToCart extends CartEvent {
  final Product product;
  AddToCart(this.product);

  @override
  List<Object> get props => [product];
}

class RemoveFromCart extends CartEvent {
  final Product product;
  RemoveFromCart(this.product);

  @override
  List<Object> get props => [product];
}

class DecreaseQuantity extends CartEvent {
  final Product product;
  DecreaseQuantity(this.product);

  @override
  List<Object> get props => [product];
}

class ClearCart extends CartEvent {}

/// Adds several products at once, e.g. to buy a past order again.
class AddItemsToCart extends CartEvent {
  final List<CartItem> items;
  AddItemsToCart(this.items);

  @override
  List<Object> get props => [items];
}

// Cart Item Model
class CartItem extends Equatable {
  final Product product;
  final int quantity;

  const CartItem({required this.product, this.quantity = 1});

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'product': ProductModel.fromEntity(product).toJson(),
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
    quantity: (json['quantity'] as num).toInt(),
  );

  @override
  List<Object> get props => [product, quantity];
}

// Cart State
class CartState extends Equatable {
  final List<CartItem> items;

  const CartState({this.items = const []});

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => items.fold(
    0.0,
    (sum, item) => sum + (item.product.price * item.quantity),
  );

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }

  @override
  List<Object> get props => [items];
}

// Cart Bloc

/// The shopping cart.
///
/// With [SharedPreferences] the cart is saved after every change and comes
/// back on the next launch; without (in tests) it only lives in memory.
class CartBloc extends Bloc<CartEvent, CartState> {
  static const storageKey = 'cart';

  final SharedPreferences? _prefs;

  CartBloc([this._prefs]) : super(CartState(items: _read(_prefs))) {
    on<AddToCart>(_onAddToCart);
    on<AddItemsToCart>(_onAddItemsToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<DecreaseQuantity>(_onDecreaseQuantity);
    on<ClearCart>(_onClearCart);
  }

  static List<CartItem> _read(SharedPreferences? prefs) {
    final raw = prefs?.getString(storageKey);
    if (raw == null) return const [];
    try {
      return [
        for (final json in jsonDecode(raw) as List<dynamic>)
          CartItem.fromJson(json as Map<String, dynamic>),
      ];
    } catch (e) {
      debugPrint('Could not read saved cart: $e');
      return const [];
    }
  }

  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    final items = change.nextState.items;
    if (items.isEmpty) {
      _prefs?.remove(storageKey);
    } else {
      _prefs?.setString(
        storageKey,
        jsonEncode([for (final item in items) item.toJson()]),
      );
    }
  }

  /// [items] with [quantity] more of [product].
  static List<CartItem> _added(
    List<CartItem> items,
    Product product,
    int quantity,
  ) {
    final result = List<CartItem>.from(items);
    final existingIndex = result.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Increase quantity if product already in cart
      result[existingIndex] = result[existingIndex].copyWith(
        quantity: result[existingIndex].quantity + quantity,
      );
    } else {
      // Add new product to cart
      result.add(CartItem(product: product, quantity: quantity));
    }
    return result;
  }

  void _onAddToCart(AddToCart event, Emitter<CartState> emit) {
    emit(state.copyWith(items: _added(state.items, event.product, 1)));
  }

  void _onAddItemsToCart(AddItemsToCart event, Emitter<CartState> emit) {
    var items = state.items;
    for (final item in event.items) {
      items = _added(items, item.product, item.quantity);
    }
    emit(state.copyWith(items: items));
  }

  void _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) {
    final items = List<CartItem>.from(state.items);
    items.removeWhere((item) => item.product.id == event.product.id);
    emit(state.copyWith(items: items));
  }

  void _onDecreaseQuantity(DecreaseQuantity event, Emitter<CartState> emit) {
    final items = List<CartItem>.from(state.items);
    final existingIndex = items.indexWhere(
      (item) => item.product.id == event.product.id,
    );

    if (existingIndex >= 0) {
      if (items[existingIndex].quantity > 1) {
        // Decrease quantity
        items[existingIndex] = items[existingIndex].copyWith(
          quantity: items[existingIndex].quantity - 1,
        );
      } else {
        // Remove item if quantity is 1
        items.removeAt(existingIndex);
      }
      emit(state.copyWith(items: items));
    }
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
