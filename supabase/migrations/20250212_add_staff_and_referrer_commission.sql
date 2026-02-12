-- Create staff table for business employees
CREATE TABLE IF NOT EXISTS staff (
    id UUID PRIMARY KEY DEFAULT extensions.uuid_generate_v4(),
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    phone TEXT,
    email TEXT,
    role TEXT NOT NULL DEFAULT 'staff',
    commission_rate DECIMAL(5, 2) DEFAULT 0.00 CHECK (commission_rate >= 0 AND commission_rate <= 100),
    is_active BOOLEAN DEFAULT TRUE,
    profile_image_url TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add referrer fields to service_bookings table
ALTER TABLE service_bookings 
ADD COLUMN IF NOT EXISTS referrer_staff_id UUID REFERENCES staff(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS referrer_commission_amount DECIMAL(10, 2) DEFAULT 0.00,
ADD COLUMN IF NOT EXISTS referrer_commission_paid BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS referrer_commission_paid_at TIMESTAMP WITH TIME ZONE;

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_staff_business_id ON staff(business_id);
CREATE INDEX IF NOT EXISTS idx_staff_is_active ON staff(is_active);
CREATE INDEX IF NOT EXISTS idx_service_bookings_referrer_staff_id ON service_bookings(referrer_staff_id);
CREATE INDEX IF NOT EXISTS idx_service_bookings_referrer_commission_paid ON service_bookings(referrer_commission_paid);

-- Enable Row Level Security
ALTER TABLE staff ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for staff
CREATE POLICY "Users can view their business staff"
    ON staff FOR SELECT
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their business staff"
    ON staff FOR INSERT
    WITH CHECK (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their business staff"
    ON staff FOR UPDATE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their business staff"
    ON staff FOR DELETE
    USING (
        business_id IN (
            SELECT id FROM businesses WHERE owner_id = auth.uid()
        )
    );

-- Create function to update updated_at timestamp for staff
CREATE OR REPLACE FUNCTION update_staff_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for staff updated_at
CREATE TRIGGER update_staff_updated_at
    BEFORE UPDATE ON staff
    FOR EACH ROW
    EXECUTE FUNCTION update_staff_updated_at();

-- Create function to calculate referrer commission
CREATE OR REPLACE FUNCTION calculate_referrer_commission()
RETURNS TRIGGER AS $$
DECLARE
    staff_commission_rate DECIMAL(5, 2);
BEGIN
    -- Only calculate if referrer_staff_id is set
    IF NEW.referrer_staff_id IS NOT NULL THEN
        -- Get the staff commission rate
        SELECT commission_rate INTO staff_commission_rate
        FROM staff
        WHERE id = NEW.referrer_staff_id AND is_active = TRUE;
        
        -- Calculate commission amount
        IF staff_commission_rate IS NOT NULL THEN
            NEW.referrer_commission_amount := (NEW.total_amount * staff_commission_rate / 100);
        END IF;
    ELSE
        -- Reset commission if no referrer
        NEW.referrer_commission_amount := 0.00;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to auto-calculate commission on insert/update
CREATE TRIGGER calculate_service_booking_commission
    BEFORE INSERT OR UPDATE OF referrer_staff_id, total_amount
    ON service_bookings
    FOR EACH ROW
    EXECUTE FUNCTION calculate_referrer_commission();

-- Create view for staff commission summary
CREATE OR REPLACE VIEW staff_commission_summary AS
SELECT 
    s.id AS staff_id,
    s.business_id,
    s.name AS staff_name,
    s.commission_rate,
    COUNT(sb.id) AS total_referrals,
    SUM(sb.referrer_commission_amount) AS total_commission_earned,
    SUM(CASE WHEN sb.referrer_commission_paid = TRUE THEN sb.referrer_commission_amount ELSE 0 END) AS total_commission_paid,
    SUM(CASE WHEN sb.referrer_commission_paid = FALSE THEN sb.referrer_commission_amount ELSE 0 END) AS total_commission_pending
FROM staff s
LEFT JOIN service_bookings sb ON s.id = sb.referrer_staff_id
WHERE s.is_active = TRUE
GROUP BY s.id, s.business_id, s.name, s.commission_rate;

-- Grant access to the view
GRANT SELECT ON staff_commission_summary TO authenticated;
