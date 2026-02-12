class Business {
  final String id;
  final String ownerId;
  final String name;
  final String slug;
  final String? address;
  final String? phone;
  final Map<String, dynamic>? hours;
  final String? logoUrl;
  final String themeColorHex;
  final String? linkCode; // 6-character alphanumeric code for device linking
  final String? paymentAccountNumber;
  final String? paymentAccountName;
  final String? paymentBank;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Business({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slug,
    this.address,
    this.phone,
    this.hours,
    this.logoUrl,
    this.themeColorHex = '#000000',
    this.linkCode,
    this.paymentAccountNumber,
    this.paymentAccountName,
    this.paymentBank,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      hours: json['hours'] as Map<String, dynamic>?,
      logoUrl: json['logo_url'] as String?,
      themeColorHex: json['theme_color_hex'] as String? ?? '#000000',
      linkCode: json.containsKey('link_code') ? json['link_code'] as String? : null,
      paymentAccountNumber: json['payment_account_number'] as String?,
      paymentAccountName: json['payment_account_name'] as String?,
      paymentBank: json['payment_bank'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'slug': slug,
      'address': address,
      'phone': phone,
      'hours': hours,
      'logo_url': logoUrl,
      'theme_color_hex': themeColorHex,
      'link_code': linkCode,
      'payment_account_number': paymentAccountNumber,
      'payment_account_name': paymentAccountName,
      'payment_bank': paymentBank,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Business copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? slug,
    String? address,
    String? phone,
    Map<String, dynamic>? hours,
    String? logoUrl,
    String? themeColorHex,
    String? linkCode,
    String? paymentAccountNumber,
    String? paymentAccountName,
    String? paymentBank,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Business(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      hours: hours ?? this.hours,
      logoUrl: logoUrl ?? this.logoUrl,
      themeColorHex: themeColorHex ?? this.themeColorHex,
      linkCode: linkCode ?? this.linkCode,
      paymentAccountNumber: paymentAccountNumber ?? this.paymentAccountNumber,
      paymentAccountName: paymentAccountName ?? this.paymentAccountName,
      paymentBank: paymentBank ?? this.paymentBank,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
