# Milestone 2 - Supabase Schema + RLS ✅

## Completed Features

### 1. Database Schema
Created comprehensive multi-tenant database structure:

#### Tables Created:
- **businesses** - Business profiles with theme customization
  - `theme_color_hex` field for Groove app UI theming
  - `slug` for URL-friendly business identification
  - Owner relationship via `owner_id`

- **menus** - Multiple menus per business
  - Support for different menu types (lunch, dinner, drinks, etc.)
  - Active/inactive status
  - Display ordering

- **menu_categories** - Organized menu sections
  - Nested under menus
  - Display ordering support

- **menu_items** - Individual menu items
  - Price, description, image
  - Availability toggle
  - Display ordering

- **orders** - Customer orders with seat tracking
  - **seat_label** (REQUIRED) - Customer enters table/seat info
  - Status workflow: new → accepted → preparing → ready → served/cancelled
  - Payment method and status tracking
  - Auto-calculated totals

- **order_items** - Line items with special instructions
  - Quantity and unit price
  - Item-specific notes

- **payments** - Payment transaction tracking
  - Multiple payment methods
  - Transaction IDs and metadata

### 2. Row Level Security (RLS)
Implemented comprehensive security policies:

#### Business Owners:
- ✅ Full CRUD access to their own business data
- ✅ Can view and manage all orders for their business
- ✅ Can update order status
- ✅ Can update theme_color_hex

#### Customers (Groove App Users):
- ✅ Can insert orders (must provide seat_label)
- ✅ Can view their own orders only
- ✅ Cannot read other customers' orders

#### Public Access:
- ✅ Read-only access to active businesses
- ✅ Read-only access to active menus and available items
- ✅ Enables Groove app to display menus without authentication

### 3. Helper Functions
Created utility functions for common operations:

- **get_business_by_owner()** - Fetch business for logged-in owner
- **get_full_menu()** - Get complete menu with categories and items
- **calculate_order_total()** - Auto-calculate order totals
- **generate_business_slug()** - Create unique URL-friendly slugs
- **update_order_total()** - Trigger to auto-update totals when items change

### 4. Realtime Setup
Enabled Supabase Realtime for live updates:

- ✅ Orders table - Business owners get instant notifications
- ✅ Order items table - Real-time item updates
- ✅ order_details view - Complete order info with items

### 5. Dart Models
Created type-safe models for all entities:

- **Business** - Business profile model
- **Menu** - Menu model
- **MenuCategory** - Category model
- **MenuItem** - Menu item model
- **Order** - Order model with seat_label
- **OrderItem** - Order line item model
- **Enums** - OrderStatus, PaymentMethod, PaymentStatus

## Key Design Decisions

### 1. Seat Label System
- QR codes contain only business info (no table/seat)
- Customers must enter seat_label when ordering
- Flexible: supports "Table 4", "VIP 2", "Seat 12", etc.
- No separate tables/seats table needed

### 2. Theme Customization
- Each business has theme_color_hex field
- Only business owner can update it
- Used by Groove app to customize menu UI
- Default: #000000 (black)

### 3. Multi-Tenant Security
- Complete data isolation between businesses
- Owner-based access control
- Public read access for customer-facing data
- Customers can only see their own orders

### 4. Auto-Calculated Totals
- Order totals update automatically via triggers
- No manual calculation needed
- Ensures data consistency

## Migration Files

1. **001_initial_schema.sql** - All tables and indexes
2. **002_rls_policies.sql** - Row Level Security policies
3. **003_helper_functions.sql** - Utility functions and triggers
4. **004_realtime_setup.sql** - Realtime subscriptions and views

## How to Apply

### Option 1: Supabase Dashboard
1. Go to SQL Editor in your Supabase dashboard
2. Copy each migration file in order (001 → 004)
3. Execute each one

### Option 2: Supabase CLI
```bash
supabase login
supabase link --project-ref idvrnrvqvdzppvzbbtgj
supabase db push
```

## Testing Checklist

After applying migrations:

```sql
-- Test 1: Create a business
INSERT INTO businesses (owner_id, name, slug, theme_color_hex)
VALUES (auth.uid(), 'Test Restaurant', 'test-restaurant', '#FF5733');

-- Test 2: Verify RLS (should only see your business)
SELECT * FROM businesses;

-- Test 3: Create a menu
INSERT INTO menus (business_id, name, is_active)
VALUES ('<your-business-id>', 'Main Menu', true);

-- Test 4: Test public access (logout first)
SELECT * FROM businesses WHERE is_active = true;
SELECT * FROM menus WHERE is_active = true;
```

## Next Steps - Milestone 3

Ready to implement:
- Business onboarding flow
- Business profile creation
- Theme color picker
- Logo upload
- Profile settings

## Important Notes

⚠️ **seat_label is REQUIRED** - Orders cannot be created without it
⚠️ **theme_color_hex** - Only business owners can update
⚠️ **Public read access** - Menus are publicly readable
⚠️ **Realtime enabled** - Subscribe to orders for live updates
⚠️ **Auto-calculated totals** - Don't manually set order.total_amount
