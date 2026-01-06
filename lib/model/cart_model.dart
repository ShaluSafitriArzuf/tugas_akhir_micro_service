class CartItem {
  final int id;
  final String name;
  final int quantity;
  final double price;

  CartItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      // SAFETY CHECK: Gunakan ?? (tanda tanya ganda) untuk nilai default
      // Jika id null, ganti jadi 0. Jika name null, ganti jadi "Unknown".
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Unknown Product',
      quantity: int.tryParse(json['quantity'].toString()) ?? 1,
      // Handle konversi angka yang kadang dibaca int kadang double
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}