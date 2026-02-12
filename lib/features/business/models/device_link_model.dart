class DeviceLink {
  final String id;
  final String businessId;
  final String deviceName;
  final String deviceId;
  final String linkCode;
  final bool isActive;
  final DateTime? lastConnected;
  final DateTime createdAt;
  final DateTime updatedAt;

  DeviceLink({
    required this.id,
    required this.businessId,
    required this.deviceName,
    required this.deviceId,
    required this.linkCode,
    this.isActive = true,
    this.lastConnected,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DeviceLink.fromJson(Map<String, dynamic> json) {
    return DeviceLink(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      deviceName: json['device_name'] as String,
      deviceId: json['device_id'] as String,
      linkCode: json['link_code'] as String,
      isActive: json['is_active'] as bool? ?? true,
      lastConnected: json['last_connected'] != null 
          ? DateTime.parse(json['last_connected'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'device_name': deviceName,
      'device_id': deviceId,
      'link_code': linkCode,
      'is_active': isActive,
      'last_connected': lastConnected?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get connectionStatus {
    if (!isActive) return 'Disconnected';
    if (lastConnected == null) return 'Never connected';
    
    final now = DateTime.now();
    final difference = now.difference(lastConnected!);
    
    if (difference.inMinutes < 5) return 'Online';
    if (difference.inMinutes < 30) return 'Recently active';
    if (difference.inHours < 24) return 'Offline';
    
    return 'Inactive';
  }

  String get lastConnectedDisplay {
    if (lastConnected == null) return 'Never';
    
    final now = DateTime.now();
    final difference = now.difference(lastConnected!);
    
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    
    return '${lastConnected!.day}/${lastConnected!.month}/${lastConnected!.year}';
  }

  DeviceLink copyWith({
    String? id,
    String? businessId,
    String? deviceName,
    String? deviceId,
    String? linkCode,
    bool? isActive,
    DateTime? lastConnected,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DeviceLink(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      deviceName: deviceName ?? this.deviceName,
      deviceId: deviceId ?? this.deviceId,
      linkCode: linkCode ?? this.linkCode,
      isActive: isActive ?? this.isActive,
      lastConnected: lastConnected ?? this.lastConnected,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}