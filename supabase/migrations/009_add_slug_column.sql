-- Add slug column to businesses table if it doesn't exist
-- This migration ensures the slug column is present for QR code functionality

DO $$
BEGIN
    -- Check if slug column exists
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'businesses'
        AND column_name = 'slug'
    ) THEN
        -- Add slug column
        ALTER TABLE businesses ADD COLUMN slug TEXT UNIQUE NOT NULL;

        -- Create index for faster lookups
        CREATE INDEX IF NOT EXISTS idx_businesses_slug ON businesses(slug);

        -- Update existing businesses with generated slugs
        UPDATE businesses
        SET slug = generate_business_slug(name)
        WHERE slug IS NULL;
    END IF;
END $$;