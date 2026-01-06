import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../model/cart_model.dart';
import '../model/product_model.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ApiService apiService = ApiService();
  late Future<List<Product>> futureProducts;
  int _cartItemCount = 0;

  // ===== WARNA COKLAT SOFT =====
  static const Color brownPrimary = Color(0xFF8D6E63);
  static const Color brownSoft = Color(0xFFD7CCC8);
  static const Color brownBg = Color(0xFFEFEBE9);

  @override
  void initState() {
    super.initState();
    _refreshProducts();
    _loadCartCount();
  }

  void _refreshProducts() {
    setState(() {
      futureProducts = apiService.getProducts();
    });
  }

  Future<void> _loadCartCount() async {
    List<CartItem> cartItems = await apiService.getCart();
    if (mounted) {
      setState(() {
        _cartItemCount = cartItems.length;
      });
    }
  }

  Future<void> _addToCart(Product product) async {
    bool success = await apiService.addToCart(
      product.id!,
      1,
      product.name,
      product.price.toInt(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? "Berhasil ditambahkan ke keranjang"
                : "Gagal menambahkan ke keranjang",
          ),
          backgroundColor: success ? brownPrimary : Colors.redAccent,
          duration: const Duration(seconds: 1),
        ),
      );
      if (success) _loadCartCount();
    }
  }

  void _navigateToForm({Product? product}) async {
    bool? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormPage(product: product),
      ),
    );

    if (result == true) {
      _refreshProducts();
    }
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("Hapus Produk?"),
        content: const Text("Produk ini akan dihapus permanen"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = await apiService.deleteProduct(id);
              if (success) {
                _refreshProducts();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Produk berhasil dihapus"),
                    ),
                  );
                }
              }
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
        title: const Text("Daftar Produk"),
        backgroundColor: brownPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartPage()),
                );
                _loadCartCount();
              },
              icon: Badge(
                label: Text(_cartItemCount.toString()),
                isLabelVisible: _cartItemCount > 0,
                backgroundColor: Colors.white,
                textColor: brownPrimary,
                child: const Icon(Icons.shopping_cart),
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: brownPrimary,
        onPressed: () => _navigateToForm(product: null),
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: FutureBuilder<List<Product>>(
        future: futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Belum ada produk"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final product = snapshot.data![index];

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailPage(product: product),
                      ),
                    );
                    _loadCartCount();
                  },
                  leading: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: brownSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      color: brownPrimary,
                    ),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "Rp ${product.price}",
                      style: const TextStyle(
                        color: brownPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ADD TO CART
                      IconButton(
                        icon: Icon(
                          Icons.add_shopping_cart,
                          color: brownPrimary,
                        ),
                        onPressed: () {
                          if (product.id != null) {
                            _addToCart(product);
                          }
                        },
                      ),
                      // EDIT
                      IconButton(
                        icon: Icon(
                          Icons.edit,
                          color: brownPrimary.withOpacity(0.8),
                        ),
                        onPressed: () =>
                            _navigateToForm(product: product),
                      ),
                      // DELETE
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _confirmDelete(product.id!),
                      ),
                    ],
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
