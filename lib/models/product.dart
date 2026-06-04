class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingObj = json['rating'] as Map<String, dynamic>?;
    double parsedPrice;
    try {
      parsedPrice = (json['price'] as num).toDouble();
    } catch (_) {
      parsedPrice = double.tryParse('${json['price']}') ?? 0.0;
    }

    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      price: parsedPrice,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      image: json['image'] as String? ?? '',
      rating: (ratingObj != null && ratingObj['rate'] != null)
          ? (ratingObj['rate'] as num).toDouble()
          : 0.0,
      ratingCount: (ratingObj != null && ratingObj['count'] != null)
          ? (ratingObj['count'] as int)
          : 0,
    );
  }
}
