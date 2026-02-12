-- Helper function to get business by owner
CREATE OR REPLACE FUNCTION get_business_by_owner(owner_uuid UUID)
RETURNS TABLE (
  id UUID,
  name TEXT,
  slug TEXT,
  address TEXT,
  phone TEXT,
  hours JSONB,
  logo_url TEXT,
  theme_color_hex TEXT,
  is_active BOOLEAN,
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    b.id,
    b.name,
    b.slug,
    b.address,
    b.phone,
    b.hours,
    b.logo_url,
    b.theme_color_hex,
    b.is_active,
    b.created_at,
    b.updated_at
  FROM businesses b
  WHERE b.owner_id = owner_uuid;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to get full menu with categories and items
CREATE OR REPLACE FUNCTION get_full_menu(menu_uuid UUID)
RETURNS JSON AS $$
DECLARE
  result JSON;
BEGIN
  SELECT json_build_object(
    'menu', json_build_object(
      'id', m.id,
      'name', m.name,
      'description', m.description,
      'is_active', m.is_active
    ),
    'categories', (
      SELECT json_agg(
        json_build_object(
          'id', mc.id,
          'name', mc.name,
          'description', mc.description,
          'display_order', mc.display_order,
          'items', (
            SELECT json_agg(
              json_build_object(
                'id', mi.id,
                'name', mi.name,
                'description', mi.description,
                'price', mi.price,
                'image_url', mi.image_url,
                'is_available', mi.is_available,
                'display_order', mi.display_order
              ) ORDER BY mi.display_order, mi.name
            )
            FROM menu_items mi
            WHERE mi.category_id = mc.id
            AND mi.is_available = true
          )
        ) ORDER BY mc.display_order, mc.name
      )
      FROM menu_categories mc
      WHERE mc.menu_id = m.id
    )
  ) INTO result
  FROM menus m
  WHERE m.id = menu_uuid;
  
  RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function to calculate order total
CREATE OR REPLACE FUNCTION calculate_order_total(order_uuid UUID)
RETURNS DECIMAL(10, 2) AS $$
DECLARE
  total DECIMAL(10, 2);
BEGIN
  SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
  INTO total
  FROM order_items oi
  WHERE oi.order_id = order_uuid;
  
  RETURN total;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update order total when order items change
CREATE OR REPLACE FUNCTION update_order_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE orders
  SET total_amount = calculate_order_total(
    CASE 
      WHEN TG_OP = 'DELETE' THEN OLD.order_id
      ELSE NEW.order_id
    END
  )
  WHERE id = CASE 
    WHEN TG_OP = 'DELETE' THEN OLD.order_id
    ELSE NEW.order_id
  END;
  
  RETURN CASE 
    WHEN TG_OP = 'DELETE' THEN OLD
    ELSE NEW
  END;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_order_total_on_items_change
AFTER INSERT OR UPDATE OR DELETE ON order_items
FOR EACH ROW EXECUTE FUNCTION update_order_total();

-- Function to generate unique business slug
CREATE OR REPLACE FUNCTION generate_business_slug(business_name TEXT)
RETURNS TEXT AS $$
DECLARE
  base_slug TEXT;
  final_slug TEXT;
  counter INTEGER := 0;
BEGIN
  -- Convert to lowercase, replace spaces with hyphens, remove special chars
  base_slug := lower(regexp_replace(business_name, '[^a-zA-Z0-9\s-]', '', 'g'));
  base_slug := regexp_replace(base_slug, '\s+', '-', 'g');
  base_slug := regexp_replace(base_slug, '-+', '-', 'g');
  base_slug := trim(both '-' from base_slug);
  
  final_slug := base_slug;
  
  -- Check if slug exists and append number if needed
  WHILE EXISTS (SELECT 1 FROM businesses WHERE slug = final_slug) LOOP
    counter := counter + 1;
    final_slug := base_slug || '-' || counter;
  END LOOP;
  
  RETURN final_slug;
END;
$$ LANGUAGE plpgsql;
