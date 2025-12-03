class Product {
  final int? id;
  final String title;
  final String description;
  final double price;
  final String image;
  final int stock;

  Product({
    this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.image,
    required this.stock,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'image': image,
      'stock': stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> m) {
    return Product(
      id: m['id'] as int?,
      title: m['title'] ?? '',
      description: m['description'] ?? '',
      price: (m['price'] is int)
          ? (m['price'] as int).toDouble()
          : (m['price'] ?? 0.0),
      image: m['image'] ?? '',
      stock: m['stock'] ?? 0,
    );
  }
}
