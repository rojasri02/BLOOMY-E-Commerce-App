
class ProductModel {
  final int id;
  final String title;
  final String description;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String category;
  final String thumbnail;
  final List<String> images;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.category,
    required this.thumbnail,
    required this.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final List<String> productImages =
        (json['images'] as List<dynamic>?)
            ?.map((image) => image.toString())
            .where((image) => image.trim().isNotEmpty)
            .toList() ??
            [];

    final String apiThumbnail =
    (json['thumbnail'] ?? '').toString().trim();

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? 'Unknown Product').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
      (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: (json['category'] ?? '').toString(),
      thumbnail: apiThumbnail.isNotEmpty
          ? apiThumbnail
          : (productImages.isNotEmpty ? productImages.first : ''),
      images: productImages,
    );
  }

  double get discountedPrice {
    return price - (price * discountPercentage / 100);
  }
}
