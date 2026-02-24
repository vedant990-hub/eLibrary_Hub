import '../models/book.dart';
import '../models/borrowing.dart';
import '../models/reservation.dart';
import 'wallet_service.dart';

/// Service for library operations. Now integrates with Firebase and WalletService.
/// Replace with Firebase/Firestore integration when backend is ready.
class LibraryService {
  static final LibraryService _instance = LibraryService._internal();
  factory LibraryService() => _instance;
  LibraryService._internal();

  final WalletService _walletService = WalletService();

  final List<Book> _books = _mockBooks;
  final List<Reservation> _reservations = _mockReservations;
  final List<Borrowing> _borrowings = _mockBorrowings;

  List<Book> getAllBooks() => List.unmodifiable(_books);

  List<Book> searchBooks(String query) {
    if (query.trim().isEmpty) return getAllBooks();
    final lower = query.toLowerCase();
    return _books
        .where((b) =>
            b.title.toLowerCase().contains(lower) ||
            b.author.toLowerCase().contains(lower) ||
            b.category.toLowerCase().contains(lower))
        .toList();
  }

  List<Book> getBooksByCategory(String category) {
    if (category == 'All') return getAllBooks();
    return _books.where((b) => b.category == category).toList();
  }

  List<String> getCategories() {
    return ['All', ..._books.map((b) => b.category).toSet().toList()..sort()];
  }

  Book? getBookById(String id) {
    try {
      return _books.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Reservation> getMyReservations() => List.unmodifiable(_reservations);

  List<Borrowing> getMyBorrowings() => List.unmodifiable(_borrowings);

  /// Borrow a book with wallet integration
  Future<String> borrowBook(String userId, Book book) async {
    try {
      // Check if user can borrow (wallet balance)
      final canBorrow = await _walletService.canBorrowBook(userId);
      if (!canBorrow) {
        throw Exception('Insufficient wallet balance for security deposit');
      }

      // Check book availability
      if (!book.isAvailable) {
        throw Exception('Book is not available for borrowing');
      }

      // Process borrowing through wallet service
      final borrowingId = await _walletService.borrowBook(
        userId: userId,
        bookId: book.id,
        bookTitle: book.title,
        bookAuthor: book.author,
      );

      // Update local book availability (in real app, this would be in Firestore)
      // For now, we'll keep the mock data approach

      return borrowingId;
    } catch (e) {
      throw Exception('Failed to borrow book: $e');
    }
  }

  /// Return a book with fine calculation and deposit refund
  Future<void> returnBook(String borrowingId) async {
    try {
      await _walletService.returnBook(borrowingId);
      // In real implementation, update book availability in Firestore
    } catch (e) {
      throw Exception('Failed to return book: $e');
    }
  }

  void reserveBook(Book book) {
    _reservations.add(Reservation(
      id: 'res-${DateTime.now().millisecondsSinceEpoch}',
      bookId: book.id,
      bookTitle: book.title,
      bookAuthor: book.author,
      reservedAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 3)),
      status: ReservationStatus.pending,
    ));
  }

  void cancelReservation(String reservationId) {
    _reservations.removeWhere((r) => r.id == reservationId);
  }

  bool isReserved(String bookId) {
    return _reservations.any((r) =>
        r.bookId == bookId &&
        (r.status == ReservationStatus.pending || r.status == ReservationStatus.ready));
  }

  /// Get wallet service instance for direct access
  WalletService get walletService => _walletService;
}

final List<Book> _mockBooks = [
  const Book(
    id: '1',
    title: 'To Kill a Mockingbird',
    author: 'Harper Lee',
    category: 'Fiction',
    description:
        'A novel about racial injustice and moral growth in the American South.',
    totalCopies: 5,
    availableCopies: 2,
    shelfLocation: 'F-L-101',
  ),
  const Book(
    id: '2',
    title: '1984',
    author: 'George Orwell',
    category: 'Fiction',
    description: 'A dystopian social science fiction novel.',
    totalCopies: 4,
    availableCopies: 0,
    shelfLocation: 'F-O-102',
  ),
  const Book(
    id: '3',
    title: 'Clean Code',
    author: 'Robert C. Martin',
    category: 'Technology',
    description: 'A handbook of agile software craftsmanship.',
    totalCopies: 3,
    availableCopies: 1,
    shelfLocation: 'T-M-201',
  ),
  const Book(
    id: '4',
    title: 'The Great Gatsby',
    author: 'F. Scott Fitzgerald',
    category: 'Fiction',
    description: 'A story of decadence and excess in the Jazz Age.',
    totalCopies: 6,
    availableCopies: 4,
    shelfLocation: 'F-F-103',
  ),
  const Book(
    id: '5',
    title: 'Introduction to Algorithms',
    author: 'Thomas H. Cormen',
    category: 'Technology',
    description: 'Comprehensive algorithms textbook.',
    totalCopies: 2,
    availableCopies: 1,
    shelfLocation: 'T-C-202',
  ),
  const Book(
    id: '6',
    title: 'Pride and Prejudice',
    author: 'Jane Austen',
    category: 'Romance',
    description: 'A romantic novel of manners.',
    totalCopies: 5,
    availableCopies: 3,
    shelfLocation: 'R-A-301',
  ),
  const Book(
    id: '7',
    title: 'Sapiens',
    author: 'Yuval Noah Harari',
    category: 'History',
    description: 'A brief history of humankind.',
    totalCopies: 4,
    availableCopies: 2,
    shelfLocation: 'H-H-401',
  ),
  const Book(
    id: '8',
    title: 'Atomic Habits',
    author: 'James Clear',
    category: 'Self-Help',
    description: 'Tiny changes, remarkable results.',
    totalCopies: 3,
    availableCopies: 0,
    shelfLocation: 'S-C-501',
  ),
];

final List<Reservation> _mockReservations = [
  Reservation(
    id: 'res-1',
    bookId: '2',
    bookTitle: '1984',
    bookAuthor: 'George Orwell',
    reservedAt: DateTime.now().subtract(const Duration(hours: 2)),
    expiresAt: DateTime.now().add(const Duration(days: 1)),
    status: ReservationStatus.pending,
  ),
  Reservation(
    id: 'res-2',
    bookId: '8',
    bookTitle: 'Atomic Habits',
    bookAuthor: 'James Clear',
    reservedAt: DateTime.now().subtract(const Duration(days: 1)),
    expiresAt: DateTime.now().add(const Duration(days: 2)),
    status: ReservationStatus.ready,
  ),
];

final List<Borrowing> _mockBorrowings = [
  Borrowing(
    id: 'borrow-1',
    userId: 'user-1', // Mock user ID
    bookId: '1',
    bookTitle: 'To Kill a Mockingbird',
    bookAuthor: 'Harper Lee',
    borrowedAt: DateTime.now().subtract(const Duration(days: 10)),
    dueDate: DateTime.now().add(const Duration(days: 4)),
    status: BorrowingStatus.active,
  ),
  Borrowing(
    id: 'borrow-2',
    userId: 'user-1', // Mock user ID
    bookId: '4',
    bookTitle: 'The Great Gatsby',
    bookAuthor: 'F. Scott Fitzgerald',
    borrowedAt: DateTime.now().subtract(const Duration(days: 18)),
    dueDate: DateTime.now().subtract(const Duration(days: 2)),
    status: BorrowingStatus.active,
  ),
];
