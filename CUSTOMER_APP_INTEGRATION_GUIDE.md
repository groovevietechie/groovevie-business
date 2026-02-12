# Customer App Integration Guide - Staff Referrer Selection

## Overview
This guide explains how to integrate the staff referrer selection feature into the customer app, allowing customers to select which staff member referred them when making a service booking.

## Backend Setup (Already Complete)
✅ Database migration applied
✅ Staff table created
✅ Commission calculation trigger active
✅ RLS policies configured

## Customer App Requirements

### 1. Fetch Active Staff Members

When a customer is about to make a booking, fetch the list of active staff members for the selected business.

#### API Call
```dart
// Fetch active staff for a business
Future<List<Staff>> getActiveStaff(String businessId) async {
  final response = await supabase
      .from('staff')
      .select()
      .eq('business_id', businessId)
      .eq('is_active', true)
      .order('name');
  
  return (response as List)
      .map((json) => Staff.fromJson(json))
      .toList();
}
```

#### Staff Model (Customer App)
```dart
class Staff {
  final String id;
  final String name;
  final String role;
  final String? profileImageUrl;

  Staff({
    required this.id,
    required this.name,
    required this.role,
    this.profileImageUrl,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
    );
  }
}
```

### 2. Add Referrer Selection to Booking Form

#### UI Component Example
```dart
class ReferrerSelectionWidget extends StatefulWidget {
  final String businessId;
  final Function(String?) onReferrerSelected;

  const ReferrerSelectionWidget({
    required this.businessId,
    required this.onReferrerSelected,
  });

  @override
  State<ReferrerSelectionWidget> createState() => _ReferrerSelectionWidgetState();
}

class _ReferrerSelectionWidgetState extends State<ReferrerSelectionWidget> {
  List<Staff> _staffList = [];
  String? _selectedStaffId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    try {
      final staff = await getActiveStaff(widget.businessId);
      setState(() {
        _staffList = staff;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    if (_staffList.isEmpty) {
      return const SizedBox.shrink(); // Hide if no staff
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Were you referred by a staff member?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Optional - Select if someone referred you',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedStaffId,
          decoration: const InputDecoration(
            labelText: 'Select Referrer',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('No referrer'),
            ),
            ..._staffList.map((staff) {
              return DropdownMenuItem<String>(
                value: staff.id,
                child: Row(
                  children: [
                    if (staff.profileImageUrl != null)
                      CircleAvatar(
                        radius: 16,
                        backgroundImage: NetworkImage(staff.profileImageUrl!),
                      )
                    else
                      CircleAvatar(
                        radius: 16,
                        child: Text(staff.name[0]),
                      ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(staff.name),
                        Text(
                          staff.role,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
          onChanged: (value) {
            setState(() {
              _selectedStaffId = value;
            });
            widget.onReferrerSelected(value);
          },
        ),
      ],
    );
  }
}
```

### 3. Update Booking Creation

Include the `referrer_staff_id` when creating a booking.

#### Updated Booking Model
```dart
class ServiceBookingRequest {
  final String businessId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String? serviceTypeId;
  final DateTime eventDate;
  final int numberOfParticipants;
  final double totalAmount;
  final Map<String, dynamic> serviceDetails;
  final String? referrerStaffId; // NEW FIELD

  ServiceBookingRequest({
    required this.businessId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    this.serviceTypeId,
    required this.eventDate,
    required this.numberOfParticipants,
    required this.totalAmount,
    required this.serviceDetails,
    this.referrerStaffId, // NEW FIELD
  });

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'service_type_id': serviceTypeId,
      'status': 'pending',
      'booking_date': DateTime.now().toIso8601String(),
      'event_date': eventDate.toIso8601String(),
      'number_of_participants': numberOfParticipants,
      'total_amount': totalAmount,
      'service_details': serviceDetails,
      'referrer_staff_id': referrerStaffId, // NEW FIELD
    };
  }
}
```

#### Create Booking API Call
```dart
Future<void> createBooking(ServiceBookingRequest booking) async {
  await supabase
      .from('service_bookings')
      .insert(booking.toJson());
  
  // Commission is automatically calculated by database trigger
  // No additional logic needed!
}
```

### 4. Integration in Booking Flow

#### Example Booking Screen
```dart
class ServiceBookingScreen extends StatefulWidget {
  final String businessId;
  final String serviceTypeId;

  const ServiceBookingScreen({
    required this.businessId,
    required this.serviceTypeId,
  });

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedReferrerId;
  
  // Other form fields...
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Customer information fields
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            
            // Referrer selection
            ReferrerSelectionWidget(
              businessId: widget.businessId,
              onReferrerSelected: (staffId) {
                setState(() {
                  _selectedReferrerId = staffId;
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Other booking details...
            
            const SizedBox(height: 32),
            
            // Submit button
            ElevatedButton(
              onPressed: _submitBooking,
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final booking = ServiceBookingRequest(
      businessId: widget.businessId,
      customerName: _nameController.text,
      customerPhone: _phoneController.text,
      customerEmail: _emailController.text,
      serviceTypeId: widget.serviceTypeId,
      eventDate: _selectedEventDate,
      numberOfParticipants: _numberOfParticipants,
      totalAmount: _calculatedTotal,
      serviceDetails: _buildServiceDetails(),
      referrerStaffId: _selectedReferrerId, // Include referrer
    );

    try {
      await createBooking(booking);
      // Show success message
      Navigator.pop(context);
    } catch (e) {
      // Show error message
    }
  }
}
```

## Important Notes

### 1. Optional Field
- Referrer selection should be **optional**
- Customers can skip this field
- Don't make it required in validation

### 2. Automatic Commission Calculation
- Commission is calculated automatically by database trigger
- No need to calculate in app code
- Trigger formula: `total_amount * staff_commission_rate / 100`

### 3. Privacy Considerations
- Only show active staff members
- Don't expose commission rates to customers
- Only show staff name, role, and photo

### 4. Error Handling
```dart
try {
  final staff = await getActiveStaff(businessId);
  // Use staff list
} catch (e) {
  // If staff fetch fails, hide the referrer section
  // Don't block booking process
  print('Failed to load staff: $e');
}
```

### 5. Performance
- Cache staff list for the session
- Refresh only when necessary
- Consider pagination if staff list is large

## Testing Checklist

- [ ] Staff list loads correctly
- [ ] Can select a staff member
- [ ] Can deselect (choose "No referrer")
- [ ] Booking works without referrer
- [ ] Booking works with referrer
- [ ] Commission is calculated in database
- [ ] Business app shows referrer info
- [ ] UI handles loading states
- [ ] UI handles error states
- [ ] Works with no staff members

## UI/UX Best Practices

1. **Placement**: Add referrer selection after customer details, before payment
2. **Visibility**: Make it clear this is optional
3. **Clarity**: Use clear labels like "Were you referred by someone?"
4. **Simplicity**: Simple dropdown or list selection
5. **Feedback**: Show confirmation when referrer is selected

## Example Flow

1. Customer opens booking screen
2. Fills in personal details
3. Sees optional referrer section
4. Selects staff member (or skips)
5. Completes booking details
6. Submits booking
7. Database automatically calculates commission
8. Business sees referrer info in booking details

## Support

For questions or issues:
- Check database migration is applied
- Verify RLS policies allow customer access
- Test with Supabase dashboard first
- Check Flutter logs for API errors
