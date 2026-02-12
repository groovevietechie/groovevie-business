# Supabase Database Setup

## Overview
This directory contains SQL migrations for the Groovevie Business multi-tenant system.

## Key Features

### Multi-Tenant Architecture
- Each business is owned by a user (owner_id)
- Business owners can only access their own data
- Public read access for Groove customer app

### Seat Label System
- Orders include a required `seat_label` field (e.g., "Table 4", "VIP 2")
- Customers must provide seat/table info when ordering
- No separate tables/seats table needed

### Theme Customization
- Each business has a `theme_color_hex` field
- Only business owners can update their theme color
- Used to customize the Groove app UI for that business

### Row Level Security (RLS)
All tables have RLS enabled with policies for:
- Business owners: Full CRUD on their own data
- Customers: Can create orders, view their own orders
- Public: Read-only access to active menus/items

## Migrations

### 001_initial_schema.sql
Creates all tables:
- `businesses` - Business profiles with theme_color_hex
- `menus` - Multiple menus per business
- `menu_categories` - Categories within menus
- `menu_items` - Items with price, availability
- `orders` - Orders with seat_label (required)
- `order_items` - Line items with notes
- `payments` - Payment tracking

### 002_rls_policies.sql
Implements Row Level Security:
- Business owner policies (full access to their data)
- Customer policies (insert orders, view own orders)
- Public policies (read-only menu access)

### 003_helper_functions.sql
Utility functions:
- `get_business_by_owner()` - Get business for logged-in owner
- `get_full_menu()` - Get complete menu with categories/items
- `calculate_order_total()` - Auto-calculate order totals
- `generate_business_slug()` - Create unique URL-friendly slugs

### 004_realtime_setup.sql
Enables Realtime subscriptions:
- Orders table (for live order notifications)
- Order items table
- `order_details` view (complete order info)

## How to Apply Migrations

### Option 1: Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to SQL Editor
3. Copy and paste each migration file in order
4. Execute each one

### Option 2: Supabase CLI
```bash
# Install Supabase CLI
npm install -g supabase

# Login
supabase login

# Link to your project
supabase link --project-ref idvrnrvqvdzppvzbbtgj

# Apply migrations
supabase db push
```

## Testing the Setup

After applying migrations, test with:

```sql
-- Create a test business
INSERT INTO businesses (owner_id, name, slug, theme_color_hex)
VALUES (auth.uid(), 'Test Restaurant', 'test-restaurant', '#FF5733');

-- Verify RLS is working
SELECT * FROM businesses; -- Should only see your own business
```

## Important Notes

1. **seat_label is required** - Orders cannot be created without it
2. **theme_color_hex** - Only business owners can update this field
3. **Public read access** - Groove app can read menus without authentication
4. **Realtime enabled** - Business owners get instant order notifications
5. **Auto-calculated totals** - Order totals update automatically when items change
