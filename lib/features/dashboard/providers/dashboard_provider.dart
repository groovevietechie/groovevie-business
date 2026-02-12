import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';
import 'package:groovevie_business/features/orders/models/order_models.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';

// Dashboard metrics model
class DashboardMetrics {
  final int todayOrderCount;
  final double todayRevenue;
  final int totalOrders;
  final double totalRevenue;
  final List<TopItem> topItems;
  final List<Order> recentOrders;
  // Booking metrics
  final int todayBookingCount;
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final List<ServiceBooking> recentBookings;

  DashboardMetrics({
    required this.todayOrderCount,
    required this.todayRevenue,
    required this.totalOrders,
    required this.totalRevenue,
    required this.topItems,
    required this.recentOrders,
    required this.todayBookingCount,
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.recentBookings,
  });

  factory DashboardMetrics.empty() {
    return DashboardMetrics(
      todayOrderCount: 0,
      todayRevenue: 0,
      totalOrders: 0,
      totalRevenue: 0,
      topItems: [],
      recentOrders: [],
      todayBookingCount: 0,
      totalBookings: 0,
      pendingBookings: 0,
      confirmedBookings: 0,
      recentBookings: [],
    );
  }
}

class TopItem {
  final String itemName;
  final int quantity;
  final double revenue;

  TopItem({
    required this.itemName,
    required this.quantity,
    required this.revenue,
  });
}

// Provider for dashboard metrics with realtime updates
final dashboardMetricsProvider = StreamProvider<DashboardMetrics>((ref) {
  final businessState = ref.watch(businessProvider);
  
  // Handle loading state
  if (businessState.isLoading) {
    return Stream.value(DashboardMetrics.empty());
  }
  
  final business = businessState.value;
  if (business == null) {
    return Stream.value(DashboardMetrics.empty());
  }

  // Stream orders for real-time updates
  return SupabaseConfig.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('business_id', business.id)
      .order('created_at', ascending: false)
      .asyncMap((ordersData) async {
    final orders = ordersData.map((json) => Order.fromJson(json)).toList();
    
    // Fetch bookings data
    final bookingsResponse = await SupabaseConfig.client
        .from('service_bookings')
        .select()
        .eq('business_id', business.id)
        .order('created_at', ascending: false);
    
    final bookings = (bookingsResponse as List)
        .map((json) => ServiceBooking.fromJson(json))
        .toList();
    
    // Calculate today's date range
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    
    // Filter today's orders
    final todayOrders = orders.where((o) => 
      o.createdAt.isAfter(todayStart) && 
      o.createdAt.isBefore(todayEnd) &&
      o.status != OrderStatus.cancelled
    ).toList();
    
    // Filter today's bookings
    final todayBookings = bookings.where((b) => 
      b.bookingDate.isAfter(todayStart) && 
      b.bookingDate.isBefore(todayEnd) &&
      b.status != ServiceStatus.cancelled
    ).toList();
    
    // Calculate metrics
    final todayOrderCount = todayOrders.length;
    final todayRevenue = todayOrders.fold<double>(
      0, 
      (sum, order) => sum + order.totalAmount,
    );
    
    final totalOrders = orders.where((o) => o.status != OrderStatus.cancelled).length;
    final totalRevenue = orders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, order) => sum + order.totalAmount);
    
    // Calculate booking metrics
    final todayBookingCount = todayBookings.length;
    final totalBookings = bookings.where((b) => b.status != ServiceStatus.cancelled).length;
    final pendingBookings = bookings.where((b) => b.status == ServiceStatus.pending).length;
    final confirmedBookings = bookings.where((b) => b.status == ServiceStatus.confirmed).length;
    
    // Get top items (need to fetch order items)
    final topItems = await _getTopItems(business.id);
    
    // Get recent orders (last 2 for dashboard)
    final recentOrders = orders.take(2).toList();
    
    // Get recent bookings (last 2 for dashboard)
    final recentBookings = bookings.take(2).toList();
    
    return DashboardMetrics(
      todayOrderCount: todayOrderCount,
      todayRevenue: todayRevenue,
      totalOrders: totalOrders,
      totalRevenue: totalRevenue,
      topItems: topItems,
      recentOrders: recentOrders,
      todayBookingCount: todayBookingCount,
      totalBookings: totalBookings,
      pendingBookings: pendingBookings,
      confirmedBookings: confirmedBookings,
      recentBookings: recentBookings,
    );
  });
});

// Helper function to get top items
Future<List<TopItem>> _getTopItems(String businessId) async {
  try {
    // Query to get top items by quantity (limit to 2 for dashboard)
    final response = await SupabaseConfig.client.rpc(
      'get_top_items',
      params: {'business_uuid': businessId, 'item_limit': 2},
    );
    
    if (response == null) return [];
    
    return (response as List).map((item) {
      return TopItem(
        itemName: item['item_name'] as String,
        quantity: item['total_quantity'] as int,
        revenue: (item['total_revenue'] as num).toDouble(),
      );
    }).toList();
  } catch (e) {
    // If RPC doesn't exist yet, return empty list
    return [];
  }
}

// Provider for today's stats (quick access)
final todayStatsProvider = StreamProvider<TodayStats>((ref) {
  final metrics = ref.watch(dashboardMetricsProvider);
  
  return metrics.when(
    data: (data) => Stream.value(TodayStats(
      orderCount: data.todayOrderCount,
      revenue: data.todayRevenue,
    )),
    loading: () => Stream.value(TodayStats.empty()),
    error: (_, __) => Stream.value(TodayStats.empty()),
  );
});

class TodayStats {
  final int orderCount;
  final double revenue;

  TodayStats({
    required this.orderCount,
    required this.revenue,
  });

  factory TodayStats.empty() {
    return TodayStats(orderCount: 0, revenue: 0);
  }
}

// Provider for all recent orders (for Recent Activity screen)
final allRecentOrdersProvider = StreamProvider<List<Order>>((ref) {
  final businessState = ref.watch(businessProvider);
  
  // Handle loading state
  if (businessState.isLoading) {
    return Stream.value([]);
  }
  
  final business = businessState.value;
  if (business == null) {
    return Stream.value([]);
  }

  return SupabaseConfig.client
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('business_id', business.id)
      .order('created_at', ascending: false)
      .map((ordersData) {
    return ordersData.map((json) => Order.fromJson(json)).toList();
  });
});
