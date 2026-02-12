// Service models for the service tracking feature

// Keep the enum for backward compatibility, but add custom service type support
enum ServiceType {
  roomBooking,
  partyBooking,
}

enum ServiceStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}

enum DrinkCategory {
  water,
  beer,
  whiskey,
  spirit,
  cognac,
  gin,
  rum,
  cocktail,
  bitters,
}

enum PerformerType {
  stripper,
  dancer,
  singer,
}

// New model for custom service types
class CustomServiceType {
  final String id;
  final String businessId;
  final String name;
  final String description;
  final String iconName;
  final String colorHex;
  final bool isActive;
  final int displayOrder;
  final Map<String, dynamic> defaultPricingStructure;
  final List<String> defaultAvailableOptions;
  final Map<String, dynamic> metadata;
  final int configurationCount;
  final int bookingCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CustomServiceType({
    required this.id,
    required this.businessId,
    required this.name,
    required this.description,
    required this.iconName,
    required this.colorHex,
    required this.isActive,
    required this.displayOrder,
    required this.defaultPricingStructure,
    required this.defaultAvailableOptions,
    required this.metadata,
    this.configurationCount = 0,
    this.bookingCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory CustomServiceType.fromJson(Map<String, dynamic> json) {
    return CustomServiceType(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      iconName: json['icon_name'] as String? ?? 'options_outline',
      colorHex: json['color_hex'] as String? ?? '#000000',
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 0,
      defaultPricingStructure: json['default_pricing_structure'] as Map<String, dynamic>? ?? {},
      defaultAvailableOptions: List<String>.from(json['default_available_options'] as List? ?? []),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      configurationCount: json['configuration_count'] as int? ?? 0,
      bookingCount: json['booking_count'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'business_id': businessId,
      'name': name,
      'description': description,
      'icon_name': iconName,
      'color_hex': colorHex,
      'is_active': isActive,
      'display_order': displayOrder,
      'default_pricing_structure': defaultPricingStructure,
      'default_available_options': defaultAvailableOptions,
      'metadata': metadata,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
    
    // Only include id if it's not empty (for updates)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

  CustomServiceType copyWith({
    String? id,
    String? businessId,
    String? name,
    String? description,
    String? iconName,
    String? colorHex,
    bool? isActive,
    int? displayOrder,
    Map<String, dynamic>? defaultPricingStructure,
    List<String>? defaultAvailableOptions,
    Map<String, dynamic>? metadata,
    int? configurationCount,
    int? bookingCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomServiceType(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      defaultPricingStructure: defaultPricingStructure ?? this.defaultPricingStructure,
      defaultAvailableOptions: defaultAvailableOptions ?? this.defaultAvailableOptions,
      metadata: metadata ?? this.metadata,
      configurationCount: configurationCount ?? this.configurationCount,
      bookingCount: bookingCount ?? this.bookingCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ServiceBooking {
  final String id;
  final String businessId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final ServiceType? serviceType; // Keep for backward compatibility
  final String? serviceTypeId; // New field for custom service types
  final ServiceStatus status;
  final DateTime bookingDate;
  final DateTime eventDate;
  final int numberOfParticipants;
  final double totalAmount;
  final Map<String, dynamic> serviceDetails;
  final String? referrerStaffId;
  final double? referrerCommissionAmount;
  final bool? referrerCommissionPaid;
  final DateTime? referrerCommissionPaidAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceBooking({
    required this.id,
    required this.businessId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    this.serviceType, // Optional for backward compatibility
    this.serviceTypeId, // New field
    required this.status,
    required this.bookingDate,
    required this.eventDate,
    required this.numberOfParticipants,
    required this.totalAmount,
    required this.serviceDetails,
    this.referrerStaffId,
    this.referrerCommissionAmount,
    this.referrerCommissionPaid,
    this.referrerCommissionPaidAt,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceBooking.fromJson(Map<String, dynamic> json) {
    return ServiceBooking(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      customerEmail: json['customer_email'] as String,
      serviceType: json['service_type'] != null 
          ? ServiceType.values.firstWhere(
              (e) => e.name == json['service_type'],
              orElse: () => ServiceType.roomBooking,
            )
          : null,
      serviceTypeId: json['service_type_id'] as String?,
      status: ServiceStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ServiceStatus.pending,
      ),
      bookingDate: DateTime.parse(json['booking_date'] as String),
      eventDate: DateTime.parse(json['event_date'] as String),
      numberOfParticipants: json['number_of_participants'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      serviceDetails: json['service_details'] as Map<String, dynamic>,
      referrerStaffId: json['referrer_staff_id'] as String?,
      referrerCommissionAmount: (json['referrer_commission_amount'] as num?)?.toDouble(),
      referrerCommissionPaid: json['referrer_commission_paid'] as bool?,
      referrerCommissionPaidAt: json['referrer_commission_paid_at'] != null 
          ? DateTime.parse(json['referrer_commission_paid_at'] as String) 
          : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'business_id': businessId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'status': status.name,
      'booking_date': bookingDate.toIso8601String(),
      'event_date': eventDate.toIso8601String(),
      'number_of_participants': numberOfParticipants,
      'total_amount': totalAmount,
      'service_details': serviceDetails,
      'referrer_staff_id': referrerStaffId,
      'referrer_commission_amount': referrerCommissionAmount,
      'referrer_commission_paid': referrerCommissionPaid,
      'referrer_commission_paid_at': referrerCommissionPaidAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
    
    // Include service type fields
    if (serviceType != null) {
      json['service_type'] = serviceType!.name;
    }
    if (serviceTypeId != null) {
      json['service_type_id'] = serviceTypeId;
    }
    
    // Only include id if it's not empty (for updates)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }
}

class RoomBookingDetails {
  final String roomType;
  final double pricePerHour;
  final int durationHours;
  final DateTime startTime;
  final DateTime endTime;
  final String? specialRequests;

  const RoomBookingDetails({
    required this.roomType,
    required this.pricePerHour,
    required this.durationHours,
    required this.startTime,
    required this.endTime,
    this.specialRequests,
  });

  factory RoomBookingDetails.fromJson(Map<String, dynamic> json) {
    return RoomBookingDetails(
      roomType: json['room_type'] as String,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      durationHours: json['duration_hours'] as int,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      specialRequests: json['special_requests'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'room_type': roomType,
      'price_per_hour': pricePerHour,
      'duration_hours': durationHours,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'special_requests': specialRequests,
    };
  }
}

class PartyBookingDetails {
  final DateTime partyTime;
  final List<DrinkSelection> drinks;
  final List<FoodSelection> food;
  final List<ShishaSelection> shisha;
  final List<EscortSelection> escorts;
  final List<PerformerSelection> performers;
  final List<BrandedWearSelection> brandedWears;
  final List<AccessorySelection> accessories;
  final DjSelection? dj;
  final String? specialRequests;

  const PartyBookingDetails({
    required this.partyTime,
    required this.drinks,
    required this.food,
    required this.shisha,
    required this.escorts,
    required this.performers,
    required this.brandedWears,
    required this.accessories,
    this.dj,
    this.specialRequests,
  });

  factory PartyBookingDetails.fromJson(Map<String, dynamic> json) {
    return PartyBookingDetails(
      partyTime: DateTime.parse(json['party_time'] as String),
      drinks: (json['drinks'] as List? ?? [])
          .map((e) => DrinkSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      food: (json['food'] as List? ?? [])
          .map((e) => FoodSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      shisha: (json['shisha'] as List? ?? [])
          .map((e) => ShishaSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      escorts: (json['escorts'] as List? ?? [])
          .map((e) => EscortSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      performers: (json['performers'] as List? ?? [])
          .map((e) => PerformerSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      brandedWears: (json['branded_wears'] as List? ?? [])
          .map((e) => BrandedWearSelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      accessories: (json['accessories'] as List? ?? [])
          .map((e) => AccessorySelection.fromJson(e as Map<String, dynamic>))
          .toList(),
      dj: json['dj'] != null ? DjSelection.fromJson(json['dj'] as Map<String, dynamic>) : null,
      specialRequests: json['special_requests'] as String?,
    );
  }
}

class DrinkSelection {
  final String id;
  final String name;
  final DrinkCategory category;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const DrinkSelection({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory DrinkSelection.fromJson(Map<String, dynamic> json) {
    return DrinkSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      category: DrinkCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => DrinkCategory.water,
      ),
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class FoodSelection {
  final String id;
  final String name;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const FoodSelection({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory FoodSelection.fromJson(Map<String, dynamic> json) {
    return FoodSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class ShishaSelection {
  final String id;
  final String flavor;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const ShishaSelection({
    required this.id,
    required this.flavor,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory ShishaSelection.fromJson(Map<String, dynamic> json) {
    return ShishaSelection(
      id: json['id'] as String,
      flavor: json['flavor'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class EscortSelection {
  final String id;
  final String name;
  final String specifications;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const EscortSelection({
    required this.id,
    required this.name,
    required this.specifications,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory EscortSelection.fromJson(Map<String, dynamic> json) {
    return EscortSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      specifications: json['specifications'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class PerformerSelection {
  final String id;
  final String name;
  final PerformerType type;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const PerformerSelection({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory PerformerSelection.fromJson(Map<String, dynamic> json) {
    return PerformerSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      type: PerformerType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PerformerType.dancer,
      ),
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class BrandedWearSelection {
  final String id;
  final String name;
  final String size;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const BrandedWearSelection({
    required this.id,
    required this.name,
    required this.size,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory BrandedWearSelection.fromJson(Map<String, dynamic> json) {
    return BrandedWearSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      size: json['size'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class AccessorySelection {
  final String id;
  final String name;
  final String type;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const AccessorySelection({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory AccessorySelection.fromJson(Map<String, dynamic> json) {
    return AccessorySelection(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

class DjSelection {
  final String id;
  final String name;
  final int durationHours;
  final double unitPrice;
  final double totalPrice;

  const DjSelection({
    required this.id,
    required this.name,
    required this.durationHours,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory DjSelection.fromJson(Map<String, dynamic> json) {
    return DjSelection(
      id: json['id'] as String,
      name: json['name'] as String,
      durationHours: json['duration_hours'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
    );
  }
}

// Service Configuration for Business
class ServiceConfiguration {
  final String id;
  final String businessId;
  final ServiceType? serviceType; // Keep for backward compatibility
  final String? serviceTypeId; // New field for custom service types
  final String title;
  final String description;
  final bool isActive;
  final Map<String, dynamic> pricingStructure;
  final List<String> availableOptions;
  final String terms;
  final String conditions;
  final Map<String, dynamic> customFields;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceConfiguration({
    required this.id,
    required this.businessId,
    this.serviceType, // Optional for backward compatibility
    this.serviceTypeId, // New field
    required this.title,
    required this.description,
    required this.isActive,
    required this.pricingStructure,
    required this.availableOptions,
    required this.terms,
    required this.conditions,
    required this.customFields,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceConfiguration.fromJson(Map<String, dynamic> json) {
    return ServiceConfiguration(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      serviceType: json['service_type'] != null
          ? ServiceType.values.firstWhere(
              (e) => e.name == json['service_type'],
              orElse: () => ServiceType.roomBooking,
            )
          : null,
      serviceTypeId: json['service_type_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      isActive: json['is_active'] as bool,
      pricingStructure: json['pricing_structure'] as Map<String, dynamic>,
      availableOptions: List<String>.from(json['available_options'] as List),
      terms: json['terms'] as String,
      conditions: json['conditions'] as String,
      customFields: json['custom_fields'] as Map<String, dynamic>,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'business_id': businessId,
      'title': title,
      'description': description,
      'is_active': isActive,
      'pricing_structure': pricingStructure,
      'available_options': availableOptions,
      'terms': terms,
      'conditions': conditions,
      'custom_fields': customFields,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
    
    // Include service type fields
    if (serviceType != null) {
      json['service_type'] = serviceType!.name;
    }
    if (serviceTypeId != null) {
      json['service_type_id'] = serviceTypeId;
    }
    
    // Only include id if it's not empty (for updates)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

  ServiceConfiguration copyWith({
    String? id,
    String? businessId,
    ServiceType? serviceType,
    String? serviceTypeId,
    String? title,
    String? description,
    bool? isActive,
    Map<String, dynamic>? pricingStructure,
    List<String>? availableOptions,
    String? terms,
    String? conditions,
    Map<String, dynamic>? customFields,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceConfiguration(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      serviceType: serviceType ?? this.serviceType,
      serviceTypeId: serviceTypeId ?? this.serviceTypeId,
      title: title ?? this.title,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      pricingStructure: pricingStructure ?? this.pricingStructure,
      availableOptions: availableOptions ?? this.availableOptions,
      terms: terms ?? this.terms,
      conditions: conditions ?? this.conditions,
      customFields: customFields ?? this.customFields,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Service Options for Business Configuration
class ServiceOption {
  final String id;
  final String businessId;
  final String name;
  final String category;
  final double price;
  final bool isActive;
  final String? description;
  final String? imageUrl;
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceOption({
    required this.id,
    required this.businessId,
    required this.name,
    required this.category,
    required this.price,
    required this.isActive,
    this.description,
    this.imageUrl,
    this.metadata,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceOption.fromJson(Map<String, dynamic> json) {
    return ServiceOption(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      isActive: json['is_active'] as bool,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'business_id': businessId,
      'name': name,
      'category': category,
      'price': price,
      'is_active': isActive,
      'description': description,
      'image_url': imageUrl,
      'metadata': metadata,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
    
    // Only include id if it's not empty (for updates)
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

  ServiceOption copyWith({
    String? id,
    String? businessId,
    String? name,
    String? category,
    double? price,
    bool? isActive,
    String? description,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceOption(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ServiceMetrics {
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int completedBookings;
  final int cancelledBookings;
  final double totalRevenue;
  final double todayRevenue;
  final List<ServiceBooking> recentBookings;
  final List<TopServiceItem> topServices;

  const ServiceMetrics({
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.completedBookings,
    required this.cancelledBookings,
    required this.totalRevenue,
    required this.todayRevenue,
    required this.recentBookings,
    required this.topServices,
  });

  factory ServiceMetrics.fromJson(Map<String, dynamic> json) {
    return ServiceMetrics(
      totalBookings: json['total_bookings'] as int,
      pendingBookings: json['pending_bookings'] as int,
      confirmedBookings: json['confirmed_bookings'] as int,
      completedBookings: json['completed_bookings'] as int,
      cancelledBookings: json['cancelled_bookings'] as int,
      totalRevenue: (json['total_revenue'] as num).toDouble(),
      todayRevenue: (json['today_revenue'] as num).toDouble(),
      recentBookings: (json['recent_bookings'] as List? ?? [])
          .map((e) => ServiceBooking.fromJson(e as Map<String, dynamic>))
          .toList(),
      topServices: (json['top_services'] as List? ?? [])
          .map((e) => TopServiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TopServiceItem {
  final String serviceName;
  final int bookingCount;
  final double revenue;

  const TopServiceItem({
    required this.serviceName,
    required this.bookingCount,
    required this.revenue,
  });

  factory TopServiceItem.fromJson(Map<String, dynamic> json) {
    return TopServiceItem(
      serviceName: json['service_name'] as String,
      bookingCount: json['booking_count'] as int,
      revenue: (json['revenue'] as num).toDouble(),
    );
  }
}

// Custom service option for custom service types
class CustomServiceOption {
  final String id;
  final String name;
  final String description;
  final double price;
  final bool isRequired;

  const CustomServiceOption({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.isRequired = false,
  });

  factory CustomServiceOption.fromJson(Map<String, dynamic> json) {
    return CustomServiceOption(
      id: json['id'] as String? ?? '',
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isRequired: json['is_required'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'is_required': isRequired,
    };
  }

  CustomServiceOption copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    bool? isRequired,
  }) {
    return CustomServiceOption(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      isRequired: isRequired ?? this.isRequired,
    );
  }
}