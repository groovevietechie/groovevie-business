import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/services/models/staff_models.dart';
import 'package:groovevie_business/features/services/providers/staff_provider.dart';
import 'package:groovevie_business/features/services/presentation/widgets/create_staff_dialog.dart';
import 'package:groovevie_business/core/utils/currency_formatter.dart';

class StaffManagementScreen extends ConsumerWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffState = ref.watch(staffListProvider);
    final commissionState = ref.watch(staffCommissionSummaryProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Staff Management',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Ionicons.person_add_outline, color: Colors.white, size: 20),
              onPressed: () => _showCreateStaffDialog(context, ref),
              tooltip: 'Add Staff',
            ),
          ),
        ],
      ),
      body: staffState.when(
        data: (staff) {
          if (staff.isEmpty) {
            return _buildEmptyState(context, ref);
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(staffListProvider.future),
            color: Colors.black,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Commission Summary Section
                commissionState.when(
                  data: (summaries) {
                    if (summaries.isNotEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Commission Summary',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildCommissionSummaryCard(context, summaries),
                          const SizedBox(height: 24),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                // Staff List Section
                const Text(
                  'Staff Members',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ...staff.map((member) => _buildStaffCard(context, ref, member)),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Ionicons.alert_circle_outline,
                  size: 48,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Failed to load staff',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(staffListProvider.future),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommissionSummaryCard(BuildContext context, List<StaffCommissionSummary> summaries) {
    final totalPending = summaries.fold<double>(
      0.0,
      (sum, item) => sum + item.totalCommissionPending,
    );
    final totalPaid = summaries.fold<double>(
      0.0,
      (sum, item) => sum + item.totalCommissionPaid,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryItem(
              context,
              'Pending',
              CurrencyFormatter.format(totalPending),
              Colors.black,
              Ionicons.time_outline,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryItem(
              context,
              'Paid',
              CurrencyFormatter.format(totalPaid),
              Colors.grey,
              Ionicons.checkmark_circle_outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffCard(BuildContext context, WidgetRef ref, Staff staff) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: staff.isActive ? Colors.black : Colors.grey[400],
              borderRadius: BorderRadius.circular(12),
              image: staff.profileImageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(staff.profileImageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: staff.profileImageUrl == null
                ? Center(
                    child: Text(
                      staff.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${staff.role} • ${staff.commissionRate}% commission',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (staff.phone != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    staff.phone!,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: staff.isActive 
                  ? Colors.black.withOpacity(0.1) 
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              staff.isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: staff.isActive ? Colors.black : Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton(
            icon: Icon(Ionicons.ellipsis_vertical, size: 16, color: Colors.grey[700]),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Ionicons.create_outline, size: 16, color: Colors.grey[700]),
                    const SizedBox(width: 8),
                    const Text('Edit', style: TextStyle(fontSize: 12)),
                  ],
                ),
                onTap: () => Future.delayed(
                  Duration.zero,
                  () => _showEditStaffDialog(context, ref, staff),
                ),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(
                      staff.isActive ? Ionicons.close_circle_outline : Ionicons.checkmark_circle_outline,
                      size: 16,
                      color: Colors.grey[700],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      staff.isActive ? 'Deactivate' : 'Activate',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                onTap: () => _toggleStaffStatus(ref, staff),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Ionicons.trash_outline, size: 16, color: Colors.grey[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Delete',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
                onTap: () => Future.delayed(
                  Duration.zero,
                  () => _showDeleteConfirmation(context, ref, staff),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Ionicons.people_outline,
              size: 64,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Staff Members Yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add staff members to track referral commissions',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateStaffDialog(context, ref),
            icon: const Icon(Ionicons.person_add_outline, size: 16),
            label: const Text('Add Staff Member', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateStaffDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const CreateStaffDialog(),
    );

    if (result == true) {
      ref.refresh(staffListProvider.future);
      ref.refresh(staffCommissionSummaryProvider.future);
    }
  }

  void _showEditStaffDialog(BuildContext context, WidgetRef ref, Staff staff) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => CreateStaffDialog(staff: staff),
    );

    if (result == true) {
      ref.refresh(staffListProvider.future);
      ref.refresh(staffCommissionSummaryProvider.future);
    }
  }

  void _toggleStaffStatus(WidgetRef ref, Staff staff) async {
    final repository = ref.read(staffRepositoryProvider);
    await repository.updateStaff(staff.copyWith(isActive: !staff.isActive));
    ref.refresh(staffListProvider.future);
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Staff staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete Staff Member',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete ${staff.name}?',
          style: const TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final repository = ref.read(staffRepositoryProvider);
              await repository.deleteStaff(staff.id);
              ref.refresh(staffListProvider.future);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.grey[700], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
