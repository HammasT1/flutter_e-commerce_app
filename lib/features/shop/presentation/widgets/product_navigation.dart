import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../pages/product_details_page.dart';

/// Hero tag for a product image on a given screen.
///
/// Each screen uses its own [source] so images only animate between the
/// tapped card and the details page, not between e.g. Home and Cart.
String productHeroTag(String source, Product product) =>
    '$source-product-${product.id}';

/// Opens the details page for [product]. The card's image flies into the
/// details page when [source] matches the tag used on the card.
void openProductDetails(
  BuildContext context,
  Product product, {
  required String source,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ProductDetailsPage(
        product: product,
        heroTag: productHeroTag(source, product),
      ),
    ),
  );
}
