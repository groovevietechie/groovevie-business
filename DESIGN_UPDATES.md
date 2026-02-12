# Design Updates - Black & White Theme + Nigerian Naira

## Changes Required

### 1. Currency Changes ($ → ₦)
All currency displays must use Nigerian Naira (₦) instead of Dollar ($)

**Files to Update:**
- Dashboard screen - All revenue displays
- Orders screens - Order totals, item prices
- Menu screens - Item prices
- Profile screen - Any price displays
- Analytics - Revenue metrics

**Implementation:**
```dart
// Use CurrencyFormatter utility
import 'package:groovevie_business/lib/core/utils/currency_formatter.dart';

// Instead of: '\$${amount.toStringAsFixed(2)}'
// Use: CurrencyFormatter.format(amount)
// Result: ₦1,234.56
```

### 2. Color Removal (Strict Black & White)
Remove ALL colors except black, white, and shades of gray

**Elements to Update:**

#### Status Colors → Black/White/Gray
- New orders: Black background, white text
- Accepted: Gray background, black text  
- Preparing: Black border, white background
- Ready: Black background, white text
- Served: Light gray background, dark gray text
- Cancelled: Dark gray background, white text

#### Metric Cards → Black/White
- Remove blue, green, purple, orange backgrounds
- Use black icons on white background
- Black borders for separation

#### Buttons → Black/White
- Primary: Black background, white text
- Secondary: White background, black text, black border
- Disabled: Gray background, light gray text

#### Icons → Black/White
- All icons: Black or white (depending on background)
- No colored icons

#### Badges → Black/White/Gray
- Use black/white/gray combinations
- No colored badges

### 3. Specific File Updates

#### Dashboard Screen
```dart
// Remove colored metric cards
_MetricCard(
  icon: Ionicons.receipt,
  label: 'Today\'s Orders',
  value: metrics.todayOrderCount.toString(),
  color: Colors.black, // Changed from Colors.blue
)

// Update currency
Text(CurrencyFormatter.format(metrics.todayRevenue))
```

#### Orders List Screen
```dart
// Remove status colors
Color _getStatusColor(OrderStatus status) {
  // Return only black/white/gray
  switch (status) {
    case OrderStatus.newOrder:
      return Colors.black;
    case OrderStatus.accepted:
      return Colors.black87;
    case OrderStatus.preparing:
      return Colors.black54;
    // etc.
  }
}

// Update currency
Text(CurrencyFormatter.format(order.totalAmount))
```

#### Menu Screens
```dart
// Update price input
TextField(
  decoration: InputDecoration(
    labelText: 'Price *',
    hintText: '0.00',
    prefixText: '₦ ', // Changed from '\$ '
  ),
)

// Display prices
Text(CurrencyFormatter.format(item.price))
```

#### Theme Color Selection
```dart
// Keep only black/white/gray options
final List<ColorOption> _colors = [
  ColorOption(name: 'Black', hex: '#000000'),
  ColorOption(name: 'Dark Gray', hex: '#424242'),
  ColorOption(name: 'Gray', hex: '#757575'),
  ColorOption(name: 'Light Gray', hex: '#BDBDBD'),
  ColorOption(name: 'White', hex: '#FFFFFF'),
];
```

### 4. Container Styling

#### Cards
```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    border: Border.all(color: Colors.black12),
    borderRadius: BorderRadius.circular(12),
  ),
)
```

#### Status Badges
```dart
Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: Colors.black, // or Colors.white
    border: Border.all(color: Colors.black),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(
    'Status',
    style: TextStyle(
      color: Colors.white, // or Colors.black
      fontWeight: FontWeight.bold,
    ),
  ),
)
```

### 5. Icon Colors

All icons should be:
- Black on white background
- White on black background
- Gray for disabled/inactive states

```dart
Icon(
  Ionicons.receipt,
  color: Colors.black, // No colored icons
  size: 24,
)
```

### 6. Currency Display Best Practices

#### For Nigerian Naira:
```dart
// Good - Uses proper formatting
CurrencyFormatter.format(1234.56)
// Output: ₦1,234.56

// Good - Compact display
'${CurrencyFormatter.symbol}${amount.toStringAsFixed(0)}'
// Output: ₦1235

// Good - Large numbers
CurrencyFormatter.format(1234567.89)
// Output: ₦1,234,567.89
```

#### Responsive Display:
```dart
// For small screens, use compact format
final isSmallScreen = MediaQuery.of(context).size.width < 360;
final displayAmount = isSmallScreen
    ? '${CurrencyFormatter.symbol}${amount.toStringAsFixed(0)}'
    : CurrencyFormatter.format(amount);
```

### 7. PDF/QR Code Updates

#### QR Poster
```dart
// Update currency in PDF
pw.Text(
  '${CurrencyFormatter.symbol}${price.toStringAsFixed(2)}',
  style: pw.TextStyle(fontSize: 14),
)
```

### 8. Database Display

No database changes needed - prices stored as DECIMAL remain the same.
Only display formatting changes.

## Implementation Priority

### High Priority (User-Facing)
1. ✅ Currency formatter utility created
2. ⚠️ Dashboard - Update all currency displays
3. ⚠️ Orders - Update prices and totals
4. ⚠️ Menu - Update price inputs and displays
5. ⚠️ Remove all colored status indicators

### Medium Priority (Visual)
6. ⚠️ Update metric card colors
7. ⚠️ Update button colors (keep black/white)
8. ⚠️ Update icon colors
9. ⚠️ Update badge colors

### Low Priority (Optional)
10. ⚠️ Theme color selection (limit to grayscale)
11. ⚠️ PDF/QR updates

## Testing Checklist

### Currency Display
- [ ] Dashboard shows ₦ symbol
- [ ] Orders show ₦ for totals
- [ ] Menu items show ₦ for prices
- [ ] Price input has ₦ prefix
- [ ] Large numbers format correctly (₦1,234,567.89)
- [ ] Small screens display properly

### Color Scheme
- [ ] No blue colors visible
- [ ] No green colors visible
- [ ] No orange colors visible
- [ ] No red colors visible (except errors)
- [ ] Only black/white/gray used
- [ ] Status indicators use grayscale
- [ ] Icons are black or white
- [ ] Buttons are black/white

### Responsive Design
- [ ] Currency displays on small screens (< 360px)
- [ ] Currency displays on medium screens (360-600px)
- [ ] Currency displays on large screens (> 600px)
- [ ] No text overflow
- [ ] Proper spacing maintained

## Notes

- Nigerian Naira symbol: ₦ (Unicode: U+20A6)
- Use `intl` package for proper formatting
- Maintain readability with black/white contrast
- Use gray shades for hierarchy
- Keep borders thin (1px) for clean look
- Use elevation sparingly (max 2-4)

## Status

- ✅ Currency formatter created
- ✅ Theme updated to black/white
- ⚠️ Individual screens need updates
- ⚠️ Testing required

**Next Steps:** Update all screens to use CurrencyFormatter and remove colored elements.
