import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.image,
    super.description,
    super.category,
    super.brand,
    super.oldPrice,
    super.rating,
    super.reviewCount,
    super.stock,
    super.images,
  });

  /// Wraps a [Product] so it can be saved with [toJson].
  factory ProductModel.fromEntity(Product p) => p is ProductModel
      ? p
      : ProductModel(
          id: p.id,
          title: p.title,
          price: p.price,
          image: p.image,
          description: p.description,
          category: p.category,
          brand: p.brand,
          oldPrice: p.oldPrice,
          rating: p.rating,
          reviewCount: p.reviewCount,
          stock: p.stock,
          images: p.images,
        );

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final image = (json['image'] ?? json['thumbnail'] ?? '') as String;
    final images =
        (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
        const <String>[];

    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      image: image,
      description: (json['description'] ?? '') as String,
      category: (json['category'] ?? 'Other') as String,
      brand: (json['brand'] ?? '') as String,
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      images: images,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'image': image,
    'description': description,
    'category': category,
    'brand': brand,
    'oldPrice': oldPrice,
    'rating': rating,
    'reviewCount': reviewCount,
    'stock': stock,
    'images': images,
  };
}
