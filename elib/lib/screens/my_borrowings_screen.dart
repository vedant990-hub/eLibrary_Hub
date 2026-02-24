import 'package:flutter/material.dart';
import '../models/borrowing.dart';
import '../services/library_service.dart';
import '../services/wallet_service.dart';

/// Screen showing user's borrowed books and due dates.
class MyBorrowingsScreen extends StatefulWidget {
  const MyBorrowingsScreen({super.key});

  @override
  State<MyBorrowingsScreen> createState() => _MyBorrowingsScreenState();
}

class _MyBorrowingsScreenState extends State<MyBorrowingsScreen> {
  final LibraryService _library = LibraryService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borrowings = _library.getMyBorrowings();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Borrowings'),
      ),
      body: borrowings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    size: 80,
                    color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active borrowings',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Books you borrow will appear here\nwith due dates',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: borrowings.length,
              itemBuilder: (_, i) {
                final b = borrowings[i];
                return _BorrowingCard(
                  borrowing: b,
                  onReturn: () async {
                    try {
                      await _library.returnBook(b.id);
                      setState(() {}); // Refresh the list
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Book returned successfully'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error returning book: $e'),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                );
              },
            ),
    );
  }
}

class _BorrowingCard extends StatelessWidget {
  final Borrowing borrowing;
  final VoidCallback? onReturn;

  const _BorrowingCard({required this.borrowing, this.onReturn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final walletService = WalletService();
    final reminderMessage = walletService.getDueReminderMessage(borrowing.dueDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: borrowing.isOverdue
          ? Colors.red.shade50
          : borrowing.daysRemaining <= 2
              ? Colors.amber.shade50
              : theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.menu_book_rounded,
                  color: borrowing.isOverdue
                      ? Colors.red.shade700
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        borrowing.bookTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        borrowing.bookAuthor,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (borrowing.isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Overdue',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: borrowing.isOverdue
                    ? Colors.red.shade100
                    : borrowing.daysRemaining <= 2
                        ? Colors.amber.shade100
                        : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                reminderMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: borrowing.isOverdue
                      ? Colors.red.shade900
                      : borrowing.daysRemaining <= 2
                          ? Colors.amber.shade900
                          : Colors.blue.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DateChip(
                  label: 'Borrowed',
                  date: borrowing.borrowedAt,
                ),
                _DateChip(
                  label: 'Due',
                  date: borrowing.dueDate,
                  isOverdue: borrowing.isOverdue,
                ),
              ],
            ),
            if (!borrowing.isOverdue && borrowing.daysRemaining <= 3) ...[
              const SizedBox(height: 8),
              Text(
                '${borrowing.daysRemaining} days remaining',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.amber.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onReturn,
                icon: const Icon(Icons.keyboard_return),
                label: const Text('Return Book'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final DateTime date;
  final bool isOverdue;

  const _DateChip({
    required this.label,
    required this.date,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          _formatDate(date),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: isOverdue ? Colors.red.shade800 : null,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}
