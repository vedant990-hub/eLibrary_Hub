/// Model representing a wallet transaction.
class WalletTransaction {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final DateTime timestamp;
  final String? description;
  final String? borrowingId;

  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.timestamp,
    this.description,
    this.borrowingId,
  });

  factory WalletTransaction.fromMap(Map<String, dynamic> map) {
    return WalletTransaction(
      id: map['id'] as String,
      userId: map['userId'] as String,
      type: TransactionType.values.byName(map['type'] as String),
      amount: (map['amount'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp'] as String),
      description: map['description'] as String?,
      borrowingId: map['borrowingId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
      'borrowingId': borrowingId,
    };
  }
}

enum TransactionType {
  deposit_deducted,
  deposit_refunded,
  fine_deducted,
  fine_paid,
  wallet_topup,
  wallet_withdrawal,
}