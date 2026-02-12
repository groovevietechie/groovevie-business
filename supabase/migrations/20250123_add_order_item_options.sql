-- Create order_item_options table to store selected menu item options for order items
CREATE TABLE IF NOT EXISTS order_item_options (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_item_id UUID NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    option_id UUID NOT NULL REFERENCES menu_item_options(id) ON DELETE RESTRICT,
    option_name TEXT NOT NULL, -- Store name for historical purposes
    option_price DECIMAL(10,2) NOT NULL DEFAULT 0, -- Store price at time of order
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_order_item_options_order_item_id ON order_item_options(order_item_id);
CREATE INDEX IF NOT EXISTS idx_order_item_options_option_id ON order_item_options(option_id);

-- Enable RLS (Row Level Security)
ALTER TABLE order_item_options ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for order item options
-- Business owners can view order item options for their orders
CREATE POLICY "Business owners can view order item options for their orders" ON order_item_options
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM order_items oi
            JOIN orders o ON oi.order_id = o.id
            JOIN businesses b ON o.business_id = b.id
            WHERE oi.id = order_item_options.order_item_id
            AND b.owner_id = auth.uid()
        )
    );

-- Customers can view order item options for their orders
CREATE POLICY "Customers can view order item options for their orders" ON order_item_options
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM order_items oi
            JOIN orders o ON oi.order_id = o.id
            WHERE oi.id = order_item_options.order_item_id
            AND o.customer_id = auth.uid()
        )
    );

-- Only the system can insert order item options (via API)
CREATE POLICY "System can insert order item options" ON order_item_options
    FOR INSERT WITH CHECK (true);

-- No updates or deletes allowed on order item options (immutable order history)
-- This ensures order integrity and prevents tampering with historical data

-- Create a function to calculate order item total including options
CREATE OR REPLACE FUNCTION calculate_order_item_total(order_item_id_param UUID)
RETURNS DECIMAL(10,2) AS $$
DECLARE
    item_total DECIMAL(10,2);
    options_total DECIMAL(10,2);
    quantity_val INTEGER;
BEGIN
    -- Get the base item total and quantity
    SELECT (unit_price * quantity), quantity
    INTO item_total, quantity_val
    FROM order_items
    WHERE id = order_item_id_param;
    
    -- Get the total price of all options for this order item
    SELECT COALESCE(SUM(option_price), 0)
    INTO options_total
    FROM order_item_options
    WHERE order_item_id = order_item_id_param;
    
    -- Return total: (base_price + options_price) * quantity
    RETURN item_total + (options_total * quantity_val);
END;
$$ LANGUAGE plpgsql;

-- Create a view for order details with options
CREATE OR REPLACE VIEW order_details_with_options AS
SELECT 
    o.id as order_id,
    o.business_id,
    o.customer_id,
    o.seat_label,
    o.customer_note,
    o.status,
    o.payment_method,
    o.payment_status,
    o.total_amount,
    o.estimated_ready_time,
    o.estimated_delivery_time,
    o.business_comment,
    o.created_at as order_created_at,
    o.updated_at as order_updated_at,
    json_agg(
        json_build_object(
            'id', oi.id,
            'menu_item_id', oi.menu_item_id,
            'menu_item_name', mi.name,
            'quantity', oi.quantity,
            'unit_price', oi.unit_price,
            'item_note', oi.item_note,
            'subtotal', oi.unit_price * oi.quantity,
            'selected_options', COALESCE(option_details.options, '[]'::json),
            'total_with_options', calculate_order_item_total(oi.id)
        ) ORDER BY oi.created_at
    ) as items
FROM orders o
LEFT JOIN order_items oi ON o.id = oi.order_id
LEFT JOIN menu_items mi ON oi.menu_item_id = mi.id
LEFT JOIN (
    SELECT 
        oio.order_item_id,
        json_agg(
            json_build_object(
                'id', oio.id,
                'option_id', oio.option_id,
                'option_name', oio.option_name,
                'option_price', oio.option_price
            ) ORDER BY oio.created_at
        ) as options
    FROM order_item_options oio
    GROUP BY oio.order_item_id
) option_details ON oi.id = option_details.order_item_id
GROUP BY o.id, o.business_id, o.customer_id, o.seat_label, o.customer_note, 
         o.status, o.payment_method, o.payment_status, o.total_amount,
         o.estimated_ready_time, o.estimated_delivery_time, o.business_comment,
         o.created_at, o.updated_at;

-- Grant access to the view
GRANT SELECT ON order_details_with_options TO authenticated;
GRANT SELECT ON order_details_with_options TO anon;