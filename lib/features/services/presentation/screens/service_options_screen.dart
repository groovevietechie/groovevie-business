import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/services/providers/services_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/service_option_card.dart';
import 'package:groovevie_business/features/services/presentation/widgets/create_service_option_dialog.dart';

class ServiceOptionsScreen extends ConsumerWidget {
  const ServiceOptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceOptionsState = ref.watch(serviceOptionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Options'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showCreateOptionDialog(context, ref),
            icon: const Icon(Icons.add),
            tooltip: 'Add Service Option',
          ),
        ],
      ),
      body: serviceOptionsState.when(
        data: (options) {
          if (options.isEmpty) {
            return _buildEmptyState(context, ref);
          }
          
          // Group options by category
          final groupedOptions = <String, List<dynamic>>{};
          for (final option in options) {
            if (!groupedOptions.containsKey(option.category)) {
              groupedOptions[option.category] = [];
            }
            groupedOptions[option.category]!.add(option);
          }
          
          return RefreshIndicator(
            onRefresh: () => ref.refresh(serviceOptionsProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groupedOptions.length,
              itemBuilder: (context, index) {
                final category = groupedOptions.keys.elementAt(index);
                final categoryOptions = groupedOptions[category]!;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Header
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              category,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${categoryOptions.length} items',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Category Options
                    ...categoryOptions.map((option) => ServiceOptionCard(
                      option: option,
                      onTap: () => _showEditOptionDialog(context, ref, option),
                      onEdit: () => _showEditOptionDialog(context, ref, option),
                      onDelete: () => _showDeleteConfirmation(context, ref, option),
                    )),
                  ],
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
                'Failed to load service options',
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
                onPressed: () => ref.refresh(serviceOptionsProvider.future),
                child: const Text('Retry'),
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
            Icons.inventory_2_outlined,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No Service Options Yet',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Add service options that customers can book',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateOptionDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Add Service Option'),
          ),
        ],
      ),
    );
  }

  void _showCreateOptionDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateServiceOptionDialog(
        onCreated: () => ref.refresh(serviceOptionsProvider.future),
      ),
    );
  }

  void _showEditOptionDialog(BuildContext context, WidgetRef ref, option) {
    showDialog(
      context: context,
      builder: (context) => CreateServiceOptionDialog(
        option: option,
        onCreated: () => ref.refresh(serviceOptionsProvider.future),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, option) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service Option'),
        content: Text('Are you sure you want to delete "${option.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(serviceOptionsProvider.notifier).deleteServiceOption(option.id);
              ref.refresh(serviceOptionsProvider.future);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}