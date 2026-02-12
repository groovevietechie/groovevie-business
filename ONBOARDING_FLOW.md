# Groovevie Business - Complete Onboarding Flow

## Overview
New business owners go through a seamless onboarding process from signup to having a fully functional restaurant management system.

## Complete User Journey

### Step 1: Sign Up / Login
**Screen:** Login Screen (`/login`)

**Options:**
- Email/Password authentication
- OTP (One-Time Password) authentication

**Actions:**
1. User enters email and password
2. OR user enters email and receives OTP
3. User verifies OTP code
4. Authentication successful

**Result:** User is authenticated and redirected automatically

---

### Step 2: Business Profile Creation
**Screen:** Business Onboarding (`/onboarding`)

**Auto-Redirect:** 
- If user is authenticated but has no business profile
- Automatic redirect from any route to `/onboarding`

**Information Required:**
- ✅ Business Name (required)
- Address (optional)
- Phone (optional)
- Logo (optional - placeholder ready)

**Actions:**
1. User fills in business information
2. System auto-generates unique URL slug from business name
3. User clicks "Continue to Theme Selection"

**Result:** Business profile created, redirected to theme selection

---

### Step 3: Theme Color Selection
**Screen:** Theme Color Selection (`/theme-color-selection`)

**Purpose:** Customize the Groove customer app appearance

**Options:**
- 20 professional color options
- Live preview of selected color
- Can skip and set later

**Actions:**
1. User views color grid
2. User selects preferred color
3. Live preview shows how it looks
4. User clicks "Save & Continue" or "Skip for now"

**Result:** Theme color saved, redirected to Dashboard

---

### Step 4: Menu Setup
**Screen:** Menu Tab (`/menu`)

**First-Time Experience:**
- Empty state with "Create Menu" button
- Clear guidance on next steps

**Menu Creation Process:**

#### 4.1 Create Menu
1. Click "Create Menu"
2. Enter menu name (e.g., "Lunch Menu", "Dinner Menu")
3. Add description (optional)
4. Set active status
5. Save

#### 4.2 Add Categories
1. Open menu
2. Click "Add Category"
3. Enter category name (e.g., "Appetizers", "Main Course")
4. Add description (optional)
5. Save
6. Repeat for more categories

#### 4.3 Add Menu Items

**Option A: Individual Items**
1. Open category
2. Click "Add Item"
3. Enter item details:
   - Name (required)
   - Description (optional)
   - Price (required)
   - Availability toggle
4. Save
5. Repeat for more items

**Option B: Bulk Add Items** ⭐
1. Open category
2. Click "Bulk Add" icon
3. Fill in multiple item forms
4. Click "Add Another Item" as needed
5. Remove unwanted items
6. Click "Save All"
7. All items created at once

**Result:** Complete menu with categories and items

---

### Step 5: QR Code Generation
**Screen:** QR Tab (`/qr`)

**Purpose:** Generate QR code for customers to scan

**Features:**
- Automatic QR code generation
- Business-only QR (no table info)
- Professional poster preview

**Actions:**
1. View QR code poster
2. Export as PDF (for printing)
3. OR Share as PNG (for digital use)
4. Print and display at restaurant

**Result:** QR code ready for customers

---

### Step 6: Ready to Receive Orders!
**Screen:** Orders Tab (`/orders`)

**Status:** Business is now live and ready

**What Happens:**
1. Customers scan QR code
2. Customers view menu in Groove app
3. Customers enter seat/table label
4. Customers place orders
5. Orders appear instantly in business app
6. Business owner accepts and processes orders

---

## Complete Onboarding Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    NEW USER JOURNEY                          │
└─────────────────────────────────────────────────────────────┘

1. SIGN UP / LOGIN
   ↓
   [Login Screen]
   - Email/Password OR OTP
   - Authentication
   ↓
   
2. BUSINESS PROFILE (Auto-Redirect)
   ↓
   [Business Onboarding Screen]
   - Business Name ✓
   - Address, Phone (optional)
   - Logo (optional)
   - Auto-generate slug
   ↓
   
3. THEME COLOR (Auto-Redirect)
   ↓
   [Theme Color Selection Screen]
   - Choose from 20 colors
   - Live preview
   - Save or Skip
   ↓
   
4. DASHBOARD (Auto-Redirect)
   ↓
   [Dashboard Screen]
   - Welcome message
   - Empty state metrics
   - Guidance to add menu
   ↓
   
5. MENU SETUP (User Action)
   ↓
   [Menu Tab]
   - Create Menu
   - Add Categories
   - Add Items (Individual or Bulk)
   ↓
   
6. QR CODE (User Action)
   ↓
   [QR Tab]
   - View QR code
   - Export PDF/PNG
   - Print and display
   ↓
   
7. READY FOR ORDERS! ✓
   ↓
   [Orders Tab]
   - Receive orders in real-time
   - Process orders
   - Track analytics
```

---

## Automatic Redirects

### Route Guards Implementation

```dart
// In app_router.dart
redirect: (context, state) async {
  final isAuthenticated = SupabaseConfig.client.auth.currentUser != null;
  final isAuthRoute = state.matchedLocation == '/login';
  final isOnboardingRoute = state.matchedLocation == '/onboarding' || 
                            state.matchedLocation == '/theme-color-selection';
  
  // Not authenticated → Login
  if (!isAuthenticated && !isAuthRoute) {
    return '/login';
  }
  
  // Authenticated + on login page → Dashboard
  if (isAuthenticated && isAuthRoute) {
    return '/dashboard';
  }
  
  // Authenticated + no business profile → Onboarding
  if (isAuthenticated && !isOnboardingRoute) {
    final business = ref.read(businessProvider).value;
    if (business == null) {
      return '/onboarding';
    }
  }
  
  return null; // Allow navigation
}
```

### What This Means:

1. **New User Signs Up:**
   - Login → Auto-redirect to `/onboarding`
   - Cannot access main app without business profile

2. **Completes Business Profile:**
   - Onboarding → Auto-redirect to `/theme-color-selection`
   - Can skip theme selection

3. **Completes Theme Selection:**
   - Theme Selection → Auto-redirect to `/dashboard`
   - Now has full access to app

4. **Returning User:**
   - Login → Auto-redirect to `/dashboard`
   - No onboarding needed

---

## Time Estimates

### Minimum Setup Time: ~5 minutes
- Sign up: 1 minute
- Business profile: 1 minute
- Theme color: 30 seconds
- Create menu: 1 minute
- Add 1 category: 30 seconds
- Add 5 items (bulk): 2 minutes

### Recommended Setup Time: ~15-20 minutes
- Sign up: 1 minute
- Business profile (with details): 3 minutes
- Theme color: 1 minute
- Create 2-3 menus: 3 minutes
- Add 5-10 categories: 5 minutes
- Add 20-30 items (bulk): 5-7 minutes

---

## User Experience Highlights

### 🎯 Guided Experience
- Clear step-by-step process
- Automatic redirects
- No confusion about what to do next

### ⚡ Quick Setup
- Minimal required fields
- Bulk add for efficiency
- Skip optional steps

### 🔄 Flexible
- Can skip theme selection
- Can add more menus later
- Can update everything anytime

### 📱 Intuitive
- Empty states with guidance
- Clear call-to-action buttons
- Helpful tooltips and tips

---

## Post-Onboarding Features

### Immediately Available:
- ✅ Dashboard with metrics
- ✅ Menu management
- ✅ Order receiving (real-time)
- ✅ QR code generation
- ✅ Profile settings

### Can Be Added Later:
- Additional menus
- More categories and items
- Logo upload
- Business hours
- Theme color changes

---

## Support & Guidance

### Empty States
Every screen has helpful empty states:
- "No menus yet" → "Create your first menu"
- "No categories yet" → "Add categories to organize"
- "No items yet" → "Add items to this category"
- "No orders yet" → "Orders will appear here"

### Tips & Information
- QR screen has usage tips
- Bulk add has instructions
- Dashboard shows guidance
- Profile has settings info

---

## Business Owner Benefits

### Fast Setup
- Get online in minutes
- No technical knowledge needed
- Guided step-by-step

### Professional Appearance
- Custom theme colors
- Professional QR posters
- Clean menu presentation

### Immediate Value
- Start receiving orders right away
- Real-time order management
- Analytics from day one

### Scalable
- Add more menus as needed
- Expand menu items easily
- Grow with your business

---

## Technical Implementation

### State Management
```dart
// Business provider checks for profile
final businessProvider = StateNotifierProvider<BusinessNotifier, AsyncValue<Business?>>

// Auto-loads on app start
BusinessNotifier() : super(const AsyncValue.loading()) {
  _loadBusiness();
}

// Router uses this to determine redirect
if (business == null && !businessState.isLoading) {
  return '/onboarding';
}
```

### Onboarding Screens
1. `BusinessOnboardingScreen` - Profile creation
2. `ThemeColorSelectionScreen` - Color picker
3. Both navigate forward automatically

### Menu Setup
1. `MenuListScreen` - Empty state with create button
2. `MenuDetailScreen` - Categories management
3. `CategoryDetailScreen` - Items management
4. `BulkAddItemsScreen` - Efficient item creation

---

## Summary

The Groovevie Business app provides a **complete, guided onboarding experience**:

1. ✅ **Sign Up** - Quick authentication
2. ✅ **Business Profile** - Essential information
3. ✅ **Theme Color** - Brand customization
4. ✅ **Menu Setup** - Efficient bulk add
5. ✅ **QR Code** - Ready to print
6. ✅ **Live Orders** - Start receiving immediately

**Result:** Business owners can go from signup to receiving orders in as little as 5-10 minutes!

The flow is:
- **Automatic** - Smart redirects
- **Guided** - Clear next steps
- **Flexible** - Skip optional steps
- **Efficient** - Bulk operations
- **Professional** - Polished experience

**Status: FULLY IMPLEMENTED** ✅
