import 'package:flutter/material.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/core/utils/currency_formatter.dart';
import 'package:intl/intl.dart';

class ServiceBookingCard extends StatelessWidget {
  final ServiceBooking booking;
  final Function(ServiceStatus) onStatusChanged;
  final VoidCallback onDelete;

  const ServiceBookingCard({
    super.key,
    required this.booking,
    required this.onStatusChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with customer info and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.customerName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        booking.customerPhone,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (booking.customerEmail.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(
                          booking.customerEmail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(booking.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _getStatusLabel(booking.status),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(booking.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(booking.totalAmount),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Service details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.room_service_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        booking.serviceType?.name ?? 'Unknown',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('MMM dd, yyyy - hh:mm a').format(booking.eventDate),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.group_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${booking.numberOfParticipants} participants',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Actions
            Row(
              children: [
                // Status change dropdown
                if (booking.status != ServiceStatus.completed && 
                    booking.status != ServiceStatus.cancelled) ...[
                  Expanded(
                    child: DropdownButtonFormField<ServiceStatus>(
                      value: booking.status,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: _getAvailableStatuses(booking.status).map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(_getStatusLabel(status)),
                        );
                      }).toList(),
                      onChanged: (newStatus) {
                        if (newStatus != null && newStatus != booking.status) {
                          onStatusChanged(newStatus);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                
                // Delete button
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  tooltip: 'Delete booking',
                ),
                
                // More details button
                IconButton(
                  onPressed: () => _showBookingDetails(context),
                  icon: const Icon(Icons.info_outline),
                  tooltip: 'View details',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.pending:
        return Colors.orange;
      case ServiceStatus.confirmed:
        return Colors.blue;
      case ServiceStatus.inProgress:
        return Colors.purple;
      case ServiceStatus.completed:
        return Colors.green;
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

  List<ServiceStatus> _getAvailableStatuses(ServiceStatus currentStatus) {
    switch (currentStatus) {
      case ServiceStatus.pending:
        return [
          ServiceStatus.pending,
          ServiceStatus.confirmed,
          ServiceStatus.cancelled,
        ];
      case ServiceStatus.confirmed:
        return [
          ServiceStatus.confirmed,
          ServiceStatus.inProgress,
          ServiceStatus.cancelled,
        ];
      case ServiceStatus.inProgress:
        return [
          ServiceStatus.inProgress,
          ServiceStatus.completed,
          ServiceStatus.cancelled,
        ];
      case ServiceStatus.completed:
      case ServiceStatus.cancelled:
        return [currentStatus]; // No changes allowed
    }
  }

  void _showBookingDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Booking Details - ${booking.customerName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Service Type', booking.serviceType?.name ?? 'Unknown'),
              _buildDetailRow('Event Date', DateFormat('MMM dd, yyyy - hh:mm a').format(booking.eventDate)),
              _buildDetailRow('Participants', booking.numberOfParticipants.toString()),
              _buildDetailRow('Total Amount', CurrencyFormatter.format(booking.totalAmount)),
              _buildDetailRow('Booking Date', DateFormat('MMM dd, yyyy - hh:mm a').format(booking.bookingDate)),
              _buildDetailRow('Status', _getStatusLabel(booking.status)),
              
              if (booking.serviceDetails.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Service Details:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    booking.serviceDetails.toString(),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}