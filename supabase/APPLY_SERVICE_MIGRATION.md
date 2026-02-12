# Service Options Enhancement Migration

This document explains how to apply the service options enhancement migration to your Supabase database.

## Migration Files

- `20241225_enhance_service_options.sql` - Main enhancement migration
- `20241225_rollback_enhance_service_options.sql` - Rollback migration (if needed)

## What This Migration Does

### 1. Database Constraints & Validation
- Adds unique constraint to prevent duplicate service configurations per business/service type
- Adds validation for service option categories
- Ensures all prices are non-negative
- Validates custom_fields JSON structure

### 2. Performance Improvements
- Creates indexes for better query performance
- Adds composite indexes for common filtering operations

### 3. Helper Functions
- `get_service_config_with_prices()` - Efficiently retrieves service configuration with parsed option prices
- `update_service_option_prices()` - Bulk updates option prices in service configuration
- `validate_service_config_custom_fields()` - Validates JSON structure on insert/update

### 4. Views & Analytics
- `service_options_by_category` - View for analyzing service options by category

## How to Apply

### Option 1: Using Supabase CLI (Recommended)
```bash
# Navigate to your project directory
cd your-project-directory

# Apply the migration
supabase db push

# Or apply specific migration
supabase migration up --file 20241225_enhance_service_options.sql
```

### Option 2: Using Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Copy and paste the contents of `20241225_enhance_service_options.sql`
4. Execute the SQL

### Option 3: Using psql (if you have direct database access)
```bash
psql -h your-db-host -U postgres -d postgres -f supabase/migrations/20241225_enhance_service_options.sql
```

## Verification

After applying the migration, verify it worked by running these queries:

```sql
-- Check if constraints were added
SELECT conname, contype 
FROM pg_constraint 
WHERE conrelid = 'service_configurations'::regclass 
   OR conrelid = 'service_options'::regclass;

-- Check if functions were created
SELECT proname 
FROM pg_proc 
WHERE proname IN ('get_service_config_with_prices', 'update_service_option_prices');

-- Check if view was created
SELECT viewname 
FROM pg_views 
WHERE viewname = 'service_options_by_category';
```

## Rollback (if needed)

If you need to rollback the changes:

```bash
# Using Supabase CLI
supabase migration down

# Or manually apply rollback
psql -h your-db-host -U postgres -d postgres -f supabase/migrations/20241225_rollback_enhance_service_options.sql
```

## Impact on Application

### Positive Changes
- Better data integrity with constraints
- Improved query performance with new indexes
- Enhanced functionality with helper functions
- Better validation of service configuration data

### Potential Issues
- Existing invalid data might cause constraint violations
- Applications using direct SQL queries might need updates to use new functions

### Code Changes Required
The Flutter application has been updated to:
- Use the new helper functions when available
- Fallback to original methods if functions don't exist
- Handle the enhanced data validation

## Testing

After migration, test these features:
1. Create/edit service configurations
2. Add/remove service options
3. Set service option prices
4. Verify data validation works
5. Check performance of service option queries

## Support

If you encounter issues:
1. Check the migration logs for error messages
2. Verify your database user has sufficient permissions
3. Ensure all prerequisite migrations have been applied
4. Use the rollback migration if needed to restore previous state