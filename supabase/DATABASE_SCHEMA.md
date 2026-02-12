# Database Schema Reference

## Entity Relationship Diagram

```
auth.users (Supabase Auth)
    ↓ owner_id
businesses
    ├── theme_color_hex (customizable)
    ├── slug (unique, URL-friendly)
    └── is_active
        ↓ business_id
    ┌───────┴───────┬─────────────────┐
  menus          orders         services
    ↓              ├── seat_label      ├── service_configurations
menu_categories   ├── status           ├── service_options
    ↓              └── total_amount    └── service_bookings
menu_items             ↓ order_id
    ↑              order_items
    └──────────────────┘ menu_item_id
```

## Table Details

### businesses
Primary business entity with theme customization.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| owner_id | UUID | FK to auth.users |
| name | TEXT | Business name |
| slug | TEXT | Unique URL slug |
| address | TEXT | Physical address |
| phone | TEXT | Contact phone |
| hours | JSONB | Operating hours |
| logo_url | TEXT | Logo image URL |
| **theme_color_hex** | TEXT | Theme color for Groove app |
| **payment_account_number** | TEXT | Payment account number |
| **payment_account_name** | TEXT | Payment account name |
| **payment_bank** | TEXT | Payment bank name |
| is_active | BOOLEAN | Active status |

**Key Points:**
- One business per owner (can be changed later)
- `theme_color_hex` customizes Groove app UI
- `slug` used in QR codes: `groove://b/<slug>`
- Payment details (`payment_account_number`, `payment_account_name`, `payment_bank`) displayed to customers for payments

### menus
Multiple menus per business (e.g., lunch, dinner, drinks).

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| business_id | UUID | FK to businesses |
| name | TEXT | Menu name |
| description | TEXT | Menu description |
| image_url | TEXT | Menu image URL |
| is_active | BOOLEAN | Active status |
| display_order | INTEGER | Sort order |

### menu_categories
Sections within a menu (e.g., Appetizers, Mains, Desserts).

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| menu_id | UUID | FK to menus |
| name | TEXT | Category name |
| description | TEXT | Category description |
| image_url | TEXT | Category image URL |
| display_order | INTEGER | Sort order |

### menu_items
Individual items with pricing and availability.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| category_id | UUID | FK to menu_categories |
| name | TEXT | Item name |
| description | TEXT | Item description |
| price | DECIMAL(10,2) | Item price |
| image_url | TEXT | Item image URL |
| is_available | BOOLEAN | Availability toggle |
| display_order | INTEGER | Sort order |

### orders
Customer orders with seat tracking.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| business_id | UUID | FK to businesses |
| customer_id | UUID | FK to auth.users (nullable) |
| **seat_label** | TEXT | **REQUIRED** - Table/seat info |
| customer_note | TEXT | Order-level note |
| status | TEXT | Order status (enum) |
| payment_method | TEXT | Payment method (enum) |
| payment_status | TEXT | Payment status (enum) |
| total_amount | DECIMAL(10,2) | Auto-calculated total |

**Status Workflow:**
```
new → accepted → preparing → ready → served
                                  ↘ cancelled
```

**Key Points:**
- `seat_label` is REQUIRED (e.g., "Table 4", "VIP 2")
- `total_amount` auto-updates via trigger
- Customers can only see their own orders

### order_items
Line items with quantities and notes.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| order_id | UUID | FK to orders |
| menu_item_id | UUID | FK to menu_items |
| quantity | INTEGER | Item quantity |
| unit_price | DECIMAL(10,2) | Price at order time |
| item_note | TEXT | Item-specific note |

**Key Points:**
- `unit_price` captured at order time (price history)
- `item_note` for special instructions per item
- Related `order_item_options` store selected menu item options

### order_item_options
Selected menu item options for order items.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| order_item_id | UUID | FK to order_items |
| option_id | UUID | FK to menu_item_options |
| option_name | TEXT | Option name (historical) |
| option_price | DECIMAL(10,2) | Option price at order time |

**Key Points:**
- Stores selected options for each order item
- `option_name` and `option_price` captured for historical accuracy
- Immutable once created (no updates/deletes allowed)
- Used to display detailed order information to businesses

### payments
Payment transaction tracking.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| order_id | UUID | FK to orders |
| amount | DECIMAL(10,2) | Payment amount |
| payment_method | TEXT | Payment method |
| status | TEXT | Payment status |
| transaction_id | TEXT | External transaction ID |
| metadata | JSONB | Additional payment data |

## Service Tables

### service_configurations
Service type configurations for businesses (room booking, party booking).

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| business_id | UUID | FK to businesses |
| service_type | TEXT | 'roomBooking' or 'partyBooking' |
| title | TEXT | Service title |
| description | TEXT | Service description |
| is_active | BOOLEAN | Active status |
| pricing_structure | JSONB | Base pricing info |
| available_options | TEXT[] | Available service options |
| terms | TEXT | Terms of service |
| conditions | TEXT | Service conditions |
| **custom_fields** | JSONB | **Enhanced**: option_prices, drink_categories |

**Key Points:**
- Unique constraint on (business_id, service_type)
- `custom_fields.option_prices` stores pricing for service options
- `custom_fields.drink_categories` stores available drink types
- Validated JSON structure with triggers

### service_options
Individual service options that businesses can offer.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| business_id | UUID | FK to businesses |
| name | TEXT | Option name |
| **category** | TEXT | **Validated**: Rooms, Drinks, Food, etc. |
| **price** | DECIMAL(10,2) | **Non-negative** price |
| is_active | BOOLEAN | Active status |
| description | TEXT | Option description |
| image_url | TEXT | Option image URL |
| metadata | JSONB | Additional option data |

**Valid Categories:**
- Rooms, Drinks, Food, Shisha, Escorts
- Performers, Branded Wears, Accessories, DJ Services

### service_bookings
Customer service bookings and reservations.

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| business_id | UUID | FK to businesses |
| customer_name | TEXT | Customer name |
| customer_phone | TEXT | Customer phone |
| customer_email | TEXT | Customer email |
| service_type | TEXT | 'roomBooking' or 'partyBooking' |
| status | TEXT | Booking status (enum) |
| booking_date | TIMESTAMPTZ | When booking was made |
| event_date | TIMESTAMPTZ | When event occurs |
| number_of_participants | INTEGER | Number of people |
| total_amount | DECIMAL(10,2) | Total booking cost |
| service_details | JSONB | Detailed booking info |

**Service Booking Status:**
```
pending → confirmed → inProgress → completed
                                ↘ cancelled
```

## Enums

### OrderStatus
- `new` - Just created
- `accepted` - Business accepted
- `preparing` - Being prepared
- `ready` - Ready for pickup/delivery
- `served` - Completed
- `cancelled` - Cancelled

### PaymentMethod
- `cash` - Cash payment
- `card` - Card payment
- `mobile` - Mobile payment

### PaymentStatus
- `pending` - Not yet paid
- `paid` - Payment completed
- `failed` - Payment failed

### ServiceType
- `roomBooking` - Room reservation service
- `partyBooking` - Party/event booking service

### ServiceStatus
- `pending` - Booking submitted
- `confirmed` - Booking confirmed
- `inProgress` - Service in progress
- `completed` - Service completed
- `cancelled` - Booking cancelled

## Indexes

Performance indexes created on:
- `businesses.owner_id`
- `businesses.slug`
- `menus.business_id`
- `menu_categories.menu_id`
- `menu_items.category_id`
- `orders.business_id`
- `orders.customer_id`
- `orders.status`
- `orders.created_at`
- `order_items.order_id`
- `payments.order_id`
- **Service indexes:**
  - `service_bookings.business_id`
  - `service_bookings.status`
  - `service_bookings.event_date`
  - `service_configurations.business_id`
  - `service_configurations.service_type`
  - `service_options.business_id`
  - `service_options.category`
  - `service_options.name` (search performance)
  - `service_options(business_id, category)` (composite)

## Storage Buckets

### business-logos
- **Purpose**: Store business logo images
- **Public Access**: Yes
- **File Size Limit**: 5MB
- **Allowed Formats**: JPEG, JPG, PNG, WebP
- **Path Structure**: `business-logos/{owner_id}/{filename}`

### menu-images
- **Purpose**: Store menu images
- **Public Access**: Yes
- **File Size Limit**: 5MB
- **Allowed Formats**: JPEG, JPG, PNG, WebP
- **Path Structure**: `menu-images/{business_id}/{filename}`

### category-images
- **Purpose**: Store menu category images
- **Public Access**: Yes
- **File Size Limit**: 5MB
- **Allowed Formats**: JPEG, JPG, PNG, WebP
- **Path Structure**: `category-images/{business_id}/{filename}`

### menu-items
- **Purpose**: Store individual menu item images
- **Public Access**: Yes
- **File Size Limit**: 5MB
- **Allowed Formats**: JPEG, JPG, PNG, WebP
- **Path Structure**: `menu-items/{business_id}/{filename}`

## Views

### order_details
Complete order information with items.

```sql
SELECT * FROM order_details WHERE business_id = '<business-id>';
```

Returns:
- Order info (id, seat_label, status, etc.)
- Items array with menu item names
- Aggregated in JSON format

### order_details_with_options
Complete order information with items and selected options.

```sql
SELECT * FROM order_details_with_options WHERE business_id = '<business-id>';
```

Returns:
- Order info (id, seat_label, status, etc.)
- Items array with menu item names and selected options
- Option details include name and price at time of order
- Calculated totals including option prices

### service_options_by_category
Service options grouped by category with analytics.

```sql
SELECT * FROM service_options_by_category WHERE business_id = '<business-id>';
```

Returns:
- Category name and business_id
- option_count, average_price, min_price, max_price
- active_options count

## Functions

### get_business_by_owner(owner_uuid)
Get business for a specific owner.

```sql
SELECT * FROM get_business_by_owner(auth.uid());
```

### get_full_menu(menu_uuid)
Get complete menu with categories and items.

```sql
SELECT get_full_menu('<menu-id>');
```

### calculate_order_total(order_uuid)
Calculate total for an order.

```sql
SELECT calculate_order_total('<order-id>');
```

### calculate_order_item_total(order_item_uuid)
Calculate total for an order item including selected options.

```sql
SELECT calculate_order_item_total('<order-item-id>');
```

Returns the total price for an order item: (base_price + options_price) * quantity

### generate_business_slug(business_name)
Generate unique slug from business name.

```sql
SELECT generate_business_slug('My Restaurant');
-- Returns: 'my-restaurant'
```

### get_service_config_with_prices(business_id, service_type)
Get service configuration with parsed option prices.

```sql
SELECT * FROM get_service_config_with_prices('<business-id>', 'partyBooking');
```

Returns:
- Complete service configuration
- Parsed option_prices and drink_categories from custom_fields

### update_service_option_prices(business_id, service_type, option_prices)
Bulk update service option prices.

```sql
SELECT update_service_option_prices(
  '<business-id>', 
  'partyBooking', 
  '{"shisha": 5000, "dj_services": 25000}'::jsonb
);
```

## Triggers

### Auto-Update Timestamps
All tables have `updated_at` auto-updated on UPDATE.

### Auto-Calculate Order Total
`order_items` changes trigger `orders.total_amount` recalculation.

### Service Configuration Validation
`service_configurations` validates `custom_fields` JSON structure on insert/update.

## Realtime Subscriptions

Subscribe to orders for live updates:

```dart
final subscription = supabase
  .from('orders')
  .stream(primaryKey: ['id'])
  .eq('business_id', businessId)
  .listen((data) {
    // Handle new/updated orders
  });
```

Subscribe to service bookings:

```dart
final serviceSubscription = supabase
  .from('service_bookings')
  .stream(primaryKey: ['id'])
  .eq('business_id', businessId)
  .listen((data) {
    // Handle new/updated service bookings
  });
```

## Security (RLS)

### Business Owners
- ✅ Full CRUD on their business data
- ✅ View/update orders for their business
- ✅ Full CRUD on their service configurations
- ✅ Full CRUD on their service options
- ✅ Full CRUD on their service bookings

### Customers
- ✅ Insert orders (with seat_label)
- ✅ View only their own orders
- ✅ Insert service bookings
- ✅ View service configurations (read-only)
- ✅ View active service options (read-only)

### Public
- ✅ Read active businesses
- ✅ Read active menus/items
- ✅ Read active service configurations
- ✅ Read active service options
- ❌ No write access
- ❌ Cannot read orders or service bookings
