import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ecommerce_app/features/shop/domain/entities/product.dart';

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

class LoadOrders extends OrderEvent {}

// State
class OrderState extends Equatable {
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
class OrderItem extends Equatable {
  final Product product;
  final int quantity;

  const OrderItem({required this.product, required this.quantity});

  @override
  List<Object?> get props => [product, quantity];
}

class Order extends Equatable {
  final String id;
  final List<OrderItem> items;
  final double total;
  final DateTime date;
  final String customerName;
  final String address;
  final String phone;
  final String status;

  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.customerName,
    required this.address,
    required this.phone,
    this.status = 'Processing',
  });

  @override
  List<Object?> get props => [
    id,
    items,
    total,
    date,
    customerName,
    address,
    phone,
    status,
  ];
}

// Bloc
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc() : super(const OrderState()) {
    on<PlaceOrder>(_onPlaceOrder);
    on<LoadOrders>(_onLoadOrders);
  }

  void _onPlaceOrder(PlaceOrder event, Emitter<OrderState> emit) {
    final order = Order(
      id: 'ORD${DateTime.now().millisecondsSinceEpoch}',
      items: event.items,
      total: event.total,
      date: DateTime.now(),
      customerName: event.customerName,
      address: event.address,
      phone: event.phone,
    );

    final updatedOrders = [order, ...state.orders];
    emit(state.copyWith(orders: updatedOrders));
  }

  void _onLoadOrders(LoadOrders event, Emitter<OrderState> emit) {
    emit(state.copyWith(isLoading: true));
    // In a real app, you would fetch orders from an API or local storage
    emit(state.copyWith(isLoading: false));
  }
}
