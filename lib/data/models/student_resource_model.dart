
class StudentResourceModel {
  final String id;
  final String type;
  final String title;
  final String author;
  final String description;
  final String format;
  final String fileSize;
  final int price;
  final double rating;
  final int? sellerId;

  const StudentResourceModel({
    required this.id,
    required this.type,
    required this.title,
    required this.author,
    required this.price,
    this.description = '',
    this.format = '',
    this.fileSize = '',
    this.rating = 0,
    this.sellerId,
  });

  factory StudentResourceModel.fromApi(
      Map<String, dynamic> json,
      ) {
    return StudentResourceModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['category']?.toString() ?? 'Other',
      price: (json['price_pkr'] as num?)?.toInt() ?? 0,
      sellerId: (json['seller_id'] as num?)?.toInt(),

      // These are absent from ListingOut.
      author: '',
      format: '',
      fileSize: '',
      rating: 0,
    );
  }

  int? get listingId => int.tryParse(id);
}
