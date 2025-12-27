class Book {
  final String id;
  final String title;
  final String author;
  final String thumbnail;
  final int pageCount;
  int currentPage;
  String status;
  final String description;
  int? userId; // optional, for local DB

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.thumbnail,
    required this.pageCount,
    this.currentPage = 0,
    this.status = 'toRead',
    this.description = '',
    this.userId,
  });

  //  This is the factory constructor for API books
  factory Book.fromApi(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] ?? {};
    return Book(
      id: json['id'] ?? '',
      title: volumeInfo['title'] ?? 'Sans titre',
      author: (volumeInfo['authors'] != null && volumeInfo['authors'].isNotEmpty)
          ? volumeInfo['authors'][0]
          : 'Inconnu',
      thumbnail: volumeInfo['imageLinks']?['thumbnail'] ?? '',
      pageCount: volumeInfo['pageCount'] ?? 0,
      description: volumeInfo['description'] ?? 'Aucune description disponible',
      userId: null, // API books are global
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'thumbnail': thumbnail,
      'pageCount': pageCount,
      'currentPage': currentPage,
      'status': status,
      'description': description,
      'user_id': userId,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      title: map['title'],
      author: map['author'],
      thumbnail: map['thumbnail'],
      pageCount: map['pageCount'],
      currentPage: map['currentPage'],
      status: map['status'],
      description: map['description'] ?? '',
      userId: map['user_id'],
    );
  }
}
