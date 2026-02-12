# Groovevie Business - Quick Start Guide

## Prerequisites

1. **Flutter SDK** - Latest stable version
2. **Supabase Account** - Project created
3. **Poppins Fonts** - Downloaded from Google Fonts

## Setup Instructions

### 1. Install Dependencies

```bash
cd groovevie_business
flutter pub get
```

### 2. Add Poppins Fonts

Download from [Google Fonts](https://fonts.google.com/specimen/Poppins) and place in `fonts/`:
- Poppins-Regular.ttf
- Poppins-Medium.ttf
- Poppins-SemiBold.ttf
- Poppins-Bold.ttf

### 3. Apply Database Migrations

Go to your Supabase Dashboard → SQL Editor and run in order:

1. `supabase/migrations/001_initial_schema.sql`
2. `supabase/migrations/002_rls_policies.sql`
3. `supabase/migrations/003_helper_functions.sql`
4. `supabase/migrations/004_realtime_setup.sql`

Or use Supabase CLI:
```bash
supabase login
supabase link --project-ref idvrnrvqvdzppvzbbtgj
supabase db push
```

### 4. Verify Environment

Check `.env` file contains:
```
SUPABASE_PROJECT_URL=https://idvrnrvqvdzppvzbbtgj.supabase.co
SUPABASE_ANON_PUBLIC_KEY=eyJhbGci...
```

### 5. Run the App

```bash
flutter run
```

## First-Time User Flow

### 1. Create Account
- Open app → Login screen
- Use email/password or OTP
- Create account in Supabase Auth

### 2. Business Onboarding
- Automatically redirected to onboarding
- Enter business name (required)
- Enter address and phone (optional)
- Click "Continue to Theme Selection"

### 3. Choose Theme Color
- Select from 20 color options
- See live preview
- Click "Save & Continue" or "Skip for now"

### 4. Access Dashboard
- Redirected to main app
- Bottom navigation: Dashboard, Menu, Orders, QR, Profile

## Testing the App

### Test Authentication
```dart
// Email/Password
Email: test@example.com
Password: password123

// OTP
Email: test@example.com
→ Check email for OTP code
```

### Test Onboarding
1. Login with new account
2. Verify redirect to `/onboarding`
3. Fill business form
4. Verify slug generation
5. Select theme color
6. Verify redirect to `/dashboard`

### Test Profile
1. Navigate to Profile tab
2. View business information
3. Click "Change" on theme color
4. Select new color
5. Verify update

## Project Structure

```
lib/
├── core/
│   ├── config/
│   │   └── supabase_config.dart       # Supabase initialization
│   ├── router/
│   │   ├── app_router.dart            # Route configuration
│   │   └── shell_with_navbar.dart     # Bottom nav shell
│   └── theme/
│       └── app_theme.dart             # App theme
├── features/
│   ├── auth/
│   │   ├── providers/
│   │   │   └── auth_provider.dart     # Auth state
│   │   └── presentation/
│   │       └── screens/
│   │           └── login_screen.dart  # Login/OTP
│   ├── business/
│   │   ├── models/
│   │   │   └── business_model.dart    # Business model
│   │   ├── providers/
│   │   │   └── business_provider.dart # Business state
│   │   └── presentation/
│   │       └── screens/
│   │           ├── business_onboarding_screen.dart
│   │           └── theme_color_selection_screen.dart
│   ├── dashboard/
│   ├── menu/
│   ├── orders/
│   ├── qr/
│   └── profile/
└── main.dart
```

## Common Issues

### Issue: Fonts not loading
**Solution:** Ensure font files are in `fonts/` directory and pubspec.yaml is correct

### Issue: Supabase connection error
**Solution:** Verify `.env` file exists and contains correct credentials

### Issue: Redirect loop
**Solution:** Clear app data and restart. Ensure business profile exists in database.

### Issue: RLS policy error
**Solution:** Verify all migrations are applied in correct order

## Development Tips

### Hot Reload
```bash
# In terminal where app is running
r  # Hot reload
R  # Hot restart
```

### Check Diagnostics
Use IDE diagnostics or:
```bash
flutter analyze
```

### View Logs
```bash
flutter logs
```

### Clear Data
```bash
flutter clean
flutter pub get
```

## Next Steps

After setup is complete:

1. ✅ Test authentication flow
2. ✅ Test onboarding flow
3. ✅ Test theme color selection
4. ✅ Test profile screen
5. 🔄 Ready for Milestone 4 - Menu Builder

## Support

### Documentation
- `MILESTONE_1_COMPLETE.md` - Foundation details
- `MILESTONE_2_COMPLETE.md` - Database schema
- `MILESTONE_3_COMPLETE.md` - Onboarding flow
- `PROJECT_STATUS.md` - Overall progress
- `supabase/README.md` - Database setup
- `supabase/DATABASE_SCHEMA.md` - Schema reference

### Key Features Implemented
- ✅ Authentication (email/password + OTP)
- ✅ Route guards
- ✅ Business onboarding
- ✅ Theme color customization
- ✅ Profile management
- ✅ Multi-tenant database
- ✅ Row Level Security

### Coming Soon
- Menu management
- Order tracking
- QR code generation
- Dashboard analytics

---

**Current Status:** Milestone 3 Complete - Ready for Menu Builder!
