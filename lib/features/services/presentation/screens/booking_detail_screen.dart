import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/features/services/models/staff_models.dart';
import 'package:groovevie_business/features/services/providers/service_provider.dart';
import 'package:groovevie_business/features/services/providers/staff_provider.dart';
import 'package:groovevie_business/core/utils/currency_formatter.dart';

class BookingDetailScreen extends ConsumerWidget {
  final ServiceBooking booking;

  const BookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffListAsync = ref.watch(staffListProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          PopupMenuButton<ServiceStatus>(
            onSelected: (status) {
              ref.read(serviceBookingsProvider.notifier)
                  .updateBookingStatus(booking.id, status);
              Navigator.pop(context);
            },
            itemBuilder: (context) => ServiceStatus.values
                .map((status) => PopupMenuItem(
                      value: status,
                      child: Text(_getStatusLabel(status)),
                    ))
                .toList(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Information
            _SectionCard(
              title: 'Customer Information',
              icon: Ionicons.person_outline,
              child: Column(
                children: [
                  _InfoRow('Name', booking.customerName),
                  _InfoRow('Phone', booking.customerPhone),
                  _InfoRow('Email', booking.customerEmail),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Booking Information
            _SectionCard(
              title: 'Booking Information',
              icon: Ionicons.calendar_outline,
              child: Column(
                children: [
                  _InfoRow('Service Type', booking.serviceType != null 
                      ? _getServiceTypeLabel(booking.serviceType!) 
                      : 'Unknown Service Type'),
                  _InfoRow('Status', _getStatusLabel(booking.status)),
                  _InfoRow('Event Date', '${booking.eventDate.day}/${booking.eventDate.month}/${booking.eventDate.year}'),
                  _InfoRow('Participants', '${booking.numberOfParticipants} people'),
                  _InfoRow('Total Amount', CurrencyFormatter.format(booking.totalAmount)),
                  if (booking.createdAt != null)
                    _InfoRow('Booking Date', '${booking.createdAt!.day}/${booking.createdAt!.month}/${booking.createdAt!.year}'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Referrer Commission Information
            if (booking.referrerStaffId != null)
              staffListAsync.when(
                data: (staffList) {
                  final referrer = staffList.firstWhere(
                    (s) => s.id == booking.referrerStaffId,
                    orElse: () => Staff(
                      id: '',
                      businessId: '',
                      name: 'Unknown Staff',
                      role: '',
                      commissionRate: 0,
                      isActive: false,
                    ),
                  );
                  
                  return Column(
                    children: [
                      _SectionCard(
                        title: 'Referrer Commission',
                        icon: Ionicons.cash_outline,
                        child: Column(
                          children: [
                            _InfoRow('Referred By', referrer.name),
                            _InfoRow('Commission Rate', '${referrer.commissionRate}%'),
                            _InfoRow('Commission Amount', 
                                CurrencyFormatter.format(booking.referrerCommissionAmount ?? 0)),
                            _InfoRow('Commission Status', 
                                booking.referrerCommissionPaid == true ? 'Paid' : 'Pending'),
                            if (booking.referrerCommissionPaidAt != null)
                              _InfoRow('Paid On', 
                                  '${booking.referrerCommissionPaidAt!.day}/${booking.referrerCommissionPaidAt!.month}/${booking.referrerCommissionPaidAt!.year}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),

            // Service Details
            if (booking.serviceType == ServiceType.roomBooking)
              _RoomBookingDetails(details: RoomBookingDetails.fromJson(booking.serviceDetails))
            else if (booking.serviceType == ServiceType.partyBooking)
              _PartyBookingDetails(details: PartyBookingDetails.fromJson(booking.serviceDetails)),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                if (booking.status == ServiceStatus.pending) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(serviceBookingsProvider.notifier)
                            .updateBookingStatus(booking.id, ServiceStatus.confirmed);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Ionicons.checkmark),
                      label: const Text('Confirm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(serviceBookingsProvider.notifier)
                            .updateBookingStatus(booking.id, ServiceStatus.cancelled);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Ionicons.close),
                      label: const Text('Cancel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
                if (booking.status == ServiceStatus.confirmed) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(serviceBookingsProvider.notifier)
                            .updateBookingStatus(booking.id, ServiceStatus.inProgress);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Ionicons.play),
                      label: const Text('Start Service'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
                if (booking.status == ServiceStatus.inProgress) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(serviceBookingsProvider.notifier)
                            .updateBookingStatus(booking.id, ServiceStatus.completed);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Ionicons.checkmark_circle),
                      label: const Text('Complete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getServiceTypeLabel(ServiceType type) {
    switch (type) {
      case ServiceType.roomBooking:
        return 'Room Booking';
      case ServiceType.partyBooking:
        return 'Party Booking';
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
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.black),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomBookingDetails extends StatelessWidget {
  final RoomBookingDetails details;

  const _RoomBookingDetails({required this.details});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Room Details',
      icon: Ionicons.bed_outline,
      child: Column(
        children: [
          _InfoRow('Room Type', details.roomType),
          _InfoRow('Price per Hour', CurrencyFormatter.format(details.pricePerHour)),
          _InfoRow('Duration', '${details.durationHours} hours'),
          _InfoRow('Start Time', '${details.startTime.hour}:${details.startTime.minute.toString().padLeft(2, '0')}'),
          _InfoRow('End Time', '${details.endTime.hour}:${details.endTime.minute.toString().padLeft(2, '0')}'),
          if (details.specialRequests != null && details.specialRequests!.isNotEmpty)
            _InfoRow('Special Requests', details.specialRequests!),
        ],
      ),
    );
  }
}

class _PartyBookingDetails extends StatelessWidget {
  final PartyBookingDetails details;

  const _PartyBookingDetails({required this.details});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionCard(
          title: 'Party Details',
          icon: Ionicons.musical_notes_outline,
          child: Column(
            children: [
              _InfoRow('Party Time', '${details.partyTime.hour}:${details.partyTime.minute.toString().padLeft(2, '0')}'),
              if (details.specialRequests != null && details.specialRequests!.isNotEmpty)
                _InfoRow('Special Requests', details.specialRequests!),
            ],
          ),
        ),
        
        if (details.drinks.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Drinks',
            icon: Ionicons.wine_outline,
            child: Column(
              children: details.drinks.map((drink) => 
                _InfoRow('${drink.name} (${drink.category.name})', 
                        '${drink.quantity}x ${CurrencyFormatter.format(drink.unitPrice)} = ${CurrencyFormatter.format(drink.totalPrice)}')
              ).toList(),
            ),
          ),
        ],

        if (details.food.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Food',
            icon: Ionicons.restaurant_outline,
            child: Column(
              children: details.food.map((food) => 
                _InfoRow(food.name, 
                        '${food.quantity}x ${CurrencyFormatter.format(food.unitPrice)} = ${CurrencyFormatter.format(food.totalPrice)}')
              ).toList(),
            ),
          ),
        ],

        if (details.performers.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Performers',
            icon: Ionicons.people_outline,
            child: Column(
              children: details.performers.map((performer) => 
                _InfoRow('${performer.name} (${performer.type.name})', 
                        '${performer.quantity}x ${CurrencyFormatter.format(performer.unitPrice)} = ${CurrencyFormatter.format(performer.totalPrice)}')
              ).toList(),
            ),
          ),
        ],

        if (details.dj != null) ...[
          const SizedBox(height: 16),
          _SectionCard(
            title: 'DJ Service',
            icon: Ionicons.disc_outline,
            child: Column(
              children: [
                _InfoRow(details.dj!.name, 
                        '${details.dj!.durationHours}h x ${CurrencyFormatter.format(details.dj!.unitPrice)} = ${CurrencyFormatter.format(details.dj!.totalPrice)}'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}