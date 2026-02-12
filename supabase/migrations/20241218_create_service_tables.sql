-- Create service_bookings table
CREATE TABLE IF NOT EXISTS service_bookings (
    id UUID PRIMARY KEY DEFAULT extensions.uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    customer_name TEXT NOT NULL,
    customer_phone TEXT NOT NULL,
    customer_email TEXT NOT NULL,
    service_type TEXT NOT NULL CHECK (service_type IN ('roomBooking', 'partyBooking')),
    status TEXT NOT NULL CHECK (status IN ('pending', 'confirmed', 'inProgress', 'completed', 'cancelled')),
    booking_date TIMESTAMP WITH TIME ZONE NOT NULL,
    event_date TIMESTAMP WITH TIME ZONE NOT NULL,
    number_of_participants INTEGER NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    service_details JSONB NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create service_configurations table
CREATE TABLE IF NOT EXISTS service_configurations (
    id UUID PRIMARY KEY DEFAULT extensions.uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    service_type TEXT NOT NULL CHECK (service_type IN ('roomBooking', 'partyBooking')),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    pricing_structure JSONB NOT NULL,
    available_options TEXT[] DEFAULT '{}',
    terms TEXT NOT NULL,
    conditions TEXT NOT NULL,
    custom_fields JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create service_options table
CREATE TABLE IF NOT EXISTS service_options (
    id UUID PRIMARY KEY DEFAULT extensions.uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    description TEXT,
    image_url TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_service_bookings_business_id ON service_bookings(business_id);
CREATE INDEX IF NOT EXISTS idx_service_bookings_status ON service_bookings(status);
CREATE INDEX IF NOT EXISTS idx_service_bookings_event_date ON service_bookings(event_date);
CREATE INDEX IF NOT EXISTS idx_service_bookings_created_at ON service_bookings(created_at);

CREATE INDEX IF NOT EXISTS idx_service_configurations_business_id ON service_configurations(business_id);
CREATE INDEX IF NOT EXISTS idx_service_configurations_service_type ON service_configurations(service_type);
CREATE INDEX IF NOT EXISTS idx_service_configurations_is_active ON service_configurations(is_active);

CREATE INDEX IF NOT EXISTS idx_service_options_business_id ON service_options(business_id);
CREATE INDEX IF NOT EXISTS idx_service_options_category ON service_options(category);
CREATE INDEX IF NOT EXISTS idx_service_options_is_active ON service_options(is_active);

-- Enable Row Level Security
ALTER TABLE service_bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_configurations ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_options ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for service_bookings
CREATE POLICY "Users can view their business service bookings"
    ON service_bookings FOR SELECT
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their business service bookings"
    ON service_bookings FOR INSERT
    WITH CHECK (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their business service bookings"
    ON service_bookings FOR UPDATE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their business service bookings"
    ON service_bookings FOR DELETE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

-- Create RLS policies for service_configurations
CREATE POLICY "Users can view their business service configurations"
    ON service_configurations FOR SELECT
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their business service configurations"
    ON service_configurations FOR INSERT
    WITH CHECK (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their business service configurations"
    ON service_configurations FOR UPDATE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their business service configurations"
    ON service_configurations FOR DELETE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

-- Create RLS policies for service_options
CREATE POLICY "Users can view their business service options"
    ON service_options FOR SELECT
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their business service options"
    ON service_options FOR INSERT
    WITH CHECK (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their business service options"
    ON service_options FOR UPDATE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their business service options"
    ON service_options FOR DELETE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_service_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
CREATE TRIGGER update_service_bookings_updated_at
    BEFORE UPDATE ON service_bookings
    FOR EACH ROW
    EXECUTE FUNCTION update_service_updated_at();

CREATE TRIGGER update_service_configurations_updated_at
    BEFORE UPDATE ON service_configurations
    FOR EACH ROW
    EXECUTE FUNCTION update_service_updated_at();

CREATE TRIGGER update_service_options_updated_at
    BEFORE UPDATE ON service_options
    FOR EACH ROW
    EXECUTE FUNCTION update_service_updated_at();
