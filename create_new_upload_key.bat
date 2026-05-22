@echo off
echo ========================================
echo Creating New Upload Key Keystore
echo ========================================
echo.
echo This script will create a new keystore for your upload key.
echo Use this AFTER Google approves your upload key reset request.
echo.
pause

echo.
echo Creating new upload key keystore...
echo.
echo You will be prompted to enter:
echo - Keystore password (use: E3Graphy7793 or create a new one)
echo - Key password (same as keystore password)
echo - Your name and organization details
echo.

keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

echo.
echo ========================================
echo Keystore Created!
echo ========================================
echo.
echo Next steps:
echo 1. Extract the certificate: Run extract_upload_certificate.bat
echo 2. Upload the certificate to Google Play Console
echo 3. Update key.properties to use the new keystore
echo.
pause

