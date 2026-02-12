-- Rollback migration for service options enhancements
-- This migration removes the enhancements added in 20241225_enhance_service_options.sql

-- Drop the helper functions
DROP FUNCTION IF EXISTS update_service_option_prices(UUID, TEXT, JSONB);
DROP FUNCTION IF EXISTS get_service_config_with_prices(UUID, TEXT);

-- Drop the view
DROP VIEW IF EXISTS service_options_by_category;

-- Drop the validation trigger and function
DROP TRIGGER IF EXISTS validate_service_config_custom_fields_trigger ON service_configurations;
DROP FUNCTION IF EXISTS validate_service_config_custom_fields();

-- Drop the new indexes
DROP INDEX IF EXISTS idx_service_options_name;
DROP INDEX IF EXISTS idx_service_options_business_category;
DROP INDEX IF EXISTS idx_service_configurations_updated_at;
DROP INDEX IF EXISTS idx_service_options_updated_at;

-- Remove the constraints
ALTER TABLE service_configurations DROP CONSTRAINT IF EXISTS unique_business_service_type;
ALTER TABLE service_options DROP CONSTRAINT IF EXISTS valid_service_category;
ALTER TABLE service_options DROP CONSTRAINT IF EXISTS positive_price;

-- Remove comments
COMMENT ON COLUMN service_configurations.custom_fields IS NULL;
COMMENT ON TABLE service_configurations IS NULL;
COMMENT ON TABLE service_options IS NULL;
COMMENT ON COLUMN service_options.category IS NULL;
COMMENT ON COLUMN service_options.metadata IS NULL;