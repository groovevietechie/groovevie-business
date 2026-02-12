-- Create menu_item_options table
CREATE TABLE IF NOT EXISTS menu_item_options (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    price DECIMAL(10,2), -- Optional price
    is_available BOOLEAN DEFAULT true,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_menu_item_options_item_id ON menu_item_options(item_id);
CREATE INDEX IF NOT EXISTS idx_menu_item_options_display_order ON menu_item_options(item_id, display_order);

-- Enable RLS (Row Level Security)
ALTER TABLE menu_item_options ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
CREATE POLICY "Users can view menu item options for their business items" ON menu_item_options
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_options.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert menu item options for their business items" ON menu_item_options
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_options.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update menu item options for their business items" ON menu_item_options
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_options.item_id
            AND b.owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete menu item options for their business items" ON menu_item_options
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM menu_items mi
            JOIN menu_categories mc ON mi.category_id = mc.id
            JOIN menus m ON mc.menu_id = m.id
            JOIN businesses b ON m.business_id = b.id
            WHERE mi.id = menu_item_options.item_id
            AND b.owner_id = auth.uid()
        )
    );

-- Create trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_menu_item_options_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_menu_item_options_updated_at
    BEFORE UPDATE ON menu_item_options
    FOR EACH ROW
    EXECUTE FUNCTION update_menu_item_options_updated_at();