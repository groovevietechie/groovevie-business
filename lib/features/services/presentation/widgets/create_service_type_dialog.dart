import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/services/providers/service_provider.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';

class CreateServiceTypeDialog extends ConsumerStatefulWidget {
  const CreateServiceTypeDialog({super.key});

  @override
  ConsumerState<CreateServiceTypeDialog> createState() => _CreateServiceTypeDialogState();
}

class _CreateServiceTypeDialogState extends ConsumerState<CreateServiceTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedIcon = 'options_outline';
  String _selectedColor = '#000000';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _availableIcons = [
    {'name': 'options_outline', 'icon': Ionicons.options_outline, 'label': 'Options'},
    {'name': 'restaurant_outline', 'icon': Ionicons.restaurant_outline, 'label': 'Restaurant'},
    {'name': 'car_outline', 'icon': Ionicons.car_outline, 'label': 'Transport'},
    {'name': 'fitness_outline', 'icon': Ionicons.fitness_outline, 'label': 'Fitness'},
    {'name': 'camera_outline', 'icon': Ionicons.camera_outline, 'label': 'Photography'},
    {'name': 'musical_notes_outline', 'icon': Ionicons.musical_notes_outline, 'label': 'Music'},
    {'name': 'cut_outline', 'icon': Ionicons.cut_outline, 'label': 'Beauty'},
    {'name': 'construct_outline', 'icon': Ionicons.construct_outline, 'label': 'Maintenance'},
    {'name': 'school_outline', 'icon': Ionicons.school_outline, 'label': 'Education'},
    {'name': 'medical_outline', 'icon': Ionicons.medical_outline, 'label': 'Health'},
    {'name': 'home_outline', 'icon': Ionicons.home_outline, 'label': 'Home Service'},
    {'name': 'business_outline', 'icon': Ionicons.business_outline, 'label': 'Business'},
  ];

  final List<Map<String, dynamic>> _availableColors = [
    {'name': 'Black', 'value': '#000000', 'color': Colors.black},
    {'name': 'Blue', 'value': '#2196F3', 'color': Colors.blue},
    {'name': 'Green', 'value': '#4CAF50', 'color': Colors.green},
    {'name': 'Orange', 'value': '#FF9800', 'color': Colors.orange},
    {'name': 'Purple', 'value': '#9C27B0', 'color': Colors.purple},
    {'name': 'Red', 'value': '#F44336', 'color': Colors.red},
    {'name': 'Teal', 'value': '#009688', 'color': Colors.teal},
    {'name': 'Indigo', 'value': '#3F51B5', 'color': Colors.indigo},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Color _getColorFromHex(String hexColor) {
    return Color(int.parse(hexColor.substring(1), radix: 16) + 0xFF000000);
  }

  Future<void> _createServiceType() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Create the service type
      final serviceType = await ref.read(customServiceTypesProvider.notifier).createServiceType(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        iconName: _selectedIcon,
        colorHex: _selectedColor,
      );

      // Automatically create a service configuration for this service type
      await ref.read(serviceConfigurationsProvider.notifier).saveConfiguration(
        ServiceConfiguration(
          id: '',
          businessId: '',
          serviceType: null,
          serviceTypeId: serviceType.id,
          title: '${_nameController.text.trim()} Service',
          description: _descriptionController.text.trim().isNotEmpty 
              ? _descriptionController.text.trim()
              : 'Professional ${_nameController.text.trim().toLowerCase()} service with flexible pricing options.',
          isActive: true,
          pricingStructure: {
            'base_price': 10000.0,
            'hourly_rate': 5000.0,
            'minimum_charge': 20000.0,
          },
          availableOptions: [],
          terms: '''1. All bookings require advance payment
2. Cancellation must be made 24 hours in advance
3. Additional charges may apply for extra services
4. Customer is responsible for any damages
5. Service provider reserves the right to modify terms''',
          conditions: '''• Valid government ID required for booking
• No refund for no-shows
• Service subject to availability
• Prices may vary during peak seasons
• All services are subject to local regulations''',
          customFields: {},
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Service type "${_nameController.text}" created successfully with default configuration'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create service type: $e'),
            backgroundColor: Colors.red,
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getColorFromHex(_selectedColor).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _availableIcons.firstWhere(
                        (icon) => icon['name'] == _selectedIcon,
                        orElse: () => _availableIcons.first,
                      )['icon'],
                      color: _getColorFromHex(_selectedColor),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Add Service Type',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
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
              
              // Service Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Service Name',
                  hintText: 'e.g., Photography, Catering, Transport',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Ionicons.text_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a service name';
                  }
                  if (value.trim().length < 2) {
                    return 'Service name must be at least 2 characters';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              
              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Brief description of this service type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Ionicons.document_text_outline),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),
              
              // Icon Selection
              const Text(
                'Choose Icon',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _availableIcons.length,
                  itemBuilder: (context, index) {
                    final iconData = _availableIcons[index];
                    final isSelected = _selectedIcon == iconData['name'];
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIcon = iconData['name'];
                        });
                      },
                      child: Container(
                        width: 60,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? _getColorFromHex(_selectedColor).withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                                ? _getColorFromHex(_selectedColor)
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              iconData['icon'],
                              color: isSelected 
                                  ? _getColorFromHex(_selectedColor)
                                  : Colors.grey[600],
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              iconData['label'],
                              style: TextStyle(
                                fontSize: 8,
                                color: isSelected 
                                    ? _getColorFromHex(_selectedColor)
                                    : Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              
              // Color Selection
              const Text(
                'Choose Color',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableColors.map((colorData) {
                  final isSelected = _selectedColor == colorData['value'];
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorData['value'];
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorData['color'],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.grey.withOpacity(0.3),
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Ionicons.checkmark,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createServiceType,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Create Service Type'),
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