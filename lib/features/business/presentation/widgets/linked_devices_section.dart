import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:groovevie_business/features/business/providers/business_provider.dart';
import 'package:groovevie_business/features/business/models/device_link_model.dart';

class LinkedDevicesSection extends ConsumerStatefulWidget {
  const LinkedDevicesSection({super.key});

  @override
  ConsumerState<LinkedDevicesSection> createState() => _LinkedDevicesSectionState();
}

class _LinkedDevicesSectionState extends ConsumerState<LinkedDevicesSection> {
  bool _isLinkCodeVisible = false;
  String? _linkCode;
  bool _isLoading = false;
  List<DeviceLink> _linkedDevices = [];
  bool _isLoadingDevices = false;

  @override
  void initState() {
    super.initState();
    // Load linked devices when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLinkedDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final businessAsync = ref.watch(businessProvider);
    
    return businessAsync.when(
      data: (business) {
        if (business == null) {
          return const SizedBox.shrink();
        }
        
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.devices,
                      color: Theme.of(context).primaryColor,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Linked Devices',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Connect additional devices to manage your business from multiple locations.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Link Device Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.qr_code,
                            color: Theme.of(context).primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Link New Device',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      if (!_isLinkCodeVisible) ...[
                        ElevatedButton.icon(
                          onPressed: _isLoading ? null : _showLinkCode,
                          icon: _isLoading 
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add_link),
                          label: const Text('Get Link Code'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ] else ...[
                        // Display Link Code
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _linkCode ?? '',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              IconButton(
                                onPressed: _copyLinkCode,
                                icon: const Icon(Icons.copy),
                                tooltip: 'Copy Code',
                                color: Theme.of(context).primaryColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: _hideLinkCode,
                              icon: const Icon(Icons.visibility_off),
                              label: const Text('Hide Code'),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _refreshLinkCode,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Instructions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue[700],
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'How to Link a Device',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '1. Generate a link code above\n'
                        '2. Open the GrooveVie Business app on the device you want to link\n'
                        '3. Enter the 6-character link code\n'
                        '4. Your device will be connected and appear in the list below',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.blue[700],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Connected Devices
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Connected Devices',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _loadLinkedDevices,
                      icon: _isLoadingDevices 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                if (_linkedDevices.isEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.devices_other,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'No devices connected yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Device List
                  ...(_linkedDevices.map((device) => _buildDeviceCard(device))),
                ],
              ],
            ),
          ),
        );
      },
      loading: () => const Card(
        margin: EdgeInsets.all(16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, stack) => Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error loading business data: $error'),
        ),
      ),
    );
  }

  Widget _buildDeviceCard(DeviceLink device) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          // Device Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(device.connectionStatus).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.desktop_windows,
              color: _getStatusColor(device.connectionStatus),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          
          // Device Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.deviceName,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last active: ${device.lastConnectedDisplay}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(device.connectionStatus),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              device.connectionStatus,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          // Disconnect Button
          IconButton(
            onPressed: () => _showDisconnectDialog(device),
            icon: const Icon(Icons.close),
            tooltip: 'Disconnect device',
            color: Colors.grey[600],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'online':
        return Colors.green;
      case 'recently active':
        return Colors.orange;
      case 'offline':
        return Colors.grey;
      case 'disconnected':
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _loadLinkedDevices() async {
    setState(() {
      _isLoadingDevices = true;
    });

    try {
      final devices = await ref.read(businessProvider.notifier).getLinkedDevices();
      setState(() {
        _linkedDevices = devices;
        _isLoadingDevices = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingDevices = false;
      });
      _showSnackBar('Failed to load linked devices: $e', isError: true);
    }
  }

  Future<void> _showDisconnectDialog(DeviceLink device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect Device'),
        content: Text(
          'Are you sure you want to disconnect "${device.deviceName}"?\n\n'
          'The device will no longer receive notifications and must be reconnected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _disconnectDevice(device);
    }
  }

  Future<void> _disconnectDevice(DeviceLink device) async {
    try {
      final success = await ref.read(businessProvider.notifier).disconnectDevice(device.id);
      
      if (success) {
        _showSnackBar('Device disconnected successfully');
        await _loadLinkedDevices(); // Refresh the list
      } else {
        _showSnackBar('Failed to disconnect device', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error disconnecting device: $e', isError: true);
    }
  }

  Future<void> _showLinkCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final linkCode = await ref.read(businessProvider.notifier).getLinkCode();
      
      setState(() {
        _linkCode = linkCode;
        _isLinkCodeVisible = true;
        _isLoading = false;
      });

      if (linkCode != null && linkCode.isNotEmpty) {
        _showSnackBar('Link code retrieved successfully');
      } else {
        _showSnackBar('No link code available. Please contact support.', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Failed to get link code: $e', isError: true);
    }
  }

  void _hideLinkCode() {
    setState(() {
      _isLinkCodeVisible = false;
      _linkCode = null;
    });
  }

  Future<void> _refreshLinkCode() async {
    _hideLinkCode();
    await _showLinkCode();
  }

  Future<void> _copyLinkCode() async {
    if (_linkCode != null) {
      await Clipboard.setData(ClipboardData(text: _linkCode!));
      _showSnackBar('Link code copied to clipboard');
    } else {
      _showSnackBar('No link code to copy', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
      