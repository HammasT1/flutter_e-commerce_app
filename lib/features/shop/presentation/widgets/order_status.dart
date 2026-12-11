import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../bloc/order_bloc.dart';

extension OrderStatusStyle on OrderStatus {
  Color get color => switch (this) {
    OrderStatus.placed => AppColors.primary,
    OrderStatus.packed => AppColors.primaryEnd,
    OrderStatus.shipped => AppColors.accentDeep,
    OrderStatus.delivered => AppColors.success,
  };

  IconData get icon => switch (this) {
    OrderStatus.placed => Icons.receipt_long_rounded,
    OrderStatus.packed => Icons.inventory_2_rounded,
    OrderStatus.shipped => Icons.local_shipping_rounded,
    OrderStatus.delivered => Icons.check_circle_rounded,
  };
}

/// A small colored pill with the status icon and label.
class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    // The deep pink is too dark to read on the dark theme.
    final color = status == OrderStatus.shipped && context.isDarkMode
        ? AppColors.accent
        : status.color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rebuilds [builder] with the current time every [interval], so order
/// statuses move forward while the screen is open.
class OrderClock extends StatefulWidget {
  final Widget Function(BuildContext context, DateTime now) builder;
  final Duration interval;

  const OrderClock({
    super.key,
    required this.builder,
    this.interval = const Duration(seconds: 15),
  });

  @override
  State<OrderClock> createState() => _OrderClockState();
}

class _OrderClockState extends State<OrderClock> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}
