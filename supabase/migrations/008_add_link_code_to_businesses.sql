-- Add link_code column to businesses table for Windows Order Monitor integration
-- This enables device linking functionality between mobile app and desktop application

-- Add link_code column to existing businesses table
ALTER TABLE businesses 
ADD COLUMN link_code TEXT UNIQUE;

-- Create index for fast link code lookups
CREATE INDEX idx_businesses_link_code ON businesses(link_code);

-- Function to generate unique 6-character alphanumeric link codes
CREATE OR REPLACE FUNCTION generate_link_code()
RETURNS TEXT AS $$
DECLARE
  chars TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  result TEXT := '';
  i INTEGER;
  attempts INTEGER := 0;
  max_attempts INTEGER := 100;
BEGIN
  LOOP
    result := '';
    -- Generate 6-character code
    FOR i IN 1..6 LOOP
      result := result || substr(chars, floor(random() * length(chars) + 1)::integer, 1);
    END LOOP;
    
    -- Check if code already exists
    IF NOT EXISTS (SELECT 1 FROM businesses WHERE link_code = result) THEN
      RETURN result;
    END IF;
    
    attempts := attempts + 1;
    IF attempts >= max_attempts THEN
      RAISE EXCEPTION 'Unable to generate unique link code after % attempts', max_attempts;
    END IF;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Function to ensure all existing businesses have link codes
CREATE OR REPLACE FUNCTION ensure_business_link_codes()
RETURNS void AS $$
DECLARE
  business_record RECORD;
BEGIN
  -- Update all businesses that don't have link codes
  FOR business_record IN 
    SELECT id FROM businesses WHERE link_code IS NULL
  LOOP
    UPDATE businesses 
    SET link_code = generate_link_code() 
    WHERE id = business_record.id;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-generate link codes for new businesses
CREATE OR REPLACE FUNCTION auto_generate_link_code()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.link_code IS NULL THEN
    NEW.link_code := generate_link_code();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for new business insertions
DROP TRIGGER IF EXISTS trigger_auto_generate_link_code ON businesses;
CREATE TRIGGER trigger_auto_generate_link_code
  BEFORE INSERT ON businesses
  FOR EACH ROW
  EXECUTE FUNCTION auto_generate_link_code();

-- Generate link codes for all existing businesses
SELECT ensure_business_link_codes();

-- Add comment to document the purpose
COMMENT ON COLUMN businesses.link_code IS 'Unique 6-character alphanumeric code for linking Windows Order Monitor desktop application';