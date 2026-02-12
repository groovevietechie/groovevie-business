import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/features/services/repositories/service_repository.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository();
});

final servicesProvider = AsyncNotifierProvider<ServicesNotifier, List<ServiceConfiguration>>(() {
  return ServicesNotifier();
});

final serviceOptionsProvider = AsyncNotifierProvider<ServiceOptionsNotifier, List<ServiceOption>>(() {
  return ServiceOptionsNotifier();
});

final serviceBookingsProvider = AsyncNotifierProvider<ServiceBookingsNotifier, List<ServiceBooking>>(() {
  return ServiceBookingsNotifier();
});

class ServicesNotifier extends AsyncNotifier<List<ServiceConfiguration>> {
  @override
  Future<List<ServiceConfiguration>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceConfigurations();
  }

  Future<void> createServiceConfiguration(ServiceConfiguration configuration) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.createServiceConfiguration(configuration);
    ref.invalidateSelf();
  }

  Future<void> updateServiceConfiguration(ServiceConfiguration configuration) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateServiceConfiguration(configuration);
    ref.invalidateSelf();
  }

  Future<void> deleteServiceConfiguration(String id) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceConfiguration(id);
    ref.invalidateSelf();
  }
}

class ServiceOptionsNotifier extends AsyncNotifier<List<ServiceOption>> {
  @override
  Future<List<ServiceOption>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceOptions();
  }

  Future<void> createServiceOption(ServiceOption option) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.createServiceOption(option);
    ref.invalidateSelf();
  }

  Future<void> updateServiceOption(ServiceOption option) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateServiceOption(option);
    ref.invalidateSelf();
  }

  Future<void> deleteServiceOption(String id) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceOption(id);
    ref.invalidateSelf();
  }
}

class ServiceBookingsNotifier extends AsyncNotifier<List<ServiceBooking>> {
  @override
  Future<List<ServiceBooking>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceBookings();
  }

  Future<void> updateBookingStatus(String bookingId, ServiceStatus status) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateBookingStatus(bookingId, status);
    ref.invalidateSelf();
  }

  Future<void> deleteServiceBooking(String id) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceBooking(id);
    ref.invalidateSelf();
  }
}