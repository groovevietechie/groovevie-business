# Apply Payment Details Migration

This migration adds payment details fields to the businesses table to allow business owners to input their payment information for customers to see.

## Migration File
- `20241230_add_payment_details_to_businesses.sql`

## Changes Made
- Added `payment_account_number` column (TEXT, nullable)
- Added `payment_account_name` column (TEXT, nullable) 
- Added `payment_bank` column (TEXT, nullable)

## How to Apply

### Option 1: Using Supabase CLI (Recommended)
```bash
supabase db push
```

### Option 2: Manual SQL Execution
Run the following SQL in your Supabase SQL Editor:

```sql
-- Add payment details columns to businesses table
ALTER TABLE businesses 
ADD COLUMN payment_account_number TEXT,
ADD COLUMN payment_account_name TEXT,
ADD COLUMN payment_bank TEXT;

-- Add comment for documentation
COMMENT ON COLUMN businesses.payment_account_number IS 'Business payment account number for customer payments';
COMMENT ON COLUMN businesses.payment_account_name IS 'Business payment account name for customer payments';
COMMENT ON COLUMN businesses.payment_bank IS 'Business payment bank name for customer payments';
```

## Verification
After applying the migration, verify the changes:

```sql
-- Check if columns were added successfully
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'businesses' 
AND column_name IN ('payment_account_number', 'payment_account_name', 'payment_bank');
```

Expected result:
```
column_name              | data_type | is_nullable
payment_account_number   | text      | YES
payment_account_name     | text      | YES
payment_bank            | text      | YES
```

## Features Added
1. **Payment Details Section** in Profile Screen
   - Add/Edit payment account number, account name, and bank
   - Clean UI with form validation
   - Empty state when no payment details exist

2. **Business Model Updates**
   - Added payment fields to Business model
   - Updated serialization/deserialization
   - Added copyWith support for payment fields

3. **Business Provider Updates**
   - Added payment fields to updateBusiness method
   - Supports updating payment details independently

## Usage
1. Business owners can now go to Profile → Payment Details
2. Add their payment account number, account name, and bank name
3. This information will be displayed to customers in the customer app
4. Payment details can be edited anytime from the profile screen

## Security Notes
- Payment details are stored as plain text (no sensitive data like PINs)
- Only account number, account name, and bank name are stored
- Business owners control their own payment information
- RLS policies ensure only business owners can update their payment details