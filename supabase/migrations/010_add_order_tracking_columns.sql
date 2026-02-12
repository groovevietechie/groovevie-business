-- Add order tracking columns for business to set estimated times and comments
ALTER TABLE orders
ADD COLUMN estimated_ready_time TIMESTAMPTZ,
ADD COLUMN estimated_delivery_time TIMESTAMPTZ,
ADD COLUMN business_comment TEXT;

-- Add comment for documentation
COMMENT ON COLUMN orders.estimated_ready_time IS 'Estimated time when order will be ready for pickup/serving';
COMMENT ON COLUMN orders.estimated_delivery_time IS 'Estimated time when order will be delivered (if applicable)';
COMMENT ON COLUMN orders.business_comment IS 'Business comment/note for customer about order status or special instructions';