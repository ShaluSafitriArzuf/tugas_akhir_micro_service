import 'dart:convert';
// import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../model/cart_model.dart';
import '../model/product_model.dart';
import '../model/review_model.dart';
import '../model/user_model.dart';


class ApiService {
  // PENTING:
  // Gunakan '10.0.2.2' jika pakai Android Emulator
  // Gunakan 'localhost' jika pakai iOS Simulator atau Chrome
  // Gunakan IP Laptop (misal 192.168.1.x) jika pakai HP fisik
  static const String baseUrl = "http://localhost";

  // --- 1. PRODUCT SERVICE (Port 3000) ---
  Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl:3000/products'));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Gagal load produk: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  Future<bool> createProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl:3000/products'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()), // Kirim sebagai JSON
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error create product: $e");
      return false;
    }
  }

  // --- UPDATE PRODUK (PUT) ---
  Future<bool> updateProduct(int id, Product product) async {
    try {
      final response = await http.put(
        Uri.parse(
          '$baseUrl:3000/products/$id',
        ), // Pastikan backend support parameter ID
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error update product: $e");
      return false;
    }
  }

  // --- HAPUS PRODUK (DELETE) ---
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl:3000/products/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error delete product: $e");
      return false;
    }
  }

  // --- 2. USER SERVICE (Port 3001) ---
  // --- 2. USER SERVICE (Port 3001) ---
  // Sekarang menerima parameter Password
  Future<User?> registerUser(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl:3001/users'), // Pastikan port 3001
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password, // Kirim password (wajib)
        }),
      );

      // Backend Yang Mulia mengembalikan status 200/201 jika sukses
      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        // Struktur respon: { "status": "success", "data": { ... } }
        return User.fromJson(json['data']);
      } else {
        // Jika gagal (misal email sudah ada), tampilkan error di console
        print("Gagal register: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error user service: $e");
      return null;
    }
  }

  // --- 3. REVIEW SERVICE (Port 5002) ---
  Future<List<Review>> getReviewsByProductId(int productId) async {
    try {
      // Idealnya backend mendukung filter: /reviews?product_id=1
      // Namun jika endpoint mengambil SEMUA review, kita filter di sini (client-side)
      final response = await http.get(Uri.parse('$baseUrl:5002/reviews'));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];

        // Convert ke List<Review>
        List<Review> allReviews = data
            .map((item) => Review.fromJson(item))
            .toList();

        // Filter: Hanya ambil review yang productId-nya cocok
        return allReviews.where((r) => r.productId == productId).toList();
      } else {
        throw Exception('Gagal load review');
      }
    } catch (e) {
      // Return list kosong jika error agar UI tidak crash, atau throw error
      print("Error fetching reviews: $e");
      return [];
    }
  }

  // Di dalam file api_service.dart

  // --- POST REVIEW (Port 5002) ---
  Future<bool> createReview(
      int productId,
      String reviewText,
      int rating,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl:5002/reviews'),
        // PENTING: Backend pakai Form(...), jadi kirim sebagai Map biasa
        // Jangan di-jsonEncode!
        body: {
          'product_id': productId.toString(),
          'review': reviewText,
          'rating': rating.toString(),
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print("Gagal post review: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error connection: $e");
      return false;
    }
  }

  // --- 4. CART SERVICE (Port 8000) ---
  Future<List<CartItem>> getCart() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl:8000/carts'));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        // PERBAIKAN DI SINI:
        // Backend PHP mengembalikan array di dalam key 'items'
        final List<dynamic> items = jsonResponse['items'] ?? [];

        return items.map((item) => CartItem.fromJson(item)).toList();
      } else {
        print("Gagal ambil cart: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching cart: $e");
      return [];
    }
  }

  // --- HAPUS ITEM CART (Port 8000) ---
  Future<bool> deleteCartItem(int id) async {
    try {
      // PERBAIKAN: Ubah dari http.get ke http.delete
      final response = await http.delete(Uri.parse('$baseUrl:8000/carts/$id'));

      return response.statusCode == 200;
    } catch (e) {
      print("Error delete cart item: $e");
      return false;
    }
  }

  // Update parameter fungsi untuk menerima nama dan harga
  Future<bool> addToCart(
      int productId,
      int quantity,
      String name,
      int price,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl:8000/carts'),
        body: {
          'product_id': productId.toString(),
          'quantity': quantity.toString(),
          // Kirim data tambahan ini
          'name': name,
          'price': price.toString(),
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error add to cart: $e");
      return false;
    }
  }

}