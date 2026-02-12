import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/menu/models/menu_models.dart';
import 'package:groovevie_business/features/menu/providers/menu_provider.dart';
import 'package:groovevie_business/features/menu/presentation/screens/category_detail_screen.dart';
import 'package:groovevie_business/features/menu/presentation/widgets/create_category_dialog.dart';
import 'package:groovevie_business/features/menu/presentation/widgets/edit_category_dialog.dart';
import 'package:groovevie_business/features/menu/presentation/widgets/edit_menu_dialog.dart';
import 'package:groovevie_business/core/widgets/error_view.dart';

class MenuDetailScreen extends ConsumerStatefulWidget {
  final Menu menu;

  const MenuDetailScreen({super.key, required this.menu});

  @override
  ConsumerState<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends ConsumerState<MenuDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesState = ref.watch(menuCategoriesProvider(widget.menu.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.menu.name),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.settings_outline),
            onPressed: () => _showMenuSettings(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  prefixIcon: const Icon(Ionicons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Ionicons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide(
                      color: Theme.of(context).primaryColor,
                      width: 1,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              ),
            ),
          ),
          // Content
          Expanded(
            child: categoriesState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorView(
                error: error,
                stackTrace: stack,
                onRetry: () => ref.read(menuCategoriesProvider(widget.menu.id).notifier).refresh(),
              ),
              data: (categories) {
                final filteredCategories = categories.where((category) {
                  return category.name.toLowerCase().contains(_searchQuery) ||
                         (category.description?.toLowerCase().contains(_searchQuery) ?? false);
                }).toList();

                if (filteredCategories.isEmpty && categories.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.search, size: 64, color: Colors.black26),
                        const SizedBox(height: 16),
                        const Text(
                          'No categories found',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search for "$_searchQuery"',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  );
                }

                if (categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.list, size: 64, color: Colors.black26),
                        const SizedBox(height: 16),
                        const Text(
                          'No categories yet',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add categories to organize your menu',
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _showCreateCategoryDialog(context, ref),
                          icon: const Icon(Ionicons.add),
                          label: const Text('Add Category'),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filteredCategories.length,
                  itemBuilder: (context, index) {
                    final category = filteredCategories[index];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CategoryDetailScreen(
                                      menu: widget.menu,
                                      category: category,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black12,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                  children: [
                                    // Image or Icon
                                    category.imageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.network(
                                              category.imageUrl!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              height: double.infinity,
                                              errorBuilder: (context, error, stack) => const Center(
                                                child: Icon(
                                                  Ionicons.list,
                                                  size: 64,
                                                  color: Colors.black38,
                                                ),
                                              ),
                                            ),
                                          )
                                        : const Center(
                                            child: Icon(
                                              Ionicons.list,
                                              size: 64,
                                              color: Colors.black38,
                                            ),
                                          ),
                                    // Category Options
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: PopupMenuButton(
                                          icon: const Icon(Ionicons.ellipsis_vertical, size: 16, color: Colors.white),
                                          color: Colors.white,
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(Ionicons.create_outline, size: 16),
                                                  SizedBox(width: 8),
                                                  Text('Edit', style: TextStyle(fontSize: 12)),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(Ionicons.trash_outline, size: 16, color: Colors.red),
                                                  SizedBox(width: 8),
                                                  Text('Delete', style: TextStyle(fontSize: 12, color: Colors.red)),
                                                ],
                                              ),
                                            ),
                                          ],
                                          onSelected: (value) {
                                            switch (value) {
                                              case 'edit':
                                                _showEditCategoryDialog(context, ref, category);
                                                break;
                                              case 'delete':
                                                _showDeleteCategoryConfirmation(context, ref, category);
                                                break;
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            category.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateCategoryDialog(context, ref),
        child: const Icon(Ionicons.add),
      ),
    );
  }

  void _showCreateCategoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateCategoryDialog(
        menuId: widget.menu.id,
        onCreated: () {
          ref.read(menuCategoriesProvider(widget.menu.id).notifier).refresh();
        },
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, WidgetRef ref, MenuCategory category) {
    showDialog(
      context: context,
      builder: (context) => EditCategoryDialog(
        category: category,
        onUpdated: () {
          ref.read(menuCategoriesProvider(widget.menu.id).notifier).refresh();
        },
      ),
    );
  }

  void _showDeleteCategoryConfirmation(BuildContext context, WidgetRef ref, MenuCategory category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"? This will also delete all items in this category.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(menuCategoriesProvider(widget.menu.id).notifier).deleteCategory(category.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Category deleted')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showMenuSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _MenuSettingsSheet(
        menu: widget.menu,
        onMenuUpdated: () {
          // Refresh the menu data if needed
          ref.read(menusProvider.notifier).refresh();
        },
      ),
    );
  }
}

class _MenuSettingsSheet extends ConsumerStatefulWidget {
  final Menu menu;
  final VoidCallback? onMenuUpdated;

  const _MenuSettingsSheet({
    required this.menu,
    this.onMenuUpdated,
  });

  @override
  ConsumerState<_MenuSettingsSheet> createState() => _MenuSettingsSheetState();
}

class _MenuSettingsSheetState extends ConsumerState<_MenuSettingsSheet> {
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _isActive = widget.menu.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Menu Settings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Active'),
            subtitle: const Text('Menu is visible to customers'),
            value: _isActive,
            onChanged: (value) async {
              setState(() => _isActive = value);
              await ref.read(menusProvider.notifier).updateMenu(
                    widget.menu.id,
                    isActive: value,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(value ? 'Menu activated' : 'Menu deactivated'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _showEditMenuDialog(context);
            },
            icon: const Icon(Ionicons.create_outline),
            label: const Text('Edit Menu'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context);
            },
            icon: const Icon(Ionicons.trash_outline, color: Colors.red),
            label: const Text('Delete Menu', style: TextStyle(color: Colors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditMenuDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => EditMenuDialog(
        menu: widget.menu,
        onUpdated: () {
          widget.onMenuUpdated?.call();
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Menu'),
        content: Text('Are you sure you want to delete "${widget.menu.name}"? This will also delete all categories and items.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(menusProvider.notifier).deleteMenu(widget.menu.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close detail screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Menu deleted')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}