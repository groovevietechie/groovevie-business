# Service Tracking Feature Guide

## Overview
The Service Tracking feature allows businesses to manage service bookings for Room Booking and Party Booking services. This comprehensive system includes customizable service options, booking management, and tracking capabilities.

## Features

### 1. Service Types

#### Room Booking
- Room type selection
- Pricing per hour
- Duration management
- Start and end time scheduling
- Special requests

#### Party Booking
- Party time scheduling
- Comprehensive service options:
  - **Drinks**: Water, Beer, Whiskey, Spirit, Cognac, Gin, Rum, Cocktail, Bitters
  - **Food**: Menu items with descriptions
  - **Shisha**: Various flavors
  - **Escorts**: With specifications
  - **Performers**: Strippers, Dancers, Singers
  - **Branded Wears**: Custom sizes
  - **Accessories**: Balloons, Face Masks, etc.
  - **DJ Services**: With duration options
- Special requests

### 2. Service Options Management
- Create and manage service options for each category
- Set pricing for each option
- Activate/deactivate options
- Add descriptions and images
- Organize by categories

### 3. Booking Management
- View all bookings
- Filter by service type and status
- Search by customer information
- Update booking status:
  - Pending
  - Confirmed
  - In Progress
  - Completed
  - Cancelled

### 4. Service Metrics
- Total bookings count
- Pending bookings
- Confirmed bookings
- Completed bookings
- Cancelled bookings
- Total revenue
- Today's revenue
- Recent bookings list

## Database Schema

### service_bookings Table
```sql
- id: UUID (Primary Key)
- business_id: UUID (Foreign Key to businesses)
- customer_name: TEXT
- customer_phone: TEXT
- customer_email: TEXT
- service_type: TEXT (roomBooking, partyBooking)
- status: TEXT (pending, confirmed, inProgress, completed, cancelled)
- booking_date: TIMESTAMP
- event_date: TIMESTAMP
- number_of_participants: INTEGER
- total_amount: DECIMAL
- service_details: JSONB
- created_at: TIMESTAMP
- updated_at: TIMESTAMP
```

### service_options Table
```sql
- id: UUID (Primary Key)
- business_id: UUID (Foreign Key to businesses)
- name: TEXT
- category: TEXT
- price: DECIMAL
- is_active: BOOLEAN
- description: TEXT
- image_url: TEXT
- metadata: JSONB
- created_at: TIMESTAMP
- updated_at: TIMESTAMP
```

## Navigation

The Services tab is now available in the bottom navigation bar alongside:
- Dashboard
- Menu
- Orders
- Services (NEW)

## Usage

### For Business Owners

1. **Setup Service Options**
   - Navigate to Services screen
   - Tap the settings icon
   - Create service options for each category
   - Set pricing and descriptions
   - Activate the options you want to offer

2. **Manage Bookings**
   - View all bookings from the Services screen
   - Tap on a service type (Room or Party)
   - Filter by status
   - Search for specific bookings
   - Update booking status as needed

3. **Track Performance**
   - View service metrics on the main Services screen
   - Monitor total bookings and revenue
   - Track pending and completed bookings

### For Customers (Customer App Integration)

Customers will be able to:
1. Browse available service options
2. Select service type (Room or Party)
3. Choose from available options in each category
4. Specify date, time, and number of participants
5. Add special requests
6. Submit booking request
7. Track booking status

## API Integration

The service tracking feature is fully integrated with Supabase:
- Real-time updates
- Row Level Security (RLS) policies
- Automatic timestamp management
- Business-specific data isolation

## Migration

To set up the database tables, run the migration:
```bash
supabase db push
```

Or manually execute the SQL file:
```
supabase/migrations/20241218_create_service_tables.sql
```

## File Structure

```
lib/features/services/
├── models/
│   └── service_models.dart          # Data models
├── providers/
│   └── service_provider.dart        # State management
├── repositories/
│   └── service_repository.dart      # Data access layer
└── presentation/
    ├── screens/
    │   ├── services_screen.dart              # Main services dashboard
    │   ├── service_bookings_screen.dart      # Bookings list
    │   ├── booking_detail_screen.dart        # Booking details
    │   └── service_options_screen.dart       # Options management
    └── widgets/
        ├── create_service_option_dialog.dart # Create option dialog
        └── edit_service_option_dialog.dart   # Edit option dialog
```

## Next Steps

1. **Run the migration** to create database tables
2. **Test the feature** by creating service options
3. **Customize categories** based on your business needs
4. **Integrate with customer app** for booking submissions
5. **Add notifications** for new bookings
6. **Implement payment integration** for booking deposits

## Notes

- All prices are in Nigerian Naira (₦)
- Service options can be customized per business
- Booking status workflow is flexible and can be adapted
- The feature supports both manual and automated booking management
- Customer information is stored securely with RLS policies
