-- Create storage buckets for menu and category images
-- Migration: 008_menu_category_storage_setup.sql

-- Menu images bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'menu-images',
  'menu-images',
  true,
  5242880, -- 5MB limit
  ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- Category images bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'category-images',
  'category-images',
  true,
  5242880, -- 5MB limit
  ARRAY['image/jpeg', 'image/jpg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- STORAGE POLICIES - Menu Images
-- ============================================

-- Allow business owners to upload menu images
CREATE POLICY "Business owners can upload menu images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'menu-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to update menu images
CREATE POLICY "Business owners can update menu images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'menu-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to delete menu images
CREATE POLICY "Business owners can delete menu images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'menu-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow public read access to menu images
CREATE POLICY "Public can view menu images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'menu-images');

-- ============================================
-- STORAGE POLICIES - Category Images
-- ============================================

-- Allow business owners to upload category images
CREATE POLICY "Business owners can upload category images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'category-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to update category images
CREATE POLICY "Business owners can update category images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'category-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow business owners to delete category images
CREATE POLICY "Business owners can delete category images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'category-images'
  AND EXISTS (
    SELECT 1 FROM businesses
    WHERE businesses.owner_id = auth.uid()
    AND (storage.foldername(name))[1] = businesses.id::text
  )
);

-- Allow public read access to category images
CREATE POLICY "Public can view category images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'category-images');

-- ============================================
-- HELPER FUNCTIONS FOR STORAGE
-- ============================================

-- Function to get storage URL for menu image
CREATE OR REPLACE FUNCTION get_menu_image_url(business_id UUID, file_name TEXT)
RETURNS TEXT AS $$
DECLARE
  project_url TEXT;
BEGIN
  project_url := current_setting('app.settings.supabase_url', true);
  IF project_url IS NULL THEN
    project_url := 'https://idvrnrvqvdzppvzbbtgj.supabase.co';
  END IF;

  RETURN project_url || '/storage/v1/object/public/menu-images/' ||
         business_id::text || '/' || file_name;
END;
$$ LANGUAGE plpgsql;

-- Function to get storage URL for category image
CREATE OR REPLACE FUNCTION get_category_image_url(business_id UUID, file_name TEXT)
RETURNS TEXT AS $$
DECLARE
  project_url TEXT;
BEGIN
  project_url := current_setting('app.settings.supabase_url', true);
  IF project_url IS NULL THEN
    project_url := 'https://idvrnrvqvdzppvzbbtgj.supabase.co';
  END IF;

  RETURN project_url || '/storage/v1/object/public/category-images/' ||
         business_id::text || '/' || file_name;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- STORAGE PATH STRUCTURE
-- ============================================

-- Menu Images:
-- menu-images/{business_id}/{filename}
-- Example: menu-images/123e4567-e89b-12d3-a456-426614174000/lunch_menu.jpg

-- Category Images:
-- category-images/{business_id}/{filename}
-- Example: category-images/123e4567-e89b-12d3-a456-426614174000/appetizers.jpg

-- ============================================
-- NOTES
-- ============================================

-- 1. File size limit: 5MB per file
-- 2. Allowed formats: JPEG, JPG, PNG, WebP
-- 3. Public read access for all images
-- 4. Business owners can only manage their own images
-- 5. Folder structure enforces data isolation
-- 6. Use helper functions to generate URLs