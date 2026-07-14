class Article {
  final String id;
  final String name;
  final String description;
  final int quantity;
  final String imageUrl;

  Article({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.imageUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'].toString(),
      name: json['title'] ?? '',
      description: json['description']?.toString() ?? '',
      quantity: json['stock'] ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
    );
  }
}
