import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/providers/services_provider.dart';
import 'package:groovevie_business/features/services/providers/service_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/service_configuration_card.dart';
import 'package:groovevie_business/features/services/presentation/widgets/create_service_type_dialog.dart';
import 'package:groovevie_business/features/services/presentation/screens/service_configuration_screen.dart';
import 'package:groovevie_business/features/services/presentation/screens/service_bookings_screen.dart';
import 'package:groovevie_business/features/services/presentation/screens/service_options_screen.dart';
import 'package:groovevie_business/features/services/presentation/screens/staff_management_screen.dart';

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesState = ref.watch(servicesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ServiceBookingsScreen()),
            ),
            icon: const Icon(Icons.event_note_outlined),
            tooltip: 'View Bookings',
          ),
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ServiceOptionsScreen()),
            ),
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'Manage Options',
          ),
          IconButton(
            onPressed: () => _showCreateServiceTypeDialog(context, ref),
            icon: const Icon(Icons.add),
            tooltip: 'Create Service Type',
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Actions
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        'Service Bookings',
                        'View and manage customer bookings',
                        Icons.event_note_outlined,
                        Colors.black,
                        () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const ServiceBookingsScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        'Service Options',
                        'Manage available service options',
                        Icons.inventory_2_outlined,
                        Colors.black,
                        () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const ServiceOptionsScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        'Staff Management',
                        'Manage staff and referral commissions',
                        Icons.people_outline,
                        Colors.blue,
                        () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const StaffManagementScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ],
            ),
          ),
          
          // Services List
          Expanded(
            child: servicesState.when(
              data: (services) {
                if (services.isEmpty) {
                  return _buildEmptyState(context, ref);
                }
                
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(servicesProvider.future),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      return ServiceConfigurationCard(
                        configuration: services[index],
                        onTap: () => _navigateToServiceDetail(context, services[index].id),
                        onEdit: () => _showEditServiceDialog(context, ref, services[index]),
                        onDelete: () => _showDeleteConfirmation(context, ref, services[index]),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load services',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(servicesProvider.future),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.room_service_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No Services Yet',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first service to start accepting bookings',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateServiceTypeDialog(context, ref),
            icon: const Icon(Icons.category_outlined),
            label: const Text('Create Service Type'),
          ),
        ],
      ),
    );
  }

  void _showEditServiceDialog(BuildContext context, WidgetRef ref, configuration) {
    // Navigate to the service configuration screen for editing
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ServiceConfigurationScreen(
          serviceType: configuration.serviceType,
          serviceTypeId: configuration.serviceTypeId,
        ),
      ),
    ).then((_) {
      // Refresh the services list when returning from configuration screen
      ref.refresh(servicesProvider.future);
    });
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, configuration) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: Text('Are you sure you want to delete "${configuration.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(servicesProvider.notifier).deleteServiceConfiguration(configuration.id);
              ref.refresh(servicesProvider.future);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showCreateServiceTypeDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreateServiceTypeDialog(),
    );
    
    if (result == true) {
      // Refresh the services list as new service types might affect configurations
      ref.refresh(servicesProvider.future);
      ref.refresh(customServiceTypesProvider);
    }
  }

  void _navigateToServiceDetail(BuildContext context, String serviceId) {
    Navigator.of(context).pushNamed('/services/$serviceId');
  }
}