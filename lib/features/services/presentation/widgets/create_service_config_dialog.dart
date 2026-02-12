import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/features/services/providers/services_provider.dart';
import 'package:groovevie_business/features/services/providers/service_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/create_service_type_dialog.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class CreateServiceConfigDialog extends ConsumerStatefulWidget {
  final ServiceConfiguration? configuration;
  final VoidCallback? onCreated;

  const CreateServiceConfigDialog({
    super.key,
    this.configuration,
    this.onCreated,
  });

  @override
  ConsumerState<CreateServiceConfigDialog> createState() => _CreateServiceConfigDialogState();
}

class _CreateServiceConfigDialogState extends ConsumerState<CreateServiceConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _termsController = TextEditingController();
  final _conditionsController = TextEditingController();
  
  String? _selectedServiceType = 'roomBooking';
  String? _selectedCustomServiceTypeId;
  bool _isActive = true;
  bool _isLoading = false;
  
  final List<String> _availableOptions = [];
  final Map<String, double> _optionPrices = {};
  final Map<String, dynamic> _pricingStructure = {};
  final Map<String, dynamic> _customFields = {};
  
  // Controllers for new option
  final _newOptionController = TextEditingController();
  final _newOptionPriceController = TextEditingController();
  
  // Controllers for pricing structure
  final _basePriceController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  final _minimumChargeController = TextEditingController();
  
  // Controllers for custom fields
  final _customFieldKeyController = TextEditingController();
  final _customFieldValueController = TextEditingController();

  // Number formatter for Nigerian Naira
  final _currencyFormatter = NumberFormat('#,###', 'en_US');

  String _formatCurrency(double amount) {
    return '₦${_currencyFormatter.format(amount.toInt())}';
  }

  @override
  void initState() {
    super.initState();
    if (widget.configuration != null) {
      _initializeFromConfiguration();
    }
  }

  void _initializeFromConfiguration() {
    final config = widget.configuration!;
    _titleController.text = config.title;
    _descriptionController.text = config.description;
    _termsController.text = config.terms;
    _conditionsController.text = config.conditions;
    
    // Handle both traditional and custom service types
    if (config.serviceType != null) {
      _selectedServiceType = config.serviceType!.name;
      _selectedCustomServiceTypeId = null;
    } else if (config.serviceTypeId != null) {
      _selectedServiceType = null;
      _selectedCustomServiceTypeId = config.serviceTypeId;
    } else {
      _selectedServiceType = 'roomBooking';
      _selectedCustomServiceTypeId = null;
    }
    
    _isActive = config.isActive;
    
    _availableOptions.addAll(config.availableOptions);
    _pricingStructure.addAll(config.pricingStructure);
    _customFields.addAll(config.customFields);
    
    // Initialize option prices from custom fields
    if (config.customFields['option_prices'] is Map) {
      final prices = config.customFields['option_prices'] as Map;
      for (final entry in prices.entries) {
        _optionPrices[entry.key.toString()] = (entry.value as num).toDouble();
      }
    }
    
    // Initialize pricing structure fields
    if (_pricingStructure['base_price'] != null) {
      _basePriceController.text = _pricingStructure['base_price'].toString();
    }
    if (_pricingStructure['hourly_rate'] != null) {
      _hourlyRateController.text = _pricingStructure['hourly_rate'].toString();
    }
    if (_pricingStructure['minimum_charge'] != null) {
      _minimumChargeController.text = _pricingStructure['minimum_charge'].toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _conditionsController.dispose();
    _newOptionController.dispose();
    _newOptionPriceController.dispose();
    _basePriceController.dispose();
    _hourlyRateController.dispose();
    _minimumChargeController.dispose();
    _customFieldKeyController.dispose();
    _customFieldValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.room_service_outlined,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.configuration == null ? 'Create Service' : 'Edit Service',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            
            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Service Type Selection
                      Text(
                        'Service Type',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Consumer(
                        builder: (context, ref, child) {
                          final customServiceTypesAsync = ref.watch(customServiceTypesProvider);
                          
                          return customServiceTypesAsync.when(
                            loading: () => const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            error: (error, stack) => Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error, color: Colors.red.shade600),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Error loading service types: $error',
                                      style: TextStyle(color: Colors.red.shade700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            data: (customServiceTypes) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Service Type Dropdown
                                DropdownButtonFormField<String>(
                                  value: _selectedServiceType ?? _selectedCustomServiceTypeId,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'Select service type',
                                  ),
                                  items: [
                                    // Traditional service types
                                    const DropdownMenuItem(
                                      value: 'roomBooking',
                                      child: Row(
                                        children: [
                                          Icon(Ionicons.bed_outline, size: 16),
                                          SizedBox(width: 8),
                                          Text('Room Booking'),
                                        ],
                                      ),
                                    ),
                                    const DropdownMenuItem(
                                      value: 'partyBooking',
                                      child: Row(
                                        children: [
                                          Icon(Ionicons.partly_sunny_outline, size: 16),
                                          SizedBox(width: 8),
                                          Text('Party Booking'),
                                        ],
                                      ),
                                    ),
                                    // Custom service types
                                    ...customServiceTypes.map((customType) {
                                      return DropdownMenuItem(
                                        value: customType.id,
                                        child: Row(
                                          children: [
                                            Icon(
                                              _getIconFromName(customType.iconName),
                                              size: 16,
                                              color: _getColorFromHex(customType.colorHex),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(customType.name),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        if (value == 'roomBooking' || value == 'partyBooking') {
                                          _selectedServiceType = value;
                                          _selectedCustomServiceTypeId = null;
                                          _loadServiceTypeDefaults(value);
                                        } else {
                                          _selectedServiceType = null;
                                          _selectedCustomServiceTypeId = value;
                                          _loadCustomServiceTypeDefaults(value, customServiceTypes);
                                        }
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                // Add new service type button
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _showCreateServiceTypeDialog(context, ref),
                                        icon: const Icon(Ionicons.add),
                                        label: const Text('Create New Service Type'),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Title
                      Text(
                        'Title',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter service title',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Title is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Description
                      Text(
                        'Description',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter service description',
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Description is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      
                      // Pricing Structure Section
                      Text(
                        'Pricing Structure',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _basePriceController,
                                      decoration: const InputDecoration(
                                        labelText: 'Base Price',
                                        prefixText: '₦',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _hourlyRateController,
                                      decoration: const InputDecoration(
                                        labelText: 'Hourly Rate',
                                        prefixText: '₦',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _minimumChargeController,
                                decoration: const InputDecoration(
                                  labelText: 'Minimum Charge',
                                  prefixText: '₦',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Available Options Section
                      Text(
                        'Available Options',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Add new option
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: _newOptionController,
                                      decoration: const InputDecoration(
                                        labelText: 'Option Name',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _newOptionPriceController,
                                      decoration: const InputDecoration(
                                        labelText: 'Price',
                                        prefixText: '₦',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: _addOption,
                                    child: const Text('Add'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Professional options button
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _addProfessionalOptions,
                                      icon: const Icon(Icons.business_center),
                                      label: const Text('Add Professional Options'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Options list
                              if (_availableOptions.isNotEmpty) ...[
                                const Divider(),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _availableOptions.length,
                                  itemBuilder: (context, index) {
                                    final option = _availableOptions[index];
                                    final price = _optionPrices[option] ?? 0.0;
                                    return ListTile(
                                      title: Text(option),
                                      subtitle: Text(_formatCurrency(price)),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined),
                                            onPressed: () => _editOption(index),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline),
                                            onPressed: () => _removeOption(index),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Custom Fields Section
                      Text(
                        'Custom Fields',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Add new custom field
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _customFieldKeyController,
                                      decoration: const InputDecoration(
                                        labelText: 'Field Name',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _customFieldValueController,
                                      decoration: const InputDecoration(
                                        labelText: 'Field Value',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: _addCustomField,
                                    child: const Text('Add'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Professional custom fields button
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _addProfessionalCustomFields,
                                      icon: const Icon(Icons.settings_suggest),
                                      label: const Text('Add Standard Fields'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Custom fields list
                              if (_customFields.isNotEmpty) ...[
                                const Divider(),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _customFields.length,
                                  itemBuilder: (context, index) {
                                    final key = _customFields.keys.elementAt(index);
                                    final value = _customFields[key];
                                    if (key == 'option_prices') return const SizedBox.shrink();
                                    return ListTile(
                                      title: Text(key),
                                      subtitle: Text(value.toString()),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined),
                                            onPressed: () => _editCustomField(key),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline),
                                            onPressed: () => _removeCustomField(key),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Terms
                      Text(
                        'Terms',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _termsController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter terms and conditions',
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Terms are required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Conditions
                      Text(
                        'Conditions',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _conditionsController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Enter booking conditions',
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Conditions are required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Active Status
                      SwitchListTile(
                        title: const Text('Active'),
                        subtitle: const Text('Service is available for booking'),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveConfiguration,
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(widget.configuration == null ? 'Create' : 'Update'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveConfiguration() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Build pricing structure
      final pricingStructure = <String, dynamic>{};
      if (_basePriceController.text.isNotEmpty) {
        pricingStructure['base_price'] = double.tryParse(_basePriceController.text) ?? 0.0;
      }
      if (_hourlyRateController.text.isNotEmpty) {
        pricingStructure['hourly_rate'] = double.tryParse(_hourlyRateController.text) ?? 0.0;
      }
      if (_minimumChargeController.text.isNotEmpty) {
        pricingStructure['minimum_charge'] = double.tryParse(_minimumChargeController.text) ?? 0.0;
      }
      
      // Build custom fields including option prices
      final customFields = Map<String, dynamic>.from(_customFields);
      if (_optionPrices.isNotEmpty) {
        customFields['option_prices'] = _optionPrices;
      }
      
      final configuration = ServiceConfiguration(
        id: widget.configuration?.id ?? '',
        businessId: widget.configuration?.businessId ?? '',
        serviceType: _selectedServiceType != null 
            ? ServiceType.values.firstWhere(
                (e) => e.name == _selectedServiceType,
                orElse: () => ServiceType.roomBooking,
              )
            : null,
        serviceTypeId: _selectedCustomServiceTypeId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? '' 
            : _descriptionController.text.trim(),
        isActive: _isActive,
        pricingStructure: pricingStructure,
        availableOptions: _availableOptions,
        terms: _termsController.text.trim(),
        conditions: _conditionsController.text.trim(),
        customFields: customFields,
        createdAt: widget.configuration?.createdAt,
        updatedAt: DateTime.now(),
      );
      
      if (widget.configuration == null) {
        await ref.read(servicesProvider.notifier).createServiceConfiguration(configuration);
      } else {
        await ref.read(servicesProvider.notifier).updateServiceConfiguration(configuration);
      }
      
      widget.onCreated?.call();
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.configuration == null 
                  ? 'Service created successfully' 
                  : 'Service updated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _addOption() {
    final optionName = _newOptionController.text.trim();
    final priceText = _newOptionPriceController.text.trim();
    
    if (optionName.isEmpty) return;
    
    final price = double.tryParse(priceText) ?? 0.0;
    
    setState(() {
      _availableOptions.add(optionName);
      _optionPrices[optionName] = price;
      _newOptionController.clear();
      _newOptionPriceController.clear();
    });
  }

  void _removeOption(int index) {
    setState(() {
      final option = _availableOptions[index];
      _availableOptions.removeAt(index);
      _optionPrices.remove(option);
    });
  }

  void _editOption(int index) {
    final option = _availableOptions[index];
    final price = _optionPrices[option] ?? 0.0;
    
    final nameController = TextEditingController(text: option);
    final priceController = TextEditingController(text: price.toInt().toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Option'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Option Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixText: '₦',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = nameController.text.trim();
              final newPrice = double.tryParse(priceController.text.trim()) ?? 0.0;
              
              if (newName.isNotEmpty) {
                setState(() {
                  // Remove old entry
                  _availableOptions.removeAt(index);
                  _optionPrices.remove(option);
                  
                  // Add updated entry
                  _availableOptions.insert(index, newName);
                  _optionPrices[newName] = newPrice;
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _addCustomField() {
    final key = _customFieldKeyController.text.trim();
    final value = _customFieldValueController.text.trim();
    
    if (key.isEmpty || value.isEmpty) return;
    
    setState(() {
      _customFields[key] = value;
      _customFieldKeyController.clear();
      _customFieldValueController.clear();
    });
  }

  void _removeCustomField(String key) {
    setState(() {
      _customFields.remove(key);
    });
  }

  void _editCustomField(String key) {
    final value = _customFields[key];
    
    final keyController = TextEditingController(text: key);
    final valueController = TextEditingController(text: value.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Custom Field'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyController,
              decoration: const InputDecoration(
                labelText: 'Field Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: valueController,
              decoration: const InputDecoration(
                labelText: 'Field Value',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newKey = keyController.text.trim();
              final newValue = valueController.text.trim();
              
              if (newKey.isNotEmpty && newValue.isNotEmpty) {
                setState(() {
                  // Remove old entry if key changed
                  if (newKey != key) {
                    _customFields.remove(key);
                  }
                  
                  // Add updated entry
                  _customFields[newKey] = newValue;
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _loadServiceTypeDefaults(String serviceType) {
    // Clear existing options and pricing
    _availableOptions.clear();
    _optionPrices.clear();
    _basePriceController.clear();
    _hourlyRateController.clear();
    _minimumChargeController.clear();
    
    // Load defaults based on service type
    switch (serviceType) {
      case 'roomBooking':
        _availableOptions.addAll([
          'Standard Room',
          'Deluxe Room',
          'VIP Room',
          'Conference Room',
          'Meeting Room',
        ]);
        _optionPrices.addAll({
          'Standard Room': 25000.0,
          'Deluxe Room': 50000.0,
          'VIP Room': 100000.0,
          'Conference Room': 75000.0,
          'Meeting Room': 35000.0,
        });
        _basePriceController.text = '25000';
        _hourlyRateController.text = '12500';
        _minimumChargeController.text = '50000';
        break;
        
      case 'partyBooking':
        _availableOptions.addAll([
          'DJ Service',
          'Catering',
          'Decoration',
          'Photography',
          'Security',
          'Sound System',
          'Lighting',
          'Entertainment',
        ]);
        _optionPrices.addAll({
          'DJ Service': 150000.0,
          'Catering': 12500.0, // per person
          'Decoration': 100000.0,
          'Photography': 200000.0,
          'Security': 75000.0,
          'Sound System': 125000.0,
          'Lighting': 90000.0,
          'Entertainment': 250000.0,
        });
        _basePriceController.text = '250000';
        _hourlyRateController.text = '50000';
        _minimumChargeController.text = '500000';
        break;
    }
    
    setState(() {});
  }

  void _loadCustomServiceTypeDefaults(String serviceTypeId, List<CustomServiceType> customServiceTypes) {
    // Clear existing options and pricing
    _availableOptions.clear();
    _optionPrices.clear();
    _basePriceController.clear();
    _hourlyRateController.clear();
    _minimumChargeController.clear();
    
    // Find the custom service type
    final customType = customServiceTypes.firstWhere(
      (type) => type.id == serviceTypeId,
      orElse: () => const CustomServiceType(
        id: '',
        businessId: '',
        name: 'Custom Service',
        description: '',
        iconName: 'options_outline',
        colorHex: '#000000',
        isActive: true,
        displayOrder: 0,
        defaultPricingStructure: {},
        defaultAvailableOptions: [],
        metadata: {},
      ),
    );
    
    // Load defaults from custom service type
    _availableOptions.addAll(customType.defaultAvailableOptions);
    
    // Load default pricing structure
    if (customType.defaultPricingStructure['base_price'] != null) {
      _basePriceController.text = customType.defaultPricingStructure['base_price'].toString();
    } else {
      _basePriceController.text = '10000';
    }
    
    if (customType.defaultPricingStructure['hourly_rate'] != null) {
      _hourlyRateController.text = customType.defaultPricingStructure['hourly_rate'].toString();
    } else {
      _hourlyRateController.text = '5000';
    }
    
    if (customType.defaultPricingStructure['minimum_charge'] != null) {
      _minimumChargeController.text = customType.defaultPricingStructure['minimum_charge'].toString();
    } else {
      _minimumChargeController.text = '20000';
    }
    
    // Set default option prices
    for (final option in _availableOptions) {
      _optionPrices[option] = 10000.0; // Default price
    }
    
    setState(() {});
  }

  IconData _getIconFromName(String iconName) {
    switch (iconName) {
      case 'restaurant_outline':
        return Ionicons.restaurant_outline;
      case 'car_outline':
        return Ionicons.car_outline;
      case 'fitness_outline':
        return Ionicons.fitness_outline;
      case 'camera_outline':
        return Ionicons.camera_outline;
      case 'musical_notes_outline':
        return Ionicons.musical_notes_outline;
      case 'cut_outline':
        return Ionicons.cut_outline;
      case 'construct_outline':
        return Ionicons.construct_outline;
      case 'school_outline':
        return Ionicons.school_outline;
      case 'medical_outline':
        return Ionicons.medical_outline;
      case 'home_outline':
        return Ionicons.home_outline;
      case 'business_outline':
        return Ionicons.business_outline;
      case 'bed_outline':
        return Ionicons.bed_outline;
      case 'party_outline':
        return Ionicons.wine_outline;
      default:
        return Ionicons.options_outline;
    }
  }

  Color _getColorFromHex(String hexColor) {
    return Color(int.parse(hexColor.substring(1), radix: 16) + 0xFF000000);
  }

  Future<void> _showCreateServiceTypeDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreateServiceTypeDialog(),
    );
    
    if (result == true) {
      // Refresh the custom service types
      ref.refresh(customServiceTypesProvider);
    }
  }

  void _addProfessionalOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Professional Options'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select professional options to add:'),
              const SizedBox(height: 16),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: _getProfessionalOptions().map((option) {
                    final isAdded = _availableOptions.contains(option['name']);
                    return CheckboxListTile(
                      title: Text(option['name'] as String),
                      subtitle: Text(_formatCurrency(option['price'] as double)),
                      value: isAdded,
                      onChanged: (value) {
                        setState(() {
                          if (value == true && !isAdded) {
                            _availableOptions.add(option['name'] as String);
                            _optionPrices[option['name'] as String] = option['price'] as double;
                          } else if (value == false && isAdded) {
                            _availableOptions.remove(option['name']);
                            _optionPrices.remove(option['name']);
                          }
                        });
                        Navigator.of(context).pop();
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getProfessionalOptions() {
    if (_selectedServiceType != null) {
      switch (_selectedServiceType) {
        case 'roomBooking':
          return [
            {'name': 'Executive Suite', 'price': 150000.0},
            {'name': 'Boardroom', 'price': 100000.0},
            {'name': 'Training Room', 'price': 60000.0},
            {'name': 'Presentation Equipment', 'price': 40000.0},
            {'name': 'Catering Service', 'price': 15000.0},
            {'name': 'Technical Support', 'price': 50000.0},
            {'name': 'Parking Space', 'price': 10000.0},
            {'name': 'WiFi Premium', 'price': 7500.0},
          ];
        case 'partyBooking':
          return [
            {'name': 'Live Band', 'price': 400000.0},
            {'name': 'Professional MC', 'price': 150000.0},
            {'name': 'Premium Bar Service', 'price': 250000.0},
            {'name': 'Valet Parking', 'price': 100000.0},
            {'name': 'Event Coordinator', 'price': 200000.0},
            {'name': 'Floral Arrangements', 'price': 125000.0},
            {'name': 'Photo Booth', 'price': 175000.0},
            {'name': 'Video Recording', 'price': 300000.0},
          ];
        default:
          return [];
      }
    } else {
      // For custom service types, provide generic professional options
      return [
        {'name': 'Premium Package', 'price': 100000.0},
        {'name': 'Standard Package', 'price': 50000.0},
        {'name': 'Basic Package', 'price': 25000.0},
        {'name': 'Additional Support', 'price': 30000.0},
        {'name': 'Extended Service', 'price': 40000.0},
        {'name': 'Premium Support', 'price': 60000.0},
        {'name': 'Express Service', 'price': 75000.0},
        {'name': 'Consultation', 'price': 20000.0},
      ];
    }
  }

  void _addProfessionalCustomFields() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Standard Fields'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select standard fields to add:'),
              const SizedBox(height: 16),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: _getStandardCustomFields().map((field) {
                    final isAdded = _customFields.containsKey(field['key']);
                    return CheckboxListTile(
                      title: Text(field['name'] as String),
                      subtitle: Text(field['description'] as String),
                      value: isAdded,
                      onChanged: (value) {
                        setState(() {
                          if (value == true && !isAdded) {
                            _customFields[field['key'] as String] = field['defaultValue'];
                          } else if (value == false && isAdded) {
                            _customFields.remove(field['key']);
                          }
                        });
                        Navigator.of(context).pop();
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getStandardCustomFields() {
    return [
      {
        'key': 'cancellation_policy',
        'name': 'Cancellation Policy',
        'description': 'Cancellation terms and conditions',
        'defaultValue': '24 hours notice required for cancellation',
      },
      {
        'key': 'advance_payment',
        'name': 'Advance Payment',
        'description': 'Required advance payment percentage',
        'defaultValue': '50%',
      },
      {
        'key': 'capacity_limit',
        'name': 'Capacity Limit',
        'description': 'Maximum number of participants',
        'defaultValue': '100',
      },
      {
        'key': 'duration_limit',
        'name': 'Duration Limit',
        'description': 'Maximum booking duration in hours',
        'defaultValue': '8',
      },
      {
        'key': 'setup_time',
        'name': 'Setup Time',
        'description': 'Required setup time before event',
        'defaultValue': '2 hours',
      },
      {
        'key': 'cleanup_time',
        'name': 'Cleanup Time',
        'description': 'Required cleanup time after event',
        'defaultValue': '1 hour',
      },
      {
        'key': 'security_deposit',
        'name': 'Security Deposit',
        'description': 'Refundable security deposit amount',
        'defaultValue': '100000',
      },
      {
        'key': 'insurance_required',
        'name': 'Insurance Required',
        'description': 'Whether event insurance is required',
        'defaultValue': 'false',
      },
      {
        'key': 'age_restriction',
        'name': 'Age Restriction',
        'description': 'Minimum age requirement',
        'defaultValue': '18+',
      },
      {
        'key': 'dress_code',
        'name': 'Dress Code',
        'description': 'Required dress code for the service',
        'defaultValue': 'Smart casual',
      },
    ];
  }
}