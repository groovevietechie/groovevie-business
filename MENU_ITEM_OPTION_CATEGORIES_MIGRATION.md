# Menu Item Option Categories Migration Guide

This guide explains how to apply the enhanced menu item options migration that adds support for organized option categories.

## What This Migration Does

The migration enhances the menu item options system by adding **option categories**. Instead of having a flat list of options, you can now organize options into categories like:

- **Protein**: Beef (+₦500), Chicken (+₦300), Fish (+₦400)
- **Soup**: Vegetable (free), Pepper soup (+₦200), Egusi (+₦300)
- **Extras**: Extra rice (+₦100), Plantain (+₦150), Salad (+₦200)

## Key Features

### Option Categories
- **Name**: Category name (e.g., "Protein", "Soup")
- **Description**: Optional description
- **Required**: Whether customers must select at least one option from this category
- **Allow Multiple**: Whether customers can select multiple options from this category

### Enhanced Options
- Options now belong to categories instead of directly to items
- Each option can have an optional price
- Better organization and user experience

## Database Changes

### New Table: `menu_item_option_categories`
- `id` - Unique identifier for each category
- `item_id` - References the parent menu item
- `name` - Category name (e.g., "Protein", "Soup")
- `description` - Optional category description
- `is_required` - Whether customer must select at least one option
- `allow_multiple` - Whether customer can select multiple options
- `display_order` - Order in which categories are displayed
- `created_at` / `updated_at` - Timestamps

### Updated Table: `menu_item_options`
- Changed `item_id` to `category_id` (now references option categories)
- Maintains all existing fields: `name`, `price`, `is_available`, etc.

### Data Migration
- Existing options are automatically migrated to a default "Options" category
- No data loss occurs during migration
- All existing functionality is preserved

## How to Apply

### Prerequisites
Make sure you've already applied the basic menu item options migration:
```bash
# If you haven't applied the basic options migration yet
supabase db push
```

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
3. Copy and paste the contents of `supabase/migrations/20250122_add_menu_item_option_categories.sql`
4. Execute the SQL

### Option 3: Using psql
```bash
# Connect to your database
psql "your-database-connection-string"

# Run the migration
\i supabase/migrations/20250122_add_menu_item_option_categories.sql
```

## Verification

After applying the migration, verify it worked by:

1. **Check table creation:**
   ```sql
   SELECT table_name FROM information_schema.tables 
   WHERE table_name = 'menu_item_option_categories';
   ```

2. **Check data migration:**
   ```sql
   -- Check that existing options were migrated to categories
   SELECT 
     moc.name as category_name,
     mo.name as option_name,
     mo.price
   FROM menu_item_option_categories moc
   JOIN menu_item_options mo ON moc.id = mo.category_id
   LIMIT 5;
   ```

3. **Test in your app:**
   - Create a new menu item with categorized options
   - Edit an existing menu item to organize options into categories
   - Verify categories and options display correctly

## Example Usage

### Before (Flat Options)
- Fried Rice (₦2,000)
  - with chicken (+₦500)
  - with beef (+₦600)
  - with vegetable soup (free)
  - with pepper soup (+₦200)
  - extra plantain (+₦150)

### After (Categorized Options)
- Fried Rice (₦2,000)
  - **Protein** (Required, Single Choice)
    - Chicken (+₦500)
    - Beef (+₦600)
  - **Soup** (Optional, Single Choice)
    - Vegetable soup (free)
    - Pepper soup (+₦200)
  - **Extras** (Optional, Multiple Choice)
    - Extra plantain (+₦150)
    - Salad (+₦200)

## Features Added

### For Business Owners
- **Organized Options**: Group related options together
- **Category Settings**: Mark categories as required or optional
- **Multiple Selection**: Allow customers to select multiple options from a category
- **Better UX**: Cleaner, more intuitive interface for managing options
- **Flexible Pricing**: Each option can have its own price or be free

### For Customers (Future Implementation)
- **Clear Organization**: Options grouped by category (Protein, Soup, etc.)
- **Selection Rules**: Clear indication of required vs optional categories
- **Multiple Selection**: Select multiple options where allowed
- **Price Transparency**: See price adjustments for each option

## Code Changes

The following files were updated to support option categories:

1. **Models** (`lib/features/menu/models/menu_models.dart`)
   - Added `MenuItemOptionCategory` class
   - Updated `MenuItemOption` to reference categories
   - Updated `MenuItem` to use option categories

2. **UI Components**
   - Enhanced `MenuItemOptionsWidget` with category support
   - Updated `CreateItemDialog` and `EditItemDialog`
   - Better visual organization with category sections

3. **Provider** (`lib/features/menu/providers/menu_provider.dart`)
   - Updated to handle option categories in create/update operations
   - Modified queries to fetch categories with nested options
   - Proper cascade handling for category deletion

## Migration Safety

- **Backward Compatible**: Existing options are preserved
- **No Data Loss**: All existing options are migrated to default categories
- **Gradual Adoption**: You can continue using simple options or adopt categories
- **Rollback Safe**: Migration can be rolled back if needed

## Rollback (If Needed)

If you need to rollback this migration:

```sql
-- WARNING: This will lose category organization but preserve options
-- First, migrate options back to items directly
ALTER TABLE menu_item_options ADD COLUMN item_id UUID;

UPDATE menu_item_options 
SET item_id = moc.item_id
FROM menu_item_option_categories moc
WHERE menu_item_options.category_id = moc.id;

-- Add foreign key constraint
ALTER TABLE menu_item_options 
ADD CONSTRAINT fk_menu_item_options_item 
FOREIGN KEY (item_id) REFERENCES menu_items(id) ON DELETE CASCADE;

-- Drop category references
ALTER TABLE menu_item_options DROP COLUMN category_id;

-- Drop the categories table
DROP TABLE menu_item_option_categories CASCADE;
```

**Warning:** Rolling back will lose all category organization but preserve individual options.

## Support

If you encounter any issues:
1. Check the Supabase logs for error details
2. Verify your database permissions
3. Ensure the basic options migration was applied first
4. Contact support if problems persist

## Next Steps

After applying this migration:
1. Test creating menu items with categorized options
2. Organize existing menu items into logical option categories
3. Set appropriate category rules (required/optional, single/multiple)
4. Consider implementing category-aware ordering in your customer app
5. Train staff on the new categorized options system