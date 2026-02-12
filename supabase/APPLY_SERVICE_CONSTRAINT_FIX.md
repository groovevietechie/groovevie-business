# Fix Service Configuration Constraint Issue

## Problem
You're getting a duplicate key error when trying to create a service configuration:
```
PostgrestException(message: duplicate key value violates unique constraint "unique_business_service_type", code: 23505)
```

This suggests that either:
1. The old constraint `unique_business_service_type` still exists in the database
2. You're trying to create a duplicate service configuration
3. The migrations haven't been applied properly

## Solution

### Step 1: Check Current Database State
Run this query in your Supabase SQL editor to check existing constraints:

```sql
-- Check existing constraints on service_configurations table
SELECT 
    conname as constraint_name,
    contype as constraint_type,
    pg_get_constraintdef(oid) as constraint_definition
FROM pg_constraint 
WHERE conrelid = 'service_configurations'::regclass
ORDER BY conname;
```

### Step 2: Check for Existing Service Configurations
Run this query to see if you already have service configurations:

```sql
-- Check existing service configurations
SELECT 
    id,
    business_id,
    service_type,
    service_type_id,
    title,
    is_active,
    created_at
FROM service_configurations
ORDER BY created_at DESC;
```

### Step 3: Apply the Constraint Fix
Run this migration to fix the constraint issue:

```sql
-- Remove the old constraint if it exists
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_service_type;

-- Ensure the correct constraints exist
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_traditional_service_type;

ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_traditional_service_type 
UNIQUE (business_id, service_type);

ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_custom_service_type;

ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_custom_service_type 
UNIQUE (business_id, service_type_id);

-- Ensure the check constraint exists
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS service_type_or_service_type_id_required;

ALTER TABLE service_configurations 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);
```

### Step 4: If You Have Duplicate Configurations
If you find duplicate service configurations in Step 2, you'll need to decide which one to keep and delete the others:

```sql
-- Example: Delete duplicate configurations (keep the most recent one)
-- CAUTION: Replace the IDs with actual IDs from your database
DELETE FROM service_configurations 
WHERE id = 'old-configuration-id-to-delete';
```

### Step 5: Test the Fix
After applying the constraint fix, try creating your service configuration again from the app.

## Prevention
To prevent this issue in the future:
1. Always check if a service configuration already exists before creating a new one
2. Use the update functionality when modifying existing configurations
3. Ensure all database migrations are applied in the correct order

## Alternative Solution: Use the App's Update Logic
The app should automatically detect existing configurations and update them instead of creating new ones. If this isn't working, the issue might be in the `getServiceConfiguration` or `getServiceConfigurationById` methods not finding the existing configuration properly.

Check if you have any service configurations in your database that might be causing the conflict.