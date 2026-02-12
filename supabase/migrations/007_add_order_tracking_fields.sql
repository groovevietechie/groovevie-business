-- Add order tracking fields to orders table
ALTER TABLE orders
ADD COLUMN estimated_ready_time TIMESTAMPTZ,
ADD COLUMN estimated_delivery_time TIMESTAMPTZ,
ADD COLUMN business_comment TEXT;

-- Add comment to describe the new columns
COMMENT ON COLUMN orders.estimated_ready_time IS 'Estimated time when order will be ready';
COMMENT ON COLUMN orders.estimated_delivery_time IS 'Estimated time when order will be delivered/served';
COMMENT ON COLUMN orders.business_comment IS 'Business comment/note for the customer about the order';
