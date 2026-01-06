import 'package:flutter/material.dart';

import '../api/api_service.dart';
import '../model/product_model.dart';
import '../model/review_model.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final ApiService apiService = ApiService();
  late Future<List<Review>> futureReviews;

  final TextEditingController reviewController = TextEditingController();
  int selectedRating = 5;

  // ===== WARNA COKLAT =====
  static const Color brownPrimary = Color(0xFF8D6E63);
  static const Color brownSoft = Color(0xFFD7CCC8);
  static const Color brownBg = Color(0xFFEFEBE9);

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  void _loadReviews() {
    if (widget.product.id != null) {
      setState(() {
        futureReviews = apiService.getReviewsByProductId(widget.product.id!);
      });
    } else {
      futureReviews = Future.value([]);
    }
  }

  void _showReviewDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: brownBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                "Tulis Ulasan",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // RATING
                  Row(
                    children: [
                      const Text("Rating"),
                      const SizedBox(width: 12),
                      DropdownButton<int>(
                        value: selectedRating,
                        items: [1, 2, 3, 4, 5].map((value) {
                          return DropdownMenuItem<int>(
                            value: value,
                            child: Row(
                              children: [
                                Text(value.toString()),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setStateDialog(() {
                            selectedRating = newValue!;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // TEXT REVIEW
                  TextField(
                    controller: reviewController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Pendapat kamu",
                      hintText: "Barangnya bagus banget ✨",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brownPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    if (reviewController.text.isEmpty) return;

                    bool success = await apiService.createReview(
                      widget.product.id!,
                      reviewController.text,
                      selectedRating,
                    );

                    Navigator.pop(context);

                    if (success) {
                      reviewController.clear();
                      selectedRating = 5;
                      _loadReviews();

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Ulasan berhasil dikirim"),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Gagal mengirim ulasan"),
                        ),
                      );
                    }
                  },
                  child: const Text("Kirim"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brownBg,
      appBar: AppBar(
        title: Text(widget.product.name),
        backgroundColor: brownPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: brownSoft,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: const Icon(
                Icons.image,
                size: 90,
                color: brownPrimary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Rp ${widget.product.price}",
                    style: const TextStyle(
                      fontSize: 20,
                      color: brownPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.product.description,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Text(
                "Ulasan Pembeli",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            FutureBuilder<List<Review>>(
              future: futureReviews,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text("Belum ada ulasan"),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final review = snapshot.data![index];
                    return Card(
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: brownSoft,
                          child: Text(
                            "${review.rating}⭐",
                            style: const TextStyle(color: brownPrimary),
                          ),
                        ),
                        title: Text(
                          "Rating ${review.rating}/5",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(review.reviewText),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 90),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showReviewDialog,
        backgroundColor: brownPrimary,
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text(
          "Tulis Review",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
