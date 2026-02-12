# Groovevie Business - Project Status

## Overview
Multi-tenant restaurant management app for business owners to manage menus, receive orders, and track analytics.

## Milestones Progress

### ✅ Milestone 1 - Foundation (COMPLETE)
**Status:** Ready to run (needs Poppins fonts)

**Completed:**
- Flutter app setup with go_router + Riverpod + Supabase
- Black/white theme with Poppins font
- Bottom navigation (Dashboard, Menu, Orders, QR, Profile)
- Authentication (email/password + OTP)
- Route guards
- Placeholder screens

**Files Created:**
- Core: config, router, theme
- Features: auth, dashboard, menu, orders, qr, profile
- Environment: .env with Supabase credentials
SUPABASE_PROJECT_URL=https://idvrnrvqvdzppvzbbtgj.supabase.co
SUPABASE_ANON_PUBLIC_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlkdnJucnZxdmR6cHB2emJidGdqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4MzIzMTksImV4cCI6MjA4MDQwODMxOX0.JNi8HXhzk6UP9e32p1zaFi03NSy4zKdMTyZgHP8Hcuc


---

### ✅ Milestone 2 - Supabase Schema + RLS (COMPLETE)
**Status:** Ready to apply to Supabase

**Completed:**
- Multi-tenant database schema (7 tables)
- Row Level Security policies
- Helper functions and triggers
- Realtime setup for orders
- Dart models for all entities

**Key Features:**
- ✅ seat_label required in orders (no tables table)
- ✅ theme_color_hex for business customization
- ✅ Public read access for Groove app
- ✅ Auto-calculated order totals
- ✅ Complete data isolation between businesses

**Files Created:**
- 4 SQL migration files
- Dart models (Business, Menu, MenuItem, Order, etc.)
- Comprehensive documentation

**Next Action:**
Apply migrations to Supabase via Dashboard or CLI

---

### ✅ Milestone 3 - Business Onboarding + Theme Color (COMPLETE)
**Status:** Ready to test

**Completed:**
- Business profile creation flow
- Auto-redirect to onboarding if no business exists
- Business name (required), address, phone (optional)
- Logo upload placeholder
- Theme color picker with 20 colors
- Live preview of selected color
- Save theme_color_hex to database
- Update theme color in Profile settings
- Enhanced profile screen with business info

**Files Created:**
- Business provider (Riverpod state management)
- Business onboarding screen
- Theme color selection screen
- Enhanced profile screen

**Next Action:**
Test the onboarding flow with a new user

---

### 🔄 Milestone 4 - Menu Builder (NEXT)
**Status:** Ready to start

**Requirements:**
- Create/edit menus, categories, items
- Bulk add items UX
- Image upload for items
- Menu activation toggle
- Item sorting

---

### ⏳ Milestone 5 - QR Screen (PENDING)
**Requirements:**
- Generate QR code (business-only, no seat info)
- QR payload: groove://b/<slug>
- Universal link: https://groovevie.com/b/<slug>
- Professional poster layout
- Export as PDF and PNG

---

### ⏳ Milestone 6 - Orders (PENDING)
**Requirements:**
- Orders inbox with Realtime
- Show seat_label, items, notes
- Order status workflow
- Filtering (New/In Progress/Completed)

---

### ⏳ Milestone 7 - Dashboard Analytics (PENDING)
**Requirements:**
- Today's order count
- Total revenue
- Top items by quantity
- Recent orders list

---

## Quick Start

### Prerequisites
1. Flutter SDK installed
2. Supabase account with project created
3. Poppins font files downloaded

### Setup Steps

1. **Install Dependencies**
   ```bash
   cd groovevie_business
   flutter pub get
   ```

2. **Add Poppins Fonts**
   - Download from Google Fonts
   - Place in `fonts/` directory:
     - Poppins-Regular.ttf
     - Poppins-Medium.ttf
     - Poppins-SemiBold.ttf
     - Poppins-Bold.ttf

3. **Apply Database Migrations**
   - Go to Supabase Dashboard → SQL Editor
   - Run migrations in order:
     - 001_initial_schema.sql
     - 002_rls_policies.sql
     - 003_helper_functions.sql
     - 004_realtime_setup.sql

4. **Run the App**
   ```bash
   flutter run
   ```

### Test Login
Create a test user in Supabase Auth, then use email/password or OTP to login.

---

## Architecture

### Folder Structure
```
lib/
├── core/
│   ├── config/          # Supabase config
│   ├── router/          # go_router setup
│   └── theme/           # App theme
├── features/
│   ├── auth/            # Authentication
│   ├── business/        # Business models
│   ├── dashboard/       # Dashboard screen
│   ├── menu/            # Menu management
│   ├── orders/          # Orders management
│   ├── profile/         # Profile screen
│   └── qr/              # QR code generation
└── main.dart
```

### State Management
- **Riverpod** for global state
- **StateNotifier** for auth state
- **StreamProvider** for Realtime orders (coming in M6)

### Database
- **Supabase** PostgreSQL
- **RLS** for security
- **Realtime** for live updates

---

## Environment Variables

`.env` file contains:
```
SUPABASE_PROJECT_URL=https://idvrnrvqvdzppvzbbtgj.supabase.co
SUPABASE_ANON_PUBLIC_KEY=eyJhbGci...
```

---

## Documentation

- `MILESTONE_1_COMPLETE.md` - Foundation details
- `MILESTONE_2_COMPLETE.md` - Database schema details
- `supabase/README.md` - Migration guide
- `supabase/DATABASE_SCHEMA.md` - Schema reference
- `fonts/README.md` - Font installation guide

---

## Next Steps

1. ✅ Apply database migrations to Supabase
2. ✅ Download and add Poppins fonts
3. 🔄 Start Milestone 3 - Business onboarding flow

---

## Notes

- QR codes contain only business info (no seat/table)
- Customers enter seat_label when ordering
- Each business has customizable theme_color_hex
- Public can read menus without authentication
- Business owners can only access their own data
