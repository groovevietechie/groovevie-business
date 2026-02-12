-- Fix service_type constraints for custom service types support
-- This migration ensures the service_configurations table properly supports both traditional and custom service types

-- First, let's check and fix the service_type column constraint
-- Remove NOT NULL constraint from service_type if it exists
ALTER TABLE service_configurations 
ALTER COLUMN service_type DROP NOT NULL;

-- Ensure the check constraint exists for either service_type OR service_type_id
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS service_type_or_service_type_id_required;

ALTER TABLE service_configurations 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);

-- Ensure valid traditional service types constraint exists
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS valid_traditional_service_type;

ALTER TABLE service_configurations 
ADD CONSTRAINT valid_traditional_service_type 
CHECK (
    service_type IS NULL OR 
    service_type IN ('roomBooking', 'partyBooking')
);

-- Ensure unique constraints exist
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_traditional_service_type;

ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_traditional_service_type 
UNIQUE (business_id, service_type);

ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_custom_service_type;

ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_custom_service_type 
UNIQUE (business_id, service_type_id);

-- Also fix service_bookings table constraints
ALTER TABLE service_bookings 
ALTER COLUMN service_type DROP NOT NULL;

-- Ensure the check constraint exists for service_bookings
ALTER TABLE service_bookings 
DROP CONSTRAINT IF EXISTS service_type_or_service_type_id_required;

ALTER TABLE service_bookings 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);

-- Ensure valid traditional service types constraint exists for service_bookings
ALTER TABLE service_bookings 
DROP CONSTRAINT IF EXISTS valid_traditional_service_type;

ALTER TABLE service_bookings 
ADD CONSTRAINT valid_traditional_service_type 
CHECK (
    service_type IS NULL OR 
    service_type IN ('roomBooking', 'partyBooking')
);

-- Add helpful comments
COMMENT ON CONSTRAINT service_type_or_service_type_id_required ON service_configurations IS 'Ensures either service_type (traditional) or service_type_id (custom) is provided, but not both';
COMMENT ON CONSTRAINT service_type_or_service_type_id_required ON service_bookings IS 'Ensures either service_type (traditional) or service_type_id (custom) is provided, but not both';