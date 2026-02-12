import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/menu/models/menu_models.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

final menusProvider = StateNotifierProvider<MenusNotifier, AsyncValue<List<Menu>>>((ref) {
  return MenusNotifier(ref);
});

class MenusNotifier extends StateNotifier<AsyncValue<List<Menu>>> {
  final Ref ref;

  MenusNotifier(this.ref) : super(const AsyncValue.loading()) {
    // Listen to business provider changes and reload menus when business changes
    ref.listen(businessProvider, (previous, next) {
      if (next.value != null && previous?.value?.id != next.value?.id) {
        _loadMenus();
      }
    });
    _loadMenus();
  }

  Future<void> _loadMenus() async {
    try {
      final businessState = ref.read(businessProvider);
      
      // If business is still loading, wait for it
      if (businessState.isLoading) {
        state = const AsyncValue.loading();
        return;
      }
      
      final business = businessState.value;
      if (business == null) {
        state = const AsyncValue.data([]);
        return;
      }

      final response = await SupabaseConfig.client
          .from('menus')
          .select()
          .eq('business_id', business.id)
          .order('display_order');

      final menus = (response as List).map((json) => Menu.fromJson(json)).toList();
      state = AsyncValue.data(menus);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Menu> createMenu({
    required String name,
    String? description,
    String? imageUrl,
    bool isActive = true,
  }) async {
    final businessState = ref.read(businessProvider);
    

    
    if (businessState.isLoading) {
      throw Exception('Business profile is still loading. Please wait and try again.');
    }
    
    final business = businessState.value;
    if (business == null) {
      throw Exception('Business profile not found. Please complete your business setup first.');
    }

    final data = {
      'business_id': business.id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'is_active': isActive,
      'display_order': state.value?.length ?? 0,
    };

    final response = await SupabaseConfig.client
        .from('menus')
        .insert(data)
        .select()
        .single();

    final menu = Menu.fromJson(response);
    state = AsyncValue.data([...?state.value, menu]);
    return menu;
  }

  Future<void> updateMenu(String menuId, {
    String? name,
    String? description,
    String? imageUrl,
    bool? isActive,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (isActive != null) data['is_active'] = isActive;

    await SupabaseConfig.client
        .from('menus')
        .update(data)
        .eq('id', menuId);

    await _loadMenus();
  }

  Future<void> deleteMenu(String menuId) async {
    await SupabaseConfig.client.from('menus').delete().eq('id', menuId);
    await _loadMenus();
  }

  void refresh() {
    _loadMenus();
  }
}

// Provider for categories of a specific menu
final menuCategoriesProvider = StateNotifierProvider.family<MenuCategoriesNotifier, AsyncValue<List<MenuCategory>>, String>(
  (ref, menuId) => MenuCategoriesNotifier(menuId),
);

class MenuCategoriesNotifier extends StateNotifier<AsyncValue<List<MenuCategory>>> {
  final String menuId;

  MenuCategoriesNotifier(this.menuId) : super(const AsyncValue.loading()) {
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await SupabaseConfig.client
          .from('menu_categories')
          .select()
          .eq('menu_id', menuId)
          .order('display_order');

      final categories = (response as List).map((json) => MenuCategory.fromJson(json)).toList();
      state = AsyncValue.data(categories);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<MenuCategory> createCategory({
    required String name,
    String? description,
    String? imageUrl,
  }) async {
    final data = {
      'menu_id': menuId,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'display_order': state.value?.length ?? 0,
    };

    final response = await SupabaseConfig.client
        .from('menu_categories')
        .insert(data)
        .select()
        .single();

    final category = MenuCategory.fromJson(response);
    state = AsyncValue.data([...?state.value, category]);
    return category;
  }

  Future<void> updateCategory(String categoryId, {
    String? name,
    String? description,
    String? imageUrl,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    if (imageUrl != null) data['image_url'] = imageUrl;

    await SupabaseConfig.client
        .from('menu_categories')
        .update(data)
        .eq('id', categoryId);

    await _loadCategories();
  }

  Future<void> deleteCategory(String categoryId) async {
    await SupabaseConfig.client.from('menu_categories').delete().eq('id', categoryId);
    await _loadCategories();
  }

  void refresh() {
    _loadCategories();
  }
}

// Provider for items of a specific category
final categoryItemsProvider = StateNotifierProvider.family<CategoryItemsNotifier, AsyncValue<List<MenuItem>>, String>(
  (ref, categoryId) => CategoryItemsNotifier(categoryId),
);

class CategoryItemsNotifier extends StateNotifier<AsyncValue<List<MenuItem>>> {
  final String categoryId;

  CategoryItemsNotifier(this.categoryId) : super(const AsyncValue.loading()) {
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final response = await SupabaseConfig.client
          .from('menu_items')
          .select('''
            *,
            menu_item_option_categories (
              id,
              item_id,
              name,
              description,
              is_required,
              allow_multiple,
              display_order,
              created_at,
              updated_at,
              menu_item_options (
                id,
                category_id,
                name,
                price,
                is_available,
                display_order,
                created_at,
                updated_at
              )
            )
          ''')
          .eq('category_id', categoryId)
          .order('display_order');

      final items = (response as List).map((json) {
        // Transform the option categories data
        final optionCategoriesData = json['menu_item_option_categories'] as List? ?? [];
        final optionCategories = optionCategoriesData.map((categoryJson) {
          // Transform the options data for this category
          final optionsData = categoryJson['menu_item_options'] as List? ?? [];
          final options = optionsData.map((optionJson) => MenuItemOption.fromJson(optionJson)).toList();
          
          // Create MenuItemOptionCategory with options
          final categoryJsonWithOptions = Map<String, dynamic>.from(categoryJson);
          categoryJsonWithOptions['options'] = options.map((option) => option.toJson()).toList();
          
          return MenuItemOptionCategory.fromJson(categoryJsonWithOptions);
        }).toList();
        
        // Create MenuItem with option categories
        final itemJson = Map<String, dynamic>.from(json);
        itemJson['option_categories'] = optionCategories.map((category) => category.toJson()).toList();
        
        return MenuItem.fromJson(itemJson);
      }).toList();
      
      state = AsyncValue.data(items);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<MenuItem> createItem({
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    bool isAvailable = true,
    List<MenuItemOptionCategory> options = const [],
  }) async {
    final data = {
      'category_id': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'display_order': state.value?.length ?? 0,
    };

    final response = await SupabaseConfig.client
        .from('menu_items')
        .insert(data)
        .select()
        .single();

    final item = MenuItem.fromJson(response);
    
    // Create option categories if provided
    if (options.isNotEmpty) {
      for (int categoryIndex = 0; categoryIndex < options.length; categoryIndex++) {
        final optionCategory = options[categoryIndex];
        
        // Insert option category
        final categoryData = {
          'item_id': item.id,
          'name': optionCategory.name,
          'description': optionCategory.description,
          'is_required': optionCategory.isRequired,
          'allow_multiple': optionCategory.allowMultiple,
          'display_order': categoryIndex,
        };

        final categoryResponse = await SupabaseConfig.client
            .from('menu_item_option_categories')
            .insert(categoryData)
            .select()
            .single();

        final createdCategoryId = categoryResponse['id'] as String;

        // Insert options for this category
        if (optionCategory.options.isNotEmpty) {
          final optionsData = optionCategory.options.asMap().entries.map((entry) => {
            'category_id': createdCategoryId,
            'name': entry.value.name,
            'price': entry.value.price,
            'is_available': entry.value.isAvailable,
            'display_order': entry.key,
          }).toList();

          await SupabaseConfig.client
              .from('menu_item_options')
              .insert(optionsData);
        }
      }
    }

    // Reload to get the item with option categories
    await _loadItems();
    return item;
  }

  Future<void> createBulkItems(List<Map<String, dynamic>> items) async {
    final currentLength = state.value?.length ?? 0;
    
    final itemsData = items.asMap().entries.map((entry) {
      return {
        'category_id': categoryId,
        'name': entry.value['name'],
        'description': entry.value['description'],
        'price': entry.value['price'],
        'image_url': entry.value['image_url'],
        'is_available': entry.value['is_available'] ?? true,
        'display_order': currentLength + entry.key,
      };
    }).toList();

    await SupabaseConfig.client.from('menu_items').insert(itemsData);
    await _loadItems();
  }

  Future<void> updateItem(String itemId, {
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    List<MenuItemOptionCategory>? options,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (description != null) data['description'] = description;
    if (price != null) data['price'] = price;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (isAvailable != null) data['is_available'] = isAvailable;

    await SupabaseConfig.client
        .from('menu_items')
        .update(data)
        .eq('id', itemId);

    // Update option categories if provided
    if (options != null) {
      // Delete existing option categories (this will cascade delete options)
      await SupabaseConfig.client
          .from('menu_item_option_categories')
          .delete()
          .eq('item_id', itemId);

      // Insert new option categories and their options
      if (options.isNotEmpty) {
        for (int categoryIndex = 0; categoryIndex < options.length; categoryIndex++) {
          final optionCategory = options[categoryIndex];
          
          // Insert option category
          final categoryData = {
            'item_id': itemId,
            'name': optionCategory.name,
            'description': optionCategory.description,
            'is_required': optionCategory.isRequired,
            'allow_multiple': optionCategory.allowMultiple,
            'display_order': categoryIndex,
          };

          final categoryResponse = await SupabaseConfig.client
              .from('menu_item_option_categories')
              .insert(categoryData)
              .select()
              .single();

          final createdCategoryId = categoryResponse['id'] as String;

          // Insert options for this category
          if (optionCategory.options.isNotEmpty) {
            final optionsData = optionCategory.options.asMap().entries.map((entry) => {
              'category_id': createdCategoryId,
              'name': entry.value.name,
              'price': entry.value.price,
              'is_available': entry.value.isAvailable,
              'display_order': entry.key,
            }).toList();

            await SupabaseConfig.client
                .from('menu_item_options')
                .insert(optionsData);
          }
        }
      }
    }

    await _loadItems();
  }

  Future<void> deleteItem(String itemId) async {
    await SupabaseConfig.client.from('menu_items').delete().eq('id', itemId);
    await _loadItems();
  }

  void refresh() {
    _loadItems();
  }
}
