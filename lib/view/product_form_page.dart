import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../model/product_model.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product; // null = tambah, ada = edit

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isLoading = false;

  // ===== WARNA COKLAT =====
  static const Color brownPrimary = Color(0xFF8D6E63);
  static const Color brownSoft = Color(0xFFD7CCC8);
  static const Color brownBg = Color(0xFFEFEBE9);

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _descController.text = widget.product!.description;
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final productData = Product(
      id: widget.product?.id,
      name: _nameController.text,
      price: int.parse(_priceController.text),
      description: _descController.text,
    );

    bool success;
    if (widget.product == null) {
      success = await _apiService.createProduct(productData);
    } else {
      success = await _apiService.updateProduct(
        widget.product!.id!,
        productData,
      );
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? "Produk berhasil disimpan!" : "Gagal menyimpan produk",
        ),
        backgroundColor: success ? brownPrimary : Colors.redAccent,
      ),
    );

    if (success) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      backgroundColor: brownBg,
      appBar: AppBar(
        backgroundColor: brownPrimary,
        foregroundColor: Colors.white,
        title: Text(isEdit ? "Edit Produk" : "Tambah Produk"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          color: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.shopping_bag,
                    size: 70,
                    color: brownPrimary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEdit ? "Perbarui Produk" : "Produk Baru",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Nama Produk
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration(
                      "Nama Produk",
                      Icons.inventory,
                    ),
                    validator: (value) =>
                    value!.isEmpty ? "Nama produk wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Harga
                  TextFormField(
                    controller: _priceController,
                    decoration: _inputDecoration(
                      "Harga (Rp)",
                      Icons.attach_money,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                    value!.isEmpty ? "Harga wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Deskripsi
                  TextFormField(
                    controller: _descController,
                    decoration: _inputDecoration(
                      "Deskripsi Produk",
                      Icons.description,
                    ),
                    maxLines: 3,
                    validator: (value) =>
                    value!.isEmpty ? "Deskripsi wajib diisi" : null,
                  ),
                  const SizedBox(height: 30),

                  // Tombol Simpan
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brownPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : Text(
                        isEdit ? "Update Produk" : "Simpan Produk",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: brownPrimary),
      filled: true,
      fillColor: brownSoft.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
