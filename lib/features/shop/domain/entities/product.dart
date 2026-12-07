import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int id;
  final String title;
  final String description;
  final String category;
  final String brand;
  final double price;

  /// Original price before discount. Null when the product is not on sale.
  final double? oldPrice;
  final double rating;
  final int reviewCount;
  final int stock;

  /// Main image, used for thumbnails and cards.
  final String image;

  /// All images for the product gallery. The main image is always included.
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.description = '',
    this.category = 'Other',
    this.brand = '',
    this.oldPrice,
    this.rating = 0,
    this.reviewCount = 0,
    this.stock = 0,
    this.images = const [],
  });

  bool get isOnSale => oldPrice != null && oldPrice! > price;

  /// Discount as a whole percentage, e.g. 20 for 20% off. 0 when not on sale.
  int get discountPercent =>
      isOnSale ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;

  bool get inStock => stock > 0;

  bool get isLowStock => stock > 0 && stock <= 5;

  List<String> get gallery => images.isEmpty ? [image] : images;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    brand,
    price,
    oldPrice,
    rating,
    reviewCount,
    stock,
    image,
    images,
  ];
}
