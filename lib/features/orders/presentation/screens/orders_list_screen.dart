import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/orders/providers/orders_provider.dart';
import 'package:groovevie_business/features/orders/models/order_models.dart';
import 'package:groovevie_business/features/orders/presentation/screens/order_detail_screen.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:groovevie_business/core/utils/currency_formatter.dart';

class OrdersListScreen extends ConsumerWidget {
  const OrdersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final statsAsync = ref.watch(orderStatsProvider);
    final currentFilter = ref.watch(orderFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          // Stats badge
          statsAsync.when(
            data: (stats) => stats.newOrders > 0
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
                          '${stats.newOrders} New',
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
                    isSelected: currentFilter == OrderFilter.all,
                    onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.all,
                    count: statsAsync.value?.total,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'New',
                    isSelected: currentFilter == OrderFilter.newOrders,
                    onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.newOrders,
                    count: statsAsync.value?.newOrders,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'In Progress',
                    isSelected: currentFilter == OrderFilter.inProgress,
                    onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.inProgress,
                    count: statsAsync.value?.inProgress,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Completed',
                    isSelected: currentFilter == OrderFilter.completed,
                    onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.completed,
                    count: statsAsync.value?.completed,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),

          // Date Filter (only show when 'All' tab is selected)
          if (currentFilter == OrderFilter.all)
            _DateFilterSection(),

          // Orders List
          Expanded(
            child: ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Ionicons.alert_circle, size: 24, color: Colors.black),
                    const SizedBox(height: 14),
                    Text('Error: $error', style: const TextStyle(color: Colors.black)),
                  ],
                ),
              ),
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.receipt, size: 24, color: Colors.black),
                        const SizedBox(height: 14),
                        Text(
                          _getEmptyMessage(currentFilter),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Orders will appear here in real-time',
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _OrderCard(order: order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getEmptyMessage(OrderFilter filter) {
    switch (filter) {
      case OrderFilter.newOrders:
        return 'No new orders';
      case OrderFilter.inProgress:
        return 'No orders in progress';
      case OrderFilter.completed:
        return 'No completed orders';
      case OrderFilter.all:
      default:
        return 'No orders yet';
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

class _OrderCard extends ConsumerWidget {
  final Order order;

  const _OrderCard({required this.order});

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
        return Colors.black;
      case OrderStatus.accepted:
        return Colors.grey[400]!; // Light grey
      case OrderStatus.preparing:
        return Colors.grey[600]!; // Grey
      case OrderStatus.ready:
        return Colors.black;
      case OrderStatus.served:
        return Colors.black;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
        return 'New';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Widget? _buildActionButton(BuildContext context, WidgetRef ref) {
    final orderActions = ref.read(orderActionsProvider);
    final currentFilter = ref.watch(orderFilterProvider);
    
    // Show action buttons in the "In Progress" tab for accepted, preparing, and ready orders
    if (currentFilter != OrderFilter.inProgress) {
      return null;
    }

    switch (order.status) {
      case OrderStatus.accepted:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              try {
                await orderActions.startPreparing(order.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order preparation started')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[400],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Start Preparing',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      
      case OrderStatus.preparing:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              try {
                await orderActions.markReady(order.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order marked as ready')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Mark as Ready',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      
      case OrderStatus.ready:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              try {
                await orderActions.markServed(order.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order marked as served')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Mark as Served',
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
    final statusColor = _getStatusColor(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(orderId: order.id),
            ),
          );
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
                      _getStatusLabel(order.status),
                      style: TextStyle(
                        color: statusColor == Colors.black ? Colors.white : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Time
                  Text(
                    timeago.format(order.createdAt),
                    style: const TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Seat Label
              Row(
                children: [
                  const Icon(Ionicons.location, size: 16, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    order.seatLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Total Amount
              Row(
                children: [
                  const Icon(Ionicons.cash, size: 12, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.format(order.totalAmount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  // Payment Status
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
                      order.paymentStatus == PaymentStatus.paid ? 'Paid' : 'Pending',
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Customer Note
              if (order.customerNote != null && order.customerNote!.isNotEmpty) ...[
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
                      Icon(Ionicons.chatbox, size: 14, color: Colors.black),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.customerNote!,
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.black,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Action Button (only in In Progress tab)
              if (_buildActionButton(context, ref) != null) ...[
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
// Date Filter Section Widget
class _DateFilterSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateRange = ref.watch(dateRangeFilterProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          top: BorderSide(color: Colors.grey.withOpacity(0.2)),
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Ionicons.calendar_outline,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                // Start Date
                Expanded(
                  child: _DateButton(
                    label: 'From',
                    date: dateRange.startDate,
                    onTap: () => _selectStartDate(context, ref),
                  ),
                ),
                const SizedBox(width: 12),
                // End Date
                Expanded(
                  child: _DateButton(
                    label: 'To',
                    date: dateRange.endDate,
                    onTap: () => _selectEndDate(context, ref),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Quick Filter and Clear Button
          Row(
            children: [
              // Quick filter button
              GestureDetector(
                onTap: () => _showQuickFilters(context, ref),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Ionicons.options_outline,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
              if (dateRange.hasDateFilter) ...[
                const SizedBox(width: 8),
                // Clear Filter Button
                GestureDetector(
                  onTap: () {
                    ref.read(dateRangeFilterProvider.notifier).state = DateRange();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Ionicons.close,
                      size: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectStartDate(BuildContext context, WidgetRef ref) async {
    final currentRange = ref.read(dateRangeFilterProvider);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentRange.startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Colors.black,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      ref.read(dateRangeFilterProvider.notifier).state = DateRange(
        startDate: picked,
        endDate: currentRange.endDate,
      );
    }
  }

  Future<void> _selectEndDate(BuildContext context, WidgetRef ref) async {
    final currentRange = ref.read(dateRangeFilterProvider);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentRange.endDate ?? DateTime.now(),
      firstDate: currentRange.startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Colors.black,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      ref.read(dateRangeFilterProvider.notifier).state = DateRange(
        startDate: currentRange.startDate,
        endDate: picked,
      );
    }
  }

  void _showQuickFilters(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Date Filters',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            _QuickFilterButton(
              label: 'Today',
              onTap: () {
                final today = DateTime.now();
                ref.read(dateRangeFilterProvider.notifier).state = DateRange(
                  startDate: DateTime(today.year, today.month, today.day),
                  endDate: DateTime(today.year, today.month, today.day),
                );
                Navigator.pop(context);
              },
            ),
            _QuickFilterButton(
              label: 'Yesterday',
              onTap: () {
                final yesterday = DateTime.now().subtract(const Duration(days: 1));
                ref.read(dateRangeFilterProvider.notifier).state = DateRange(
                  startDate: DateTime(yesterday.year, yesterday.month, yesterday.day),
                  endDate: DateTime(yesterday.year, yesterday.month, yesterday.day),
                );
                Navigator.pop(context);
              },
            ),
            _QuickFilterButton(
              label: 'Last 7 Days',
              onTap: () {
                final today = DateTime.now();
                final weekAgo = today.subtract(const Duration(days: 7));
                ref.read(dateRangeFilterProvider.notifier).state = DateRange(
                  startDate: DateTime(weekAgo.year, weekAgo.month, weekAgo.day),
                  endDate: DateTime(today.year, today.month, today.day),
                );
                Navigator.pop(context);
              },
            ),
            _QuickFilterButton(
              label: 'Last 30 Days',
              onTap: () {
                final today = DateTime.now();
                final monthAgo = today.subtract(const Duration(days: 30));
                ref.read(dateRangeFilterProvider.notifier).state = DateRange(
                  startDate: DateTime(monthAgo.year, monthAgo.month, monthAgo.day),
                  endDate: DateTime(today.year, today.month, today.day),
                );
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _QuickFilterButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickFilterButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

// Date Button Widget
class _DateButton extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: date != null ? Colors.black : Colors.grey.withOpacity(0.3),
            width: date != null ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              date != null 
                  ? '${date!.day}/${date!.month}/${date!.year}'
                  : 'Select date',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: date != null ? Colors.black : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }
}