-- Fix the order update policy issue
-- Drop the problematic "Prevent update orders" policy if it exists
DROP POLICY IF EXISTS "Prevent update orders" ON orders;

-- Ensure the correct update policy exists for business owners
DROP POLICY IF EXISTS "Business owners can update their orders" ON orders;
CREATE POLICY "Business owners can update their orders"
  ON orders FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM businesses
      WHERE businesses.id = orders.business_id
      AND businesses.owner_id = auth.uid()
    )
  );