import 'dart:math' as math;

import '../entities/product.dart';

/// Picks products to suggest alongside [product] ("You may also like").
///
/// Order of preference:
/// 1. same category,
/// 2. closest price (compared as a ratio, so $20 vs $25 counts as close as
///    $200 vs $250),
/// 3. higher rating.
///
/// [product] itself is never included. Returns at most [limit] products.
List<Product> getRecommendations(
  Product product,
  List<Product> catalog, {
  int limit = 6,
}) {
  double priceGap(Product p) {
    if (p.price <= 0 || product.price <= 0) return double.infinity;
    return (math.log(p.price / product.price)).abs();
  }

  final candidates = catalog.where((p) => p.id != product.id).toList()
    ..sort((a, b) {
      final aSame = a.category == product.category ? 0 : 1;
      final bSame = b.category == product.category ? 0 : 1;
      if (aSame != bSame) return aSame - bSame;
      final byPrice = priceGap(a).compareTo(priceGap(b));
      if (byPrice != 0) return byPrice;
      return b.rating.compareTo(a.rating);
    });
  return candidates.take(limit).toList(growable: false);
}
