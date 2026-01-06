import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../model/cart_model.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ApiService apiService = ApiService();
  late Future<List<CartItem>> _cartFuture;

  double _grandTotal = 0.0;

  // ===== SOFT BROWN THEME =====
  static const Color brownPrimary = Color(0xFF8D6E63);
  static const Color brownSoft = Color(0xFFD7CCC8);
  static const Color brownBg = Color(0xFFEFEBE9);

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartFuture = apiService.getCart().then((items) {
        _calculateTotal(items);
        return items;
      });
    });
  }

  void _calculateTotal(List<CartItem> items) {
    double total = 0.0;
    for (var item in items) {
      total += (item.price * item.quantity);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _grandTotal = total;
        });
      }
    });
  }

  // ===== KONFIRMASI HAPUS =====
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("Hapus Item?"),
        content: const Text("Item ini akan dihapus dari keranjang"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = await apiService.deleteCartItem(id);

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? "Item berhasil dihapus"
                        : "Gagal menghapus item",
                  ),
                  backgroundColor:
                  success ? brownPrimary : Colors.redAccent,
                ),
              );

              if (success) _loadCart();
            },
            child: const Text(
              "Hapus",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brownBg,
      appBar: AppBar(
        title: const Text("Keranjang Kamu"),
        backgroundColor: brownPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      // ===== BOTTOM TOTAL =====
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Total Belanja",
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  "Rp ${_grandTotal.toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brownPrimary,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: _grandTotal > 0
                  ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                    Text("Fitur Checkout belum tersedia"),
                  ),
                );
              }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: brownPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
              ),
              child: const Text(
                "Checkout",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),

      // ===== CART LIST =====
      body: FutureBuilder<List<CartItem>>(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Keranjang kamu kosong"),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              final subTotal = item.price * item.quantity;

              return Dismissible(
                key: Key(item.id.toString()),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  _confirmDelete(item.id);
                  return false; // biar ga langsung kehapus
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:
                  const Icon(Icons.delete, color: Colors.white),
                ),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: brownSoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.shopping_bag,
                            color: brownPrimary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Qty ${item.quantity} x Rp ${item.price}",
                                style: const TextStyle(
                                    color: Colors.grey),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Rp ${subTotal.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: brownPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          icon:
                          const Icon(Icons.delete_rounded),
                          color: Colors.red[300],
                          onPressed: () =>
                              _confirmDelete(item.id),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
