class Order {
  final String id;
  final String businessId;
  final String? customerId;
  final String seatLabel; // Required: e.g., "Table 4", "VIP 2"
  final String? customerNote;
  final OrderStatus status;
  final PaymentMethod? paymentMethod;
  final PaymentStatus paymentStatus;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem>? items;
  final DateTime? estimatedReadyTime;
  final DateTime? estimatedDeliveryTime;
  final String? businessComment;

  Order({
    required this.id,
    required this.businessId,
    this.customerId,
    required this.seatLabel,
    this.customerNote,
    this.status = OrderStatus.newOrder,
    this.paymentMethod,
    this.paymentStatus = PaymentStatus.pending,
    this.totalAmount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.items,
    this.estimatedReadyTime,
    this.estimatedDeliveryTime,
    this.businessComment,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      businessId: json['business_id']?.toString() ?? '',
      customerId: json['customer_id'] as String?,
      seatLabel: json['seat_label']?.toString() ?? 'Unknown Seat',
      customerNote: json['customer_note'] as String?,
      status: OrderStatus.fromString(json['status'] as String? ?? 'new'),
      paymentMethod: json['payment_method'] != null
          ? PaymentMethod.fromString(json['payment_method'] as String)
          : null,
      paymentStatus: PaymentStatus.fromString(
        json['payment_status'] as String? ?? 'pending',
      ),
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
      items: json['items'] != null
          ? (json['items'] as List)
              .map((item) => OrderItem.fromJson(item))
              .toList()
          : null,
      estimatedReadyTime: json['estimated_ready_time'] != null ? DateTime.parse(json['estimated_ready_time'] as String) : null,
      estimatedDeliveryTime: json['estimated_delivery_time'] != null ? DateTime.parse(json['estimated_delivery_time'] as String) : null,
      businessComment: json['business_comment'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'customer_id': customerId,
      'seat_label': seatLabel,
      'customer_note': customerNote,
      'status': status.value,
      'payment_method': paymentMethod?.value,
      'payment_status': paymentStatus.value,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String menuItemId;
  final String? menuItemName;
  final int quantity;
  final double unitPrice;
  final String? itemNote;
  final List<OrderItemOption>? selectedOptions;
  final DateTime createdAt;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    this.menuItemName,
    required this.quantity,
    required this.unitPrice,
    this.itemNote,
    this.selectedOptions,
    required this.createdAt,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      orderId: json['order_id']?.toString() ?? '',
      menuItemId: json['menu_item_id']?.toString() ?? '',
      menuItemName: json['menu_item_name'] as String?,
      quantity: json['quantity'] as int? ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      itemNote: json['item_note'] as String?,
      selectedOptions: json['selected_options'] != null
          ? (json['selected_options'] as List)
              .map((option) => OrderItemOption.fromJson(option))
              .toList()
          : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'item_note': itemNote,
      'created_at': createdAt.toIso8601String(),
    };
  }

  double get subtotal => quantity * unitPrice;
  
  double get totalWithOptions {
    final optionsPrice = selectedOptions?.fold<double>(0, (sum, option) => sum + option.optionPrice) ?? 0;
    return (unitPrice + optionsPrice) * quantity;
  }
}

class OrderItemOption {
  final String id;
  final String orderItemId;
  final String optionId;
  final String optionName;
  final double optionPrice;
  final DateTime createdAt;

  OrderItemOption({
    required this.id,
    required this.orderItemId,
    required this.optionId,
    required this.optionName,
    required this.optionPrice,
    required this.createdAt,
  });

  factory OrderItemOption.fromJson(Map<String, dynamic> json) {
    return OrderItemOption(
      id: json['id']?.toString() ?? '',
      orderItemId: json['order_item_id']?.toString() ?? '',
      optionId: json['option_id']?.toString() ?? '',
      optionName: json['option_name']?.toString() ?? '',
      optionPrice: (json['option_price'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_item_id': orderItemId,
      'option_id': optionId,
      'option_name': optionName,
      'option_price': optionPrice,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

enum OrderStatus {
  newOrder('new'),
  accepted('accepted'),
  preparing('preparing'),
  ready('ready'),
  served('served'),
  cancelled('cancelled');

  final String value;
  const OrderStatus(this.value);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.newOrder,
    );
  }
}

enum PaymentMethod {
  cash('cash'),
  card('card'),
  mobile('mobile');

  final String value;
  const PaymentMethod(this.value);

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (method) => method.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}

enum PaymentStatus {
  pending('pending'),
  paid('paid'),
  failed('failed');

  final String value;
  const PaymentStatus(this.value);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}
