/// Model representing an active book borrowing.
class Borrowing {
  final String id;
  final String userId;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final DateTime borrowedAt;
  final DateTime dueDate;
  final BorrowingStatus status;
  final bool isOverdue;

  const Borrowing({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.borrowedAt,
    required this.dueDate,
    this.status = BorrowingStatus.active,
    this.isOverdue = false,
  });

  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;

  int get overdueDays {
    if (!isOverdue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  factory Borrowing.fromMap(Map<String, dynamic> map) {
    final dueDate = DateTime.parse(map['dueDate'] as String);
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(now) &&
        BorrowingStatus.values.byName(map['status'] as String? ?? 'active') == BorrowingStatus.active;

    return Borrowing(
      id: map['id'] as String,
      userId: map['userId'] as String,
      bookId: map['bookId'] as String,
      bookTitle: map['bookTitle'] as String,
      bookAuthor: map['bookAuthor'] as String,
      borrowedAt: DateTime.parse(map['borrowedAt'] as String),
      dueDate: dueDate,
      status: BorrowingStatus.values.byName(map['status'] as String? ?? 'active'),
      isOverdue: isOverdue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'borrowedAt': borrowedAt.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'status': status.name,
    };
  }
}

enum BorrowingStatus {
  active,
  returned,
  overdue,
}
