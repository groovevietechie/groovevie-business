# Database Update Summary - Service Options Enhancement

## Overview
This update enhances the service configuration system to support user-defined pricing for service options and improved service option management.

## Files Created/Modified

### New Migration Files
- `supabase/migrations/20241225_enhance_service_options.sql` - Main enhancement migration
- `supabase/migrations/20241225_rollback_enhance_service_options.sql` - Rollback migration
- `supabase/APPLY_SERVICE_MIGRATION.md` - Migration application guide

### Updated Files
- `lib/features/services/presentation/screens/service_configuration_screen.dart` - Enhanced UI
- `lib/features/services/repositories/service_repository.dart` - New database functions
- `supabase/DATABASE_SCHEMA.md` - Updated documentation

## Database Changes

### 1. New Constraints
```sql
-- Prevent duplicate service configurations
ALTER TABLE service_configurations 
ADD CONSTRAINT unique_business_service_type 
UNIQUE (business_id, service_type);

-- Validate service option categories
ALTER TABLE service_options 
ADD CONSTRAINT valid_service_category 
CHECK (category IN ('Rooms', 'Drinks', 'Food', 'Shisha', 'Escorts', 
                   'Performers', 'Branded Wears', 'Accessories', 'DJ Services'));

-- Ensure non-negative prices
ALTER TABLE service_options 
ADD CONSTRAINT positive_price 
CHECK (price >= 0);
```

### 2. New Indexes
```sql
-- Performance improvements
CREATE INDEX idx_service_options_name ON service_options(name);
CREATE INDEX idx_service_options_business_category ON service_options(business_id, category);
CREATE INDEX idx_service_configurations_updated_at ON service_configurations(updated_at DESC);
CREATE INDEX idx_service_options_updated_at ON service_options(updated_at DESC);
```

### 3. New Functions
```sql
-- Get service configuration with parsed option prices
get_service_config_with_prices(business_id UUID, service_type TEXT)

-- Bulk update service option prices
update_service_option_prices(business_id UUID, service_type TEXT, option_prices JSONB)

-- Validate custom_fields JSON structure
validate_service_config_custom_fields()
```

### 4. New Views
```sql
-- Service options analytics by category
CREATE VIEW service_options_by_category AS
SELECT 
    business_id,
    category,
    COUNT(*) as option_count,
    AVG(price) as average_price,
    MIN(price) as min_price,
    MAX(price) as max_price,
    COUNT(*) FILTER (WHERE is_active = true) as active_options
FROM service_options
GROUP BY business_id, category;
```

### 5. Enhanced Data Validation
- JSON structure validation for `service_configurations.custom_fields`
- Automatic validation of option_prices (must be numeric and non-negative)
- Automatic validation of drink_categories (must be array)

## Application Changes

### Enhanced Service Configuration Screen
1. **Service Option Pricing Section**
   - Price input fields for each service option (except food/drinks)
   - Fields automatically enable/disable based on option selection
   - Form validation for price inputs

2. **Service Option Management Section**
   - Inline display of existing service options
   - Create new service options directly from configuration
   - Edit/delete existing options
   - Quick navigation to full service options screen

3. **Data Persistence**
   - Option prices stored in `custom_fields.option_prices`
   - Proper loading/saving of existing configurations
   - Integration with service options database

### Repository Enhancements
- New `updateServiceOptionPrices()` method for efficient bulk updates
- Enhanced `getServiceConfiguration()` with fallback support
- Utilizes new database functions when available

## Data Structure

### custom_fields JSON Structure
```json
{
  "option_prices": {
    "shisha": 5000.0,
    "escorts": 15000.0,
    "performers": 20000.0,
    "branded_wears": 3000.0,
    "accessories": 1500.0,
    "dj_services": 25000.0
  },
  "drink_categories": [
    "water", "beer", "whiskey", "spirit", 
    "cognac", "gin", "rum", "cocktail", "bitters"
  ]
}
```

## Migration Steps

### 1. Apply Migration
```bash
# Using Supabase CLI
supabase db push

# Or manually
psql -f supabase/migrations/20241225_enhance_service_options.sql
```

### 2. Verify Migration
```sql
-- Check constraints
SELECT conname FROM pg_constraint 
WHERE conrelid IN ('service_configurations'::regclass, 'service_options'::regclass);

-- Check functions
SELECT proname FROM pg_proc 
WHERE proname IN ('get_service_config_with_prices', 'update_service_option_prices');
```

### 3. Test Application
- Create/edit service configurations
- Set service option prices
- Add/remove service options
- Verify data validation

## Benefits

### For Users
- ✅ Set custom prices for service options
- ✅ Add/remove service options easily
- ✅ Better organization of service configuration
- ✅ Real-time validation of inputs

### For System
- ✅ Better data integrity with constraints
- ✅ Improved query performance with indexes
- ✅ Enhanced data validation
- ✅ Cleaner separation of concerns

### For Developers
- ✅ Helper functions for common operations
- ✅ Better error handling and validation
- ✅ Comprehensive documentation
- ✅ Easy rollback if needed

## Rollback Plan

If issues arise, use the rollback migration:
```bash
psql -f supabase/migrations/20241225_rollback_enhance_service_options.sql
```

This will:
- Remove all new constraints
- Drop helper functions and views
- Remove new indexes
- Restore original functionality

## Testing Checklist

- [ ] Migration applies successfully
- [ ] Service configuration screen loads
- [ ] Can set prices for service options
- [ ] Can add new service options
- [ ] Can edit existing service options
- [ ] Can delete service options
- [ ] Data validation works correctly
- [ ] Performance is acceptable
- [ ] No breaking changes to existing functionality

## Support

For issues or questions:
1. Check migration logs for errors
2. Verify database permissions
3. Test with rollback migration if needed
4. Review application logs for validation errors