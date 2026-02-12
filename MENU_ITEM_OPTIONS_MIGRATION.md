# Menu Item Options Migration Guide

This guide explains how to apply the menu item options migration to add support for customizable options to menu items.

## What This Migration Does

The migration adds a new `menu_item_options` table that allows menu items to have optional extras or variations with optional pricing. For example:
- A "Fried Rice" item can have options like "with chicken (+₦500)", "with plantain (+₦300)", or "extra spicy (no charge)"

## Database Changes

### New Table: `menu_item_options`
- `id` - Unique identifier for each option
- `item_id` - References the parent menu item
- `name` - Option name (e.g., "with chicken", "extra cheese")
- `price` - Optional additional price for the option
- `is_available` - Whether the option is currently available
- `display_order` - Order in which options are displayed
- `created_at` / `updated_at` - Timestamps

### Security
- Row Level Security (RLS) policies ensure users can only access options for their own business items
- Proper foreign key constraints with CASCADE delete

## How to Apply

### Option 1: Using Supabase CLI (Recommended)
```bash
# Navigate to your project directory
cd your-project-directory

# Apply the migration
supabase db push
```

### Option 2: Manual Application via Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to the SQL Editor
3. Copy and paste the contents of `supabase/migrations/20250122_add_menu_item_options.sql`
4. Execute the SQL

### Option 3: Using psql
```bash
# Connect to your database
psql "your-database-connection-string"

# Run the migration
\i supabase/migrations/20250122_add_menu_item_options.sql
```

## Verification

After applying the migration, verify it worked by:

1. **Check table creation:**
   ```sql
   SELECT table_name FROM information_schema.tables 
   WHERE table_name = 'menu_item_options';
   ```

2. **Check RLS policies:**
   ```sql
   SELECT schemaname, tablename, policyname 
   FROM pg_policies 
   WHERE tablename = 'menu_item_options';
   ```

3. **Test in your app:**
   - Create a new menu item with options
   - Edit an existing menu item to add options
   - Verify options display correctly

## Features Added

### For Business Owners
- Add optional extras to menu items (e.g., "with chicken", "extra cheese")
- Set optional prices for each option
- Enable/disable options independently
- Reorder options as needed

### For Customers (Future Implementation)
- See available options when viewing menu items
- Select desired options when placing orders
- See price adjustments for selected options

## Code Changes

The following files were updated to support menu item options:

1. **Models** (`lib/features/menu/models/menu_models.dart`)
   - Added `MenuItemOption` class
   - Updated `MenuItem` to include options list

2. **UI Components**
   - New `MenuItemOptionsWidget` for managing options
   - Updated `CreateItemDialog` and `EditItemDialog` to include options

3. **Provider** (`lib/features/menu/providers/menu_provider.dart`)
   - Updated to handle options in create/update operations
   - Modified queries to fetch options with items

## Rollback (If Needed)

If you need to rollback this migration:

```sql
-- Remove the table (this will also remove all option data)
DROP TABLE IF EXISTS menu_item_options CASCADE;

-- Remove the trigger function
DROP FUNCTION IF EXISTS update_menu_item_options_updated_at() CASCADE;
```

**Warning:** Rolling back will permanently delete all menu item options data.

## Support

If you encounter any issues:
1. Check the Supabase logs for error details
2. Verify your database permissions
3. Ensure all previous migrations have been applied
4. Contact support if problems persist

## Next Steps

After applying this migration:
1. Test creating menu items with options
2. Verify options display correctly in your app
3. Consider implementing option selection in the customer ordering flow
4. Update any existing menu items to add relevant options