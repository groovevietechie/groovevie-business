import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/orders/models/order_models.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

// Filter enum for orders
enum OrderFilter { all, newOrders, inProgress, completed }

// Date range class for filtering
class DateRange {
  final DateTime? startDate;
  final DateTime? endDate;

  DateRange({this.startDate, this.endDate});

  bool get hasDateFilter => startDate != null || endDate != null;

  bool isOrderInRange(DateTime orderDate) {
    if (!hasDateFilter) return true;
    
    if (startDate != null && orderDate.isBefore(startDate!)) {
      return false;
    }
    
    if (endDate != null) {
      // Add one day to endDate to include orders from the end date
      final endOfDay = DateTime(endDate!.year, endDate!.month, endDate!.day + 1);
      if (orderDate.isAfter(endOfDay)) {
        return false;
      }
    }
    
    return true;
  }
}

// Provider for order filter
final orderFilterProvider = StateProvider<OrderFilter>((ref) => OrderFilter.all);

// Provider for date range filter
final dateRangeFilterProvider = StateProvider<DateRange>((ref) => DateRange());

// Provider for orders with realtime updates
final ordersProvider = StreamProvider<List<Order>>((ref) {
  final businessState = ref.watch(businessProvider);
  final filter = ref.watch(orderFilterProvider);
  final dateRange = ref.watch(dateRangeFilterProvider);
  
  // Handle loading state
  if (businessState.isLoading) {
    return Stream.value([]);
  }
  
  final business = businessState.value;
  if (business == null) {
    return Stream.value([]);
  }

  // Build query based on filter
  var query = SupabaseConfig.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('business_id', business.id)
      .order('created_at', ascending: false);

  // Apply status and date filters
  return query.map((data) {
    final orders = data.map((json) => Order.fromJson(json)).toList();
    
    // Apply date filter first (only for 'All' tab)
    List<Order> filteredOrders = orders;
    if (filter == OrderFilter.all && dateRange.hasDateFilter) {
      filteredOrders = orders.where((o) => dateRange.isOrderInRange(o.createdAt)).toList();
    }
    
    // Filter based on selected filter
    switch (filter) {
      case OrderFilter.newOrders:
        return orders.where((o) => o.status == OrderStatus.newOrder).toList();
      case OrderFilter.inProgress:
        return orders.where((o) => 
          o.status == OrderStatus.accepted || 
          o.status == OrderStatus.preparing || 
          o.status == OrderStatus.ready
        ).toList();
      case OrderFilter.completed:
        return orders.where((o) => 
          o.status == OrderStatus.served || 
          o.status == OrderStatus.cancelled
        ).toList();
      case OrderFilter.all:
      default:
        return filteredOrders;
    }
  });
});

// Provider for order details with items and options
final orderDetailsProvider = FutureProvider.family<Order, String>((ref, orderId) async {
  final response = await SupabaseConfig.client
      .from('order_details_with_options')
      .select()
      .eq('order_id', orderId)
      .single();

  return Order.fromJson(response);
});

// Notifier for order actions
final orderActionsProvider = Provider((ref) => OrderActions(ref));

class OrderActions {
  final Ref ref;

  OrderActions(this.ref);

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    await SupabaseConfig.client
        .from('orders')
        .update({'status': newStatus.value})
        .eq('id', orderId);
  }

  Future<void> acceptOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.accepted);
  }

  Future<void> startPreparing(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.preparing);
  }

  Future<void> markReady(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.ready);
  }

  Future<void> markServed(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.served);
  }

  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  Future<void> updatePaymentStatus(String orderId, PaymentStatus newStatus) async {
    await SupabaseConfig.client
        .from('orders')
        .update({'payment_status': newStatus.value})
        .eq('id', orderId);
  }

  Future<void> updateOrderTrackingInfo(
    String orderId, {
    DateTime? estimatedReadyTime,
    DateTime? estimatedDeliveryTime,
    String? businessComment,
  }) async {
    final updates = <String, dynamic>{};
    if (estimatedReadyTime != null) {
      updates['estimated_ready_time'] = estimatedReadyTime.toIso8601String();
    }
    if (estimatedDeliveryTime != null) {
      updates['estimated_delivery_time'] = estimatedDeliveryTime.toIso8601String();
    }
    if (businessComment != null) {
      updates['business_comment'] = businessComment;
    }

    if (updates.isNotEmpty) {
      await SupabaseConfig.client
          .from('orders')
          .update(updates)
          .eq('id', orderId);
    }
  }
}

// Provider for order statistics
final orderStatsProvider = StreamProvider<OrderStats>((ref) {
  final businessState = ref.watch(businessProvider);
  
  // Handle loading state
  if (businessState.isLoading) {
    return Stream.value(OrderStats.empty());
  }
  
  final business = businessState.value;
  if (business == null) {
    return Stream.value(OrderStats.empty());
  }

  return SupabaseConfig.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('business_id', business.id)
      .map((data) {
    final orders = data.map((json) => Order.fromJson(json)).toList();
    
    final newCount = orders.where((o) => o.status == OrderStatus.newOrder).length;
    final inProgressCount = orders.where((o) => 
      o.status == OrderStatus.accepted || 
      o.status == OrderStatus.preparing || 
      o.status == OrderStatus.ready
    ).length;
    final completedCount = orders.where((o) => o.status == OrderStatus.served).length;
    
    return OrderStats(
      newOrders: newCount,
      inProgress: inProgressCount,
      completed: completedCount,
      total: orders.length,
    );
  });
});

class OrderStats {
  final int newOrders;
  final int inProgress;
  final int completed;
  final int total;

  OrderStats({
    required this.newOrders,
    required this.inProgress,
    required this.completed,
    required this.total,
  });

  factory OrderStats.empty() {
    return OrderStats(
      newOrders: 0,
      inProgress: 0,
      completed: 0,
      total: 0,
    );
  }
}
