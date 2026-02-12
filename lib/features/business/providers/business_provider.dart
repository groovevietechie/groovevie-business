import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/business/models/business_model.dart';
import 'package:groovevie_business/features/business/models/device_link_model.dart';

final businessProvider = StateNotifierProvider<BusinessNotifier, AsyncValue<Business?>>((ref) {
  return BusinessNotifier();
});

class BusinessNotifier extends StateNotifier<AsyncValue<Business?>> {
  BusinessNotifier() : super(const AsyncValue.loading()) {
    _loadBusiness();
  }

  Future<void> _loadBusiness() async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;
      if (userId == null) {
        state = const AsyncValue.data(null);
        return;
      }

      // First try to get business data with all columns
      Map<String, dynamic>? response;
      try {
        response = await SupabaseConfig.client
            .from('businesses')
            .select()
            .eq('owner_id', userId)
            .maybeSingle();
      } catch (e) {
        // If there's an error (possibly due to missing link_code column),
        // try with explicit column selection excluding link_code
        response = await SupabaseConfig.client
            .from('businesses')
            .select('id, owner_id, name, slug, address, phone, hours, logo_url, theme_color_hex, is_active, created_at, updated_at')
            .eq('owner_id', userId)
            .maybeSingle();
      }

      if (response == null) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.data(Business.fromJson(response));
      }
    } catch (e, stack) {
      print('Business loading error: $e');
      print('Stack trace: $stack');
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Business> createBusiness({
    required String name,
    required String slug,
    String? address,
    String? phone,
    Map<String, dynamic>? hours,
    String? logoUrl,
    String themeColorHex = '#000000',
  }) async {
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final data = {
      'owner_id': userId,
      'name': name,
      'slug': slug,
      'address': address,
      'phone': phone,
      'hours': hours,
      'logo_url': logoUrl,
      'theme_color_hex': themeColorHex,
      'is_active': true,
    };

    final response = await SupabaseConfig.client
        .from('businesses')
        .insert(data)
        .select()
        .single();

    final business = Business.fromJson(response);
    state = AsyncValue.data(business);
    
    // Small delay to ensure state propagation
    await Future.delayed(const Duration(milliseconds: 100));
    
    return business;
  }

  Future<void> updateBusiness({
    String? name,
    String? address,
    String? phone,
    Map<String, dynamic>? hours,
    String? logoUrl,
    String? themeColorHex,
    String? paymentAccountNumber,
    String? paymentAccountName,
    String? paymentBank,
    bool? isActive,
  }) async {
    final currentBusiness = state.value;
    if (currentBusiness == null) throw Exception('No business to update');

    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (address != null) data['address'] = address;
    if (phone != null) data['phone'] = phone;
    if (hours != null) data['hours'] = hours;
    if (logoUrl != null) data['logo_url'] = logoUrl;
    if (themeColorHex != null) data['theme_color_hex'] = themeColorHex;
    if (paymentAccountNumber != null) data['payment_account_number'] = paymentAccountNumber;
    if (paymentAccountName != null) data['payment_account_name'] = paymentAccountName;
    if (paymentBank != null) data['payment_bank'] = paymentBank;
    if (isActive != null) data['is_active'] = isActive;

    final response = await SupabaseConfig.client
        .from('businesses')
        .update(data)
        .eq('id', currentBusiness.id)
        .select()
        .single();

    state = AsyncValue.data(Business.fromJson(response));
  }

  Future<String> generateSlug(String businessName) async {
    final response = await SupabaseConfig.client
        .rpc('generate_business_slug', params: {'business_name': businessName});
    return response as String;
  }

  Future<String?> getLinkCode() async {
    final currentBusiness = state.value;
    if (currentBusiness == null) return null;
    
    // If link code is already available, return it
    if (currentBusiness.linkCode != null && currentBusiness.linkCode!.isNotEmpty) {
      return currentBusiness.linkCode;
    }
    
    // Otherwise, try to fetch fresh data from database
    try {
      final response = await SupabaseConfig.client
          .from('businesses')
          .select('link_code')
          .eq('id', currentBusiness.id)
          .single();
      
      final linkCode = response['link_code'] as String?;
      
      // Update the current state with the fetched link code
      if (linkCode != null && linkCode.isNotEmpty) {
        state = AsyncValue.data(currentBusiness.copyWith(linkCode: linkCode));
      }
      
      return linkCode;
    } catch (e) {
      // If link_code column doesn't exist yet, return null
      print('Link code fetch error (column may not exist yet): $e');
      return null;
    }
  }

  Future<List<DeviceLink>> getLinkedDevices() async {
    final currentBusiness = state.value;
    if (currentBusiness == null) return [];
    
    try {
      final response = await SupabaseConfig.client
          .from('device_links')
          .select('*')
          .eq('business_id', currentBusiness.id)
          .eq('is_active', true)
          .order('last_connected', ascending: false);
      
      return response.map((json) => DeviceLink.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching linked devices: $e');
      return [];
    }
  }

  Future<bool> disconnectDevice(String deviceLinkId) async {
    try {
      await SupabaseConfig.client
          .from('device_links')
          .update({'is_active': false, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', deviceLinkId);
      
      return true;
    } catch (e) {
      print('Error disconnecting device: $e');
      return false;
    }
  }

  void refresh() {
    _loadBusiness();
  }
  
  // Method to wait for business to be loaded
  Future<Business?> waitForBusiness() async {
    // If already loaded, return immediately
    if (state.hasValue) {
      return state.value;
    }
    
    // Wait for the state to change
    await for (final newState in stream) {
      if (newState.hasValue) {
        return newState.value;
      }
      if (newState.hasError) {
        throw newState.error!;
      }
    }
    
    return null;
  }
}
