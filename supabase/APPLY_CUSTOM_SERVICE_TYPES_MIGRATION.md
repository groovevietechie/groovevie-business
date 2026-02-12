# Apply Custom Service Types Migration

This migration adds support for custom service types to the database schema.

## What This Migration Does

1. **Creates `service_types` table** for storing custom service types
2. **Modifies `service_configurations` table** to support both traditional and custom service types
3. **Modifies `service_bookings` table** to support both traditional and custom service types
4. **Adds helper functions** for managing custom service types
5. **Creates views** for easier querying of service configurations

## How to Apply

### Option 1: Using Supabase CLI (Recommended)

```bash
# Navigate to your project directory
cd your-project-directory

# Apply the migration
supabase db push

# Or if you want to apply just this migration
supabase migration up --include-all
```

### Option 2: Using Supabase Dashboard

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Copy and paste the contents of `20241225_add_custom_service_types_support.sql`
4. Click **Run** to execute the migration

### Option 3: Manual SQL Execution

Connect to your database and run the SQL commands from the migration file.

## What Changes After Migration

### Database Schema Changes

1. **New Table: `service_types`**
   - Stores custom service types created by businesses
   - Includes name, description, icon, color, and configuration

2. **Modified Table: `service_configurations`**
   - Added `service_type_id` column for custom service types
   - Made `service_type` column nullable
   - Added constraints to ensure either `service_type` OR `service_type_id` is set

3. **Modified Table: `service_bookings`**
   - Added `service_type_id` column for custom service types
   - Made `service_type` column nullable
   - Added constraints to ensure either `service_type` OR `service_type_id` is set

### New Functions Available

- `get_business_service_types(business_id)` - Get all service types for a business
- `create_service_type_with_config(...)` - Create a new custom service type
- `delete_service_type_safe(...)` - Safely delete a service type

### New Views Available

- `all_service_configurations` - Combined view of traditional and custom service configurations

## Verification

After applying the migration, you can verify it worked by running:

```sql
-- Check if service_types table exists
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name = 'service_types';

-- Check if new columns were added
SELECT column_name, is_nullable, data_type 
FROM information_schema.columns 
WHERE table_name = 'service_configurations' 
AND column_name = 'service_type_id';

-- Test creating a custom service type
SELECT create_service_type_with_config(
    'your-business-id'::uuid,
    'Test Service',
    'Test description'
);
```

## Rollback (If Needed)

If you need to rollback this migration, you can:

1. Drop the new constraints and columns
2. Restore the original NOT NULL constraints
3. Drop the `service_types` table

**Warning**: Rollback will delete all custom service types and their configurations!

```sql
-- Rollback script (use with caution!)
ALTER TABLE service_configurations DROP COLUMN service_type_id;
ALTER TABLE service_configurations ALTER COLUMN service_type SET NOT NULL;
ALTER TABLE service_configurations ADD CONSTRAINT service_configurations_service_type_check 
CHECK (service_type IN ('roomBooking', 'partyBooking'));

ALTER TABLE service_bookings DROP COLUMN service_type_id;
ALTER TABLE service_bookings ALTER COLUMN service_type SET NOT NULL;
ALTER TABLE service_bookings ADD CONSTRAINT service_bookings_service_type_check 
CHECK (service_type IN ('roomBooking', 'partyBooking'));

DROP TABLE service_types CASCADE;
```

## Impact on Application

After this migration:

1. **Existing functionality** continues to work unchanged
2. **Custom service types** can now be created and managed
3. **Service configurations** can be created for custom service types
4. **Service bookings** can be made for custom service types

The application code has already been updated to handle both traditional and custom service types seamlessly.