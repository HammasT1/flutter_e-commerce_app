import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/product_model.dart';
import '../../domain/entities/product.dart';

// Events
abstract class OrderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class PlaceOrder extends OrderEvent {
  final List<OrderItem> items;
  final double total;
  final String customerName;
  final String address;
  final String phone;

  PlaceOrder({
    required this.items,
    required this.total,
    required this.customerName,
    required this.address,
    required this.phone,
  });

  @override
  List<Object?> get props => [items, total, customerName, address, phone];
}

/// Reads the saved orders again.
class LoadOrders extends OrderEvent {}

// State
class OrderState extends Equatable {
  /// Newest first.
  final List<Order> orders;
  final bool isLoading;

  const OrderState({this.orders = const [], this.isLoading = false});

  OrderState copyWith({List<Order>? orders, bool? isLoading}) {
    return OrderState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [orders, isLoading];
}

// Models

/// Where an order is on its way to the customer.
///
/// There is no backend, so the status is simulated from how long ago the
/// order was placed: each step starts [after] that much time.
enum OrderStatus {
  placed('Placed', 'We received your order', Duration.zero),
  packed('Packed', 'Your items are packed', Duration(minutes: 1)),
  shipped('Shipped', 'On the way to you', Duration(minutes: 5)),
  delivered('Delivered', 'Enjoy your purchase!', Duration(minutes: 30));

  final String label;
  final String description;
  final Duration after;

  const OrderStatus(this.label, this.description, this.after);

  bool get isFinal => this == OrderStatus.delivered;
}

class OrderItem extends Equatable {
  /// The product as it was when ordered (price included).
  final Product product;
  final int quantity;

  const OrderItem({required this.product, required this.quantity});

  double get lineTotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
    'product': ProductModel.fromEntity(product).toJson(),
    'quantity': quantity,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
    quantity: (json['quantity'] as num).toInt(),
  );

  @override
  List<Object?> get props => [product, quantity];
}

class Order extends Equatable {
  final String id;
  final List<OrderItem> items;

  /// What the customer paid, shipping included.
  final double total;
  final DateTime date;
  final String customerName;
  final String address;
  final String phone;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.customerName,
    required this.address,
    required this.phone,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get shipping => (total - subtotal).clamp(0, double.infinity);

  /// The status at [now].
  OrderStatus statusAt(DateTime now) {
    final elapsed = now.difference(date);
    return OrderStatus.values.lastWhere(
      (s) => elapsed >= s.after,
      orElse: () => OrderStatus.placed,
    );
  }

  OrderStatus get status => statusAt(DateTime.now());

  /// When [step] is (or was) reached.
  DateTime timeOf(OrderStatus step) => date.add(step.after);

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': [for (final item in items) item.toJson()],
    'total': total,
    'date': date.toIso8601String(),
    'customerName': customerName,
    'address': address,
    'phone': phone,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    items: [
      for (final item in json['items'] as List<dynamic>)
        OrderItem.fromJson(item as Map<String, dynamic>),
    ],
    total: (json['total'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    customerName: json['customerName'] as String,
    address: json['address'] as String,
    phone: json['phone'] as String,
  );

  @override
  List<Object?> get props => [
    id,
    items,
    total,
    date,
    customerName,
    address,
    phone,
  ];
}

// Bloc

/// The customer's orders, newest first.
///
/// With [SharedPreferences] the orders are saved and come back on the next
/// launch; without (in tests) they only live in memory.
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  static const storageKey = 'orders';

  final SharedPreferences? _prefs;

  OrderBloc([this._prefs]) : super(OrderState(orders: _read(_prefs))) {
    on<PlaceOrder>(_onPlaceOrder);
    on<LoadOrders>(_onLoadOrders);
  }

  static List<Order> _read(SharedPreferences? prefs) {
    final raw = prefs?.getString(storageKey);
    if (raw == null) return const [];
    try {
      return [
        for (final json in jsonDecode(raw) as List<dynamic>)
          Order.fromJson(json as Map<String, dynamic>),
      ];
    } catch (e) {
      // Saved by an older version, or damaged: start over.
      debugPrint('Could not read saved orders: $e');
      return const [];
    }
  }

  void _onPlaceOrder(PlaceOrder event, Emitter<OrderState> emit) {
    final now = DateTime.now();
    final order = Order(
      id: 'ORD${now.millisecondsSinceEpoch}',
      items: event.items,
      total: event.total,
      date: now,
      customerName: event.customerName,
      address: event.address,
      phone: event.phone,
    );

    final orders = [order, ...state.orders];
    emit(state.copyWith(orders: orders));
    _prefs?.setString(
      storageKey,
      jsonEncode([for (final o in orders) o.toJson()]),
    );
  }

  void _onLoadOrders(LoadOrders event, Emitter<OrderState> emit) {
    if (_prefs == null) return;
    emit(state.copyWith(orders: _read(_prefs)));
  }
}
