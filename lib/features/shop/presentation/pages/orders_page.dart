import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_animation.dart';
import '../bloc/order_bloc.dart';
import '../widgets/order_status.dart';
import '../widgets/product_image.dart';
import 'main_shell.dart';
import 'order_details_page.dart';

/// All past orders, newest first. Opens from the Orders card on Profile and
/// from "View Orders" after checkout.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.brandGradient),
        ),
      ),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state.orders.isEmpty) return const _EmptyOrders();
          return OrderClock(
            builder: (context, now) => ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: state.orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) => _EntranceAnimation(
                index: i,
                child: _OrderCard(order: state.orders[i], now: now),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final DateTime now;

  const _OrderCard({required this.order, required this.now});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final count = order.itemCount;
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
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OrderDetailsPage(order: order)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#${order.id}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat(
                              'MMM d, yyyy • h:mm a',
                            ).format(order.date),
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSubtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrderStatusChip(order.statusAt(now)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _Thumbnails(order: order)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${order.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          '$count ${count == 1 ? 'item' : 'items'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSubtle,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.chevron_right_rounded, color: palette.iconMuted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Overlapping round-cornered product photos, with "+N" when there are more
/// than fit.
class _Thumbnails extends StatelessWidget {
  static const size = 48.0;
  static const step = 34.0;
  static const maxShown = 4;

  final Order order;

  const _Thumbnails({required this.order});

  @override
  Widget build(BuildContext context) {
    final items = order.items;
    final shown = items.take(maxShown).toList();
    final extra = items.length - shown.length;
    final tiles = <Widget>[
      for (final item in shown)
        _tile(context, ProductImage(item.product.image)),
      if (extra > 0)
        _tile(
          context,
          Container(
            color: context.palette.surfaceAlt,
            alignment: Alignment.center,
            child: Text(
              '+$extra',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: size,
        width: size + step * (tiles.length - 1),
        child: Stack(
          children: [
            for (var i = 0; i < tiles.length; i++)
              Positioned(left: step * i, child: tiles[i]),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Widget child) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.surface, width: 2),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppAnimationView(AppAnimation.emptyCart),
            const SizedBox(height: 24),
            Text(
              'No Orders Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: context.palette.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your orders will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: context.palette.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => showHomeTab(context),
              icon: const Icon(Icons.shopping_bag_rounded),
              label: const Text('Start Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slides and fades a card up, a little later for each [index].
class _EntranceAnimation extends StatelessWidget {
  final int index;
  final Widget child;

  const _EntranceAnimation({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final delay = (index.clamp(0, 6)) * 60;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay),
      curve: Interval(delay / (380 + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
