import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/menu/models/menu_models.dart';
import 'package:groovevie_business/features/menu/providers/menu_provider.dart';
import 'package:groovevie_business/features/menu/presentation/screens/menu_detail_screen.dart';
import 'package:groovevie_business/features/menu/presentation/widgets/create_menu_dialog.dart';
import 'package:groovevie_business/features/menu/presentation/widgets/edit_menu_dialog.dart';
import 'package:groovevie_business/core/widgets/error_view.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

class MenuListScreen extends ConsumerWidget {
  const MenuListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _MenuListScreenContent(ref: ref);
  }
}

class _MenuListScreenContent extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _MenuListScreenContent({required this.ref});

  @override
  ConsumerState<_MenuListScreenContent> createState() => _MenuListScreenContentState();
}

class _MenuListScreenContentState extends ConsumerState<_MenuListScreenContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final businessState = widget.ref.watch(businessProvider);
    final menusState = widget.ref.watch(menusProvider);
    
    // Check if business exists before showing menu content
    if (businessState.value == null && !businessState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Menu Management'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Ionicons.business, size: 64, color: Colors.black26),
              SizedBox(height: 16),
              Text(
                'Business Profile Required',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Please complete your business setup first',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Management'),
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
                    hintText: 'Search menus...',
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
            child: menusState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorView(
                error: error,
                stackTrace: stack,
                onRetry: () => widget.ref.read(menusProvider.notifier).refresh(),
              ),
              data: (menus) {
                final filteredMenus = menus.where((menu) {
                  return menu.name.toLowerCase().contains(_searchQuery) ||
                         (menu.description?.toLowerCase().contains(_searchQuery) ?? false);
                }).toList();

                if (filteredMenus.isEmpty && menus.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.search, size: 64, color: Colors.black26),
                        const SizedBox(height: 16),
                        const Text(
                          'No menus found',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Try adjusting your search for "$_searchQuery"',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  );
                }

                if (menus.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Ionicons.restaurant, size: 64, color: Colors.black26),
                        const SizedBox(height: 16),
                        const Text(
                          'No menus yet',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Create your first menu to get started',
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _showCreateMenuDialog(context, widget.ref),
                          icon: const Icon(Ionicons.add),
                          label: const Text('Create Menu'),
                        ),
                      ],
                    ),
                  );
                }

                // Replace the GridView.builder section with this fixed version:

                return RefreshIndicator(
                  onRefresh: () async {
                    widget.ref.read(menusProvider.notifier).refresh();
                  },
                  color: Colors.black,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 16, // Reduced spacing since title is now inside
                      childAspectRatio: 0.85, // Adjusted to accommodate card + title
                    ),
                    itemCount: filteredMenus.length,
                  itemBuilder: (context, index) {
                    final menu = filteredMenus[index];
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
                                    builder: (context) => MenuDetailScreen(menu: menu),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: menu.isActive ? Colors.black : Colors.black12,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                  children: [
                                    // Image or Icon
                                    menu.imageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.network(
                                              menu.imageUrl!,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              height: double.infinity,
                                              errorBuilder: (context, error, stack) => Center(
                                                child: Icon(
                                                  Ionicons.restaurant,
                                                  size: 64,
                                                  color: menu.isActive ? Colors.white : Colors.black38,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Center(
                                            child: Icon(
                                              Ionicons.restaurant,
                                              size: 64,
                                              color: menu.isActive ? Colors.white : Colors.black38,
                                            ),
                                          ),
                                    // Active/Inactive Badge
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: menu.isActive ? Colors.green.withOpacity(0.9) : Colors.grey.withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.2),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          menu.isActive ? 'Active' : 'Inactive',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Menu Options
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
                                            PopupMenuItem(
                                              value: 'toggle',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    menu.isActive ? Ionicons.eye_off_outline : Ionicons.eye_outline,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    menu.isActive ? 'Deactivate' : 'Activate',
                                                    style: TextStyle(fontSize: 12),
                                                  ),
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
                                                _showEditMenuDialog(context, widget.ref, menu);
                                                break;
                                              case 'toggle':
                                                _toggleMenuStatus(widget.ref, menu);
                                                break;
                                              case 'delete':
                                                _showDeleteMenuConfirmation(context, widget.ref, menu);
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
                        // Menu Title below the card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            menu.name,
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateMenuDialog(context, widget.ref),
        child: const Icon(Ionicons.add),
      ),
    );
  }

  void _showCreateMenuDialog(BuildContext context, WidgetRef ref) {
    final business = ref.read(businessProvider).value;
    if (business == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete your business setup first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => CreateMenuDialog(
        onCreated: () {
          ref.read(menusProvider.notifier).refresh();
        },
      ),
    );
  }

  void _showEditMenuDialog(BuildContext context, WidgetRef ref, Menu menu) {
    showDialog(
      context: context,
      builder: (context) => EditMenuDialog(
        menu: menu,
        onUpdated: () {
          ref.read(menusProvider.notifier).refresh();
        },
      ),
    );
  }

  Future<void> _toggleMenuStatus(WidgetRef ref, Menu menu) async {
    await ref.read(menusProvider.notifier).updateMenu(
          menu.id,
          isActive: !menu.isActive,
        );
  }

  void _showDeleteMenuConfirmation(BuildContext context, WidgetRef ref, Menu menu) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Menu'),
        content: Text('Are you sure you want to delete "${menu.name}"? This will also delete all categories and items.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(menusProvider.notifier).deleteMenu(menu.id);
              if (context.mounted) {
                Navigator.pop(context);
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
