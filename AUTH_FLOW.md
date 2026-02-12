# Authentication Flow - Groovevie Business

## Overview
Complete authentication system with registration, login, and OTP options.

## Authentication Options

### 1. Register (New Users)
**Purpose:** Create a new account

**Flow:**
1. User opens app → Login screen
2. User clicks "Register" button
3. Screen changes to registration mode
4. User enters:
   - Email address
   - Password (min 6 characters)
   - Confirm password
5. User clicks "Create Account"
6. Account created in Supabase Auth
7. Verification email sent (optional)
8. User automatically logged in
9. Redirected to business onboarding

**Validation:**
- Email format validation
- Password minimum 6 characters
- Passwords must match
- Email must be unique

**UI Changes:**
- Title: "Create your account"
- Button: "Create Account"
- Toggle: "Already have an account? Sign In"
- Confirm password field visible

---

### 2. Login (Existing Users)
**Purpose:** Sign in to existing account

**Flow:**
1. User opens app → Login screen
2. User enters:
   - Email address
   - Password
3. User clicks "Sign In"
4. Authentication verified
5. User logged in
6. Redirected to dashboard (or onboarding if no business profile)

**UI:**
- Title: "Manage your restaurant"
- Button: "Sign In"
- Toggle: "Don't have an account? Register"

---

### 3. OTP Login (Alternative)
**Purpose:** Passwordless authentication

**Flow:**
1. User clicks "Sign in with OTP"
2. User enters email address
3. User clicks "Send OTP"
4. OTP code sent to email
5. User enters OTP code
6. User clicks "Verify OTP"
7. Authentication verified
8. User logged in
9. Redirected to dashboard

**UI:**
- OTP input field appears
- "Send OTP" button
- "Verify OTP" button
- Toggle: "Sign in with password"

---

## Complete User Journey

### New User (First Time)
```
1. Open App
   ↓
2. Login Screen (default: Sign In mode)
   ↓
3. Click "Register"
   ↓
4. Enter email, password, confirm password
   ↓
5. Click "Create Account"
   ↓
6. Account created + Auto login
   ↓
7. Redirect to Business Onboarding
   ↓
8. Complete business profile
   ↓
9. Choose theme color
   ↓
10. Access full app
```

### Returning User
```
1. Open App
   ↓
2. Login Screen
   ↓
3. Enter email and password
   ↓
4. Click "Sign In"
   ↓
5. Redirect to Dashboard
```

---

## Screen States

### Default State (Sign In)
```
┌─────────────────────────────────┐
│     🏢 Groovevie Business       │
│   Manage your restaurant        │
│                                 │
│  📧 Email                       │
│  🔒 Password                    │
│                                 │
│  [      Sign In      ]          │
│                                 │
│  Don't have an account?         │
│  [Register]                     │
│                                 │
│  [Sign in with OTP]             │
└─────────────────────────────────┘
```

### Register State
```
┌─────────────────────────────────┐
│     🏢 Groovevie Business       │
│   Create your account           │
│                                 │
│  📧 Email                       │
│  🔒 Password                    │
│  🔒 Confirm Password            │
│  Password must be at least      │
│  6 characters                   │
│                                 │
│  [   Create Account   ]         │
│                                 │
│  Already have an account?       │
│  [Sign In]                      │
│                                 │
│  [Sign in with OTP]             │
└─────────────────────────────────┘
```

### OTP State
```
┌─────────────────────────────────┐
│     🏢 Groovevie Business       │
│   Manage your restaurant        │
│                                 │
│  📧 Email                       │
│                                 │
│  [     Send OTP      ]          │
│                                 │
│  (After OTP sent)               │
│  🔑 OTP Code                    │
│                                 │
│  [    Verify OTP     ]          │
│                                 │
│  [Sign in with password]        │
└─────────────────────────────────┘
```

---

## Technical Implementation

### Auth Provider Methods

```dart
// Sign up new user
Future<void> signUpWithPassword(String email, String password) async {
  final response = await SupabaseConfig.client.auth.signUp(
    email: email,
    password: password,
  );
  state = response.user;
}

// Sign in existing user
Future<void> signInWithPassword(String email, String password) async {
  final response = await SupabaseConfig.client.auth.signInWithPassword(
    email: email,
    password: password,
  );
  state = response.user;
}

// Send OTP
Future<void> sendOtp(String email) async {
  await SupabaseConfig.client.auth.signInWithOtp(email: email);
}

// Verify OTP
Future<void> verifyOtp(String email, String token) async {
  final response = await SupabaseConfig.client.auth.verifyOTP(
    email: email,
    token: token,
    type: OtpType.email,
  );
  state = response.user;
}

// Sign out
Future<void> signOut() async {
  await SupabaseConfig.client.auth.signOut();
  state = null;
}
```

### Login Screen State

```dart
class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  
  bool _isRegisterMode = false;  // Toggle between login/register
  bool _isOtpMode = false;       // Toggle OTP mode
  bool _isLoading = false;       // Loading state
  bool _otpSent = false;         // OTP sent status
}
```

### Validation

```dart
// Registration validation
if (_passwordController.text.length < 6) {
  _showError('Password must be at least 6 characters');
  return;
}

if (_passwordController.text != _confirmPasswordController.text) {
  _showError('Passwords do not match');
  return;
}
```

---

## Error Handling

### Common Errors

**Invalid Email:**
- Message: "Invalid email format"
- Action: User corrects email

**Password Too Short:**
- Message: "Password must be at least 6 characters"
- Action: User enters longer password

**Passwords Don't Match:**
- Message: "Passwords do not match"
- Action: User re-enters confirm password

**Email Already Exists:**
- Message: "Email already registered"
- Action: User clicks "Sign In" instead

**Invalid Credentials:**
- Message: "Invalid email or password"
- Action: User checks credentials or resets password

**OTP Expired:**
- Message: "OTP code expired"
- Action: User requests new OTP

---

## Security Features

### Password Requirements
- Minimum 6 characters
- Stored securely in Supabase Auth
- Hashed and encrypted

### Email Verification
- Optional email verification
- Verification link sent to email
- Can be enabled in Supabase settings

### Session Management
- Secure token-based sessions
- Auto-refresh tokens
- Persistent login (optional)

### Rate Limiting
- Supabase handles rate limiting
- Prevents brute force attacks
- Automatic lockout after failed attempts

---

## User Experience

### Smooth Transitions
- Toggle between modes without losing data
- Email field persists across modes
- Clear visual feedback
- Loading states during operations

### Clear Messaging
- Descriptive error messages
- Success confirmations
- Helpful hints (password requirements)
- Toggle text changes based on mode

### Accessibility
- Clear labels
- Icon indicators
- Keyboard navigation
- Screen reader support

---

## Testing Checklist

### Registration
- ✅ Create account with valid email/password
- ✅ Validate password length (min 6)
- ✅ Validate passwords match
- ✅ Show error for existing email
- ✅ Auto-login after registration
- ✅ Redirect to onboarding

### Login
- ✅ Sign in with valid credentials
- ✅ Show error for invalid credentials
- ✅ Redirect to dashboard
- ✅ Redirect to onboarding if no business

### OTP
- ✅ Send OTP to email
- ✅ Verify OTP code
- ✅ Show error for invalid OTP
- ✅ Show error for expired OTP
- ✅ Redirect after verification

### UI/UX
- ✅ Toggle between login/register
- ✅ Toggle to OTP mode
- ✅ Clear form on mode change
- ✅ Show loading states
- ✅ Display error messages
- ✅ Success feedback

---

## Post-Authentication Flow

### After Successful Authentication:

**New User (No Business Profile):**
```
Login/Register → Onboarding → Theme Selection → Dashboard
```

**Existing User (Has Business Profile):**
```
Login → Dashboard
```

**Route Guard Logic:**
```dart
if (!isAuthenticated) {
  return '/login';  // Redirect to login
}

if (isAuthenticated && !hasBusiness) {
  return '/onboarding';  // Redirect to onboarding
}

// Otherwise, allow navigation
```

---

## Summary

The authentication system provides:

✅ **Registration** - New users can create accounts
✅ **Login** - Existing users can sign in
✅ **OTP** - Passwordless authentication option
✅ **Validation** - Email and password validation
✅ **Error Handling** - Clear error messages
✅ **Security** - Secure password storage
✅ **UX** - Smooth transitions and feedback
✅ **Auto-Redirect** - Smart routing after auth

**Status: FULLY IMPLEMENTED** ✅

Users can now:
1. Register a new account
2. Login to existing account
3. Use OTP for passwordless login
4. Automatically proceed to onboarding
5. Access the full app after setup
