@echo off
echo ========================================
echo Building Release AAB with Signing
echo ========================================
echo.

echo Step 1: Cleaning previous builds...
call flutter clean

echo.
echo Step 2: Getting dependencies...
call flutter pub get

echo.
echo Step 3: Building release bundle...
echo This will use android\key.properties and android\app\upload-keystore.jks
call flutter build appbundle --release

echo.
echo ========================================
echo Build Complete!
echo ========================================
echo.
echo AAB location: build\app\outputs\bundle\release\app-release.aab
echo.
echo Next steps:
echo 1. Verify the AAB is signed correctly
echo 2. Upload to Google Play Console
echo.
pause
