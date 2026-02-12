-- Create storage buckets for business assets

-- Business logos bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'business-logos',
  'business-logos',
  true,
  5242880, -- 5MB limit
  ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- Menu item images bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'menu-items',
  'menu-items',
  true,
  5242880, -- 5MB limit
  ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- STORAGE POLICIES - Business Logos
-- ============================================

-- Allow authenticated users to upload their business logo
CREATE POLICY "Business owners can upload their logo"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'business-logos'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- Allow authenticated users to update their business logo
CREATE POLICY "Business owners can update their logo"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'business-logos'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- Allow authenticated users to delete their business logo
CREATE POLICY "Business owners can delete their logo"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'business-logos'
  AND (storage.foldername(name))[1] = auth.uid()::text
);

-- Allow public read access to business logos
CREATE POLICY "Public can view business logos"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'business-logos');

-- ============================================
-- STORAGE POLICIES - Menu Items
-- ============================================

-- Allow business owners to upload menu item images
CREATE POLICY "Business owners can upload menu item images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'menu-items'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to update menu item images
CREATE POLICY "Business owners can update menu item images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'menu-items'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to delete menu item images
CREATE POLICY "Business owners can delete menu item images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'menu-items'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow public read access to menu item images
CREATE POLICY "Public can view menu item images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'menu-items');

-- ============================================
-- HELPER FUNCTIONS FOR STORAGE
-- ============================================

-- Function to get storage URL for business logo
CREATE OR REPLACE FUNCTION get_business_logo_url(business_id UUID, file_name TEXT)
RETURNS TEXT AS $$
DECLARE
  project_url TEXT;
BEGIN
  -- Get the Supabase project URL from environment or use placeholder
  project_url := current_setting('app.settings.supabase_url', true);
  IF project_url IS NULL THEN
    project_url := 'https://idvrnrvqvdzppvzbbtgj.supabase.co';
  END IF;
  
  RETURN project_url || '/storage/v1/object/public/business-logos/' || 
         (SELECT owner_id FROM businesses WHERE id = business_id)::text || '/' || file_name;
END;
$$ LANGUAGE plpgsql;

-- Function to get storage URL for menu item image
CREATE OR REPLACE FUNCTION get_menu_item_image_url(business_id UUID, file_name TEXT)
RETURNS TEXT AS $$
DECLARE
  project_url TEXT;
BEGIN
  project_url := current_setting('app.settings.supabase_url', true);
  IF project_url IS NULL THEN
    project_url := 'https://idvrnrvqvdzppvzbbtgj.supabase.co';
  END IF;
  
  RETURN project_url || '/storage/v1/object/public/menu-items/' || 
         business_id::text || '/' || file_name;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- STORAGE PATH STRUCTURE
-- ============================================

-- Business Logos:
-- business-logos/{owner_id}/{filename}
-- Example: business-logos/123e4567-e89b-12d3-a456-426614174000/logo.png

-- Menu Items:
-- menu-items/{business_id}/{filename}
-- Example: menu-items/123e4567-e89b-12d3-a456-426614174000/pizza.jpg

-- ============================================
-- NOTES
-- ============================================

-- 1. File size limit: 5MB per file
-- 2. Allowed formats: JPEG, JPG, PNG, WebP
-- 3. Public read access for all images
-- 4. Business owners can only manage their own images
-- 5. Folder structure enforces data isolation
-- 6. Use helper functions to generate URLs
