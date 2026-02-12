# Quick Guide: Apply Staff Referrer Commission Migration

## Prerequisites
- Supabase project set up and running
- Database access (CLI or Dashboard)

## Step-by-Step Instructions

### Method 1: Supabase CLI (Recommended)

1. **Ensure you're in the project root directory**
   ```bash
   cd /path/to/groovevie_business
   ```

2. **Link to your Supabase project** (if not already linked)
   ```bash
   supabase link --project-ref your-project-ref
   ```

3. **Apply the migration**
   ```bash
   supabase db push
   ```

4. **Verify the migration**
   ```bash
   supabase db diff
   ```

### Method 2: Supabase Dashboard

1. **Open Supabase Dashboard**
   - Go to https://app.supabase.com
   - Select your project

2. **Navigate to SQL Editor**
   - Click on "SQL Editor" in the left sidebar
   - Click "New query"

3. **Copy Migration SQL**
   - Open file: `supabase/migrations/20250212_add_staff_and_referrer_commission.sql`
   - Copy all content (Ctrl+A, Ctrl+C)

4. **Execute Migration**
   - Paste into SQL Editor
   - Click "Run" or press Ctrl+Enter
   - Wait for success message

5. **Verify Tables Created**
   - Go to "Table Editor"
   - Check for new `staff` table
   - Check `service_bookings` table for new columns

### Method 3: Direct Database Connection

If you have direct database access:

```bash
psql -h your-db-host -U postgres -d postgres -f supabase/migrations/20250212_add_staff_and_referrer_commission.sql
```

## Verification Steps

After applying the migration, verify:

1. **Check `staff` table exists**
   ```sql
   SELECT * FROM staff LIMIT 1;
   ```

2. **Check `service_bookings` has new columns**
   ```sql
   SELECT column_name 
   FROM information_schema.columns 
   WHERE table_name = 'service_bookings' 
   AND column_name LIKE 'referrer%';
   ```

3. **Check view exists**
   ```sql
   SELECT * FROM staff_commission_summary LIMIT 1;
   ```

4. **Check RLS policies**
   ```sql
   SELECT * FROM pg_policies WHERE tablename = 'staff';
   ```

## Testing the Feature

1. **Open the Business App**
   ```bash
   flutter run
   ```

2. **Navigate to Services**
   - Tap on "Services" in bottom navigation

3. **Open Staff Management**
   - Tap on "Staff Management" quick action card

4. **Add a Test Staff Member**
   - Tap the "+" icon in app bar
   - Fill in details:
     - Name: "John Doe"
     - Role: "Sales Representative"
     - Commission Rate: "10"
   - Tap "Add"

5. **Verify Staff Created**
   - Check staff appears in list
   - Verify commission rate shows correctly

## Troubleshooting

### Error: "relation 'staff' already exists"
- The migration was already applied
- No action needed

### Error: "permission denied"
- Check database user has CREATE TABLE permissions
- Verify you're connected to correct database

### Error: "column already exists"
- Some columns may have been added previously
- Safe to ignore if migration completes

### App shows "Failed to load staff"
- Verify migration applied successfully
- Check RLS policies are created
- Ensure user is authenticated
- Check business_id is set correctly

## Rollback (If Needed)

If you need to rollback the migration:

```sql
-- Drop the view
DROP VIEW IF EXISTS staff_commission_summary;

-- Drop triggers
DROP TRIGGER IF EXISTS calculate_service_booking_commission ON service_bookings;
DROP TRIGGER IF EXISTS update_staff_updated_at ON staff;

-- Drop functions
DROP FUNCTION IF EXISTS calculate_referrer_commission();
DROP FUNCTION IF EXISTS update_staff_updated_at();

-- Remove columns from service_bookings
ALTER TABLE service_bookings 
DROP COLUMN IF EXISTS referrer_staff_id,
DROP COLUMN IF EXISTS referrer_commission_amount,
DROP COLUMN IF EXISTS referrer_commission_paid,
DROP COLUMN IF EXISTS referrer_commission_paid_at;

-- Drop staff table
DROP TABLE IF EXISTS staff;
```

## Support

If you encounter issues:
1. Check Supabase logs in Dashboard
2. Review migration file for syntax errors
3. Verify database connection
4. Check Flutter app logs for API errors

## Next Steps

After successful migration:
1. Test staff management features in business app
2. Implement referrer selection in customer app
3. Test commission calculation with real bookings
4. Set up commission payment workflow
