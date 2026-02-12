-- Enhancement migration for service options and pricing
-- This migration adds constraints and improvements to support the new service option pricing functionality

-- Add unique constraint to prevent duplicate service configurations per business and service type
ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_service_type 
UNIQUE (business_id, service_type);

-- Add check constraint for service option categories
ALTER TABLE service_options 
ADD CONSTRAINT valid_service_category 
CHECK (category IN (
    'Rooms', 'Drinks', 'Food', 'Shisha', 'Escorts', 
    'Performers', 'Branded Wears', 'Accessories', 'DJ Services'
));

-- Add check constraint to ensure price is non-negative
ALTER TABLE service_options 
ADD CONSTRAINT positive_price 
CHECK (price >= 0);

-- Create index on service_options name for better search performance
CREATE INDEX IF NOT EXISTS idx_service_options_name ON service_options(name);

-- Create composite index for business_id and category for filtering
CREATE INDEX IF NOT EXISTS idx_service_options_business_category ON service_options(business_id, category);

-- Add comment to custom_fields column to document its usage
COMMENT ON COLUMN service_configurations.custom_fields IS 'JSON field storing additional configuration data including option_prices map and drink_categories array';

-- Create a function to validate service configuration custom_fields structure
CREATE OR REPLACE FUNCTION validate_service_config_custom_fields()
RETURNS TRIGGER AS $$
BEGIN
    -- Validate that option_prices (if present) contains valid numeric values
    IF NEW.custom_fields ? 'option_prices' THEN
        -- Check if option_prices is an object
        IF jsonb_typeof(NEW.custom_fields->'option_prices') != 'object' THEN
            RAISE EXCEPTION 'option_prices must be an object';
        END IF;
        
        -- Validate that all price values are numeric and non-negative
        IF EXISTS (
            SELECT 1 
            FROM jsonb_each(NEW.custom_fields->'option_prices') 
            WHERE jsonb_typeof(value) != 'number' OR (value::numeric) < 0
        ) THEN
            RAISE EXCEPTION 'All option_prices values must be non-negative numbers';
        END IF;
    END IF;
    
    -- Validate that drink_categories (if present) is an array
    IF NEW.custom_fields ? 'drink_categories' THEN
        IF jsonb_typeof(NEW.custom_fields->'drink_categories') != 'array' THEN
            RAISE EXCEPTION 'drink_categories must be an array';
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to validate custom_fields on insert/update
CREATE TRIGGER validate_service_config_custom_fields_trigger
    BEFORE INSERT OR UPDATE ON service_configurations
    FOR EACH ROW
    EXECUTE FUNCTION validate_service_config_custom_fields();

-- Create a view for service options with category grouping
CREATE OR REPLACE VIEW service_options_by_category AS
SELECT 
    business_id,
    category,
    COUNT(*) as option_count,
    AVG(price) as average_price,
    MIN(price) as min_price,
    MAX(price) as max_price,
    COUNT(*) FILTER (WHERE is_active = true) as active_options
FROM service_options
GROUP BY business_id, category;

-- Create a function to get service configuration with option prices
CREATE OR REPLACE FUNCTION get_service_config_with_prices(
    p_business_id UUID,
    p_service_type TEXT
)
RETURNS TABLE (
    config_id UUID,
    title TEXT,
    description TEXT,
    is_active BOOLEAN,
    pricing_structure JSONB,
    available_options TEXT[],
    terms TEXT,
    conditions TEXT,
    option_prices JSONB,
    drink_categories JSONB,
    created_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        sc.id,
        sc.title,
        sc.description,
        sc.is_active,
        sc.pricing_structure,
        sc.available_options,
        sc.terms,
        sc.conditions,
        COALESCE(sc.custom_fields->'option_prices', '{}'::jsonb) as option_prices,
        COALESCE(sc.custom_fields->'drink_categories', '[]'::jsonb) as drink_categories,
        sc.created_at,
        sc.updated_at
    FROM service_configurations sc
    WHERE sc.business_id = p_business_id 
    AND sc.service_type = p_service_type;
END;
$$ LANGUAGE plpgsql;

-- Grant execute permission on the function to authenticated users
GRANT EXECUTE ON FUNCTION get_service_config_with_prices(UUID, TEXT) TO authenticated;

-- Create a function to update service option prices in bulk
CREATE OR REPLACE FUNCTION update_service_option_prices(
    p_business_id UUID,
    p_service_type TEXT,
    p_option_prices JSONB
)
RETURNS BOOLEAN AS $$
DECLARE
    config_exists BOOLEAN;
BEGIN
    -- Check if configuration exists
    SELECT EXISTS(
        SELECT 1 FROM service_configurations 
        WHERE business_id = p_business_id AND service_type = p_service_type
    ) INTO config_exists;
    
    IF NOT config_exists THEN
        RAISE EXCEPTION 'Service configuration not found for business % and service type %', p_business_id, p_service_type;
    END IF;
    
    -- Update the custom_fields with new option prices
    UPDATE service_configurations 
    SET custom_fields = jsonb_set(
        COALESCE(custom_fields, '{}'::jsonb),
        '{option_prices}',
        p_option_prices
    ),
    updated_at = NOW()
    WHERE business_id = p_business_id AND service_type = p_service_type;
    
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Grant execute permission on the function to authenticated users
GRANT EXECUTE ON FUNCTION update_service_option_prices(UUID, TEXT, JSONB) TO authenticated;

-- Add some sample data validation
-- This ensures that existing data conforms to new constraints
DO $$
BEGIN
    -- Check if there are any service_options with invalid categories
    IF EXISTS (
        SELECT 1 FROM service_options 
        WHERE category NOT IN (
            'Rooms', 'Drinks', 'Food', 'Shisha', 'Escorts', 
            'Performers', 'Branded Wears', 'Accessories', 'DJ Services'
        )
    ) THEN
        RAISE NOTICE 'Warning: Some service options have invalid categories. Please update them manually.';
    END IF;
    
    -- Check if there are any negative prices
    IF EXISTS (SELECT 1 FROM service_options WHERE price < 0) THEN
        RAISE NOTICE 'Warning: Some service options have negative prices. Please update them manually.';
    END IF;
END $$;

-- Create indexes for better performance on common queries
CREATE INDEX IF NOT EXISTS idx_service_configurations_updated_at ON service_configurations(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_service_options_updated_at ON service_options(updated_at DESC);

-- Add helpful comments
COMMENT ON TABLE service_configurations IS 'Stores service configuration settings for businesses including pricing and available options';
COMMENT ON TABLE service_options IS 'Stores individual service options that businesses can offer to customers';
COMMENT ON COLUMN service_options.category IS 'Category of the service option (Rooms, Drinks, Food, etc.)';
COMMENT ON COLUMN service_options.metadata IS 'Additional metadata for the service option (sizes, specifications, etc.)';