class Review {
  final String? id; // Mapping dari '_id' MongoDB
  final int productId;
  final String
  reviewText; // Di JSON kuncinya 'review', di Dart kita sebut 'reviewText' biar jelas
  final int rating;

  Review({
    this.id,
    required this.productId,
    required this.reviewText,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'], // Ambil dari _id string yang sudah kita fix di Python
      productId: json['product_id'],
      reviewText:
      json['review'], // Mapping key 'review' ke variabel 'reviewText'
      rating: json['rating'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId
          .toString(), // Service Python minta Form Data string
      'review': reviewText,
      'rating': rating.toString(),
    };
  }
}