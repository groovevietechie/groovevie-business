# Fix: Disk Space Error During Flutter Compilation

## Error Message
```
FileSystemException: writeFrom failed, path = 'C:\Users\USER\AppData\Local\Temp\flutter_tools...'
(OS Error: There is not enough space on the disk., errno = 112)
```

## Quick Fixes

### Option 1: Clean Flutter Build Cache (Recommended)
```bash
# Clean the project build cache
flutter clean

# Clear Flutter's global cache
flutter pub cache clean

# Rebuild
flutter pub get
```

### Option 2: Clean Windows Temp Folder
1. Press `Win + R`
2. Type `%temp%` and press Enter
3. Select all files (Ctrl + A)
4. Delete (Shift + Delete for permanent deletion)
5. Skip any files that are in use

### Option 3: Disk Cleanup Tool
1. Press `Win + S`
2. Search for "Disk Cleanup"
3. Select your C: drive
4. Check:
   - Temporary files
   - Temporary Internet Files
   - Recycle Bin
   - Thumbnails
5. Click "Clean up system files"
6. Run cleanup

### Option 4: Free Up Space
- Empty Recycle Bin
- Uninstall unused programs
- Delete large files you don't need
- Move files to external drive

### Option 5: Change Flutter Temp Directory
Create a `.flutter` file in your project root:
```
FLUTTER_STORAGE_BASE_URL=D:\flutter_temp
```
(Replace D: with a drive that has more space)

## After Cleaning

Run these commands:
```bash
# Clean the project
flutter clean

# Get dependencies
flutter pub get

# Run the app
flutter run -d chrome
```

## Check Available Space

```bash
# PowerShell command to check disk space
Get-PSDrive C | Select-Object Used,Free
```

You should have at least 2-3 GB free for Flutter compilation.

## Prevention

Regularly run:
```bash
flutter clean
```

This removes build artifacts and frees up space.
