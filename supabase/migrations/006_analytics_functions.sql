-- Analytics functions for dashboard

-- Function to get top items by quantity
CREATE OR REPLACE FUNCTION get_top_items(business_uuid UUID, item_limit INTEGER DEFAULT 5)
RETURNS TABLE (
  item_name TEXT,
  total_quantity BIGINT,
  total_revenue NUMERIC
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    mi.name AS item_name,
    SUM(oi.quantity)::BIGINT AS total_quantity,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
  FROM order_items oi
  JOIN menu_items mi ON mi.id = oi.menu_item_id
  JOIN orders o ON o.id = oi.order_id
  WHERE o.business_id = business_uuid
    AND o.status != 'cancelled'
  GROUP BY mi.id, mi.name
  ORDER BY total_quantity DESC
  LIMIT item_limit;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get today's metrics
CREATE OR REPLACE FUNCTION get_today_metrics(business_uuid UUID)
RETURNS TABLE (
  order_count BIGINT,
  total_revenue NUMERIC,
  avg_order_value NUMERIC
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COUNT(*)::BIGINT AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_revenue,
    COALESCE(AVG(o.total_amount), 0) AS avg_order_value
  FROM orders o
  WHERE o.business_id = business_uuid
    AND o.status != 'cancelled'
    AND DATE(o.created_at) = CURRENT_DATE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get revenue by date range
CREATE OR REPLACE FUNCTION get_revenue_by_date(
  business_uuid UUID,
  start_date DATE,
  end_date DATE
)
RETURNS TABLE (
  order_date DATE,
  order_count BIGINT,
  total_revenue NUMERIC
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    DATE(o.created_at) AS order_date,
    COUNT(*)::BIGINT AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_revenue
  FROM orders o
  WHERE o.business_id = business_uuid
    AND o.status != 'cancelled'
    AND DATE(o.created_at) BETWEEN start_date AND end_date
  GROUP BY DATE(o.created_at)
  ORDER BY order_date DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get order status breakdown
CREATE OR REPLACE FUNCTION get_order_status_breakdown(business_uuid UUID)
RETURNS TABLE (
  status TEXT,
  count BIGINT,
  percentage NUMERIC
) AS $$
DECLARE
  total_count BIGINT;
BEGIN
  -- Get total count
  SELECT COUNT(*) INTO total_count
  FROM orders
  WHERE business_id = business_uuid;
  
  -- Return breakdown
  RETURN QUERY
  SELECT 
    o.status,
    COUNT(*)::BIGINT AS count,
    CASE 
      WHEN total_count > 0 THEN ROUND((COUNT(*)::NUMERIC / total_count) * 100, 2)
      ELSE 0
    END AS percentage
  FROM orders o
  WHERE o.business_id = business_uuid
  GROUP BY o.status
  ORDER BY count DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get peak hours
CREATE OR REPLACE FUNCTION get_peak_hours(business_uuid UUID)
RETURNS TABLE (
  hour_of_day INTEGER,
  order_count BIGINT,
  total_revenue NUMERIC
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    EXTRACT(HOUR FROM o.created_at)::INTEGER AS hour_of_day,
    COUNT(*)::BIGINT AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_revenue
  FROM orders o
  WHERE o.business_id = business_uuid
    AND o.status != 'cancelled'
  GROUP BY EXTRACT(HOUR FROM o.created_at)
  ORDER BY order_count DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute permissions
GRANT EXECUTE ON FUNCTION get_top_items(UUID, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION get_today_metrics(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_revenue_by_date(UUID, DATE, DATE) TO authenticated;
GRANT EXECUTE ON FUNCTION get_order_status_breakdown(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_peak_hours(UUID) TO authenticated;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_orders_created_at_date ON orders (DATE(created_at));
CREATE INDEX IF NOT EXISTS idx_orders_business_status ON orders (business_id, status);
CREATE INDEX IF NOT EXISTS idx_order_items_menu_item ON order_items (menu_item_id);

-- Comments
COMMENT ON FUNCTION get_top_items IS 'Get top selling items by quantity for a business';
COMMENT ON FUNCTION get_today_metrics IS 'Get today''s order count, revenue, and average order value';
COMMENT ON FUNCTION get_revenue_by_date IS 'Get revenue breakdown by date for a date range';
COMMENT ON FUNCTION get_order_status_breakdown IS 'Get order count and percentage by status';
COMMENT ON FUNCTION get_peak_hours IS 'Get busiest hours by order count and revenue';
