class Article {
  final String title;
  final String? description;
  final String? author;
  final String? sourceName;
  final String? imageUrl;

  Article({
    required this.title,
    this.description,
    this.author,
    this.sourceName,
    this.imageUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final source = json['source'] ?? {};
    return Article(
      title: json['title'] ?? '',
      description: json['description'],
      author: json['author'],
      sourceName: source['name'],
      imageUrl: json['urlToImage'],
    );
  }
}
