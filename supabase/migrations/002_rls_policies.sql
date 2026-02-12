-- Enable Row Level Security on all tables
ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE menus ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

-- ============================================
-- BUSINESSES TABLE POLICIES
-- ============================================

-- Business owners can read their own businesses
CREATE POLICY "Business owners can view their own businesses"
  ON businesses FOR SELECT
  USING (auth.uid() = owner_id);

-- Business owners can insert their own businesses
CREATE POLICY "Business owners can create businesses"
  ON businesses FOR INSERT
  WITH CHECK (auth.uid() = owner_id);

-- Business owners can update their own businesses (including theme_color_hex)
CREATE POLICY "Business owners can update their own businesses"
  ON businesses FOR UPDATE
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- Business owners can delete their own businesses
CREATE POLICY "Business owners can delete their own businesses"
  ON businesses FOR DELETE
  USING (auth.uid() = owner_id);

-- Public read access for Groove app (read-only)
CREATE POLICY "Public can view active businesses"
  ON businesses FOR SELECT
  USING (is_active = true);

-- ============================================
-- MENUS TABLE POLICIES
-- ============================================

-- Business owners can manage their menus
CREATE POLICY "Business owners can view their menus"
  ON menus FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = menus.business_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can create menus"
  ON menus FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = business_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can update their menus"
  ON menus FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = menus.business_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can delete their menus"
  ON menus FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = menus.business_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Public read access for active menus
CREATE POLICY "Public can view active menus"
  ON menus FOR SELECT
  USING (
    is_active = true
    AND EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = menus.business_id
      AND businesses.is_active = true
    )
  );

-- ============================================
-- MENU CATEGORIES TABLE POLICIES
-- ============================================

-- Business owners can manage their menu categories
CREATE POLICY "Business owners can view their menu categories"
  ON menu_categories FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM menus
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menus.id = menu_categories.menu_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can create menu categories"
  ON menu_categories FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM menus
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menus.id = menu_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can update their menu categories"
  ON menu_categories FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM menus
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menus.id = menu_categories.menu_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can delete their menu categories"
  ON menu_categories FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM menus
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menus.id = menu_categories.menu_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Public read access for categories of active menus
CREATE POLICY "Public can view menu categories"
  ON menu_categories FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM menus
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menus.id = menu_categories.menu_id
      AND menus.is_active = true
      AND businesses.is_active = true
    )
  );

-- ============================================
-- MENU ITEMS TABLE POLICIES
-- ============================================

-- Business owners can manage their menu items
CREATE POLICY "Business owners can view their menu items"
  ON menu_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM menu_categories
      JOIN menus ON menus.id = menu_categories.menu_id
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menu_categories.id = menu_items.category_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can create menu items"
  ON menu_items FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM menu_categories
      JOIN menus ON menus.id = menu_categories.menu_id
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menu_categories.id = category_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can update their menu items"
  ON menu_items FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM menu_categories
      JOIN menus ON menus.id = menu_categories.menu_id
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menu_categories.id = menu_items.category_id
      AND businesses.owner_id = auth.uid()
    )
  );

CREATE POLICY "Business owners can delete their menu items"
  ON menu_items FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM menu_categories
      JOIN menus ON menus.id = menu_categories.menu_id
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menu_categories.id = menu_items.category_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Public read access for available items
CREATE POLICY "Public can view available menu items"
  ON menu_items FOR SELECT
  USING (
    is_available = true
    AND EXISTS (
      SELECT 1 FROM menu_categories
      JOIN menus ON menus.id = menu_categories.menu_id
      JOIN businesses ON businesses.id = menus.business_id
      WHERE menu_categories.id = menu_items.category_id
      AND menus.is_active = true
      AND businesses.is_active = true
    )
  );

-- ============================================
-- ORDERS TABLE POLICIES
-- ============================================

-- Business owners can view orders for their business
CREATE POLICY "Business owners can view their orders"
  ON orders FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = orders.business_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Business owners can update order status
CREATE POLICY "Business owners can update their orders"
  ON orders FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = orders.business_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Customers can insert orders (but must provide seat_label)
CREATE POLICY "Customers can create orders"
  ON orders FOR INSERT
  WITH CHECK (
    seat_label IS NOT NULL
    AND seat_label != ''
    AND EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = business_id
      AND businesses.is_active = true
    )
  );

-- Customers can view their own orders
CREATE POLICY "Customers can view their own orders"
  ON orders FOR SELECT
  USING (auth.uid() = customer_id);

-- ============================================
-- ORDER ITEMS TABLE POLICIES
-- ============================================

-- Business owners can view order items for their business
CREATE POLICY "Business owners can view their order items"
  ON order_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders
      JOIN businesses ON businesses.id = orders.business_id
      WHERE orders.id = order_items.order_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Customers can insert order items when creating an order
CREATE POLICY "Customers can create order items"
  ON order_items FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_id
      AND orders.customer_id = auth.uid()
    )
  );

-- Customers can view their own order items
CREATE POLICY "Customers can view their own order items"
  ON order_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.customer_id = auth.uid()
    )
  );

-- ============================================
-- PAYMENTS TABLE POLICIES
-- ============================================

-- Business owners can view payments for their orders
CREATE POLICY "Business owners can view their payments"
  ON payments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders
      JOIN businesses ON businesses.id = orders.business_id
      WHERE orders.id = payments.order_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Business owners can update payment status
CREATE POLICY "Business owners can update payments"
  ON payments FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM orders
      JOIN businesses ON businesses.id = orders.business_id
      WHERE orders.id = payments.order_id
      AND businesses.owner_id = auth.uid()
    )
  );

-- Customers can create payments for their orders
CREATE POLICY "Customers can create payments"
  ON payments FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_id
      AND orders.customer_id = auth.uid()
    )
  );

-- Customers can view their own payments
CREATE POLICY "Customers can view their own payments"
  ON payments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = payments.order_id
      AND orders.customer_id = auth.uid()
    )
  );
