class Product {
  final int? id; // Bisa null jika auto-increment dari DB belum balik
  final String name;
  final int price;
  final String description;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.description,
  });

  // Factory untuk mengubah JSON menjadi Object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? 'No Name',
      price: json['price'] ?? 0,
      description: json['description'] ?? '-',
    );
  }

  // Method untuk mengubah Object ke JSON (jika nanti butuh POST product)
  Map<String, dynamic> toJson() {
    return {'name': name, 'price': price, 'description': description};
  }
}