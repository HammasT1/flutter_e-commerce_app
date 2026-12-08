import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../domain/entities/product.dart';
import 'product_image.dart';
import 'product_navigation.dart';

/// A titled, horizontally scrolling row of small product cards, such as
/// "Recently viewed" or "You may also like".
///
/// Place it full width: [padding] insets the title and the first and last
/// cards, and the cards scroll to the screen edges.
class ProductShelf extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Product> products;

  /// Hero source for the cards (see [productHeroTag]). Must differ from any
  /// other product image on the same screen.
  final String heroSource;

  /// Optional button at the end of the title row, e.g. "Clear".
  final Widget? action;

  final double padding;

  static const double cardWidth = 150;
  static const double cardHeight = 212;

  const ProductShelf({
    super.key,
    required this.title,
    required this.icon,
    required this.products,
    required this.heroSource,
    this.action,
    this.padding = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.palette.textPrimary,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          // Room below the cards for their shadow.
          height: cardHeight + 16,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(padding, 0, padding, 16),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            // Keyed by product so a card (and its Hero) moves with its
            // product when the list reorders, e.g. "Recently viewed".
            itemBuilder: (context, index) => _ShelfCard(
              key: ValueKey(products[index].id),
              product: products[index],
              heroSource: heroSource,
            ),
            findChildIndexCallback: (key) {
              final i = products.indexWhere((p) => ValueKey(p.id) == key);
              return i < 0 ? null : i;
            },
          ),
        ),
      ],
    );
  }
}

class _ShelfCard extends StatelessWidget {
  final Product product;
  final String heroSource;

  const _ShelfCard({
    super.key,
    required this.product,
    required this.heroSource,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: ProductShelf.cardWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openProductDetails(context, product, source: heroSource),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: productHeroTag(heroSource, product),
                      child: ProductImage(product.image),
                    ),
                    if (product.isOnSale)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.accent, AppColors.accentDeep],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '-${product.discountPercent}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.star,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
