-- Migration to add support for custom service types
-- This migration modifies the service_configurations table to support both traditional and custom service types

-- First, let's create the service_types table for custom service types
CREATE TABLE IF NOT EXISTS service_types (
    id UUID PRIMARY KEY DEFAULT extensions.uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT DEFAULT '',
    icon_name TEXT DEFAULT 'options_outline',
    color_hex TEXT DEFAULT '#000000',
    is_active BOOLEAN DEFAULT TRUE,
    display_order INTEGER DEFAULT 0,
    default_pricing_structure JSONB DEFAULT '{}',
    default_available_options TEXT[] DEFAULT '{}',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add unique constraint to prevent duplicate service type names per business
ALTER TABLE service_types 
ADD CONSTRAINT unique_business_service_type_name 
UNIQUE (business_id, name);

-- Create indexes for service_types
CREATE INDEX IF NOT EXISTS idx_service_types_business_id ON service_types(business_id);
CREATE INDEX IF NOT EXISTS idx_service_types_is_active ON service_types(is_active);
CREATE INDEX IF NOT EXISTS idx_service_types_display_order ON service_types(display_order);

-- Enable Row Level Security for service_types
ALTER TABLE service_types ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for service_types
CREATE POLICY "Users can view their business service types"
    ON service_types FOR SELECT
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their business service types"
    ON service_types FOR INSERT
    WITH CHECK (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their business service types"
    ON service_types FOR UPDATE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their business service types"
    ON service_types FOR DELETE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

-- Add trigger for updated_at on service_types
CREATE TRIGGER update_service_types_updated_at
    BEFORE UPDATE ON service_types
    FOR EACH ROW
    EXECUTE FUNCTION update_service_updated_at();

-- Now modify the service_configurations table to support custom service types
-- First, drop the existing unique constraint
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS unique_business_service_type;

-- Add service_type_id column for custom service types
ALTER TABLE service_configurations 
ADD COLUMN service_type_id UUID REFERENCES service_types(id) ON DELETE CASCADE;

-- Modify the service_type column to be nullable
ALTER TABLE service_configurations 
ALTER COLUMN service_type DROP NOT NULL;

-- Drop the existing check constraint on service_type
ALTER TABLE service_configurations 
DROP CONSTRAINT IF EXISTS service_configurations_service_type_check;

-- Add a new check constraint that allows either service_type OR service_type_id
ALTER TABLE service_configurations 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);

-- Add check constraint for valid traditional service types
ALTER TABLE service_configurations 
ADD CONSTRAINT valid_traditional_service_type 
CHECK (
    service_type IS NULL OR 
    service_type IN ('roomBooking', 'partyBooking')
);

-- Create new unique constraints
ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_traditional_service_type 
UNIQUE (business_id, service_type);

ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_custom_service_type 
UNIQUE (business_id, service_type_id);

-- Create index on service_type_id
CREATE INDEX IF NOT EXISTS idx_service_configurations_service_type_id ON service_configurations(service_type_id);

-- Update service_bookings table to support custom service types
-- Add service_type_id column
ALTER TABLE service_bookings 
ADD COLUMN service_type_id UUID REFERENCES service_types(id) ON DELETE CASCADE;

-- Modify the service_type column to be nullable
ALTER TABLE service_bookings 
ALTER COLUMN service_type DROP NOT NULL;

-- Drop the existing check constraint on service_type
ALTER TABLE service_bookings 
DROP CONSTRAINT IF EXISTS service_bookings_service_type_check;

-- Add a new check constraint that allows either service_type OR service_type_id
ALTER TABLE service_bookings 
ADD CONSTRAINT service_type_or_service_type_id_required 
CHECK (
    (service_type IS NOT NULL AND service_type_id IS NULL) OR 
    (service_type IS NULL AND service_type_id IS NOT NULL)
);

-- Add check constraint for valid traditional service types
ALTER TABLE service_bookings 
ADD CONSTRAINT valid_traditional_service_type 
CHECK (
    service_type IS NULL OR 
    service_type IN ('roomBooking', 'partyBooking')
);

-- Create index on service_type_id for service_bookings
CREATE INDEX IF NOT EXISTS idx_service_bookings_service_type_id ON service_bookings(service_type_id);

-- Create helper functions for custom service types

-- Function to get business service types (both traditional and custom)
CREATE OR REPLACE FUNCTION get_business_service_types(p_business_id UUID)
RETURNS TABLE (
    id UUID,
    business_id UUID,
    name TEXT,
    description TEXT,
    icon_name TEXT,
    color_hex TEXT,
    is_active BOOLEAN,
    display_order INTEGER,
    default_pricing_structure JSONB,
    default_available_options TEXT[],
    metadata JSONB,
    configuration_count BIGINT,
    booking_count BIGINT,
    created_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE
) AS $
BEGIN
    RETURN QUERY
    SELECT 
        st.id,
        st.business_id,
        st.name,
        st.description,
        st.icon_name,
        st.color_hex,
        st.is_active,
        st.display_order,
        st.default_pricing_structure,
        st.default_available_options,
        st.metadata,
        COALESCE(config_counts.count, 0) as configuration_count,
        COALESCE(booking_counts.count, 0) as booking_count,
        st.created_at,
        st.updated_at
    FROM service_types st
    LEFT JOIN (
        SELECT service_type_id, COUNT(*) as count
        FROM service_configurations
        WHERE business_id = p_business_id
        GROUP BY service_type_id
    ) config_counts ON st.id = config_counts.service_type_id
    LEFT JOIN (
        SELECT service_type_id, COUNT(*) as count
        FROM service_bookings
        WHERE business_id = p_business_id
        GROUP BY service_type_id
    ) booking_counts ON st.id = booking_counts.service_type_id
    WHERE st.business_id = p_business_id
    ORDER BY st.display_order, st.created_at;
END;
$ LANGUAGE plpgsql;

-- Grant execute permission on the function
GRANT EXECUTE ON FUNCTION get_business_service_types(UUID) TO authenticated;

-- Function to create a service type with default configuration
CREATE OR REPLACE FUNCTION create_service_type_with_config(
    p_business_id UUID,
    p_name TEXT,
    p_description TEXT DEFAULT '',
    p_icon_name TEXT DEFAULT 'options_outline',
    p_color_hex TEXT DEFAULT '#000000',
    p_pricing_structure JSONB DEFAULT '{}',
    p_available_options TEXT[] DEFAULT '{}'
)
RETURNS UUID AS $
DECLARE
    service_type_id UUID;
    max_order INTEGER;
BEGIN
    -- Get the next display order
    SELECT COALESCE(MAX(display_order), 0) + 1 
    INTO max_order 
    FROM service_types 
    WHERE business_id = p_business_id;
    
    -- Create the service type
    INSERT INTO service_types (
        business_id, name, description, icon_name, color_hex,
        display_order, default_pricing_structure, default_available_options
    ) VALUES (
        p_business_id, p_name, p_description, p_icon_name, p_color_hex,
        max_order, p_pricing_structure, p_available_options
    ) RETURNING id INTO service_type_id;
    
    RETURN service_type_id;
END;
$ LANGUAGE plpgsql;

-- Grant execute permission on the function
GRANT EXECUTE ON FUNCTION create_service_type_with_config(UUID, TEXT, TEXT, TEXT, TEXT, JSONB, TEXT[]) TO authenticated;

-- Function to safely delete a service type (only if no bookings exist)
CREATE OR REPLACE FUNCTION delete_service_type_safe(
    p_business_id UUID,
    p_service_type_id UUID
)
RETURNS BOOLEAN AS $
DECLARE
    booking_count INTEGER;
BEGIN
    -- Check if there are any bookings for this service type
    SELECT COUNT(*) 
    INTO booking_count 
    FROM service_bookings 
    WHERE business_id = p_business_id AND service_type_id = p_service_type_id;
    
    IF booking_count > 0 THEN
        RAISE EXCEPTION 'Cannot delete service type: % bookings exist', booking_count;
    END IF;
    
    -- Delete configurations first (due to foreign key)
    DELETE FROM service_configurations 
    WHERE business_id = p_business_id AND service_type_id = p_service_type_id;
    
    -- Delete the service type
    DELETE FROM service_types 
    WHERE business_id = p_business_id AND id = p_service_type_id;
    
    RETURN TRUE;
END;
$ LANGUAGE plpgsql;

-- Grant execute permission on the function
GRANT EXECUTE ON FUNCTION delete_service_type_safe(UUID, UUID) TO authenticated;

-- Add helpful comments
COMMENT ON TABLE service_types IS 'Stores custom service types created by businesses';
COMMENT ON COLUMN service_configurations.service_type_id IS 'Reference to custom service type (mutually exclusive with service_type)';
COMMENT ON COLUMN service_bookings.service_type_id IS 'Reference to custom service type (mutually exclusive with service_type)';

-- Create a view that combines traditional and custom service configurations
CREATE OR REPLACE VIEW all_service_configurations AS
SELECT 
    sc.id,
    sc.business_id,
    sc.service_type,
    sc.service_type_id,
    CASE 
        WHEN sc.service_type IS NOT NULL THEN sc.service_type
        WHEN st.name IS NOT NULL THEN st.name
        ELSE 'Unknown Service'
    END as service_name,
    sc.title,
    sc.description,
    sc.is_active,
    sc.pricing_structure,
    sc.available_options,
    sc.terms,
    sc.conditions,
    sc.custom_fields,
    sc.created_at,
    sc.updated_at
FROM service_configurations sc
LEFT JOIN service_types st ON sc.service_type_id = st.id;

-- Grant select permission on the view
GRANT SELECT ON all_service_configurations TO authenticated;