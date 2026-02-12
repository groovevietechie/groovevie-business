import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:groovevie_business/features/orders/providers/orders_provider.dart';
import 'package:groovevie_business/features/orders/models/order_models.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:groovevie_business/core/utils/currency_formatter.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
        return Colors.black;
      case OrderStatus.accepted:
        return Colors.grey[400]!; // Light grey
      case OrderStatus.preparing:
        return Colors.grey[600]!; // Grey
      case OrderStatus.ready:
        return Colors.black;
      case OrderStatus.served:
        return Colors.black;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
        return 'New Order';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final orderAsync = ref.watch(orderDetailsProvider(widget.orderId));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Order Details'),
          ),
          body: orderAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Ionicons.alert_circle, size: 24, color: Colors.black),
                  const SizedBox(height: 12),
                  Text('Error: $error', style: const TextStyle(color: Colors.black)),
                ],
              ),
            ),
            data: (order) {
              final statusColor = _getStatusColor(order.status);

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Status Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _getStatusLabel(order.status),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    timeago.format(order.createdAt),
                                    style: const TextStyle(fontSize: 10, color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Seat Label Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(Ionicons.location, size: 12, color: Colors.white),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Seat / Table',
                                        style: TextStyle(fontSize: 8, color: Colors.black),
                                      ),
                                      Text(
                                        order.seatLabel,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Items Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Order Items',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  if (order.items != null && order.items!.isNotEmpty)
                                    ...order.items!.map((item) => _OrderItemTile(item: item))
                                  else
                                    const Text('No items', style: TextStyle(color: Colors.black)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Customer Note
                          if (order.customerNote != null && order.customerNote!.isNotEmpty) ...[
                            Card(
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Ionicons.chatbox, color: Colors.black),
                                        SizedBox(width: 8),
                                        Text(
                                          'Customer Note',
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      order.customerNote!,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Payment Info
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Payment',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total Amount',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                        ),
                                      Text(
                                        CurrencyFormatter.format(order.totalAmount),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Payment Method',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                        ),
                                      Text(
                                        order.paymentMethod?.value.toUpperCase() ?? 'N/A',
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Payment Status',
                                        style: TextStyle(
                                          fontSize: 12,
                                        ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          order.paymentStatus.value.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 8,
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Action Buttons
                          if (order.status != OrderStatus.served && order.status != OrderStatus.cancelled)
                            _ActionButtons(
                              key: ValueKey(order.id),
                              order: order,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrderItem item;

  const _OrderItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${item.quantity}x',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 8,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.menuItemName ?? 'Item',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                
                // Display selected options if any
                if (item.selectedOptions != null && item.selectedOptions!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  ...item.selectedOptions!.map((option) => Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            option.optionName,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        if (option.optionPrice > 0)
                          Text(
                            '+${CurrencyFormatter.format(option.optionPrice)}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  )),
                ],
                
                if (item.itemNote != null && item.itemNote!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.note,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.itemNote!,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Show base price if there are options
              if (item.selectedOptions != null && item.selectedOptions!.isNotEmpty) ...[
                Text(
                  CurrencyFormatter.format(item.subtotal),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              // Show total price including options
              Text(
                CurrencyFormatter.format(item.totalWithOptions),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends ConsumerStatefulWidget {
  final Order order;

  const _ActionButtons({super.key, required this.order});

  @override
  ConsumerState<_ActionButtons> createState() => _ActionButtonsState();
}

class _ActionButtonsState extends ConsumerState<_ActionButtons> {
  bool _hasInteracted = false;

  @override
  Widget build(BuildContext context) {
    final actions = ref.read(orderActionsProvider);

    switch (widget.order.status) {
      case OrderStatus.newOrder:
        // Show tracking fields if order was just accepted
        if (_hasInteracted) {
          return _OrderTrackingFields(
            order: widget.order,
            onSave: (estimatedReadyTime, estimatedDeliveryTime, businessComment, paymentConfirmed) async {
              try {
                // Update tracking info
                await actions.updateOrderTrackingInfo(
                  widget.order.id,
                  estimatedReadyTime: estimatedReadyTime,
                  estimatedDeliveryTime: estimatedDeliveryTime,
                  businessComment: businessComment,
                );
                
                // Update payment status if confirmed
                if (paymentConfirmed && widget.order.paymentMethod == PaymentMethod.mobile) {
                  await actions.updatePaymentStatus(widget.order.id, PaymentStatus.paid);
                }
                
                // Move to preparing status
                await actions.startPreparing(widget.order.id);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order tracking info updated and preparation started')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update tracking info: $e')),
                  );
                }
              }
            },
            onCancel: null, // Don't allow canceling once accepted
          );
        }

        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  try {
                    await actions.cancelOrder(widget.order.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Order declined')),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to decline order: $e')),
                      );
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: Colors.black),
                ),
                child: const Text('Decline'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await actions.acceptOrder(widget.order.id);
                    if (context.mounted) {
                      // Refresh the order details to show updated status
                      ref.invalidate(orderDetailsProvider(widget.order.id));
                      setState(() {
                        _hasInteracted = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Order accepted successfully')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to accept order: $e')),
                      );
                    }
                  }
                },
                child: const Text('Accept Order'),
              ),
            ),
          ],
        );

      case OrderStatus.accepted:
        return ElevatedButton(
          onPressed: () async {
            try {
              await actions.startPreparing(widget.order.id);
              if (context.mounted) {
                // Refresh the order details to show updated status
                ref.invalidate(orderDetailsProvider(widget.order.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order preparation started')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to start preparing: $e')),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[400],
            foregroundColor: Colors.white,
          ),
          child: const Text('Start Preparing'),
        );

      case OrderStatus.preparing:
        return ElevatedButton(
          onPressed: () async {
            try {
              await actions.markReady(widget.order.id);
              if (context.mounted) {
                // Refresh the order details to show updated status
                ref.invalidate(orderDetailsProvider(widget.order.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order marked as ready')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to mark as ready: $e')),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[600],
            foregroundColor: Colors.white,
          ),
          child: const Text('Mark as Ready'),
        );

      case OrderStatus.ready:
        return ElevatedButton(
          onPressed: () async {
            try {
              await actions.markServed(widget.order.id);
              if (context.mounted) {
                // Refresh the order details to show updated status
                ref.invalidate(orderDetailsProvider(widget.order.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order marked as served')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to mark as served: $e')),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          child: const Text('Mark as Served'),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _OrderTrackingFields extends StatefulWidget {
  final Order order;
  final Function(DateTime?, DateTime?, String?, bool) onSave;
  final VoidCallback? onCancel;

  const _OrderTrackingFields({
    required this.order,
    required this.onSave,
    this.onCancel,
  });

  @override
  State<_OrderTrackingFields> createState() => _OrderTrackingFieldsState();
}

class _OrderTrackingFieldsState extends State<_OrderTrackingFields> {
  DateTime? estimatedReadyTime;
  DateTime? estimatedDeliveryTime;
  final TextEditingController commentController = TextEditingController();
  bool paymentConfirmed = false;

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> selectDateTime(BuildContext context, bool isReadyTime) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );

    if (pickedDate != null) {
      if (mounted) {
        final TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );

        if (pickedTime != null) {
          final DateTime selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );

          setState(() {
            if (isReadyTime) {
              estimatedReadyTime = selectedDateTime;
            } else {
              estimatedDeliveryTime = selectedDateTime;
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Order Tracking Information',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        // Estimated Ready Time
        const Text(
          'Estimated Ready Time',
          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => selectDateTime(context, true),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Ionicons.time_outline, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    estimatedReadyTime != null
                        ? DateFormat('MMM dd, yyyy hh:mm a').format(estimatedReadyTime!)
                        : 'Select date and time',
                    style: TextStyle(
                      fontSize: 8,
                      color: estimatedReadyTime != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Estimated Delivery Time
        const Text(
          'Estimated Delivery Time',
          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => selectDateTime(context, false),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Ionicons.time_outline, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    estimatedDeliveryTime != null
                        ? DateFormat('MMM dd, yyyy hh:mm a').format(estimatedDeliveryTime!)
                        : 'Select date and time',
                    style: TextStyle(
                      fontSize: 13,
                      color: estimatedDeliveryTime != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Business Comment
        const Text(
          'Business Comment (Optional)',
          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: commentController,
          maxLines: 2,
          style: const TextStyle(fontSize: 8),
          decoration: InputDecoration(
            hintText: 'Add any comments for the customer...',
            hintStyle: const TextStyle(fontSize: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(10),
          ),
        ),
        const SizedBox(height: 10),

        // Payment Confirmation (only for in-app payments)
        if (widget.order.paymentMethod == PaymentMethod.mobile) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Confirmation',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Confirm that in-app payment was received',
                        style: TextStyle(fontSize: 8, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: paymentConfirmed,
                  onChanged: (value) {
                    setState(() {
                      paymentConfirmed = value;
                    });
                  },
                  activeColor: Colors.black,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Action Buttons
        Row(
          children: [
            if (widget.onCancel != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
            if (widget.onCancel != null) const SizedBox(width: 16),
            Expanded(
              flex: widget.onCancel != null ? 2 : 1,
              child: ElevatedButton(
                onPressed: () {
                  widget.onSave(
                    estimatedReadyTime,
                    estimatedDeliveryTime,
                    commentController.text.isEmpty ? null : commentController.text,
                    paymentConfirmed,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text('Save & Start Preparing'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}