import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/menu/models/menu_models.dart';
import 'package:groovevie_business/features/menu/providers/menu_provider.dart';

class BulkAddItemsScreen extends ConsumerStatefulWidget {
  final Menu menu;
  final MenuCategory category;

  const BulkAddItemsScreen({
    super.key,
    required this.menu,
    required this.category,
  });

  @override
  ConsumerState<BulkAddItemsScreen> createState() => _BulkAddItemsScreenState();
}

class _BulkAddItemsScreenState extends ConsumerState<BulkAddItemsScreen> {
  final List<_BulkItem> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addEmptyItem();
  }

  void _addEmptyItem() {
    setState(() {
      _items.add(_BulkItem());
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  bool _validateItems() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item')),
      );
      return false;
    }

    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item ${i + 1}: Name is required')),
        );
        return false;
      }
      if (item.priceController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item ${i + 1}: Price is required')),
        );
        return false;
      }
      final price = double.tryParse(item.priceController.text.trim());
      if (price == null || price <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Item ${i + 1}: Invalid price')),
        );
        return false;
      }
    }

    return true;
  }

  Future<void> _handleSave() async {
    if (!_validateItems()) return;

    setState(() => _isLoading = true);

    try {
      final itemsData = _items.map((item) {
        return {
          'name': item.nameController.text.trim(),
          'description': item.descriptionController.text.trim().isEmpty
              ? null
              : item.descriptionController.text.trim(),
          'price': double.parse(item.priceController.text.trim()),
          'image_url': null,
          'is_available': item.isAvailable,
        };
      }).toList();

      await ref.read(categoryItemsProvider(widget.category.id).notifier).createBulkItems(itemsData);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_items.length} items added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    for (var item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Add Items'),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: _isLoading ? null : _handleSave,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save All', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black12,
            child: Row(
              children: [
                const Icon(Ionicons.information_circle_outline, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Adding items to: ${widget.category.name}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('No items added yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      return _BulkItemCard(
                        index: index,
                        item: _items[index],
                        onRemove: () => _removeItem(index),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _items.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Add All Items'),
                ),
              ),
            )
          : null,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEmptyItem,
        icon: const Icon(Ionicons.add),
        label: const Text('Add Another Item'),
      ),
    );
  }
}

class _BulkItem {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  bool isAvailable = true;

  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
  }
}

class _BulkItemCard extends StatefulWidget {
  final int index;
  final _BulkItem item;
  final VoidCallback onRemove;

  const _BulkItemCard({
    required this.index,
    required this.item,
    required this.onRemove,
  });

  @override
  State<_BulkItemCard> createState() => _BulkItemCardState();
}

class _BulkItemCardState extends State<_BulkItemCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Item ${widget.index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Ionicons.trash_outline, color: Colors.red),
                  onPressed: widget.onRemove,
                  tooltip: 'Remove item',
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: widget.item.nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name *',
                hintText: 'e.g., Margherita Pizza',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.item.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Brief description',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.item.priceController,
              decoration: const InputDecoration(
                labelText: 'Price *',
                hintText: '0.00',
                prefixText: '₦ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Available'),
              subtitle: const Text('Item is available for ordering'),
              value: widget.item.isAvailable,
              onChanged: (value) {
                setState(() {
                  widget.item.isAvailable = value;
                });
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
