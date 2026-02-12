import 'package:groovevie_business/core/config/supabase_config.dart';
import 'package:groovevie_business/features/services/models/staff_models.dart';

class StaffRepository {
  final _supabase = SupabaseConfig.client;

  Future<List<Staff>> getStaffByBusiness(String businessId) async {
    final response = await _supabase
        .from('staff')
        .select()
        .eq('business_id', businessId)
        .order('name');

    return (response as List).map((json) => Staff.fromJson(json)).toList();
  }

  Future<List<Staff>> getActiveStaffByBusiness(String businessId) async {
    final response = await _supabase
        .from('staff')
        .select()
        .eq('business_id', businessId)
        .eq('is_active', true)
        .order('name');

    return (response as List).map((json) => Staff.fromJson(json)).toList();
  }

  Future<Staff> getStaffById(String id) async {
    final response = await _supabase
        .from('staff')
        .select()
        .eq('id', id)
        .single();

    return Staff.fromJson(response);
  }

  Future<Staff> createStaff(Staff staff) async {
    final response = await _supabase
        .from('staff')
        .insert(staff.toJson())
        .select()
        .single();

    return Staff.fromJson(response);
  }

  Future<Staff> updateStaff(Staff staff) async {
    final response = await _supabase
        .from('staff')
        .update(staff.toJson())
        .eq('id', staff.id)
        .select()
        .single();

    return Staff.fromJson(response);
  }

  Future<void> deleteStaff(String id) async {
    await _supabase.from('staff').delete().eq('id', id);
  }

  Future<List<StaffCommissionSummary>> getCommissionSummary(String businessId) async {
    final response = await _supabase
        .from('staff_commission_summary')
        .select()
        .eq('business_id', businessId)
        .order('total_commission_pending', ascending: false);

    return (response as List)
        .map((json) => StaffCommissionSummary.fromJson(json))
        .toList();
  }
}
