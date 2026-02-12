-- Add payment details columns to businesses table
ALTER TABLE businesses 
ADD COLUMN payment_account_number TEXT,
ADD COLUMN payment_account_name TEXT,
ADD COLUMN payment_bank TEXT;

-- Add comment for documentation
COMMENT ON COLUMN businesses.payment_account_number IS 'Business payment account number for customer payments';
COMMENT ON COLUMN businesses.payment_account_name IS 'Business payment account name for customer payments';
COMMENT ON COLUMN businesses.payment_bank IS 'Business payment bank name for customer payments';