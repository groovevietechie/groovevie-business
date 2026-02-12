import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/features/services/providers/service_provider.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/create_service_option_dialog.dart';
import 'package:groovevie_business/features/services/presentation/widgets/edit_service_option_dialog.dart';
import 'package:groovevie_business/features/services/presentation/screens/service_options_screen.dart';
import 'package:groovevie_business/core/utils/currency_formatter.dart';

class ServiceConfigurationScreen extends ConsumerStatefulWidget {
  final ServiceType? serviceType;
  final String? serviceTypeId;

  const ServiceConfigurationScreen({super.key, this.serviceType, this.serviceTypeId});

  @override
  ConsumerState<ServiceConfigurationScreen> createState() => _ServiceConfigurationScreenState();
}

class _ServiceConfigurationScreenState extends ConsumerState<ServiceConfigurationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _termsController = TextEditingController();
  final _conditionsController = TextEditingController();
  
  bool _isActive = true;
  bool _isLoading = false;

  // Room Booking specific fields
  final _basePriceController = TextEditingController();
  final _hourlyRateController = TextEditingController();
  final _minimumHoursController = TextEditingController();
  final _maximumHoursController = TextEditingController();

  // Party Booking specific fields
  final _basePartyPriceController = TextEditingController();
  final _perPersonRateController = TextEditingController();
  final _minimumGuestsController = TextEditingController();
  final _maximumGuestsController = TextEditingController();

  // Service option prices (excluding food and drinks)
  final Map<String, TextEditingController> _optionPriceControllers = {};

  // Custom service options for party booking and custom service types
  final List<CustomServiceOption> _customServiceOptions = [];

  @override
  void initState() {
    super.initState();
    _initializePriceControllers();
    _loadExistingConfiguration();
  }

  void _initializePriceControllers() {
    // Initialize price controllers for service options (excluding food and drinks)
    final pricableOptions = ['shisha', 'escorts', 'performers', 'branded_wears', 'accessories', 'dj_services'];
    for (final option in pricableOptions) {
      _optionPriceControllers[option] = TextEditingController(text: '0');
    }
  }

  void _loadExistingConfiguration() async {
    try {
      final configNotifier = ref.read(serviceConfigurationsProvider.notifier);
      ServiceConfiguration? existingConfig;
      
      if (widget.serviceType != null) {
        existingConfig = await configNotifier.getConfiguration(widget.serviceType!);
      } else if (widget.serviceTypeId != null) {
        existingConfig = await configNotifier.getConfigurationById(widget.serviceTypeId!);
      }
      
      if (existingConfig != null && mounted) {
        setState(() {
          _titleController.text = existingConfig!.title;
          _descriptionController.text = existingConfig.description;
          _termsController.text = existingConfig.terms;
          _conditionsController.text = existingConfig.conditions;
          _isActive = existingConfig.isActive;
          
          // Load pricing structure
          if (widget.serviceType == ServiceType.roomBooking || widget.serviceTypeId != null) {
            // Room booking and custom service types use the same pricing structure
            _basePriceController.text = existingConfig.pricingStructure['base_price']?.toString() ?? '5000';
            _hourlyRateController.text = existingConfig.pricingStructure['hourly_rate']?.toString() ?? '2000';
            _minimumHoursController.text = existingConfig.pricingStructure['minimum_hours']?.toString() ?? '2';
            _maximumHoursController.text = existingConfig.pricingStructure['maximum_hours']?.toString() ?? '24';
          } else if (widget.serviceType == ServiceType.partyBooking) {
            // Only party booking uses the party-specific pricing structure
            _basePartyPriceController.text = existingConfig.pricingStructure['base_price']?.toString() ?? '50000';
            _perPersonRateController.text = existingConfig.pricingStructure['per_person_rate']?.toString() ?? '3000';
            _minimumGuestsController.text = existingConfig.pricingStructure['minimum_guests']?.toString() ?? '10';
            _maximumGuestsController.text = existingConfig.pricingStructure['maximum_guests']?.toString() ?? '500';
          }
          
          // Load service option prices from custom fields (for room booking only)
          if (widget.serviceType == ServiceType.roomBooking && existingConfig.customFields['option_prices'] != null) {
            final optionPrices = Map<String, dynamic>.from(existingConfig.customFields['option_prices']);
            for (final entry in optionPrices.entries) {
              if (_optionPriceControllers.containsKey(entry.key)) {
                _optionPriceControllers[entry.key]!.text = entry.value.toString();
              }
            }
          }
          
          // Load custom service options for party booking and custom service types
          if ((widget.serviceType == ServiceType.partyBooking || widget.serviceTypeId != null) && 
              existingConfig.customFields['custom_options'] != null) {
            final customOptionsData = existingConfig.customFields['custom_options'] as List<dynamic>;
            _customServiceOptions.clear();
            _customServiceOptions.addAll(
              customOptionsData.map((data) => CustomServiceOption.fromJson(data as Map<String, dynamic>))
            );
          }
        });
      } else {
        _initializeDefaults();
      }
    } catch (e) {
      _initializeDefaults();
    }
  }

  void _initializeDefaults() {
    if (widget.serviceType == ServiceType.roomBooking) {
      _titleController.text = 'Room Booking Service';
      _descriptionController.text = 'Premium room booking with flexible pricing and duration options.';
      _basePriceController.text = '5000';
      _hourlyRateController.text = '2000';
      _minimumHoursController.text = '2';
      _maximumHoursController.text = '24';
    } else if (widget.serviceType == ServiceType.partyBooking) {
      _titleController.text = 'Party Booking Service';
      _descriptionController.text = 'Complete party planning service with entertainment, catering, and event management.';
      _basePartyPriceController.text = '50000';
      _perPersonRateController.text = '3000';
      _minimumGuestsController.text = '10';
      _maximumGuestsController.text = '500';
    } else if (widget.serviceTypeId != null) {
      // For custom service types, get the service name from the custom service types
      final customServiceTypesAsync = ref.read(customServiceTypesProvider);
      customServiceTypesAsync.whenData((customTypes) {
        final customType = customTypes.firstWhere(
          (type) => type.id == widget.serviceTypeId,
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
        _titleController.text = '${customType.name} Service';
        _descriptionController.text = customType.description.isNotEmpty 
            ? customType.description 
            : 'Professional ${customType.name.toLowerCase()} service with flexible pricing options.';
      });
      
      // Set default pricing values for custom service types
      _basePriceController.text = '1000';
      _hourlyRateController.text = '500';
      _minimumHoursController.text = '1';
      _maximumHoursController.text = '12';
    }

    _termsController.text = '''1. All bookings require 50% advance payment
2. Cancellation must be made 48 hours in advance
3. Additional charges may apply for extra services
4. Customer is responsible for any damages
5. Service provider reserves the right to modify terms''';

    _conditionsController.text = '''• Valid government ID required for booking
• No refund for no-shows
• Service subject to availability
• Prices may vary during peak seasons
• All services are subject to local regulations''';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _conditionsController.dispose();
    _basePriceController.dispose();
    _hourlyRateController.dispose();
    _minimumHoursController.dispose();
    _maximumHoursController.dispose();
    _basePartyPriceController.dispose();
    _perPersonRateController.dispose();
    _minimumGuestsController.dispose();
    _maximumGuestsController.dispose();
    
    // Dispose price controllers
    for (final controller in _optionPriceControllers.values) {
      controller.dispose();
    }
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customServiceTypesAsync = ref.watch(customServiceTypesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${_getServiceTypeLabel(customServiceTypesAsync)} Configuration'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveConfiguration,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information
              _buildSectionCard(
                'Basic Information',
                Ionicons.information_circle_outline,
                [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Service Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Active Service'),
                      const Spacer(),
                      Switch(
                        value: _isActive,
                        onChanged: (value) => setState(() => _isActive = value),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Pricing Structure
              _buildPricingSection(),
              const SizedBox(height: 24),

              // Service Options Management (for all service types)
              _buildServiceOptionsManagementSection(),
              const SizedBox(height: 24),

              // Terms and Conditions
              _buildSectionCard(
                'Terms & Conditions',
                Ionicons.document_text_outline,
                [
                  TextFormField(
                    controller: _termsController,
                    decoration: const InputDecoration(
                      labelText: 'Terms of Service',
                      border: OutlineInputBorder(),
                      hintText: 'Enter your terms of service...',
                    ),
                    maxLines: 8,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _conditionsController,
                    decoration: const InputDecoration(
                      labelText: 'Conditions & Policies',
                      border: OutlineInputBorder(),
                      hintText: 'Enter your conditions and policies...',
                    ),
                    maxLines: 6,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.black),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPricingSection() {
    final customServiceTypesAsync = ref.watch(customServiceTypesProvider);
    final sectionTitle = _getPricingSectionTitle(customServiceTypesAsync);
    
    if (widget.serviceType == ServiceType.roomBooking || widget.serviceTypeId != null) {
      // Room booking and custom service types use the same pricing structure
      return _buildSectionCard(
        sectionTitle,
        Ionicons.cash_outline,
        [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _basePriceController,
                  decoration: const InputDecoration(
                    labelText: 'Base Price (₦)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final price = double.tryParse(value!.trim());
                    if (price == null || price < 0) return 'Invalid amount';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _hourlyRateController,
                  decoration: const InputDecoration(
                    labelText: 'Hourly Rate (₦)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final price = double.tryParse(value!.trim());
                    if (price == null || price < 0) return 'Invalid amount';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minimumHoursController,
                  decoration: const InputDecoration(
                    labelText: 'Minimum Hours',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final hours = int.tryParse(value!.trim());
                    if (hours == null || hours < 1) return 'Invalid hours';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _maximumHoursController,
                  decoration: const InputDecoration(
                    labelText: 'Maximum Hours',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final hours = int.tryParse(value!.trim());
                    if (hours == null || hours < 1) return 'Invalid hours';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      );
    } else if (widget.serviceType == ServiceType.partyBooking) {
      // Only party booking uses the party-specific pricing structure
      return _buildSectionCard(
        sectionTitle,
        Ionicons.cash_outline,
        [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _basePartyPriceController,
                  decoration: const InputDecoration(
                    labelText: 'Base Party Price (₦)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final price = double.tryParse(value!.trim());
                    if (price == null || price < 0) return 'Invalid amount';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _perPersonRateController,
                  decoration: const InputDecoration(
                    labelText: 'Per Person Rate (₦)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final price = double.tryParse(value!.trim());
                    if (price == null || price < 0) return 'Invalid amount';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minimumGuestsController,
                  decoration: const InputDecoration(
                    labelText: 'Minimum Guests',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final guests = int.tryParse(value!.trim());
                    if (guests == null || guests < 1) return 'Invalid number';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _maximumGuestsController,
                  decoration: const InputDecoration(
                    labelText: 'Maximum Guests',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Required';
                    final guests = int.tryParse(value!.trim());
                    if (guests == null || guests < 1) return 'Invalid number';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      );
    } else {
      // Fallback case - should not happen, but default to room booking structure
      return _buildSectionCard(
        'Service Pricing',
        Ionicons.cash_outline,
        [
          const Text('Unexpected service type configuration'),
        ],
      );
    }
  }

  Widget _buildServiceOptionPricesSection() {
    final pricableOptions = {
      'shisha': 'Shisha Services',
      'escorts': 'Escort Services',
      'performers': 'Performers',
      'branded_wears': 'Branded Wears',
      'accessories': 'Accessories',
      'dj_services': 'DJ Services',
    };

    return _buildSectionCard(
      'Service Option Pricing',
      Ionicons.pricetag_outline,
      [
        const Text(
          'Set default prices for your service options:',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ...pricableOptions.entries.map((entry) {
          // All options are enabled for all service types now
          const isEnabled = true;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isEnabled ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _optionPriceControllers[entry.key],
                    enabled: isEnabled,
                    decoration: InputDecoration(
                      labelText: 'Price (₦)',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      filled: !isEnabled,
                      fillColor: Colors.grey[100],
                    ),
                    keyboardType: TextInputType.number,
                    validator: isEnabled ? (value) {
                      if (value?.isEmpty == true) return 'Required';
                      final price = double.tryParse(value!);
                      if (price == null || price < 0) return 'Invalid price';
                      return null;
                    } : null,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildServiceOptionsManagementSection() {
    return Column(
      children: [
        // Custom service options (for party booking and custom service types)
        if (widget.serviceType == ServiceType.partyBooking || widget.serviceTypeId != null) ...[
          _buildCustomServiceOptionsSection(),
          const SizedBox(height: 24),
        ],
        
        // Service option pricing (for room booking only)
        if (widget.serviceType == ServiceType.roomBooking) ...[
          _buildServiceOptionPricesSection(),
          const SizedBox(height: 24),
          _buildManageServiceOptionsSection(),
        ],
      ],
    );
  }

  Widget _buildManageServiceOptionsSection() {
    return _buildSectionCard(
      'Service Options',
      Ionicons.settings_outline,
      [
        const Text(
          'Create and manage service options that customers can add to their bookings:',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Consumer(
          builder: (context, ref, child) {
            final optionsAsync = ref.watch(serviceOptionsProvider);
            
            return optionsAsync.when(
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
                    Icon(Ionicons.warning, color: Colors.red.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Error loading service options: $error',
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),
              data: (options) {
                // Filter options excluding food and drinks
                final nonFoodDrinkOptions = options.where((option) => 
                  option.category.toLowerCase() != 'food' && 
                  option.category.toLowerCase() != 'drinks'
                ).toList();

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showCreateOptionDialog(context, ref),
                            icon: const Icon(Ionicons.add),
                            label: const Text('Add Service Option'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => _navigateToServiceOptions(context),
                          icon: const Icon(Ionicons.list),
                          label: const Text('View All'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[100],
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    if (nonFoodDrinkOptions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: nonFoodDrinkOptions.length,
                          itemBuilder: (context, index) {
                            final option = nonFoodDrinkOptions[index];
                            return _ServiceOptionListTile(
                              option: option,
                              onEdit: () => _showEditOptionDialog(context, ref, option),
                              onDelete: () => _showDeleteConfirmation(context, ref, option),
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Row(
                          children: [
                            Icon(Ionicons.information_circle, color: Colors.grey),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No service options created yet. Add your first service option to get started.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildCustomServiceOptionsSection() {
    return _buildSectionCard(
      'Service Options',
      Ionicons.options_outline,
      [
        Text(
          widget.serviceTypeId != null 
              ? 'Add custom options for this service type:'
              : 'Add custom options for this service:',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showAddCustomOptionDialog(),
                icon: const Icon(Ionicons.add),
                label: const Text('Add Option'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        if (_customServiceOptions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _customServiceOptions.length,
              itemBuilder: (context, index) {
                final option = _customServiceOptions[index];
                return _CustomServiceOptionTile(
                  option: option,
                  onEdit: () => _showEditCustomOptionDialog(option, index),
                  onDelete: () => _removeCustomOption(index),
                );
              },
            ),
          ),
        ] else ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Row(
              children: [
                Icon(Ionicons.information_circle, color: Colors.grey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No custom options added yet. Add options to customize this service.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showAddCustomOptionDialog() {
    showDialog(
      context: context,
      builder: (context) => _CustomServiceOptionDialog(
        onSave: (option) {
          setState(() {
            _customServiceOptions.add(option);
          });
        },
      ),
    );
  }

  void _showEditCustomOptionDialog(CustomServiceOption option, int index) {
    showDialog(
      context: context,
      builder: (context) => _CustomServiceOptionDialog(
        option: option,
        onSave: (updatedOption) {
          setState(() {
            _customServiceOptions[index] = updatedOption;
          });
        },
      ),
    );
  }

  void _removeCustomOption(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Option'),
        content: Text('Are you sure you want to remove "${_customServiceOptions[index].name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _customServiceOptions.removeAt(index);
              });
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  String _getServiceTypeLabel(AsyncValue<List<CustomServiceType>> customServiceTypesAsync) {
    if (widget.serviceType != null) {
      return widget.serviceType == ServiceType.roomBooking ? 'Room Booking' : 'Party Booking';
    } else if (widget.serviceTypeId != null) {
      return customServiceTypesAsync.when(
        data: (customTypes) {
          final customType = customTypes.firstWhere(
            (type) => type.id == widget.serviceTypeId,
            orElse: () => const CustomServiceType(
              id: '',
              businessId: '',
              name: 'Unknown Service',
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
          return customType.name;
        },
        loading: () => 'Service',
        error: (_, __) => 'Service',
      );
    } else {
      return 'Service';
    }
  }

  String _getPricingSectionTitle(AsyncValue<List<CustomServiceType>> customServiceTypesAsync) {
    if (widget.serviceType == ServiceType.roomBooking) {
      return 'Room Booking Pricing';
    } else if (widget.serviceType == ServiceType.partyBooking) {
      return 'Party Booking Pricing';
    } else if (widget.serviceTypeId != null) {
      return customServiceTypesAsync.when(
        data: (customTypes) {
          final customType = customTypes.firstWhere(
            (type) => type.id == widget.serviceTypeId,
            orElse: () => const CustomServiceType(
              id: '',
              businessId: '',
              name: 'Service',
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
          return '${customType.name} Pricing';
        },
        loading: () => 'Service Pricing',
        error: (_, __) => 'Service Pricing',
      );
    } else {
      return 'Service Pricing';
    }
  }

  void _showCreateOptionDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateServiceOptionDialog(
        onCreated: () {
          ref.read(serviceOptionsProvider.notifier).refresh();
        },
      ),
    );
  }

  void _showEditOptionDialog(BuildContext context, WidgetRef ref, ServiceOption option) {
    showDialog(
      context: context,
      builder: (context) => EditServiceOptionDialog(
        option: option,
        onUpdated: () {
          ref.read(serviceOptionsProvider.notifier).refresh();
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, ServiceOption option) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service Option'),
        content: Text('Are you sure you want to delete "${option.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(serviceOptionsProvider.notifier).deleteOption(option.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Service option deleted')),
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

  void _navigateToServiceOptions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ServiceOptionsScreen(),
      ),
    );
  }

  Future<void> _saveConfiguration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final business = ref.read(businessProvider).value;
      if (business == null) throw Exception('Business not found');

      Map<String, dynamic> pricingStructure;
      List<String> availableOptions;
      Map<String, dynamic> customFields;

      if (widget.serviceType == ServiceType.roomBooking) {
        pricingStructure = {
          'base_price': double.tryParse(_basePriceController.text.trim()) ?? 0.0,
          'hourly_rate': double.tryParse(_hourlyRateController.text.trim()) ?? 0.0,
          'minimum_hours': int.tryParse(_minimumHoursController.text.trim()) ?? 1,
          'maximum_hours': int.tryParse(_maximumHoursController.text.trim()) ?? 24,
        };
        // For room booking, get available options from created service options
        final serviceOptionsAsync = ref.read(serviceOptionsProvider);
        availableOptions = serviceOptionsAsync.when(
          data: (options) => options.map((option) => option.name).toList(),
          loading: () => <String>[],
          error: (_, __) => <String>[],
        );
        customFields = {
          'option_prices': _optionPriceControllers.map((key, controller) => 
              MapEntry(key, double.tryParse(controller.text.trim()) ?? 0.0)),
        };
      } else if (widget.serviceType == ServiceType.partyBooking) {
        pricingStructure = {
          'base_price': double.tryParse(_basePartyPriceController.text.trim()) ?? 0.0,
          'per_person_rate': double.tryParse(_perPersonRateController.text.trim()) ?? 0.0,
          'minimum_guests': int.tryParse(_minimumGuestsController.text.trim()) ?? 1,
          'maximum_guests': int.tryParse(_maximumGuestsController.text.trim()) ?? 100,
        };
        // For party booking, use custom service options like custom service types
        availableOptions = _customServiceOptions.map((option) => option.name).toList();
        customFields = {
          'custom_options': _customServiceOptions.map((option) => option.toJson()).toList(),
        };
      } else {
        // For custom service types, use basic pricing structure
        pricingStructure = {
          'base_price': double.tryParse(_basePriceController.text.trim()) ?? 0.0,
          'hourly_rate': double.tryParse(_hourlyRateController.text.trim()) ?? 0.0,
          'minimum_hours': int.tryParse(_minimumHoursController.text.trim()) ?? 1,
          'maximum_hours': int.tryParse(_maximumHoursController.text.trim()) ?? 12,
        };
        availableOptions = _customServiceOptions.map((option) => option.name).toList();
        
        // Build option prices map - ensure all values are valid numbers
        final optionPrices = <String, double>{};
        for (final entry in _optionPriceControllers.entries) {
          final price = double.tryParse(entry.value.text.trim()) ?? 0.0;
          optionPrices[entry.key] = price;
        }
        
        customFields = {
          'custom_options': _customServiceOptions.map((option) => option.toJson()).toList(),
          'option_prices': optionPrices,
        };
      }

      final configuration = ServiceConfiguration(
        id: '', // Let the repository handle ID generation/retrieval
        businessId: business.id,
        serviceType: widget.serviceTypeId != null ? null : widget.serviceType, // Ensure serviceType is null for custom types
        serviceTypeId: widget.serviceTypeId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        isActive: _isActive,
        pricingStructure: pricingStructure,
        availableOptions: availableOptions,
        terms: _termsController.text.trim(),
        conditions: _conditionsController.text.trim(),
        customFields: customFields,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save configuration using provider
      await ref.read(serviceConfigurationsProvider.notifier).saveConfiguration(configuration);

      if (mounted) {
        // Refresh the provider to ensure UI is updated
        ref.read(serviceConfigurationsProvider.notifier).refresh();
        
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service configuration saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving configuration: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

class _ServiceOptionListTile extends StatelessWidget {
  final ServiceOption option;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ServiceOptionListTile({
    required this.option,
    required this.onEdit,
    required this.onDelete,
  });

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'rooms':
        return Ionicons.bed_outline;
      case 'drinks':
        return Ionicons.wine_outline;
      case 'food':
        return Ionicons.restaurant_outline;
      case 'shisha':
        return Ionicons.cloud_outline;
      case 'escorts':
        return Ionicons.person_outline;
      case 'performers':
        return Ionicons.people_outline;
      case 'branded wears':
        return Ionicons.shirt_outline;
      case 'accessories':
        return Ionicons.diamond_outline;
      case 'dj services':
        return Ionicons.disc_outline;
      default:
        return Ionicons.options_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: option.isActive 
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _getCategoryIcon(option.category),
              color: option.isActive ? Colors.green : Colors.grey,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${option.category} • ${CurrencyFormatter.format(option.price)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: option.isActive ? Colors.green : Colors.grey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              option.isActive ? 'Active' : 'Inactive',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Ionicons.create_outline, size: 16),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Ionicons.trash_outline, size: 16, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit();
                  break;
                case 'delete':
                  onDelete();
                  break;
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CustomServiceOptionTile extends StatelessWidget {
  final CustomServiceOption option;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomServiceOptionTile({
    required this.option,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              option.isRequired ? Ionicons.star : Ionicons.options_outline,
              color: option.isRequired ? Colors.orange : Colors.blue,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      option.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (option.isRequired) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Required',
                          style: TextStyle(
                            fontSize: 8,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (option.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    option.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.format(option.price),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Ionicons.create_outline, size: 16),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Ionicons.trash_outline, size: 16, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Remove', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit();
                  break;
                case 'delete':
                  onDelete();
                  break;
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CustomServiceOptionDialog extends StatefulWidget {
  final CustomServiceOption? option;
  final Function(CustomServiceOption) onSave;

  const _CustomServiceOptionDialog({
    this.option,
    required this.onSave,
  });

  @override
  State<_CustomServiceOptionDialog> createState() => _CustomServiceOptionDialogState();
}

class _CustomServiceOptionDialogState extends State<_CustomServiceOptionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isRequired = false;

  @override
  void initState() {
    super.initState();
    if (widget.option != null) {
      _nameController.text = widget.option!.name;
      _descriptionController.text = widget.option!.description;
      _priceController.text = widget.option!.price.toString();
      _isRequired = widget.option!.isRequired;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final option = CustomServiceOption(
      id: widget.option?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text),
      isRequired: _isRequired,
    );

    widget.onSave(option);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Ionicons.options_outline,
                    color: Colors.blue[600],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.option != null ? 'Edit Service Option' : 'Add Service Option',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Ionicons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Option Name',
                  hintText: 'e.g., Premium Package, Extra Service',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Ionicons.text_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an option name';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Brief description of this option',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Ionicons.document_text_outline),
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Price (₦)',
                  hintText: '0.00',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Ionicons.cash_outline),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a price';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price < 0) {
                    return 'Please enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              CheckboxListTile(
                title: const Text('Required Option'),
                subtitle: const Text('Customers must select this option'),
                value: _isRequired,
                onChanged: (value) {
                  setState(() {
                    _isRequired = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(widget.option != null ? 'Update' : 'Add Option'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}