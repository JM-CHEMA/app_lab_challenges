/// A product returned by DummyJSON.
class ProductModel {
  final int id;
  final String title, description, thumbnail, category;
  final double price;
  final double rating;
  final List<String> images;
  final double discount;
  final int? stock;
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.category,
    required this.price,
    this.rating = 0,
    this.images = const [],
    this.discount = 0,
    this.stock,
  });
  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    thumbnail: json['thumbnail'] as String? ?? '',
    category: json['category'] as String? ?? '',
    price: (json['price'] as num?)?.toDouble() ?? 0,
    images: (json['images'] is List)
        ? (json['images'] as List).whereType<String>().toList()
        : const [],
    discount: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
    stock: (json['stock'] as num?)?.toInt(),
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
  );
}
