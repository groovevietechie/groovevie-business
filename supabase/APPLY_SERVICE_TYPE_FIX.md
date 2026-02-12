# Apply Service Type Constraints Fix

This migration fixes the service_type constraints to properly support custom service types.

## Issue
The error "null value in column 'service_type' of relation 'service_configurations' violates not-null constraint" occurs because the service_type column still has a NOT NULL constraint, preventing custom service types from being saved.

## Solution
The migration `20241225_fix_service_type_constraints.sql` removes the NOT NULL constraint from service_type and ensures proper check constraints are in place.

## Apply Migration

### Option 1: Using Supabase CLI
```bash
supabase db push
```

### Option 2: Using Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Copy and paste the contents of `supabase/migrations/20241225_fix_service_type_constraints.sql`
4. Run the migration

### Option 3: Manual SQL Execution
Connect to your database and run:

```sql
-- Remove NOT NULL constraint from service_type
ALTER TABLE service_configurations 
ALTER COLUMN service_type DROP NOT NULL;

-- Add check constraint for either service_type OR service_type_id
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS service_type_or_service_type_id_required;

ALTER TABLE service_configurations 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);

-- Fix service_bookings table as well
ALTER TABLE service_bookings 
ALTER COLUMN service_type DROP NOT NULL;

ALTER TABLE service_bookings 
DROP CONSTRAINT IF EXISTS service_type_or_service_type_id_required;

ALTER TABLE service_bookings 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);
```

## Verification
After applying the migration, you should be able to:
1. Save custom service configurations without the NOT NULL constraint error
2. Both traditional service types (roomBooking, partyBooking) and custom service types should work
3. The constraint ensures either service_type OR service_type_id is provided, but not both

## Test
Try saving a custom service configuration again - the error should be resolved.