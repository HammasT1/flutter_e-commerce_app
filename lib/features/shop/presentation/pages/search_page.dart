import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ecommerce_app/main.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_animation.dart';
import '../widgets/category_icon.dart';
import '../widgets/product_navigation.dart';

/// Search tab: type to search by name, brand or category, or browse by
/// category. Shows top-rated products while the search box is empty.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() => _query = query);
  }

  List<Product> _matches(List<Product> products) {
    final q = _query.trim().toLowerCase();
    return products
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Search'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.brandGradient),
        ),
      ),
      body: BlocBuilder<ShopBloc, ShopState>(
        builder: (context, state) {
          if (state is! ShopLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = state.products;
          final searching = _query.trim().isNotEmpty;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _SearchField(
                controller: _controller,
                onChanged: (v) => setState(() => _query = v),
                onClear: () => _search(''),
              ),
              const SizedBox(height: 24),
              if (searching)
                ..._results(context, _matches(products))
              else ...[
                _SectionTitle('Browse categories'),
                const SizedBox(height: 12),
                _CategoryGrid(products: products, onTap: _search),
                const SizedBox(height: 28),
                _SectionTitle('Top rated'),
                const SizedBox(height: 12),
                for (final p in ([
                  ...products,
                ]..sort((a, b) => b.rating.compareTo(a.rating))).take(4))
                  _ResultTile(product: p),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _results(BuildContext context, List<Product> results) {
    if (results.isEmpty) {
      return [
        const SizedBox(height: 24),
        const Center(
          child: AppAnimationView(AppAnimation.noResults, size: 150),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'No results for "${_query.trim()}"',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.palette.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Try a product name, brand or category',
            style: TextStyle(color: context.palette.textSubtle),
          ),
        ),
      ];
    }
    return [
      Text(
        '${results.length} ${results.length == 1 ? 'result' : 'results'}',
        style: TextStyle(color: context.palette.textSubtle),
      ),
      const SizedBox(height: 12),
      for (final p in results) _ResultTile(product: p),
    ];
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: TextStyle(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search products, brands, categories',
            hintStyle: TextStyle(color: palette.textHint),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.primary,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: Icon(Icons.close_rounded, color: palette.textSubtle),
                    onPressed: onClear,
                  ),
            filled: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: context.palette.textPrimary,
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<Product> products;
  final ValueChanged<String> onTap;

  const _CategoryGrid({required this.products, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final p in products) {
      counts[p.category] = (counts[p.category] ?? 0) + 1;
    }
    final categories = counts.keys.toList()..sort();
    final palette = context.palette;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.6,
      children: [
        for (final c in categories)
          Material(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onTap(c),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        categoryIcon(c),
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            '${counts[c]} ${counts[c] == 1 ? 'item' : 'items'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSubtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  final Product product;

  const _ResultTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subtitle = [
      product.brand,
      product.category,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openProductDetails(context, product, source: 'search'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Hero(
                    tag: productHeroTag('search', product),
                    child: Image.asset(
                      product.image,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 64,
                        height: 64,
                        color: palette.surfaceAlt,
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: palette.iconMuted,
                        ),
                      ),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: palette.textPrimary,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSubtle,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.star,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                    if (product.isOnSale)
                      Text(
                        '\$${product.oldPrice!.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.textHint,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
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
