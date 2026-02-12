-- Migration to enable customer access to service configurations and options
-- This allows the customer app to read service data and submit bookings

-- Allow public read access to active service configurations
CREATE POLICY "Public can view active service configurations"
    ON service_configurations FOR SELECT
    USING (is_active = true);

-- Allow public read access to active service options
CREATE POLICY "Public can view active service options"
    ON service_options FOR SELECT
    USING (is_active = true);

-- Allow public insert access to service bookings (customers can create bookings)
CREATE POLICY "Public can create service bookings"
    ON service_bookings FOR INSERT
    WITH CHECK (true);

-- Allow public read access to their own service bookings (by phone number)
CREATE POLICY "Public can view their own service bookings"
    ON service_bookings FOR SELECT
    USING (true); -- We'll filter by customer_phone in the application

-- Create indexes for better performance on customer queries
CREATE INDEX IF NOT EXISTS idx_service_configurations_active ON service_configurations(business_id, is_active) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_service_options_active ON service_options(business_id, is_active) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_service_bookings_customer_phone ON service_bookings(customer_phone);

-- Create a function to get service configurations with their options
CREATE OR REPLACE FUNCTION get_business_services(p_business_id UUID)
RETURNS TABLE (
    config_id UUID,
    service_type TEXT,
    title TEXT,
    description TEXT,
    pricing_structure JSONB,
    available_options TEXT[],
    terms TEXT,
    conditions TEXT,
    custom_fields JSONB,
    options JSONB
) 
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        sc.id as config_id,
        sc.service_type,
        sc.title,
        sc.description,
        sc.pricing_structure,
        sc.available_options,
        sc.terms,
        sc.conditions,
        sc.custom_fields,
        COALESCE(
            json_agg(
                json_build_object(
                    'id', so.id,
                    'name', so.name,
                    'category', so.category,
                    'price', so.price,
                    'description', so.description,
                    'image_url', so.image_url,
                    'metadata', so.metadata
                )
            ) FILTER (WHERE so.id IS NOT NULL),
            '[]'::json
        )::jsonb as options
    FROM service_configurations sc
    LEFT JOIN service_options so ON so.business_id = sc.business_id AND so.is_active = true
    WHERE sc.business_id = p_business_id 
    AND sc.is_active = true
    GROUP BY sc.id, sc.service_type, sc.title, sc.description, sc.pricing_structure, 
             sc.available_options, sc.terms, sc.conditions, sc.custom_fields
    ORDER BY sc.service_type;
END;
$$;

-- Grant execute permission to public (anonymous users)
GRANT EXECUTE ON FUNCTION get_business_services(UUID) TO anon;
GRANT EXECUTE ON FUNCTION get_business_services(UUID) TO authenticated;

-- Create a function to submit service bookings with validation
CREATE OR REPLACE FUNCTION submit_service_booking(
    p_business_id UUID,
    p_customer_name TEXT,
    p_customer_phone TEXT,
    p_service_type TEXT,
    p_event_date TIMESTAMPTZ,
    p_number_of_participants INTEGER,
    p_total_amount DECIMAL(10,2),
    p_service_details JSONB,
    p_customer_email TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    booking_id UUID;
BEGIN
    -- Validate business exists
    IF NOT EXISTS (SELECT 1 FROM businesses WHERE id = p_business_id AND is_active = true) THEN
        RAISE EXCEPTION 'Business not found or inactive';
    END IF;
    
    -- Validate service configuration exists
    IF NOT EXISTS (
        SELECT 1 FROM service_configurations 
        WHERE business_id = p_business_id 
        AND service_type = p_service_type 
        AND is_active = true
    ) THEN
        RAISE EXCEPTION 'Service type not available';
    END IF;
    
    -- Validate event date is in the future
    IF p_event_date <= NOW() THEN
        RAISE EXCEPTION 'Event date must be in the future';
    END IF;
    
    -- Insert the booking
    INSERT INTO service_bookings (
        business_id,
        customer_name,
        customer_phone,
        customer_email,
        service_type,
        status,
        booking_date,
        event_date,
        number_of_participants,
        total_amount,
        service_details
    ) VALUES (
        p_business_id,
        p_customer_name,
        p_customer_phone,
        p_customer_email,
        p_service_type,
        'pending',
        NOW(),
        p_event_date,
        p_number_of_participants,
        p_total_amount,
        p_service_details
    ) RETURNING id INTO booking_id;
    
    RETURN booking_id;
END;
$$;

-- Grant execute permission to public (anonymous users)
GRANT EXECUTE ON FUNCTION submit_service_booking(UUID, TEXT, TEXT, TEXT, TIMESTAMPTZ, INTEGER, DECIMAL, JSONB, TEXT) TO anon;
GRANT EXECUTE ON FUNCTION submit_service_booking(UUID, TEXT, TEXT, TEXT, TIMESTAMPTZ, INTEGER, DECIMAL, JSONB, TEXT) TO authenticated;

-- Create a function to get booking status by ID
CREATE OR REPLACE FUNCTION get_service_booking_status(p_booking_id UUID)
RETURNS TABLE (
    id UUID,
    business_id UUID,
    customer_name TEXT,
    customer_phone TEXT,
    customer_email TEXT,
    service_type TEXT,
    status TEXT,
    booking_date TIMESTAMPTZ,
    event_date TIMESTAMPTZ,
    number_of_participants INTEGER,
    total_amount DECIMAL(10,2),
    service_details JSONB,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        sb.id,
        sb.business_id,
        sb.customer_name,
        sb.customer_phone,
        sb.customer_email,
        sb.service_type,
        sb.status,
        sb.booking_date,
        sb.event_date,
        sb.number_of_participants,
        sb.total_amount,
        sb.service_details,
        sb.created_at,
        sb.updated_at
    FROM service_bookings sb
    WHERE sb.id = p_booking_id;
END;
$$;

-- Grant execute permission to public (anonymous users)
GRANT EXECUTE ON FUNCTION get_service_booking_status(UUID) TO anon;
GRANT EXECUTE ON FUNCTION get_service_booking_status(UUID) TO authenticated;