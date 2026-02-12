# Apply Design Changes - Step by Step Guide

## Overview
This guide will help you update the app to use:
1. **Nigerian Naira (₦)** instead of Dollar ($)
2. **Strict Black & White theme** (no colors)

## Step 1: Add intl Package (Already Done)
The `intl` package is already in pubspec.yaml for currency formatting.

## Step 2: Use Currency Formatter

### Import in all files with prices:
```dart
import 'package:groovevie_business/core/utils/currency_formatter.dart';
```

### Replace all price displays:

**Find:** `'\$${amount.toStringAsFixed(2)}'`  
**Replace with:** `CurrencyFormatter.format(amount)`

**Find:** `prefixText: '\$ '`  
**Replace with:** `prefixText: '₦ '`

## Step 3: Update Colors to Black/White

### Files to Update:

#### 1. `lib/features/dashboard/presentation/screens/dashboard_screen.dart`

**Metric Cards - Remove Colors:**
```dart
// FIND:
_MetricCard(
  icon: Ionicons.receipt,
  label: 'Today\'s Orders',
  value: metrics.todayOrderCount.toString(),
  color: Colors.blue,  // ← REMOVE THIS
)

// REPLACE WITH:
_MetricCard(
  icon: Ionicons.receipt,
  label: 'Today\'s Orders',
  value: metrics.todayOrderCount.toString(),
  color: Colors.black,  // ← BLACK ONLY
)
```

**Do this for all 4 metric cards:**
- Today's Orders: `Colors.black`
- Today's Revenue: `Colors.black`
- Total Orders: `Colors.black`
- Total Revenue: `Colors.black`

**Top Items Ranking - Remove Colors:**
```dart
// FIND:
Color rankColor;
switch (rank) {
  case 1:
    rankColor = Colors.amber;  // ← REMOVE
  case 2:
    rankColor = Colors.grey.shade400;  // ← KEEP (gray is OK)
  case 3:
    rankColor = Colors.brown.shade300;  // ← REMOVE
  default:
    rankColor = Colors.grey.shade300;  // ← KEEP
}

// REPLACE WITH:
Color rankColor;
switch (rank) {
  case 1:
    rankColor = Colors.black;  // ← BLACK
  case 2:
    rankColor = Colors.grey.shade600;  // ← DARK GRAY
  case 3:
    rankColor = Colors.grey.shade400;  // ← GRAY
  default:
    rankColor = Colors.grey.shade300;  // ← LIGHT GRAY
}
```

#### 2. `lib/features/orders/presentation/screens/orders_list_screen.dart`

**Status Colors - Change to Grayscale:**
```dart
// FIND:
Color _getStatusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.newOrder:
      return Colors.blue;  // ← REMOVE
    case OrderStatus.accepted:
      return Colors.orange;  // ← REMOVE
    case OrderStatus.preparing:
      return Colors.purple;  // ← REMOVE
    case OrderStatus.ready:
      return Colors.green;  // ← REMOVE
    case OrderStatus.served:
      return Colors.grey;  // ← KEEP
    case OrderStatus.cancelled:
      return Colors.red;  // ← REMOVE
  }
}

// REPLACE WITH:
Color _getStatusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.newOrder:
      return Colors.black;  // ← BLACK (urgent)
    case OrderStatus.accepted:
      return Colors.black87;  // ← DARK GRAY
    case OrderStatus.preparing:
      return Colors.black54;  // ← MEDIUM GRAY
    case OrderStatus.ready:
      return Colors.black;  // ← BLACK (attention)
    case OrderStatus.served:
      return Colors.grey;  // ← LIGHT GRAY
    case OrderStatus.cancelled:
      return Colors.black54;  // ← MEDIUM GRAY
  }
}
```

**Filter Chips - Remove Colors:**
```dart
// FIND:
_FilterChip(
  label: 'New',
  isSelected: currentFilter == OrderFilter.newOrders,
  onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.newOrders,
  count: statsAsync.value?.newOrders,
  color: Colors.blue,  // ← REMOVE
),

// REPLACE WITH:
_FilterChip(
  label: 'New',
  isSelected: currentFilter == OrderFilter.newOrders,
  onTap: () => ref.read(orderFilterProvider.notifier).state = OrderFilter.newOrders,
  count: statsAsync.value?.newOrders,
  color: Colors.black,  // ← BLACK
),
```

**Do this for all filter chips:**
- All: `Colors.black`
- New: `Colors.black`
- In Progress: `Colors.black`
- Completed: `Colors.grey`

#### 3. `lib/features/orders/presentation/screens/order_detail_screen.dart`

**Same status color changes as above**

**Payment Status - Remove Colors:**
```dart
// FIND:
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  decoration: BoxDecoration(
    color: order.paymentStatus == PaymentStatus.paid
        ? Colors.green.shade50  // ← REMOVE
        : Colors.orange.shade50,  // ← REMOVE
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(
    order.paymentStatus.value.toUpperCase(),
    style: TextStyle(
      fontSize: 12,
      color: order.paymentStatus == PaymentStatus.paid
          ? Colors.green.shade700  // ← REMOVE
          : Colors.orange.shade700,  // ← REMOVE
      fontWeight: FontWeight.bold,
    ),
  ),
)

// REPLACE WITH:
Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  decoration: BoxDecoration(
    color: order.paymentStatus == PaymentStatus.paid
        ? Colors.black  // ← BLACK
        : Colors.white,  // ← WHITE
    border: Border.all(color: Colors.black),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(
    order.paymentStatus.value.toUpperCase(),
    style: TextStyle(
      fontSize: 12,
      color: order.paymentStatus == PaymentStatus.paid
          ? Colors.white  // ← WHITE TEXT ON BLACK
          : Colors.black,  // ← BLACK TEXT ON WHITE
      fontWeight: FontWeight.bold,
    ),
  ),
)
```

#### 4. `lib/features/menu/presentation/widgets/create_item_dialog.dart`

**Price Input - Change to Naira:**
```dart
// FIND:
TextFormField(
  controller: _priceController,
  decoration: const InputDecoration(
    labelText: 'Price *',
    hintText: '0.00',
    prefixText: '\$ ',  // ← CHANGE THIS
  ),
  // ...
)

// REPLACE WITH:
TextFormField(
  controller: _priceController,
  decoration: const InputDecoration(
    labelText: 'Price *',
    hintText: '0.00',
    prefixText: '₦ ',  // ← NAIRA SYMBOL
  ),
  // ...
)
```

#### 5. `lib/features/menu/presentation/widgets/edit_item_dialog.dart`

**Same price input change as above**

#### 6. `lib/features/business/presentation/screens/theme_color_selection_screen.dart`

**Limit Colors to Grayscale:**
```dart
// FIND:
final List<ColorOption> _colors = [
  ColorOption(name: 'Black', hex: '#000000'),
  ColorOption(name: 'Red', hex: '#EF4444'),  // ← REMOVE ALL COLORS
  // ... many colors
];

// REPLACE WITH:
final List<ColorOption> _colors = [
  ColorOption(name: 'Black', hex: '#000000'),
  ColorOption(name: 'Dark Gray', hex: '#424242'),
  ColorOption(name: 'Gray', hex: '#757575'),
  ColorOption(name: 'Medium Gray', hex: '#9E9E9E'),
  ColorOption(name: 'Light Gray', hex: '#BDBDBD'),
  ColorOption(name: 'Very Light Gray', hex: '#E0E0E0'),
  ColorOption(name: 'Off White', hex: '#F5F5F5'),
  ColorOption(name: 'White', hex: '#FFFFFF'),
];
```

#### 7. `lib/features/profile/presentation/screens/profile_screen.dart`

**Sign Out Button - Keep Black:**
```dart
// Already black, no changes needed
ElevatedButton.icon(
  onPressed: () async {
    await ref.read(authProvider.notifier).signOut();
    if (context.mounted) context.go('/login');
  },
  icon: const Icon(Ionicons.log_out_outline),
  label: const Text('Sign Out'),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.black,  // ← KEEP BLACK
    foregroundColor: Colors.white,
  ),
),
```

## Step 4: Global Search & Replace

Use your IDE's "Find in Files" feature:

### Currency Changes:
1. **Find:** `'\$`  
   **Replace:** `'₦`

2. **Find:** `prefixText: '\$ '`  
   **Replace:** `prefixText: '₦ '`

### Color Removals:
1. **Find:** `Colors.blue`  
   **Replace:** `Colors.black`

2. **Find:** `Colors.green`  
   **Replace:** `Colors.black`

3. **Find:** `Colors.orange`  
   **Replace:** `Colors.black87`

4. **Find:** `Colors.purple`  
   **Replace:** `Colors.black54`

5. **Find:** `Colors.red` (except for errors)  
   **Replace:** `Colors.black`

6. **Find:** `Colors.amber`  
   **Replace:** `Colors.black`

## Step 5: Test on Different Screen Sizes

### Small Screen (< 360px width):
```dart
// Add responsive currency display if needed
final isSmallScreen = MediaQuery.of(context).size.width < 360;
final displayAmount = isSmallScreen
    ? '₦${amount.toStringAsFixed(0)}'  // Compact: ₦1235
    : CurrencyFormatter.format(amount);  // Full: ₦1,234.56
```

### Test Devices:
- Small: iPhone SE (375px)
- Medium: iPhone 12 (390px)
- Large: iPad (768px)

## Step 6: Verify Changes

### Checklist:
- [ ] All prices show ₦ symbol
- [ ] No $ symbols anywhere
- [ ] No blue colors
- [ ] No green colors
- [ ] No orange colors
- [ ] No red colors (except error messages)
- [ ] No purple colors
- [ ] Only black, white, and gray shades
- [ ] All icons are black or white
- [ ] All buttons are black/white
- [ ] Status indicators use grayscale
- [ ] Currency displays properly on all screens

## Quick Reference

### Naira Symbol
- Unicode: U+20A6
- HTML: `&#8358;`
- Dart: `'₦'`
- Copy-paste: ₦

### Approved Colors
- `Colors.black` - Primary
- `Colors.black87` - Dark gray
- `Colors.black54` - Medium gray
- `Colors.black38` - Light gray
- `Colors.black26` - Very light gray
- `Colors.black12` - Borders
- `Colors.white` - Background
- `Colors.grey.shade[100-900]` - Gray shades

### Forbidden Colors
- ❌ Colors.blue
- ❌ Colors.green
- ❌ Colors.orange
- ❌ Colors.red (except errors)
- ❌ Colors.purple
- ❌ Colors.amber
- ❌ Colors.yellow
- ❌ Colors.pink
- ❌ Any other colors

## Notes

- Keep error messages readable (can use dark gray instead of red)
- Use opacity for hierarchy (black87, black54, black38)
- Maintain contrast for accessibility
- Test on actual devices for currency display
- Ensure ₦ symbol renders correctly on all platforms

## Status

After completing these changes:
- ✅ Currency will be in Nigerian Naira (₦)
- ✅ App will be strictly black and white
- ✅ All colored elements removed
- ✅ Professional monochrome design
- ✅ Responsive currency display

**Estimated Time:** 30-45 minutes for all changes
