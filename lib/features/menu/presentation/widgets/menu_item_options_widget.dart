import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:groovevie_business/features/menu/models/menu_models.dart';

class MenuItemOptionsWidget extends StatefulWidget {
  final List<MenuItemOptionCategory> initialOptionCategories;
  final Function(List<MenuItemOptionCategory>) onOptionCategoriesChanged;

  const MenuItemOptionsWidget({
    super.key,
    required this.initialOptionCategories,
    required this.onOptionCategoriesChanged,
  });

  @override
  State<MenuItemOptionsWidget> createState() => _MenuItemOptionsWidgetState();
}

class _MenuItemOptionsWidgetState extends State<MenuItemOptionsWidget> {
  late List<_OptionCategoryItem> _optionCategories;

  @override
  void initState() {
    super.initState();
    _optionCategories = widget.initialOptionCategories
        .map((category) => _OptionCategoryItem(
              id: category.id,
              name: category.name,
              description: category.description,
              isRequired: category.isRequired,
              allowMultiple: category.allowMultiple,
              options: category.options
                  .map((option) => _OptionItem(
                        id: option.id,
                        name: option.name,
                        price: option.price,
                        isAvailable: option.isAvailable,
                      ))
                  .toList(),
            ))
        .toList();
  }

  void _addOptionCategory() {
    setState(() {
      _optionCategories.add(_OptionCategoryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        description: null,
        isRequired: false,
        allowMultiple: true,
        options: [],
      ));
    });
    _notifyChanges();
  }

  void _removeOptionCategory(int categoryIndex) {
    setState(() {
      _optionCategories.removeAt(categoryIndex);
    });
    _notifyChanges();
  }

  void _updateOptionCategory(int categoryIndex, {
    String? name,
    String? description,
    bool? isRequired,
    bool? allowMultiple,
  }) {
    setState(() {
      if (name != null) _optionCategories[categoryIndex].name = name;
      if (description != null) _optionCategories[categoryIndex].description = description;
      if (isRequired != null) _optionCategories[categoryIndex].isRequired = isRequired;
      if (allowMultiple != null) _optionCategories[categoryIndex].allowMultiple = allowMultiple;
    });
    _notifyChanges();
  }

  void _addOption(int categoryIndex) {
    setState(() {
      _optionCategories[categoryIndex].options.add(_OptionItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '',
        price: null,
        isAvailable: true,
      ));
    });
    _notifyChanges();
  }

  void _removeOption(int categoryIndex, int optionIndex) {
    setState(() {
      _optionCategories[categoryIndex].options.removeAt(optionIndex);
    });
    _notifyChanges();
  }

  void _updateOption(int categoryIndex, int optionIndex, {
    String? name,
    double? price,
    bool? isAvailable,
  }) {
    setState(() {
      if (name != null) _optionCategories[categoryIndex].options[optionIndex].name = name;
      if (price != null) _optionCategories[categoryIndex].options[optionIndex].price = price;
      if (isAvailable != null) _optionCategories[categoryIndex].options[optionIndex].isAvailable = isAvailable;
    });
    _notifyChanges();
  }

  void _notifyChanges() {
    final validCategories = _optionCategories
        .where((category) => category.name.trim().isNotEmpty)
        .map((category) {
          final validOptions = category.options
              .where((option) => option.name.trim().isNotEmpty)
              .map((option) => MenuItemOption(
                    id: option.id,
                    categoryId: category.id,
                    name: option.name.trim(),
                    price: option.price,
                    isAvailable: option.isAvailable,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ))
              .toList();

          return MenuItemOptionCategory(
            id: category.id,
            itemId: '', // Will be set when saving
            name: category.name.trim(),
            description: category.description?.trim(),
            isRequired: category.isRequired,
            allowMultiple: category.allowMultiple,
            options: validOptions,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        })
        .toList();

    widget.onOptionCategoriesChanged(validCategories);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Option Categories',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: _addOptionCategory,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Category'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Organize options into categories like "Protein", "Soup", "Extras", etc.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),

        if (_optionCategories.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No option categories added yet. Tap "Add Category" to create organized options for this item.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          )
        else
          ...List.generate(_optionCategories.length, (categoryIndex) {
            final category = _optionCategories[categoryIndex];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                initialValue: category.name,
                                decoration: const InputDecoration(
                                  labelText: 'Category Name *',
                                  hintText: 'e.g., Protein, Soup, Extras',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                onChanged: (value) => _updateOptionCategory(categoryIndex, name: value),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                initialValue: category.description ?? '',
                                decoration: const InputDecoration(
                                  labelText: 'Description (optional)',
                                  hintText: 'Brief description',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                onChanged: (value) => _updateOptionCategory(
                                  categoryIndex,
                                  description: value.isEmpty ? null : value,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => _removeOptionCategory(categoryIndex),
                              icon: const Icon(Icons.delete_outline),
                              color: Colors.red[600],
                              tooltip: 'Remove category',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                title: const Text('Required'),
                                subtitle: const Text('Customer must select at least one'),
                                value: category.isRequired,
                                onChanged: (value) => _updateOptionCategory(
                                  categoryIndex,
                                  isRequired: value ?? false,
                                ),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                title: const Text('Allow Multiple'),
                                subtitle: const Text('Customer can select multiple options'),
                                value: category.allowMultiple,
                                onChanged: (value) => _updateOptionCategory(
                                  categoryIndex,
                                  allowMultiple: value ?? true,
                                ),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Options Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Options',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _addOption(categoryIndex),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add Option'),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        if (category.options.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.grey[600], size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'No options in this category yet.',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...List.generate(category.options.length, (optionIndex) {
                            final option = category.options[optionIndex];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: TextFormField(
                                          initialValue: option.name,
                                          decoration: const InputDecoration(
                                            labelText: 'Option Name *',
                                            hintText: 'e.g., Beef, Chicken',
                                            isDense: true,
                                            contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                          ),
                                          onChanged: (value) => _updateOption(
                                            categoryIndex,
                                            optionIndex,
                                            name: value,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextFormField(
                                          initialValue: option.price?.toStringAsFixed(2) ?? '',
                                          decoration: const InputDecoration(
                                            labelText: 'Price (optional)',
                                            hintText: '0.00',
                                            prefixText: '₦ ',
                                            isDense: true,
                                            contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                          ),
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                                          ],
                                          onChanged: (value) {
                                            final price = value.trim().isEmpty ? null : double.tryParse(value.trim());
                                            _updateOption(categoryIndex, optionIndex, price: price);
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: () => _removeOption(categoryIndex, optionIndex),
                                        icon: const Icon(Icons.delete_outline),
                                        color: Colors.red[600],
                                        tooltip: 'Remove option',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: option.isAvailable,
                                        onChanged: (value) => _updateOption(
                                          categoryIndex,
                                          optionIndex,
                                          isAvailable: value ?? true,
                                        ),
                                      ),
                                      const Text('Available'),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _OptionCategoryItem {
  final String id;
  String name;
  String? description;
  bool isRequired;
  bool allowMultiple;
  List<_OptionItem> options;

  _OptionCategoryItem({
    required this.id,
    required this.name,
    this.description,
    required this.isRequired,
    required this.allowMultiple,
    required this.options,
  });
}

class _OptionItem {
  final String id;
  String name;
  double? price;
  bool isAvailable;

  _OptionItem({
    required this.id,
    required this.name,
    this.price,
    required this.isAvailable,
  });
}