import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/library_service.dart';

/// Screen showing user's book reservations.
class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final _library = LibraryService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reservations = _library.getMyReservations();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reservations'),
      ),
      body: reservations.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 80,
                    color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reservations yet',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Discover books and reserve copies\nfrom the catalog',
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
              itemCount: reservations.length,
              itemBuilder: (_, i) {
                final r = reservations[i];
                return _ReservationCard(
                  reservation: r,
                  onCancel: () {
                    setState(() => _library.cancelReservation(r.id));
                  },
                );
              },
            ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final Reservation reservation;
  final VoidCallback onCancel;

  const _ReservationCard({
    required this.reservation,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(reservation.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.bookTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        reservation.bookAuthor,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusLabel(reservation.status),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Reserved ${_formatDate(reservation.reservedAt)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (reservation.expiresAt != null)
              Text(
                'Expires ${_formatDate(reservation.expiresAt!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (reservation.status == ReservationStatus.pending ||
                reservation.status == ReservationStatus.ready) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancel reservation'),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _statusColor(ReservationStatus s) {
    switch (s) {
      case ReservationStatus.pending:
        return Colors.amber.shade700;
      case ReservationStatus.ready:
        return Colors.green.shade700;
      case ReservationStatus.collected:
        return Colors.blue.shade700;
      case ReservationStatus.expired:
        return Colors.grey;
      case ReservationStatus.cancelled:
        return Colors.red.shade700;
    }
  }

  String _statusLabel(ReservationStatus s) {
    switch (s) {
      case ReservationStatus.pending:
        return 'Pending';
      case ReservationStatus.ready:
        return 'Ready for pickup';
      case ReservationStatus.collected:
        return 'Collected';
      case ReservationStatus.expired:
        return 'Expired';
      case ReservationStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}
