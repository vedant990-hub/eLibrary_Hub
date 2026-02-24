/// Model representing a book reservation.
class Reservation {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final DateTime reservedAt;
  final DateTime? expiresAt;
  final ReservationStatus status;

  const Reservation({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.reservedAt,
    this.expiresAt,
    this.status = ReservationStatus.pending,
  });

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      bookTitle: map['bookTitle'] as String,
      bookAuthor: map['bookAuthor'] as String,
      reservedAt: DateTime.parse(map['reservedAt'] as String),
      expiresAt: map['expiresAt'] != null
          ? DateTime.parse(map['expiresAt'] as String)
          : null,
      status: ReservationStatus.values.byName(
        map['status'] as String? ?? 'pending',
      ),
    );
  }
}

enum ReservationStatus {
  pending,
  ready,
  collected,
  expired,
  cancelled,
}
