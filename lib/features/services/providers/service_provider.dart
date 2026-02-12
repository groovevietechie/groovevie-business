import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/models/service_models.dart';
import 'package:groovevie_business/features/services/repositories/service_repository.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository();
});

final serviceBookingsProvider = AsyncNotifierProvider<ServiceBookingsNotifier, List<ServiceBooking>>(() {
  return ServiceBookingsNotifier();
});

final serviceOptionsProvider = AsyncNotifierProvider<ServiceOptionsNotifier, List<ServiceOption>>(() {
  return ServiceOptionsNotifier();
});

final serviceMetricsProvider = AsyncNotifierProvider<ServiceMetricsNotifier, ServiceMetrics>(() {
  return ServiceMetricsNotifier();
});

final serviceConfigurationsProvider = AsyncNotifierProvider<ServiceConfigurationsNotifier, List<ServiceConfiguration>>(() {
  return ServiceConfigurationsNotifier();
});

// New provider for custom service types
final customServiceTypesProvider = AsyncNotifierProvider<CustomServiceTypesNotifier, List<CustomServiceType>>(() {
  return CustomServiceTypesNotifier();
});

class ServiceBookingsNotifier extends AsyncNotifier<List<ServiceBooking>> {
  @override
  Future<List<ServiceBooking>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceBookings();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(serviceRepositoryProvider);
      return await repository.getServiceBookings();
    });
  }

  Future<void> updateBookingStatus(String bookingId, ServiceStatus status) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateBookingStatus(bookingId, status);
    refresh();
  }

  Future<void> createBooking(ServiceBooking booking) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.createServiceBooking(booking);
    refresh();
  }

  Future<void> deleteBooking(String bookingId) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceBooking(bookingId);
    refresh();
  }
}

class ServiceOptionsNotifier extends AsyncNotifier<List<ServiceOption>> {
  @override
  Future<List<ServiceOption>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceOptions();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(serviceRepositoryProvider);
      return await repository.getServiceOptions();
    });
  }

  Future<void> createOption(ServiceOption option) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.createServiceOption(option);
    refresh();
  }

  Future<void> updateOption(ServiceOption option) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateServiceOption(option);
    refresh();
  }

  Future<void> deleteOption(String optionId) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceOption(optionId);
    refresh();
  }
}

class ServiceMetricsNotifier extends AsyncNotifier<ServiceMetrics> {
  @override
  Future<ServiceMetrics> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceMetrics();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(serviceRepositoryProvider);
      return await repository.getServiceMetrics();
    });
  }
}

class ServiceConfigurationsNotifier extends AsyncNotifier<List<ServiceConfiguration>> {
  @override
  Future<List<ServiceConfiguration>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceConfigurations();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(serviceRepositoryProvider);
      return await repository.getServiceConfigurations();
    });
  }

  Future<ServiceConfiguration> saveConfiguration(ServiceConfiguration configuration) async {
    final repository = ref.read(serviceRepositoryProvider);
    final savedConfig = await repository.saveServiceConfiguration(configuration);
    refresh();
    return savedConfig;
  }

  Future<ServiceConfiguration?> getConfiguration(ServiceType serviceType) async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceConfiguration(serviceType);
  }

  Future<ServiceConfiguration?> getConfigurationById(String serviceTypeId) async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getServiceConfigurationById(serviceTypeId);
  }

  Future<void> deleteConfiguration(String configurationId) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteServiceConfiguration(configurationId);
    refresh();
  }

  Future<void> updateServiceOptionPrices(ServiceType serviceType, Map<String, double> optionPrices) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateServiceOptionPrices(serviceType, optionPrices);
    refresh();
  }
}

// New notifier for custom service types
class CustomServiceTypesNotifier extends AsyncNotifier<List<CustomServiceType>> {
  @override
  Future<List<CustomServiceType>> build() async {
    final repository = ref.read(serviceRepositoryProvider);
    return await repository.getCustomServiceTypes();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(serviceRepositoryProvider);
      return await repository.getCustomServiceTypes();
    });
  }

  Future<CustomServiceType> createServiceType({
    required String name,
    required String description,
    String iconName = 'options_outline',
    String colorHex = '#000000',
    Map<String, dynamic> pricingStructure = const {},
    List<String> availableOptions = const [],
  }) async {
    final repository = ref.read(serviceRepositoryProvider);
    final serviceType = await repository.createCustomServiceType(
      name: name,
      description: description,
      iconName: iconName,
      colorHex: colorHex,
      pricingStructure: pricingStructure,
      availableOptions: availableOptions,
    );
    refresh();
    return serviceType;
  }

  Future<void> updateServiceType(CustomServiceType serviceType) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.updateCustomServiceType(serviceType);
    refresh();
  }

  Future<void> deleteServiceType(String serviceTypeId) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.deleteCustomServiceType(serviceTypeId);
    refresh();
    
    // Also refresh configurations as they might be affected
    ref.read(serviceConfigurationsProvider.notifier).refresh();
  }

  Future<void> reorderServiceTypes(List<CustomServiceType> reorderedTypes) async {
    final repository = ref.read(serviceRepositoryProvider);
    await repository.reorderCustomServiceTypes(reorderedTypes);
    refresh();
  }
}