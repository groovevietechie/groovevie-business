-- Create menu_item_option_categories table
CREATE TABLE IF NOT EXISTS menu_item_option_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    is_required BOOLEAN DEFAULT false, -- Whether customer must select at least one option from this category
    allow_multiple BOOLEAN DEFAULT true, -- Whether customer can select multiple options from this category
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Update menu_item_options table to reference categories instead of items directly
-- First, add the new category_id column
ALTER TABLE menu_item_options ADD COLUMN IF NOT EXISTS category_id UUID;

-- Create a temporary migration function to handle existing data
DO $$
DECLARE
    item_record RECORD;
    new_category_id UUID;
BEGIN
    -- For each menu item that has options, create a default "Options" category
    FOR item_record IN 
        SELECT DISTINCT item_id 
        FROM menu_item_options 
        WHERE menu_item_options.category_id IS NULL
    LOOP
        -- Insert a default category for this item
        INSERT INTO menu_item_option_categories (item_id, name, description, display_order)
        VALUES (item_record.item_id, 'Options', 'Item options', 0)
        RETURNING id INTO new_category_id;
        
        -- Update all options for this item to reference the new category
        UPDATE menu_item_options 
        SET category_id = new_category_id 
        WHERE item_id = item_record.item_id AND menu_item_options.category_id IS NULL;
    END LOOP;
END $$;

-- Now make category_id NOT NULL and drop item_id
ALTER TABLE menu_item_options ALTER COLUMN category_id SET NOT NULL;
ALTER TABLE menu_item_options ADD CONSTRAINT fk_menu_item_options_category 
    FOREIGN KEY (category_id) REFERENCES menu_item_option_categories(id) ON DELETE CASCADE;

-- Drop existing RLS policies that reference item_id before dropping the column
DROP POLICY IF EXISTS "Users can view menu item options for their business items" ON menu_item_options;
DROP POLICY IF EXISTS "Users can insert menu item options for their business items" ON menu_item_options;
DROP POLICY IF EXISTS "Users can update menu item options for their business items" ON menu_item_options;
DROP POLICY IF EXISTS "Users can delete menu item options for their business items" ON menu_item_options;

-- Drop the old item_id column
ALTER TABLE menu_item_options DROP COLUMN IF EXISTS item_id;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_menu_item_option_categories_item_id ON menu_item_option_categories(item_id);
CREATE INDEX IF NOT EXISTS idx_menu_item_option_categories_display_order ON menu_item_option_categories(item_id, display_order);
CREATE INDEX IF NOT EXISTS idx_menu_item_options_category_id ON menu_item_options(category_id);

-- Enable RLS (Row Level Security) for option categories
ALTER TABLE menu_item_option_categories ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for option categories
CREATE POLICY "Users can view menu item option categories for their business items" ON menu_item_option_categories
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_option_categories.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert menu item option categories for their business items" ON menu_item_option_categories
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_option_categories.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update menu item option categories for their business items" ON menu_item_option_categories
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_option_categories.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete menu item option categories for their business items" ON menu_item_option_categories
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_option_categories.item_id
            AND b.owner_id = auth.uid()
        )
    );

-- Update RLS policies for menu_item_options to work with categories
CREATE POLICY "Users can view menu item options for their business items" ON menu_item_options
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM menu_item_option_categories moc
            JOIN menu_items mi ON moc.item_id = mi.id
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE moc.id = menu_item_options.category_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert menu item options for their business items" ON menu_item_options
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM menu_item_option_categories moc
            JOIN menu_items mi ON moc.item_id = mi.id
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE moc.id = menu_item_options.category_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update menu item options for their business items" ON menu_item_options
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM menu_item_option_categories moc
            JOIN menu_items mi ON moc.item_id = mi.id
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE moc.id = menu_item_options.category_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete menu item options for their business items" ON menu_item_options
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM menu_item_option_categories moc
            JOIN menu_items mi ON moc.item_id = mi.id
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE moc.id = menu_item_options.category_id
            AND b.owner_id = auth.uid()
        )
    );

-- Create trigger to update updated_at timestamp for option categories
CREATE OR REPLACE FUNCTION update_menu_item_option_categories_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_menu_item_option_categories_updated_at
    BEFORE UPDATE ON menu_item_option_categories
    FOR EACH ROW
    EXECUTE FUNCTION update_menu_item_option_categories_updated_at();