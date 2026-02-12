# GrooveVie Business App - Deployment Guide

## Latest Update: Menu Item Options Support ✅

### What's New in This Version
- **Menu Item Options Display**: Order details now show all selected menu item options
- **Enhanced Order Visibility**: Business owners can see customer selections like size, toppings, etc.
- **Improved Price Breakdown**: Shows base price and option prices separately
- **Better Order Fulfillment**: Complete information for accurate order preparation

## Deployment Steps

### 1. Database Migration (COMPLETED ✅)
The database migration has already been run and includes:
- New `order_item_options` table
- Enhanced `order_details_with_options` view
- Updated security policies
- New calculation functions

### 2. Build Location
The updated executable is located at:
```
groovevie_business\build\windows\x64\runner\Release\groovevie_business.exe
```

### 3. Installation on Other System

#### Option A: Copy Executable Only
1. **Copy the entire Release folder** to your target system:
   ```
   groovevie_business\build\windows\x64\runner\Release\
   ```
2. **Run the executable** directly:
   ```
   groovevie_business.exe
   ```

#### Option B: Create Installer Package
1. **Zip the Release folder** for easy transfer
2. **Extract on target system**
3. **Create desktop shortcut** (optional)

### 4. System Requirements
- **Windows 10/11** (64-bit)
- **Internet connection** (for Supabase database access)
- **Same .env configuration** (if using environment variables)

### 5. Configuration
Ensure the target system has the same database configuration:
- **Supabase URL**: Same as development system
- **Supabase Anon Key**: Same as development system
- **Environment variables**: Copy `.env` file if needed

## Verification Steps

### 1. Test Menu Item Options Display
1. **Create an order** with menu item options in the customer app
2. **Open the business app** on the new system
3. **View order details** and verify options are displayed:
   - Options shown under each menu item
   - Option prices displayed correctly
   - Total calculations include option prices

### 2. Test Order Management
1. **Accept orders** with options
2. **Update order status** through the workflow
3. **Verify all functionality** works as expected

## File Structure for Deployment

```
Release/
├── groovevie_business.exe          # Main executable
├── flutter_windows.dll             # Flutter runtime
├── data/                           # App data and assets
│   ├── icudtl.dat
│   ├── flutter_assets/
│   └── app.so
└── [other supporting files]
```

## Troubleshooting

### Common Issues

#### 1. Database Connection Error
- **Check internet connection**
- **Verify Supabase credentials**
- **Ensure database migration was applied**

#### 2. Options Not Displaying
- **Confirm migration was run successfully**
- **Check if orders have associated options**
- **Verify RLS policies are active**

#### 3. Performance Issues
- **Check system requirements**
- **Ensure adequate RAM (4GB+ recommended)**
- **Close unnecessary applications**

### Debug Steps
1. **Check console output** for error messages
2. **Verify database connectivity**
3. **Test with known orders that have options**

## Version Information

### Current Version Features
- ✅ Complete order management
- ✅ Menu item options display
- ✅ Service booking management
- ✅ Real-time order updates
- ✅ Business analytics
- ✅ QR code generation
- ✅ Theme customization

### Database Schema Version
- **Migration**: `20250123_add_order_item_options.sql`
- **Tables**: All menu item option tables included
- **Views**: `order_details_with_options` available
- **Functions**: `calculate_order_item_total()` available

## Shared Database Architecture

### Important Notes
Since all apps (business, customer, software) share the same database:

1. **Single Migration**: Database changes affect all apps
2. **Backward Compatibility**: Older app versions may not show new features
3. **Coordinated Updates**: Consider updating all apps together
4. **Data Consistency**: All apps see the same data immediately

### Update Recommendations
- **Business App**: Update immediately to see menu item options
- **Customer App**: Already supports menu item options
- **Software App**: May need updates if it displays order details

## Support

### If Issues Occur
1. **Check this deployment guide**
2. **Verify database migration status**
3. **Test with simple orders first**
4. **Contact development team** if problems persist

### Logs and Debugging
- **Console output**: Check for error messages
- **Database logs**: Verify query execution
- **Network connectivity**: Ensure Supabase access

## Success Indicators

### Deployment Successful When:
- ✅ App launches without errors
- ✅ Orders display with menu item options
- ✅ Option prices calculate correctly
- ✅ Order management workflow functions
- ✅ Real-time updates work properly

The updated business app now provides complete visibility into customer orders, including all selected menu item options, ensuring accurate order fulfillment and better customer service.