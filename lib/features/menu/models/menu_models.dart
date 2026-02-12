class Menu {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String? imageUrl;
  final bool isActive;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  Menu({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    this.imageUrl,
    this.isActive = true,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Menu.fromJson(Map<String, dynamic> json) {
    return Menu(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'is_active': isActive,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class MenuCategory {
  final String id;
  final String menuId;
  final String name;
  final String? description;
  final String? imageUrl;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuCategory({
    required this.id,
    required this.menuId,
    required this.name,
    this.description,
    this.imageUrl,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as String,
      menuId: json['menu_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menu_id': menuId,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class MenuItemOptionCategory {
  final String id;
  final String itemId;
  final String name;
  final String? description;
  final bool isRequired; // Whether customer must select at least one option from this category
  final bool allowMultiple; // Whether customer can select multiple options from this category
  final int displayOrder;
  final List<MenuItemOption> options;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuItemOptionCategory({
    required this.id,
    required this.itemId,
    required this.name,
    this.description,
    this.isRequired = false,
    this.allowMultiple = true,
    this.displayOrder = 0,
    this.options = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuItemOptionCategory.fromJson(Map<String, dynamic> json) {
    return MenuItemOptionCategory(
      id: json['id'] as String,
      itemId: json['item_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      isRequired: json['is_required'] as bool? ?? false,
      allowMultiple: json['allow_multiple'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 0,
      options: json['options'] != null
          ? (json['options'] as List)
              .map((option) => MenuItemOption.fromJson(option))
              .toList()
          : [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'name': name,
      'description': description,
      'is_required': isRequired,
      'allow_multiple': allowMultiple,
      'display_order': displayOrder,
      'options': options.map((option) => option.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MenuItemOptionCategory copyWith({
    String? id,
    String? itemId,
    String? name,
    String? description,
    bool? isRequired,
    bool? allowMultiple,
    int? displayOrder,
    List<MenuItemOption>? options,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItemOptionCategory(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      description: description ?? this.description,
      isRequired: isRequired ?? this.isRequired,
      allowMultiple: allowMultiple ?? this.allowMultiple,
      displayOrder: displayOrder ?? this.displayOrder,
      options: options ?? this.options,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MenuItemOption {
  final String id;
  final String categoryId; // Now references option category instead of item directly
  final String name;
  final double? price; // Optional price
  final bool isAvailable;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuItemOption({
    required this.id,
    required this.categoryId,
    required this.name,
    this.price,
    this.isAvailable = true,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuItemOption.fromJson(Map<String, dynamic> json) {
    return MenuItemOption(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      isAvailable: json['is_available'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'price': price,
      'is_available': isAvailable,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MenuItemOption copyWith({
    String? id,
    String? categoryId,
    String? name,
    double? price,
    bool? isAvailable,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItemOption(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MenuItem {
  final String id;
  final String categoryId;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final int displayOrder;
  final List<MenuItemOptionCategory> optionCategories;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
    this.displayOrder = 0,
    this.optionCategories = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      displayOrder: json['display_order'] as int? ?? 0,
      optionCategories: json['option_categories'] != null
          ? (json['option_categories'] as List)
              .map((category) => MenuItemOptionCategory.fromJson(category))
              .toList()
          : [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'display_order': displayOrder,
      'option_categories': optionCategories.map((category) => category.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MenuItem copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    int? displayOrder,
    List<MenuItemOptionCategory>? optionCategories,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItem(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      displayOrder: displayOrder ?? this.displayOrder,
      optionCategories: optionCategories ?? this.optionCategories,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
