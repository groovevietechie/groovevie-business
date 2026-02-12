// Staff models for referrer commission tracking

class Staff {
  final String id;
  final String businessId;
  final String name;
  final String? phone;
  final String? email;
  final String role;
  final double commissionRate;
  final bool isActive;
  final String? profileImageUrl;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Staff({
    required this.id,
    required this.businessId,
    required this.name,
    this.phone,
    this.email,
    required this.role,
    required this.commissionRate,
    required this.isActive,
    this.profileImageUrl,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'staff',
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] as bool? ?? true,
      profileImageUrl: json['profile_image_url'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'business_id': businessId,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'commission_rate': commissionRate,
      'is_active': isActive,
      'profile_image_url': profileImageUrl,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
    
    if (id.isNotEmpty) {
      json['id'] = id;
    }
    
    return json;
  }

  Staff copyWith({
    String? id,
    String? businessId,
    String? name,
    String? phone,
    String? email,
    String? role,
    double? commissionRate,
    bool? isActive,
    String? profileImageUrl,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Staff(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      commissionRate: commissionRate ?? this.commissionRate,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class StaffCommissionSummary {
  final String staffId;
  final String businessId;
  final String staffName;
  final double commissionRate;
  final int totalReferrals;
  final double totalCommissionEarned;
  final double totalCommissionPaid;
  final double totalCommissionPending;

  const StaffCommissionSummary({
    required this.staffId,
    required this.businessId,
    required this.staffName,
    required this.commissionRate,
    required this.totalReferrals,
    required this.totalCommissionEarned,
    required this.totalCommissionPaid,
    required this.totalCommissionPending,
  });

  factory StaffCommissionSummary.fromJson(Map<String, dynamic> json) {
    return StaffCommissionSummary(
      staffId: json['staff_id'] as String,
      businessId: json['business_id'] as String,
      staffName: json['staff_name'] as String,
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0.0,
      totalReferrals: json['total_referrals'] as int? ?? 0,
      totalCommissionEarned: (json['total_commission_earned'] as num?)?.toDouble() ?? 0.0,
      totalCommissionPaid: (json['total_commission_paid'] as num?)?.toDouble() ?? 0.0,
      totalCommissionPending: (json['total_commission_pending'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
