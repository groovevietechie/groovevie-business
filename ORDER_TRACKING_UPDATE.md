# Order Tracking Update

## Overview
Updated the order details screen to include order tracking functionality with the following features:

### Features Implemented

1. **Order Tracking Fields**
   - Estimated Ready Time (date/time picker)
   - Estimated Delivery Time (date/time picker)
   - Business Comment (optional text field)
   - All fields are saved to the database

2. **Payment Confirmation Toggle**
   - Only visible for in-app payments (mobile payment method)
   - Allows business to confirm payment was received
   - Updates payment status to "paid" when confirmed

3. **Single-Action Buttons**
   - Decline/Accept buttons never reappear after first selection
   - Once "Accept" is clicked, tracking fields are shown
   - No way to go back to decline/accept state (prevents accidental changes)

## Database Changes

### New Migration: `007_add_order_tracking_fields.sql`

Adds three new columns to the `orders` table:
- `estimated_ready_time` (TIMESTAMPTZ) - When order will be ready
- `estimated_delivery_time` (TIMESTAMPTZ) - When order will be delivered/served
- `business_comment` (TEXT) - Business note for customer

### Applying the Migration

**Option 1: Using Supabase CLI (Recommended)**
```bash
cd groovevie_business
supabase db push
```

**Option 2: Manual Application**
1. Go to your Supabase Dashboard
2. Navigate to SQL Editor
3. Copy the contents of `supabase/migrations/007_add_order_tracking_fields.sql`
4. Paste and execute the SQL

## User Flow

### For New Orders (status: "new")

1. **Initial State**: Business sees Decline/Accept buttons
2. **Click Accept**: 
   - Order status changes to "accepted"
   - Buttons are hidden
   - Tracking fields appear
3. **Fill Tracking Info**:
   - Select estimated ready time
   - Select estimated delivery time (optional)
   - Add business comment (optional)
   - If payment method is "mobile", toggle payment confirmation
4. **Click "Save & Start Preparing"**:
   - All tracking info saved to database
   - Payment status updated to "paid" if confirmed
   - Order status changes to "preparing"
   - Tracking fields disappear

### For Accepted Orders (status: "accepted")

- Shows "Start Preparing" button
- Clicking moves order to "preparing" status

### For Preparing Orders (status: "preparing")

- Shows "Mark as Ready" button
- Clicking moves order to "ready" status

### For Ready Orders (status: "ready")

- Shows "Mark as Served" button
- Clicking moves order to "served" status and closes the screen

## Code Changes

### Modified Files

1. **`lib/features/orders/presentation/screens/order_detail_screen.dart`**
   - Changed `_showTrackingFields` to `_hasInteracted` to prevent button reappearance
   - Added payment confirmation parameter to tracking fields
   - Updated tracking fields to include payment toggle for mobile payments
   - Tracking fields no longer have a cancel button once order is accepted

2. **`lib/features/orders/providers/orders_provider.dart`**
   - Already had `updateOrderTrackingInfo()` method
   - Already had `updatePaymentStatus()` method
   - Both methods properly save to database

### Database Integration

The tracking fields are saved using the existing `updateOrderTrackingInfo()` method in the orders provider:

```dart
await actions.updateOrderTrackingInfo(
  orderId,
  estimatedReadyTime: estimatedReadyTime,
  estimatedDeliveryTime: estimatedDeliveryTime,
  businessComment: businessComment,
);
```

Payment confirmation is saved using:

```dart
if (paymentConfirmed && order.paymentMethod == PaymentMethod.mobile) {
  await actions.updatePaymentStatus(orderId, PaymentStatus.paid);
}
```

## Testing Checklist

- [ ] Apply database migration
- [ ] Create a test order with mobile payment method
- [ ] Accept the order and verify tracking fields appear
- [ ] Verify decline/accept buttons don't reappear
- [ ] Fill in tracking information
- [ ] Toggle payment confirmation (for mobile payments)
- [ ] Save and verify data is stored in database
- [ ] Check that order moves to "preparing" status
- [ ] Verify payment status updates to "paid" when confirmed

## Notes

- The tracking fields are optional - business can save without filling them
- Payment confirmation only appears for "mobile" payment method
- Once an order is accepted, there's no way to go back to decline it
- All tracking data is stored in the database and can be retrieved later
- The order model already supports these fields, so no model changes were needed
