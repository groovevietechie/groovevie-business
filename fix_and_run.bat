@echo off
echo ========================================
echo Flutter Disk Space Fix and Run Script
echo ========================================
echo.

echo Step 1: Cleaning Flutter build cache...
flutter clean
echo.

echo Step 2: Cleaning Flutter pub cache...
echo This may take a moment...
flutter pub cache clean
echo.

echo Step 3: Getting dependencies...
flutter pub get
echo.

echo ========================================
echo Cleanup Complete!
echo ========================================
echo.
echo IMPORTANT: Before running the app:
echo 1. Press Win+R
echo 2. Type: %%temp%%
echo 3. Delete all files in the temp folder
echo 4. Come back and press any key to continue
echo.
pause

echo.
echo Step 4: Running the app on Chrome...
flutter run -d chrome

pause
