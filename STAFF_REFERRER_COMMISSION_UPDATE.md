# Staff Referrer Commission System - Implementation Complete

## Overview
Successfully implemented a comprehensive staff referrer commission system for the groovevie_business app. This allows businesses to track staff members who refer customers and automatically calculate their commissions based on service bookings.

## Database Changes

### Migration File
- **File**: `supabase/migrations/20250212_add_staff_and_referrer_commission.sql`
- **Status**: Already exists and ready to apply

### New Database Table: `staff`
```sql
- id (UUID, Primary Key)
- business_id (UUID, Foreign Key to businesses)
- name (TEXT, Required)
- phone (TEXT, Optional)
- email (TEXT, Optional)
- role (TEXT, Default: 'staff')
- commission_rate (DECIMAL, 0-100%, Default: 0.00)
- is_active (BOOLEAN, Default: TRUE)
- profile_image_url (TEXT, Optional)
- notes (TEXT, Optional)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

### Updated Table: `service_bookings`
Added new columns:
```sql
- referrer_staff_id (UUID, Foreign Key to staff)
- referrer_commission_amount (DECIMAL, Auto-calculated)
- referrer_commission_paid (BOOLEAN, Default: FALSE)
- referrer_commission_paid_at (TIMESTAMP, Optional)
```

### Database Features
1. **Automatic Commission Calculation**: Trigger automatically calculates commission when a booking is created or updated
2. **Row Level Security (RLS)**: Policies ensure businesses can only access their own staff data
3. **Commission Summary View**: `staff_commission_summary` provides aggregated commission data per staff member
4. **Indexes**: Optimized queries for staff lookups and commission tracking

## Application Changes

### New Files Created

#### 1. Staff Provider (`lib/features/services/providers/staff_provider.dart`)
- `staffRepositoryProvider`: Provides access to staff repository
- `staffListProvider`: Fetches all staff for current business
- `activeStaffListProvider`: Fetches only active staff members
- `staffCommissionSummaryProvider`: Fetches commission summary data
- `StaffNotifier`: State management for staff CRUD operations

#### 2. Staff Management Screen (`lib/features/services/presentation/screens/staff_management_screen.dart`)
Features:
- View all staff members with their details
- Commission summary dashboard showing pending and paid commissions
- Add new staff members
- Edit existing staff members
- Activate/deactivate staff members
- Delete staff members
- Refresh functionality

#### 3. Create/Edit Staff Dialog (`lib/features/services/presentation/widgets/create_staff_dialog.dart`)
Form fields:
- Name (required)
- Phone (optional)
- Email (optional)
- Role (required)
- Commission Rate (0-100%, required)
- Notes (optional)
- Active status toggle
- Form validation and error handling

### Updated Files

#### 1. Services Screen (`lib/features/services/presentation/screens/services_screen.dart`)
- Added "Staff Management" quick action card
- Navigation to staff management screen
- Updated layout to accommodate new action card

#### 2. Service Models (`lib/features/services/models/service_models.dart`)
Updated `ServiceBooking` class with new fields:
- `referrerStaffId`: Links booking to referring staff member
- `referrerCommissionAmount`: Stores calculated commission
- `referrerCommissionPaid`: Tracks payment status
- `referrerCommissionPaidAt`: Records payment date

#### 3. Booking Detail Screen (`lib/features/services/presentation/screens/booking_detail_screen.dart`)
- Added referrer commission information section
- Displays referring staff member details
- Shows commission rate, amount, and payment status
- Automatically fetches staff data when referrer is present

#### 4. Staff Repository (`lib/features/services/repositories/staff_repository.dart`)
Already existed with complete CRUD operations:
- `getStaffByBusiness()`: Fetch all staff for a business
- `getActiveStaffByBusiness()`: Fetch only active staff
- `getStaffById()`: Fetch single staff member
- `createStaff()`: Create new staff member
- `updateStaff()`: Update existing staff member
- `deleteStaff()`: Delete staff member
- `getCommissionSummary()`: Fetch commission summary

#### 5. Staff Models (`lib/features/services/models/staff_models.dart`)
Already existed with complete models:
- `Staff`: Main staff model with all fields
- `StaffCommissionSummary`: Aggregated commission data

## How to Apply the Migration

### Option 1: Using Supabase CLI
```bash
supabase db push
```

### Option 2: Using Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Open the migration file: `supabase/migrations/20250212_add_staff_and_referrer_commission.sql`
4. Copy the entire content
5. Paste into SQL Editor and run

### Option 3: Manual Application
Run the SQL commands from the migration file directly in your database.

## Features for Customer App

To complete the referrer commission system, the customer app needs to:

1. **Fetch Active Staff List**
   - Endpoint: Query `staff` table filtered by `business_id` and `is_active = true`
   - Display staff members in a dropdown/list during booking

2. **Include Referrer in Booking**
   - Add `referrer_staff_id` field to booking creation form
   - Optional field - customers can skip if no referrer

3. **Automatic Commission Calculation**
   - Database trigger handles calculation automatically
   - No additional logic needed in customer app

## Usage Flow

### Business App Flow
1. Business owner navigates to Services screen
2. Clicks "Staff Management" quick action
3. Adds staff members with their commission rates
4. Views commission summary and pending payments
5. Manages staff status (active/inactive)

### Customer App Flow (To Be Implemented)
1. Customer selects service and fills booking details
2. Optional: Selects referring staff member from dropdown
3. Submits booking with `referrer_staff_id`
4. Commission is automatically calculated and tracked

### Commission Tracking
1. When booking is created with referrer, commission is auto-calculated
2. Business can view commission summary in Staff Management
3. Business marks commission as paid when payment is made
4. System tracks payment date and history

## Testing Checklist

- [ ] Apply database migration successfully
- [ ] Create new staff member
- [ ] Edit existing staff member
- [ ] Deactivate/activate staff member
- [ ] Delete staff member
- [ ] View commission summary
- [ ] Create booking with referrer (from customer app)
- [ ] Verify commission auto-calculation
- [ ] View referrer info in booking details
- [ ] Mark commission as paid

## Benefits

1. **Automated Tracking**: No manual commission calculation needed
2. **Transparency**: Staff can see their referrals and earnings
3. **Incentivization**: Encourages staff to refer customers
4. **Audit Trail**: Complete history of commissions and payments
5. **Flexible Rates**: Different commission rates per staff member
6. **Business Intelligence**: Track which staff bring in most business

## Next Steps

1. **Apply the database migration** to enable the feature
2. **Test staff management** in the business app
3. **Implement referrer selection** in the customer app
4. **Add commission payment tracking** workflow
5. **Generate commission reports** for accounting

## Notes

- Commission is calculated as: `booking_total_amount * staff_commission_rate / 100`
- Only active staff members can be selected as referrers
- Deleting a staff member sets referrer to NULL in existing bookings (ON DELETE SET NULL)
- Commission summary view provides real-time aggregated data
- All staff operations are protected by Row Level Security policies
