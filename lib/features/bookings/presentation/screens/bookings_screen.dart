import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/services/providers/services_provider.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/core/widgets/error_view.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:groovevie_business/core/utils/currency_formatter.dart';

// Filter enum for bookings
enum BookingFilter { all, pending, confirmed, inProgress, completed }

// Provider for booking filter
final bookingFilterProvider = StateProvider<BookingFilter>((ref) => BookingFilter.all);

// Provider for filtered bookings
final filteredBookingsProvider = StreamProvider<List<ServiceBooking>>((ref) {
  final bookingsAsync = ref.watch(serviceBookingsProvider);
  final filter = ref.watch(bookingFilterProvider);
  
  return bookingsAsync.when(
    data: (bookings) {
      // Filter based on selected filter
      switch (filter) {
        case BookingFilter.pending:
          return Stream.value(bookings.where((b) => b.status == ServiceStatus.pending).toList());
        case BookingFilter.confirmed:
          return Stream.value(bookings.where((b) => b.status == ServiceStatus.confirmed).toList());
        case BookingFilter.inProgress:
          return Stream.value(bookings.where((b) => b.status == ServiceStatus.inProgress).toList());
        case BookingFilter.completed:
          return Stream.value(bookings.where((b) => 
            b.status == ServiceStatus.completed || 
            b.status == ServiceStatus.cancelled
          ).toList());
        case BookingFilter.all:
        default:
          return Stream.value(bookings);
      }
    },
    loading: () => Stream.value(<ServiceBooking>[]),
    error: (_, __) => Stream.value(<ServiceBooking>[]),
  );
});

// Provider for booking statistics
final bookingStatsProvider = StreamProvider<BookingStats>((ref) {
  final bookingsAsync = ref.watch(serviceBookingsProvider);
  
  return bookingsAsync.when(
    data: (bookings) {
      final pendingCount = bookings.where((b) => b.status == ServiceStatus.pending).length;
      final confirmedCount = bookings.where((b) => b.status == ServiceStatus.confirmed).length;
      final inProgressCount = bookings.where((b) => b.status == ServiceStatus.inProgress).length;
      final completedCount = bookings.where((b) => 
        b.status == ServiceStatus.completed || 
        b.status == ServiceStatus.cancelled
      ).length;
      
      return Stream.value(BookingStats(
        pending: pendingCount,
        confirmed: confirmedCount,
        inProgress: inProgressCount,
        completed: completedCount,
        total: bookings.length,
      ));
    },
    loading: () => Stream.value(BookingStats.empty()),
    error: (_, __) => Stream.value(BookingStats.empty()),
  );
});

class BookingStats {
  final int pending;
  final int confirmed;
  final int inProgress;
  final int completed;
  final int total;

  BookingStats({
    required this.pending,
    required this.confirmed,
    required this.inProgress,
    required this.completed,
    required this.total,
  });

  factory BookingStats.empty() {
    return BookingStats(
      pending: 0,
      confirmed: 0,
      inProgress: 0,
      completed: 0,
      total: 0,
    );
  }
}

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredBookingsAsync = ref.watch(filteredBookingsProvider);
    final statsAsync = ref.watch(bookingStatsProvider);
    final currentFilter = ref.watch(bookingFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          // Stats badge for pending bookings
          statsAsync.when(
            data: (stats) => stats.pending > 0
                ? Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${stats.pending} Pending',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    isSelected: currentFilter == BookingFilter.all,
                    onTap: () => ref.read(bookingFilterProvider.notifier).state = BookingFilter.all,
                    count: statsAsync.value?.total,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Pending',
                    isSelected: currentFilter == BookingFilter.pending,
                    onTap: () => ref.read(bookingFilterProvider.notifier).state = BookingFilter.pending,
                    count: statsAsync.value?.pending,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Confirmed',
                    isSelected: currentFilter == BookingFilter.confirmed,
                    onTap: () => ref.read(bookingFilterProvider.notifier).state = BookingFilter.confirmed,
                    count: statsAsync.value?.confirmed,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'In Progress',
                    isSelected: currentFilter == BookingFilter.inProgress,
                    onTap: () => ref.read(bookingFilterProvider.notifier).state = BookingFilter.inProgress,
                    count: statsAsync.value?.inProgress,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Completed',
                    isSelected: currentFilter == BookingFilter.completed,
                    onTap: () => ref.read(bookingFilterProvider.notifier).state = BookingFilter.completed,
                    count: statsAsync.value?.completed,
                    color: Colors.grey[600]!,
                  ),
                ],
              ),
            ),
          ),

          // Bookings List
          Expanded(
            child: filteredBookingsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                ),
              ),
              error: (error, stack) => ErrorView(
                error: error,
                stackTrace: stack,
                onRetry: () => ref.invalidate(serviceBookingsProvider),
              ),
              data: (bookings) {
                if (bookings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.calendar, size: 24, color: Colors.black),
                        const SizedBox(height: 14),
                        Text(
                          _getEmptyMessage(currentFilter),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Bookings will appear here in real-time',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(serviceBookingsProvider.future),
                  color: Colors.black,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      final booking = bookings[index];
                      return _BookingCard(
                        booking: booking,
                        onStatusChanged: (newStatus) => _updateBookingStatus(
                          ref,
                          booking.id,
                          newStatus,
                        ),
                        onDelete: () => _deleteBooking(
                          ref,
                          context,
                          booking,
                        ),
                        showActions: _shouldShowActions(currentFilter, booking.status),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getEmptyMessage(BookingFilter filter) {
    switch (filter) {
      case BookingFilter.pending:
        return 'No pending bookings';
      case BookingFilter.confirmed:
        return 'No confirmed bookings';
      case BookingFilter.inProgress:
        return 'No bookings in progress';
      case BookingFilter.completed:
        return 'No completed bookings';
      case BookingFilter.all:
      default:
        return 'No bookings yet';
    }
  }

  bool _shouldShowActions(BookingFilter filter, ServiceStatus status) {
    // Show actions for pending, confirmed, and in progress bookings
    return filter == BookingFilter.pending || 
           filter == BookingFilter.confirmed || 
           filter == BookingFilter.inProgress ||
           (filter == BookingFilter.all && 
            (status == ServiceStatus.pending || 
             status == ServiceStatus.confirmed || 
             status == ServiceStatus.inProgress));
  }

  Future<void> _updateBookingStatus(
    WidgetRef ref,
    String bookingId,
    ServiceStatus newStatus,
  ) async {
    try {
      await ref.read(serviceBookingsProvider.notifier).updateBookingStatus(
        bookingId,
        newStatus,
      );
    } catch (e) {
      // Handle error - could show a snackbar
    }
  }

  Future<void> _deleteBooking(
    WidgetRef ref,
    BuildContext context,
    ServiceBooking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Booking'),
        content: Text(
          'Are you sure you want to delete the booking for ${booking.customerName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(serviceBookingsProvider.notifier).deleteServiceBooking(booking.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting booking: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int? count;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.count,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? Colors.black;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : chipColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : chipColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    color: isSelected ? chipColor : Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final ServiceBooking booking;
  final Function(ServiceStatus) onStatusChanged;
  final VoidCallback onDelete;
  final bool showActions;

  const _BookingCard({
    required this.booking,
    required this.onStatusChanged,
    required this.onDelete,
    this.showActions = true,
  });

  Color _getStatusColor(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.pending:
        return Colors.grey[400]!;
      case ServiceStatus.confirmed:
        return Colors.grey[600]!;
      case ServiceStatus.inProgress:
        return Colors.grey[800]!;
      case ServiceStatus.completed:
        return Colors.black;
      case ServiceStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStatusLabel(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.pending:
        return 'Pending';
      case ServiceStatus.confirmed:
        return 'Confirmed';
      case ServiceStatus.inProgress:
        return 'In Progress';
      case ServiceStatus.completed:
        return 'Completed';
      case ServiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  Widget? _buildActionButton(BuildContext context, WidgetRef ref) {
    switch (booking.status) {
      case ServiceStatus.pending:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => onStatusChanged(ServiceStatus.confirmed),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Confirm',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () => onStatusChanged(ServiceStatus.cancelled),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        );
      
      case ServiceStatus.confirmed:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => onStatusChanged(ServiceStatus.inProgress),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Start',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      
      case ServiceStatus.inProgress:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => onStatusChanged(ServiceStatus.completed),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Mark as Completed',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = _getStatusColor(booking.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to booking detail screen if needed
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _getStatusLabel(booking.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Time
                  Text(
                    timeago.format(booking.bookingDate),
                    style: const TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Customer Name
              Row(
                children: [
                  const Icon(Ionicons.person, size: 16, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    booking.customerName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Event Date
              Row(
                children: [
                  const Icon(Ionicons.calendar, size: 16, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    '${booking.eventDate.day}/${booking.eventDate.month}/${booking.eventDate.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Total Amount and Participants
              Row(
                children: [
                  const Icon(Ionicons.cash, size: 12, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.format(booking.totalAmount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // Participants
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${booking.numberOfParticipants} people',
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Contact Info
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Ionicons.call, size: 14, color: Colors.black),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.customerPhone,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Ionicons.mail, size: 14, color: Colors.black),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.customerEmail,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Action Button
              if (showActions && _buildActionButton(context, ref) != null) ...[
                const SizedBox(height: 10),
                _buildActionButton(context, ref)!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}