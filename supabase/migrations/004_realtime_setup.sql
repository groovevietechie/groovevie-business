-- Enable Realtime for orders table
-- This allows business owners to receive real-time updates when new orders come in

ALTER PUBLICATION supabase_realtime ADD TABLE orders;
ALTER PUBLICATION supabase_realtime ADD TABLE order_items;

-- Create a view for order details with all related information
CREATE OR REPLACE VIEW order_details AS
SELECT 
  o.id,
  o.business_id,
  o.customer_id,
  o.seat_label,
  o.customer_note,
  o.status,
  o.payment_method,
  o.payment_status,
  o.total_amount,
  o.created_at,
  o.updated_at,
  json_agg(
    json_build_object(
      'id', oi.id,
      'menu_item_id', oi.menu_item_id,
      'menu_item_name', mi.name,
      'quantity', oi.quantity,
      'unit_price', oi.unit_price,
      'item_note', oi.item_note
    ) ORDER BY oi.created_at
  ) AS items
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
LEFT JOIN menu_items mi ON mi.id = oi.menu_item_id
GROUP BY o.id;

-- Grant access to the view
GRANT SELECT ON order_details TO authenticated;

-- RLS policy for order_details view
ALTER VIEW order_details SET (security_invoker = on);
