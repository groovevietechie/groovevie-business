import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/models/staff_models.dart';
import 'package:groovevie_business/features/services/repositories/staff_repository.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepository();
});

final staffListProvider = FutureProvider.autoDispose<List<Staff>>((ref) async {
  final businessAsync = ref.watch(businessProvider);
  final business = businessAsync.value;
  if (business == null) return [];
  
  final repository = ref.watch(staffRepositoryProvider);
  return repository.getStaffByBusiness(business.id);
});

final activeStaffListProvider = FutureProvider.autoDispose<List<Staff>>((ref) async {
  final businessAsync = ref.watch(businessProvider);
  final business = businessAsync.value;
  if (business == null) return [];
  
  final repository = ref.watch(staffRepositoryProvider);
  return repository.getActiveStaffByBusiness(business.id);
});

final staffCommissionSummaryProvider = FutureProvider.autoDispose<List<StaffCommissionSummary>>((ref) async {
  final businessAsync = ref.watch(businessProvider);
  final business = businessAsync.value;
  if (business == null) return [];
  
  final repository = ref.watch(staffRepositoryProvider);
  return repository.getCommissionSummary(business.id);
});

class StaffNotifier extends StateNotifier<AsyncValue<List<Staff>>> {
  final StaffRepository _repository;
  final String businessId;

  StaffNotifier(this._repository, this.businessId) : super(const AsyncValue.loading()) {
    loadStaff();
  }

  Future<void> loadStaff() async {
    state = const AsyncValue.loading();
    try {
      final staff = await _repository.getStaffByBusiness(businessId);
      state = AsyncValue.data(staff);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createStaff(Staff staff) async {
    try {
      await _repository.createStaff(staff);
      await loadStaff();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateStaff(Staff staff) async {
    try {
      await _repository.updateStaff(staff);
      await loadStaff();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteStaff(String id) async {
    try {
      await _repository.deleteStaff(id);
      await loadStaff();
    } catch (e) {
      rethrow;
    }
  }
}
