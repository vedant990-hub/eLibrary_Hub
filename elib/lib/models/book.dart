/// Model representing a book in the library catalog.
class Book {
  final String id;
  final String title;
  final String author;
  final String? isbn;
  final String category;
  final String? description;
  final String? coverUrl;
  final int totalCopies;
  final int availableCopies;
  final String? shelfLocation;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.isbn,
    required this.category,
    this.description,
    this.coverUrl,
    required this.totalCopies,
    required this.availableCopies,
    this.shelfLocation,
  });

  bool get isAvailable => availableCopies > 0;

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as String,
      title: map['title'] as String,
      author: map['author'] as String,
      isbn: map['isbn'] as String?,
      category: map['category'] as String,
      description: map['description'] as String?,
      coverUrl: map['coverUrl'] as String?,
      totalCopies: map['totalCopies'] as int? ?? 1,
      availableCopies: map['availableCopies'] as int? ?? 1,
      shelfLocation: map['shelfLocation'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'description': description,
      'coverUrl': coverUrl,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'shelfLocation': shelfLocation,
    };
  }
}
