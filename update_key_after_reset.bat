@echo off
echo ========================================
echo Update key.properties After Reset Approval
echo ========================================
echo.
echo This script will update key.properties to use the new upload keystore.
echo Only run this AFTER Google has approved your upload key reset request.
echo.
echo Have you received approval from Google? (Y/N)
set /p APPROVED="> "

if /i not "%APPROVED%"=="Y" (
    echo.
    echo Please wait for Google's approval before running this script.
    echo Check your email or Google Play Console Inbox for approval notification.
    pause
    exit /b
)

echo.
echo Updating key.properties...
echo.

REM Backup current key.properties
if exist key.properties (
    copy key.properties key.properties.backup
    echo Current key.properties backed up to: key.properties.backup
)

REM Create new key.properties
(
    echo storePassword=E3Graphy7793
    echo keyPassword=E3Graphy7793
    echo keyAlias=upload
    echo storeFile=android/app/upload-keystore.jks
) > key.properties

echo.
echo ✅ key.properties has been updated!
echo.
echo New configuration:
echo - Keystore: android/app/upload-keystore.jks
echo - Alias: upload
echo - Password: E3Graphy7793
echo.
echo Next steps:
echo 1. Run: flutter clean
echo 2. Run: flutter pub get
echo 3. Run: flutter build appbundle --release
echo 4. Upload the AAB to Google Play Console
echo.
pause

