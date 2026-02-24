import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/wallet_service.dart';

/// Screen showing user's wallet balance, transaction history, and top-up functionality.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletService _walletService = WalletService();
  final String _mockUserId = 'user-1'; // In real app, get from auth

  double _balance = 0.0;
  double _fineAmount = 0.0;
  List<WalletTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    setState(() => _isLoading = true);
    try {
      final balance = await _walletService.getWalletBalance(_mockUserId);
      final fine = await _walletService.getFineAmount(_mockUserId);
      final transactions = await _walletService.getTransactionHistory(_mockUserId);

      setState(() {
        _balance = balance;
        _fineAmount = fine;
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading wallet: $e')),
        );
      }
    }
  }

  Future<void> _topUpWallet() async {
    final controller = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Top Up Wallet'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (Rs.)',
            hintText: 'Enter amount to add (max Rs. 1000)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0 && amount <= 1000) {
                Navigator.pop(context, amount);
              } else if (amount != null && amount > 1000) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Maximum top-up amount is Rs. 1000')),
                );
              }
            },
            child: const Text('Top Up'),
          ),
        ],
      ),
    );

    if (amount != null && amount > 0) {
      try {
        await _walletService.topUpWallet(_mockUserId, amount);
        await _loadWalletData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Successfully added Rs. ${amount.toStringAsFixed(2)}')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error topping up: $e')),
          );
        }
      }
    }
  }

  Future<void> _payFine() async {
    if (_fineAmount <= 0) return;

    final payAll = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pay Fine'),
        content: Text('Pay outstanding fine of Rs. ${_fineAmount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pay Fine'),
          ),
        ],
      ),
    );

    if (payAll == true) {
      try {
        await _walletService.payFine(_mockUserId, _fineAmount);
        await _loadWalletData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fine paid successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error paying fine: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wallet'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWalletData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Wallet Balance Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            'Wallet Balance',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Rs. ${_balance.toStringAsFixed(2)}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _topUpWallet,
                            icon: const Icon(Icons.add),
                            label: const Text('Top Up'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Fine Amount Card
                  if (_fineAmount > 0)
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.warning, color: Colors.red.shade700),
                                const SizedBox(width: 8),
                                Text(
                                  'Outstanding Fine',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.red.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rs. ${_fineAmount.toStringAsFixed(2)}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _payFine,
                              icon: const Icon(Icons.payment),
                              label: const Text('Pay Fine'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade700,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Transaction History
                  Text(
                    'Transaction History',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_transactions.isEmpty)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 64,
                            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No transactions yet',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    )
                  else
                    ..._transactions.map((transaction) => _TransactionCard(transaction: transaction)),
                ],
              ),
            ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final WalletTransaction transaction;

  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getTransactionColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getTransactionIcon(),
                color: _getTransactionColor(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description ?? _getTransactionTypeLabel(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _formatDate(transaction.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${transaction.amount >= 0 ? '+' : ''}Rs. ${transaction.amount.toStringAsFixed(2)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: transaction.amount >= 0 ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTransactionColor() {
    switch (transaction.type) {
      case TransactionType.wallet_topup:
      case TransactionType.deposit_refunded:
        return Colors.green.shade700;
      case TransactionType.deposit_deducted:
      case TransactionType.fine_deducted:
      case TransactionType.fine_paid:
        return Colors.red.shade700;
      default:
        return Colors.blue.shade700;
    }
  }

  IconData _getTransactionIcon() {
    switch (transaction.type) {
      case TransactionType.wallet_topup:
        return Icons.add_circle;
      case TransactionType.deposit_deducted:
        return Icons.remove_circle;
      case TransactionType.deposit_refunded:
        return Icons.restore;
      case TransactionType.fine_deducted:
      case TransactionType.fine_paid:
        return Icons.warning;
      default:
        return Icons.receipt;
    }
  }

  String _getTransactionTypeLabel() {
    switch (transaction.type) {
      case TransactionType.wallet_topup:
        return 'Wallet Top-up';
      case TransactionType.deposit_deducted:
        return 'Security Deposit';
      case TransactionType.deposit_refunded:
        return 'Deposit Refund';
      case TransactionType.fine_deducted:
        return 'Fine Charged';
      case TransactionType.fine_paid:
        return 'Fine Payment';
      default:
        return 'Transaction';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}