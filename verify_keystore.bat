@echo off
echo ========================================
echo Keystore Verification Script
echo ========================================
echo.

echo Checking keystore file...
if exist "android\app\upload-keystore.jks" (
    echo [OK] Keystore file found at: android\app\upload-keystore.jks
    echo.
    echo Getting keystore fingerprint...
    echo Please enter the keystore password from android\key.properties when prompted.
    echo.
    keytool -list -v -keystore android\app\upload-keystore.jks -alias upload
) else (
    echo [ERROR] Keystore file not found at: android\app\upload-keystore.jks
    echo Please ensure the keystore file exists.
)

pause
