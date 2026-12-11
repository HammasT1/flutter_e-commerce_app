import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_palette.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/order_bloc.dart';
import '../widgets/fly_to_cart.dart';
import '../widgets/order_status.dart';
import '../widgets/product_image.dart';
import '../widgets/product_navigation.dart';
import 'main_shell.dart';

/// One order: where it is (timeline), what was in it, where it goes and
/// what it cost, with a button to buy it all again.
class OrderDetailsPage extends StatelessWidget {
  final Order order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.brandGradient),
        ),
        actions: const [CartIconButton(), SizedBox(width: 8)],
      ),
      body: OrderClock(
        builder: (context, now) {
          final status = order.statusAt(now);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _Section(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#${order.id}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Placed ${DateFormat('MMM d, yyyy • h:mm a').format(order.date)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.textSubtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OrderStatusChip(status),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Section(
                title: 'Tracking',
                icon: Icons.route_rounded,
                child: _Timeline(order: order, reached: status),
              ),
              const SizedBox(height: 14),
              _Section(
                title: 'Items (${order.itemCount})',
                icon: Icons.shopping_bag_rounded,
                child: Column(
                  children: [
                    for (final item in order.items)
                      _ItemRow(item: item, source: 'order-${order.id}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Section(
                title: 'Delivery',
                icon: Icons.location_on_rounded,
                child: Column(
                  children: [
                    _InfoRow(Icons.person_rounded, order.customerName),
                    _InfoRow(Icons.phone_rounded, order.phone),
                    _InfoRow(Icons.home_rounded, order.address),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Section(
                title: 'Payment',
                icon: Icons.payments_rounded,
                child: Column(
                  children: [
                    _AmountRow('Subtotal', order.subtotal),
                    _AmountRow('Shipping', order.shipping),
                    Divider(height: 20, color: palette.border),
                    _AmountRow('Total', order.total, bold: true),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Builder(
          builder: (buttonContext) => ElevatedButton.icon(
            onPressed: () => _buyAgain(buttonContext),
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Buy Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _buyAgain(BuildContext context) {
    if (order.items.isEmpty) return;
    flyToCart(context, order.items.first.product.image);
    context.read<CartBloc>().add(
      AddItemsToCart([
        for (final item in order.items)
          CartItem(product: item.product, quantity: item.quantity),
      ]),
    );
    final count = order.itemCount;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $count ${count == 1 ? 'item' : 'items'} to cart',
          ),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: Colors.white,
            onPressed: () => openCart(context),
          ),
        ),
      );
  }
}

/// Vertical steps from Placed to Delivered. Reached steps light up one after
/// the other and the line between them fills in.
class _Timeline extends StatelessWidget {
  static const dot = 34.0;

  final Order order;
  final OrderStatus reached;

  const _Timeline({required this.order, required this.reached});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final steps = OrderStatus.values;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: reached.index.toDouble()),
      duration: still
          ? Duration.zero
          : Duration(milliseconds: 350 * (reached.index + 1)),
      curve: Curves.easeInOut,
      builder: (context, progress, _) => Column(
        children: [
          for (final step in steps)
            _step(
              context,
              step,
              lit: progress >= step.index - 0.001,
              fill: (progress - step.index).clamp(0.0, 1.0),
              isLast: step == steps.last,
            ),
        ],
      ),
    );
  }

  Widget _step(
    BuildContext context,
    OrderStatus step, {
    required bool lit,
    required double fill,
    required bool isLast,
  }) {
    final palette = context.palette;
    final isCurrent = step == reached && lit;
    final time = order.timeOf(step);
    final format = DateUtils.isSameDay(time, DateTime.now())
        ? DateFormat('h:mm a')
        : DateFormat('MMM d, h:mm a');
    // A Stack rather than IntrinsicHeight: the connector line stretches to
    // the height of the text beside it.
    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: (dot - 3) / 2,
            top: dot + 4,
            bottom: 4,
            width: 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  heightFactor: fill,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryEnd],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: lit ? AppColors.brandGradient : null,
                color: lit ? null : palette.surfaceAlt,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.45),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                step.icon,
                size: 18,
                color: lit ? Colors.white : palette.iconMuted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 6, bottom: isLast ? 0 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            step.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: lit
                                  ? palette.textPrimary
                                  : palette.textHint,
                            ),
                          ),
                        ),
                        Text(
                          lit
                              ? format.format(time)
                              : 'Expected ${format.format(time)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: lit ? palette.textSubtle : palette.textHint,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: lit ? palette.textSecondary : palette.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItem item;
  final String source;

  const _ItemRow({required this.item, required this.source});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final product = item.product;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => openProductDetails(context, product, source: source),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 58,
              child: Hero(
                tag: productHeroTag(source, product),
                child: ProductImage(
                  product.image,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.quantity} × \$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 13, color: palette.textSubtle),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '\$${item.lineTotal.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final Widget child;

  const _Section({this.title, this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      title!,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: context.palette.iconMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.palette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool bold;

  const _AmountRow(this.label, this.amount, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final free = amount == 0 && label == 'Shipping';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: bold ? palette.textPrimary : palette.textSubtle,
            ),
          ),
          Text(
            free ? 'Free' : '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: bold ? 18 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              color: bold
                  ? AppColors.primary
                  : free
                  ? AppColors.success
                  : palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
