import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/providers/services_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/service_booking_card.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';

class ServiceBookingsScreen extends ConsumerWidget {
  const ServiceBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsState = ref.watch(serviceBookingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Bookings'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
      ),
      body: bookingsState.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return _buildEmptyState(context);
          }
          
          // Group bookings by status
          final groupedBookings = <ServiceStatus, List<ServiceBooking>>{};
          for (final booking in bookings) {
            if (!groupedBookings.containsKey(booking.status)) {
              groupedBookings[booking.status] = [];
            }
            groupedBookings[booking.status]!.add(booking);
          }
          
          return RefreshIndicator(
            onRefresh: () => ref.refresh(serviceBookingsProvider.future),
            child: DefaultTabController(
              length: ServiceStatus.values.length,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: true,
                    tabs: ServiceStatus.values.map((status) {
                      final count = groupedBookings[status]?.length ?? 0;
                      return Tab(
                        text: '${_getStatusLabel(status)} ($count)',
                      );
                    }).toList(),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: ServiceStatus.values.map((status) {
                        final statusBookings = groupedBookings[status] ?? [];
                        
                        if (statusBookings.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getStatusIcon(status),
                                  size: 48,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No ${_getStatusLabel(status).toLowerCase()} bookings',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: statusBookings.length,
                          itemBuilder: (context, index) {
                            return ServiceBookingCard(
                              booking: statusBookings[index],
                              onStatusChanged: (newStatus) => _updateBookingStatus(
                                ref,
                                statusBookings[index].id,
                                newStatus,
                              ),
                              onDelete: () => _deleteBooking(
                                ref,
                                context,
                                statusBookings[index],
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load bookings',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(serviceBookingsProvider.future),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No Bookings Yet',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Service bookings will appear here when customers make reservations',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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

  IconData _getStatusIcon(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.pending:
        return Icons.schedule_outlined;
      case ServiceStatus.confirmed:
        return Icons.check_circle_outline;
      case ServiceStatus.inProgress:
        return Icons.play_circle_outline;
      case ServiceStatus.completed:
        return Icons.task_alt_outlined;
      case ServiceStatus.cancelled:
        return Icons.cancel_outlined;
    }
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(serviceBookingsProvider.notifier).deleteServiceBooking(booking.id);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting booking: ${e.toString()}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }
}