# Staff Referrer Commission - Quick Reference

## 🚀 Quick Start (3 Steps)

### Step 1: Apply Migration
```bash
supabase db push
```
Or copy SQL from `supabase/migrations/20250212_add_staff_and_referrer_commission.sql` to Supabase Dashboard

### Step 2: Test Business App
```bash
flutter run
```
Navigate: Services → Staff Management → Add Staff

### Step 3: Integrate Customer App
See `CUSTOMER_APP_INTEGRATION_GUIDE.md` for details

## 📱 Business App Navigation

```
Services Screen
  └─ Staff Management (Quick Action Card)
      ├─ Commission Summary
      ├─ Staff List
      ├─ Add Staff (+)
      ├─ Edit Staff (Menu)
      ├─ Activate/Deactivate (Menu)
      └─ Delete Staff (Menu)

Booking Details
  └─ Referrer Commission Section (if referrer exists)
      ├─ Referred By
      ├─ Commission Rate
      ├─ Commission Amount
      └─ Payment Status
```

## 🗄️ Database Quick Reference

### Tables
- `staff` - Staff members with commission rates
- `service_bookings` - Updated with referrer fields

### Key Fields
```sql
-- staff table
id, business_id, name, role, commission_rate, is_active

-- service_bookings (new columns)
referrer_staff_id, referrer_commission_amount, 
referrer_commission_paid, referrer_commission_paid_at
```

### Views
- `staff_commission_summary` - Aggregated commission data

## 💻 Code Snippets

### Fetch Active Staff (Customer App)
```dart
final staff = await supabase
    .from('staff')
    .select()
    .eq('business_id', businessId)
    .eq('is_active', true)
    .order('name');
```

### Create Booking with Referrer
```dart
await supabase.from('service_bookings').insert({
  'business_id': businessId,
  'customer_name': name,
  'total_amount': amount,
  'referrer_staff_id': staffId, // Optional
  // ... other fields
});
// Commission calculated automatically!
```

### Get Commission Summary (Business App)
```dart
final summary = await supabase
    .from('staff_commission_summary')
    .select()
    .eq('business_id', businessId);
```

## 🔑 Key Features

### Automatic
- ✅ Commission calculation
- ✅ Database triggers
- ✅ RLS security

### Manual
- ✅ Staff management
- ✅ Commission payment tracking
- ✅ Referrer selection (customer)

## 📊 Commission Formula

```
Commission Amount = Total Booking Amount × (Commission Rate ÷ 100)

Example:
Booking: ₦50,000
Staff Rate: 10%
Commission: ₦50,000 × 0.10 = ₦5,000
```

## 🎯 User Flows

### Business Owner
1. Add staff → Set commission rate
2. View bookings → See referrer info
3. Check summary → Track pending commissions
4. Mark as paid → Record payment

### Customer
1. Book service → Select referrer (optional)
2. Complete booking → Commission auto-calculated

### Staff Member
1. Refer customer → Customer selects them
2. Booking created → Commission tracked
3. Get paid → Business marks as paid

## 📁 Important Files

### Documentation
- `IMPLEMENTATION_SUMMARY.md` - Overview
- `APPLY_STAFF_MIGRATION.md` - Migration guide
- `CUSTOMER_APP_INTEGRATION_GUIDE.md` - Customer app
- `STAFF_REFERRER_COMMISSION_UPDATE.md` - Full details

### Code
- `lib/features/services/providers/staff_provider.dart`
- `lib/features/services/presentation/screens/staff_management_screen.dart`
- `lib/features/services/presentation/widgets/create_staff_dialog.dart`

### Database
- `supabase/migrations/20250212_add_staff_and_referrer_commission.sql`

## ⚡ Common Commands

### Check Migration Status
```bash
supabase db diff
```

### Apply Migration
```bash
supabase db push
```

### Rollback (if needed)
```sql
DROP TABLE IF EXISTS staff CASCADE;
-- See APPLY_STAFF_MIGRATION.md for full rollback
```

### Test Query
```sql
SELECT * FROM staff WHERE business_id = 'your-business-id';
SELECT * FROM staff_commission_summary;
```

## 🐛 Quick Troubleshooting

| Issue | Solution |
|-------|----------|
| Staff not loading | Check migration applied, verify RLS |
| Commission not calculating | Check trigger exists, staff is active |
| Can't add staff | Verify user owns business, check RLS |
| Customer can't see staff | Check staff is_active = true |

## 📞 Support Checklist

Before asking for help:
- [ ] Migration applied successfully
- [ ] Business app running without errors
- [ ] User authenticated
- [ ] Business ID exists
- [ ] Staff table has data
- [ ] RLS policies active
- [ ] Checked Supabase logs
- [ ] Checked Flutter logs

## 🎓 Learning Resources

### Understanding the System
1. Read `IMPLEMENTATION_SUMMARY.md` first
2. Review database schema in migration file
3. Check code in staff_provider.dart
4. Explore UI in staff_management_screen.dart

### Implementing Customer App
1. Read `CUSTOMER_APP_INTEGRATION_GUIDE.md`
2. Copy code snippets
3. Test with Supabase dashboard first
4. Implement UI components

## ✅ Testing Checklist

### Business App
- [ ] Add staff member
- [ ] Edit staff member
- [ ] View commission summary
- [ ] Deactivate staff
- [ ] Delete staff
- [ ] View referrer in booking

### Customer App (To Do)
- [ ] Fetch staff list
- [ ] Select referrer
- [ ] Create booking with referrer
- [ ] Verify commission calculated

### Database
- [ ] Migration applied
- [ ] Triggers working
- [ ] RLS policies active
- [ ] View returns data

## 🎉 Success Indicators

You'll know it's working when:
1. ✅ Staff Management screen loads
2. ✅ Can add/edit staff
3. ✅ Commission summary shows data
4. ✅ Bookings show referrer info
5. ✅ Commission auto-calculates

## 📈 Next Level Features

After basic implementation:
- Commission payment workflow
- Staff performance reports
- Referral analytics
- Payment history
- Export commission data
- Staff notifications
- Customer referral codes

## 🔗 Quick Links

- Supabase Dashboard: https://app.supabase.com
- Flutter Docs: https://flutter.dev/docs
- Riverpod Docs: https://riverpod.dev

---

**Remember**: The commission is calculated automatically by the database. You just need to include the `referrer_staff_id` when creating a booking!
