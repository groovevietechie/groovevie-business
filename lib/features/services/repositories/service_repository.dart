import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServiceRepository {
  final SupabaseClient _client = SupabaseConfig.client;

  Future<List<ServiceBooking>> getServiceBookings() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      final response = await _client
          .from('service_bookings')
          .select('*')
          .eq('business_id', businessId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ServiceBooking.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch service bookings: $e');
    }
  }

  Future<List<ServiceOption>> getServiceOptions() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      final response = await _client
          .from('service_options')
          .select('*')
          .eq('business_id', businessId)
          .order('category', ascending: true);

      return (response as List)
          .map((json) => ServiceOption.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch service options: $e');
    }
  }

  Future<ServiceMetrics> getServiceMetrics() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Get all bookings for metrics calculation
      final bookingsResponse = await _client
          .from('service_bookings')
          .select('*')
          .eq('business_id', businessId);

      final bookings = (bookingsResponse as List)
          .map((json) => ServiceBooking.fromJson(json))
          .toList();

      // Calculate metrics
      final totalBookings = bookings.length;
      final pendingBookings = bookings.where((b) => b.status == ServiceStatus.pending).length;
      final confirmedBookings = bookings.where((b) => b.status == ServiceStatus.confirmed).length;
      final completedBookings = bookings.where((b) => b.status == ServiceStatus.completed).length;
      final cancelledBookings = bookings.where((b) => b.status == ServiceStatus.cancelled).length;

      final totalRevenue = bookings
          .where((b) => b.status == ServiceStatus.completed)
          .fold(0.0, (sum, booking) => sum + booking.totalAmount);

      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      final todayRevenue = bookings
          .where((b) => 
              b.status == ServiceStatus.completed &&
              b.createdAt != null &&
              b.createdAt!.isAfter(todayStart) &&
              b.createdAt!.isBefore(todayEnd))
          .fold(0.0, (sum, booking) => sum + booking.totalAmount);

      // Get recent bookings (last 10)
      final recentBookings = bookings.take(10).toList();

      // Calculate top services (simplified - would need more complex logic for real implementation)
      final topServices = <TopServiceItem>[];

      return ServiceMetrics(
        totalBookings: totalBookings,
        pendingBookings: pendingBookings,
        confirmedBookings: confirmedBookings,
        completedBookings: completedBookings,
        cancelledBookings: cancelledBookings,
        totalRevenue: totalRevenue,
        todayRevenue: todayRevenue,
        recentBookings: recentBookings,
        topServices: topServices,
      );
    } catch (e) {
      throw Exception('Failed to fetch service metrics: $e');
    }
  }

  Future<void> createServiceBooking(ServiceBooking booking) async {
    try {
      final json = booking.toJson();
      // Remove timestamps for creation - let database handle them
      json.remove('created_at');
      json.remove('updated_at');
      
      await _client.from('service_bookings').insert(json);
    } catch (e) {
      throw Exception('Failed to create service booking: $e');
    }
  }

  Future<void> updateBookingStatus(String bookingId, ServiceStatus status) async {
    try {
      await _client
          .from('service_bookings')
          .update({'status': status.name, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', bookingId);
    } catch (e) {
      throw Exception('Failed to update booking status: $e');
    }
  }

  Future<void> deleteServiceBooking(String bookingId) async {
    try {
      await _client.from('service_bookings').delete().eq('id', bookingId);
    } catch (e) {
      throw Exception('Failed to delete service booking: $e');
    }
  }

  Future<void> createServiceOption(ServiceOption option) async {
    try {
      final json = option.toJson();
      // Remove timestamps for creation - let database handle them
      json.remove('created_at');
      json.remove('updated_at');
      
      await _client.from('service_options').insert(json);
    } catch (e) {
      throw Exception('Failed to create service option: $e');
    }
  }

  Future<void> updateServiceOption(ServiceOption option) async {
    try {
      await _client
          .from('service_options')
          .update(option.toJson())
          .eq('id', option.id);
    } catch (e) {
      throw Exception('Failed to update service option: $e');
    }
  }

  Future<void> deleteServiceOption(String optionId) async {
    try {
      await _client.from('service_options').delete().eq('id', optionId);
    } catch (e) {
      throw Exception('Failed to delete service option: $e');
    }
  }

  // Service Configuration methods
  Future<List<ServiceConfiguration>> getServiceConfigurations() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      final response = await _client
          .from('service_configurations')
          .select('*')
          .eq('business_id', businessId)
          .order('service_type', ascending: true);

      return (response as List)
          .map((json) => ServiceConfiguration.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch service configurations: $e');
    }
  }

  Future<ServiceConfiguration?> getServiceConfiguration(ServiceType serviceType) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Use the new database function for better performance
      final response = await _client
          .rpc('get_service_config_with_prices', params: {
            'p_business_id': businessId,
            'p_service_type': serviceType.name,
          });

      if (response == null || response.isEmpty) return null;
      
      final data = response.first;
      
      // Convert the function result to ServiceConfiguration format
      final configData = {
        'id': data['config_id'],
        'business_id': businessId,
        'service_type': serviceType.name,
        'title': data['title'],
        'description': data['description'],
        'is_active': data['is_active'],
        'pricing_structure': data['pricing_structure'],
        'available_options': data['available_options'],
        'terms': data['terms'],
        'conditions': data['conditions'],
        'custom_fields': {
          'option_prices': data['option_prices'],
          'drink_categories': data['drink_categories'],
        },
        'created_at': data['created_at'],
        'updated_at': data['updated_at'],
      };
      
      return ServiceConfiguration.fromJson(configData);
    } catch (e) {
      // Fallback to original method if the function doesn't exist yet
      try {
        final user = _client.auth.currentUser;
        if (user == null) throw Exception('User not authenticated');

        // Get business ID first
        final businessResponse = await _client
            .from('businesses')
            .select('id')
            .eq('owner_id', user.id)
            .single();

        final businessId = businessResponse['id'] as String;

        final response = await _client
            .from('service_configurations')
            .select('*')
            .eq('business_id', businessId)
            .eq('service_type', serviceType.name)
            .maybeSingle();

        if (response == null) return null;
        return ServiceConfiguration.fromJson(response);
      } catch (fallbackError) {
        throw Exception('Failed to fetch service configuration: $fallbackError');
      }
    }
  }

  Future<ServiceConfiguration> saveServiceConfiguration(ServiceConfiguration configuration) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Check if configuration has either serviceType or serviceTypeId
      if (configuration.serviceType == null && configuration.serviceTypeId == null) {
        throw Exception('Service type or service type ID is required');
      }
      
      ServiceConfiguration? existing;
      
      // Get existing configuration based on service type or service type ID
      if (configuration.serviceType != null) {
        existing = await getServiceConfiguration(configuration.serviceType!);
      } else if (configuration.serviceTypeId != null) {
        existing = await getServiceConfigurationById(configuration.serviceTypeId!);
      }
      
      if (existing != null) {
        // Update existing configuration
        final updatedConfig = configuration.copyWith(
          id: existing.id,
          businessId: businessId,
          updatedAt: DateTime.now(),
        );
        
        final updateResult = await _client
            .from('service_configurations')
            .update(updatedConfig.toJson())
            .eq('id', existing.id)
            .select()
            .single();
            
        return ServiceConfiguration.fromJson(updateResult);
      } else {
        // Create new configuration
        final newConfig = configuration.copyWith(
          businessId: businessId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final json = newConfig.toJson();
        // Remove timestamps for creation - let database handle them
        json.remove('created_at');
        json.remove('updated_at');
        
        final response = await _client
            .from('service_configurations')
            .insert(json)
            .select()
            .single();
            
        return ServiceConfiguration.fromJson(response);
      }
    } catch (e) {
      throw Exception('Failed to save service configuration: $e');
    }
  }

  Future<void> createServiceConfiguration(ServiceConfiguration configuration) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Create new configuration
      final newConfig = configuration.copyWith(
        businessId: businessId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      final json = newConfig.toJson();
      // Remove timestamps for creation - let database handle them
      json.remove('created_at');
      json.remove('updated_at');
      
      await _client.from('service_configurations').insert(json);
    } catch (e) {
      throw Exception('Failed to create service configuration: $e');
    }
  }

  Future<void> updateServiceConfiguration(ServiceConfiguration configuration) async {
    try {
      await _client
          .from('service_configurations')
          .update(configuration.toJson())
          .eq('id', configuration.id);
    } catch (e) {
      throw Exception('Failed to update service configuration: $e');
    }
  }

  Future<void> deleteServiceConfiguration(String configurationId) async {
    try {
      await _client.from('service_configurations').delete().eq('id', configurationId);
    } catch (e) {
      throw Exception('Failed to delete service configuration: $e');
    }
  }

  // New method to update service option prices efficiently
  Future<void> updateServiceOptionPrices(ServiceType serviceType, Map<String, double> optionPrices) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Try to use the new database function
      try {
        await _client.rpc('update_service_option_prices', params: {
          'p_business_id': businessId,
          'p_service_type': serviceType.name,
          'p_option_prices': optionPrices,
        });
      } catch (e) {
        // Fallback to manual update if function doesn't exist
        final existingConfig = await getServiceConfiguration(serviceType);
        if (existingConfig != null) {
          final updatedCustomFields = Map<String, dynamic>.from(existingConfig.customFields);
          updatedCustomFields['option_prices'] = optionPrices;
          
          await _client
              .from('service_configurations')
              .update({
                'custom_fields': updatedCustomFields,
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', existingConfig.id);
        }
      }
    } catch (e) {
      throw Exception('Failed to update service option prices: $e');
    }
  }

  // Custom Service Types methods
  Future<List<CustomServiceType>> getCustomServiceTypes() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Try to use the database function first
      try {
        final response = await _client.rpc('get_business_service_types', params: {
          'p_business_id': businessId,
        });

        return (response as List)
            .map((json) => CustomServiceType.fromJson(json))
            .toList();
      } catch (e) {
        // Fallback to direct query if function doesn't exist
        final response = await _client
            .from('service_types')
            .select('*')
            .eq('business_id', businessId)
            .order('display_order', ascending: true);

        return (response as List)
            .map((json) => CustomServiceType.fromJson(json))
            .toList();
      }
    } catch (e) {
      throw Exception('Failed to fetch custom service types: $e');
    }
  }

  Future<CustomServiceType> createCustomServiceType({
    required String name,
    required String description,
    String iconName = 'options_outline',
    String colorHex = '#000000',
    Map<String, dynamic> pricingStructure = const {},
    List<String> availableOptions = const [],
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Try to use the database function first
      try {
        final serviceTypeId = await _client.rpc('create_service_type_with_config', params: {
          'p_business_id': businessId,
          'p_name': name,
          'p_description': description,
          'p_icon_name': iconName,
          'p_color_hex': colorHex,
          'p_pricing_structure': pricingStructure,
          'p_available_options': availableOptions,
        });

        // Fetch the created service type
        final response = await _client
            .from('service_types')
            .select('*')
            .eq('id', serviceTypeId)
            .single();

        return CustomServiceType.fromJson(response);
      } catch (e) {
        // Fallback to manual creation
        final response = await _client
            .from('service_types')
            .insert({
              'business_id': businessId,
              'name': name,
              'description': description,
              'icon_name': iconName,
              'color_hex': colorHex,
              'default_pricing_structure': pricingStructure,
              'default_available_options': availableOptions,
            })
            .select()
            .single();

        return CustomServiceType.fromJson(response);
      }
    } catch (e) {
      throw Exception('Failed to create custom service type: $e');
    }
  }

  Future<void> updateCustomServiceType(CustomServiceType serviceType) async {
    try {
      await _client
          .from('service_types')
          .update(serviceType.toJson())
          .eq('id', serviceType.id);
    } catch (e) {
      throw Exception('Failed to update custom service type: $e');
    }
  }

  Future<void> deleteCustomServiceType(String serviceTypeId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      // Try to use the safe delete function
      try {
        await _client.rpc('delete_service_type_safe', params: {
          'p_business_id': businessId,
          'p_service_type_id': serviceTypeId,
        });
      } catch (e) {
        // Fallback to manual deletion
        await _client.from('service_types').delete().eq('id', serviceTypeId);
      }
    } catch (e) {
      throw Exception('Failed to delete custom service type: $e');
    }
  }

  Future<void> reorderCustomServiceTypes(List<CustomServiceType> serviceTypes) async {
    try {
      final batch = <Map<String, dynamic>>[];
      
      for (int i = 0; i < serviceTypes.length; i++) {
        batch.add({
          'id': serviceTypes[i].id,
          'display_order': i + 1,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      // Update all service types with new display orders
      for (final update in batch) {
        await _client
            .from('service_types')
            .update(update)
            .eq('id', update['id']);
      }
    } catch (e) {
      throw Exception('Failed to reorder custom service types: $e');
    }
  }

  // Updated method to get configuration by service type ID
  Future<ServiceConfiguration?> getServiceConfigurationById(String serviceTypeId) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get business ID first
      final businessResponse = await _client
          .from('businesses')
          .select('id')
          .eq('owner_id', user.id)
          .single();

      final businessId = businessResponse['id'] as String;

      final response = await _client
          .from('service_configurations')
          .select('*')
          .eq('business_id', businessId)
          .eq('service_type_id', serviceTypeId)
          .maybeSingle();
      
      if (response == null) return null;
      return ServiceConfiguration.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch service configuration: $e');
    }
  }
}
