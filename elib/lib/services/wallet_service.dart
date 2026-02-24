import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';
import '../models/borrowing.dart';

/// Frontend-only service for managing user wallets, fines, and transactions.
/// Handles security deposits, fine calculations, and reminder logic.
/// All data is stored locally using SharedPreferences.
class WalletService {
  static const double SECURITY_DEPOSIT = 50.0;
  static const double FINE_PER_DAY = 10.0;
  static const int BORROWING_PERIOD_DAYS = 7;

  static const String _walletBalanceKey = 'wallet_balance';
  static const String _fineAmountKey = 'fine_amount';
  static const String _transactionsKey = 'transactions';
  static const String _borrowingsKey = 'borrowings';

  // Singleton pattern for consistent data access
  static final WalletService _instance = WalletService._internal();
  factory WalletService() => _instance;
  WalletService._internal();

  SharedPreferences? _prefs;
  bool _isInitialized = false;

  /// Initialize the service
  Future<void> initialize() async {
    if (!_isInitialized) {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
    }
  }

  /// Get user's wallet balance
  Future<double> getWalletBalance(String userId) async {
    await _ensureInitialized();
    final key = '${WalletService._walletBalanceKey}_$userId';
    return _prefs!.getDouble(key) ?? 100.0; // Start with $100 for demo
  }

  /// Get user's total fine amount
  Future<double> getFineAmount(String userId) async {
    await _ensureInitialized();
    final key = '${WalletService._fineAmountKey}_$userId';
    return _prefs!.getDouble(key) ?? 0.0;
  }

  /// Top up wallet balance
  Future<void> topUpWallet(String userId, double amount) async {
    if (amount <= 0) throw Exception('Top-up amount must be positive');
    if (amount > 1000) throw Exception('Top-up amount cannot exceed Rs. 1000');

    await _ensureInitialized();
    final balanceKey = '${WalletService._walletBalanceKey}_$userId';
    final currentBalance = _prefs!.getDouble(balanceKey) ?? 100.0;

    await _prefs!.setDouble(balanceKey, currentBalance + amount);

    // Add transaction record
    await _addTransaction(WalletTransaction(
      id: 'topup-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      type: TransactionType.wallet_topup,
      amount: amount,
      timestamp: DateTime.now(),
      description: 'Wallet top-up',
    ));
  }

  /// Process book borrowing with security deposit
  Future<String> borrowBook({
    required String userId,
    required String bookId,
    required String bookTitle,
    required String bookAuthor,
  }) async {
    await _ensureInitialized();

    final balance = await getWalletBalance(userId);
    if (balance < SECURITY_DEPOSIT) {
      throw Exception('Insufficient wallet balance. Required: \$${SECURITY_DEPOSIT.toStringAsFixed(2)}, Available: \$${balance.toStringAsFixed(2)}');
    }

    final borrowingId = 'borrow-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    final dueDate = now.add(const Duration(days: BORROWING_PERIOD_DAYS));

    final borrowing = Borrowing(
      id: borrowingId,
      userId: userId,
      bookId: bookId,
      bookTitle: bookTitle,
      bookAuthor: bookAuthor,
      borrowedAt: now,
      dueDate: dueDate,
      status: BorrowingStatus.active,
    );

    // Deduct security deposit
    final balanceKey = '${WalletService._walletBalanceKey}_$userId';
    await _prefs!.setDouble(balanceKey, balance - SECURITY_DEPOSIT);

    // Save borrowing
    await _saveBorrowing(borrowing);

    // Add transaction record
    await _addTransaction(WalletTransaction(
      id: 'deposit-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      type: TransactionType.deposit_deducted,
      amount: -SECURITY_DEPOSIT,
      timestamp: now,
      description: 'Security deposit for "${bookTitle}"',
      borrowingId: borrowingId,
    ));

    return borrowingId;
  }

  /// Process book return with fine calculation and deposit refund
  Future<void> returnBook(String borrowingId) async {
    await _ensureInitialized();

    final borrowing = await _getBorrowing(borrowingId);
    if (borrowing == null) {
      throw Exception('Borrowing record not found');
    }

    final userId = borrowing.userId;
    final balance = await getWalletBalance(userId);
    final fineAmount = await getFineAmount(userId);

    final now = DateTime.now();
    final fine = calculateFine(borrowing.dueDate);
    final depositRefund = SECURITY_DEPOSIT - fine;

    // Update wallet and fine
    final balanceKey = '${WalletService._walletBalanceKey}_$userId';
    final fineKey = '${WalletService._fineAmountKey}_$userId';

    await _prefs!.setDouble(balanceKey, balance + depositRefund);
    await _prefs!.setDouble(fineKey, fineAmount + fine);

    // Update borrowing status
    final updatedBorrowing = Borrowing(
      id: borrowing.id,
      userId: borrowing.userId,
      bookId: borrowing.bookId,
      bookTitle: borrowing.bookTitle,
      bookAuthor: borrowing.bookAuthor,
      borrowedAt: borrowing.borrowedAt,
      dueDate: borrowing.dueDate,
      status: BorrowingStatus.returned,
    );
    await _saveBorrowing(updatedBorrowing);

    // Add transaction records
    if (fine > 0) {
      await _addTransaction(WalletTransaction(
        id: 'fine-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        type: TransactionType.fine_deducted,
        amount: -fine,
        timestamp: now,
        description: 'Fine for overdue return of "${borrowing.bookTitle}" (${borrowing.overdueDays} days)',
        borrowingId: borrowingId,
      ));
    }

    if (depositRefund > 0) {
      await _addTransaction(WalletTransaction(
        id: 'refund-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        type: TransactionType.deposit_refunded,
        amount: depositRefund,
        timestamp: now,
        description: 'Security deposit refund for "${borrowing.bookTitle}"',
        borrowingId: borrowingId,
      ));
    }
  }

  /// Calculate fine for overdue books
  double calculateFine(DateTime dueDate) {
    final now = DateTime.now();
    if (dueDate.isAfter(now)) return 0.0;

    final overdueDays = now.difference(dueDate).inDays;
    return overdueDays * FINE_PER_DAY;
  }

  /// Get due reminder message based on due date
  String getDueReminderMessage(DateTime dueDate) {
    final now = DateTime.now();
    final daysUntilDue = dueDate.difference(now).inDays;

    if (daysUntilDue < 0) {
      final overdueDays = -daysUntilDue;
      final fine = overdueDays * FINE_PER_DAY;
      return 'Overdue by $overdueDays day${overdueDays == 1 ? '' : 's'}. Fine accumulating: \$${fine.toStringAsFixed(2)}';
    } else if (daysUntilDue <= 2) {
      return 'Due in $daysUntilDue day${daysUntilDue == 1 ? '' : 's'}. Please return soon!';
    } else {
      return 'Due in $daysUntilDue days. Enjoy reading!';
    }
  }

  /// Get user's transaction history
  Future<List<WalletTransaction>> getTransactionHistory(String userId, {int limit = 50}) async {
    await _ensureInitialized();
    final key = '${WalletService._transactionsKey}_$userId';
    final transactionsJson = _prefs!.getStringList(key) ?? [];

    final transactions = transactionsJson
        .map((json) => WalletTransaction.fromMap(jsonDecode(json)))
        .toList();

    // Sort by timestamp (newest first) and limit
    transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return transactions.take(limit).toList();
  }

  /// Get user's active borrowings
  Future<List<Borrowing>> getActiveBorrowings(String userId) async {
    await _ensureInitialized();
    final key = '${WalletService._borrowingsKey}_$userId';
    final borrowingsJson = _prefs!.getStringList(key) ?? [];

    return borrowingsJson
        .map((json) => Borrowing.fromMap(jsonDecode(json)))
        .where((borrowing) => borrowing.status == BorrowingStatus.active)
        .toList();
  }

  /// Pay outstanding fines
  Future<void> payFine(String userId, double amount) async {
    if (amount <= 0) throw Exception('Payment amount must be positive');

    await _ensureInitialized();

    final balance = await getWalletBalance(userId);
    final fineAmount = await getFineAmount(userId);

    if (balance < amount) {
      throw Exception('Insufficient wallet balance for fine payment');
    }

    if (amount > fineAmount) {
      amount = fineAmount; // Don't overpay
    }

    // Update balances
    final balanceKey = '${WalletService._walletBalanceKey}_$userId';
    final fineKey = '${WalletService._fineAmountKey}_$userId';

    await _prefs!.setDouble(balanceKey, balance - amount);
    await _prefs!.setDouble(fineKey, fineAmount - amount);

    // Add transaction record
    await _addTransaction(WalletTransaction(
      id: 'fine-payment-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      type: TransactionType.fine_paid,
      amount: -amount,
      timestamp: DateTime.now(),
      description: 'Fine payment',
    ));
  }

  /// Get borrowing statistics for user
  Future<Map<String, dynamic>> getBorrowingStats(String userId) async {
    final borrowings = await getActiveBorrowings(userId);
    final overdueCount = borrowings.where((b) => b.isOverdue).length;
    final dueSoonCount = borrowings.where((b) => b.daysRemaining <= 2 && !b.isOverdue).length;
    final totalFine = await getFineAmount(userId);

    return {
      'activeBorrowings': borrowings.length,
      'overdueBooks': overdueCount,
      'dueSoonBooks': dueSoonCount,
      'totalFine': totalFine,
    };
  }

  /// Check if user can borrow more books (wallet balance check)
  Future<bool> canBorrowBook(String userId) async {
    final balance = await getWalletBalance(userId);
    return balance >= SECURITY_DEPOSIT;
  }

  /// Ensure SharedPreferences is initialized
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  /// Add a transaction to local storage
  Future<void> _addTransaction(WalletTransaction transaction) async {
    final key = '${WalletService._transactionsKey}_${transaction.userId}';
    final transactionsJson = _prefs!.getStringList(key) ?? [];

    transactionsJson.add(jsonEncode(transaction.toMap()));

    // Keep only last 100 transactions to prevent storage bloat
    if (transactionsJson.length > 100) {
      transactionsJson.removeAt(0);
    }

    await _prefs!.setStringList(key, transactionsJson);
  }

  /// Save a borrowing to local storage
  Future<void> _saveBorrowing(Borrowing borrowing) async {
    final key = '${WalletService._borrowingsKey}_${borrowing.userId}';
    final borrowingsJson = _prefs!.getStringList(key) ?? [];

    // Remove existing borrowing if updating
    borrowingsJson.removeWhere((json) {
      final existing = Borrowing.fromMap(jsonDecode(json));
      return existing.id == borrowing.id;
    });

    borrowingsJson.add(jsonEncode(borrowing.toMap()));
    await _prefs!.setStringList(key, borrowingsJson);
  }

  /// Get a specific borrowing
  Future<Borrowing?> _getBorrowing(String borrowingId) async {
    await _ensureInitialized();

    // We need to search through all users' borrowings since we don't know the userId
    final allKeys = _prefs!.getKeys();
    for (final key in allKeys) {
      if (key.startsWith(WalletService._borrowingsKey)) {
        final borrowingsJson = _prefs!.getStringList(key) ?? [];
        for (final json in borrowingsJson) {
          final borrowing = Borrowing.fromMap(jsonDecode(json));
          if (borrowing.id == borrowingId) {
            return borrowing;
          }
        }
      }
    }
    return null;
  }
}