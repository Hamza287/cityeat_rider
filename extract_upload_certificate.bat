@echo off
echo ========================================
echo Extracting Upload Key Certificate
echo ========================================
echo.
echo This will extract the certificate from your new upload keystore.
echo You'll need to upload this certificate to Google Play Console.
echo.

if not exist "android\app\upload-keystore.jks" (
    echo [ERROR] Upload keystore not found!
    echo Please run create_new_upload_key.bat first.
    pause
    exit /b 1
)

echo Extracting certificate...
echo Enter keystore password when prompted.
echo.

keytool -export -rfc -keystore android\app\upload-keystore.jks -alias upload -file android\app\upload_certificate.pem

echo.
echo ========================================
echo Certificate Extracted!
echo ========================================
echo.
echo Certificate file: android\app\upload_certificate.pem
echo.
echo Next steps:
echo 1. Open the certificate file: android\app\upload_certificate.pem
echo 2. Copy the entire contents (including BEGIN and END lines)
echo 3. Go to Google Play Console - App Signing - Upload key certificate
echo 4. Paste the certificate and submit
echo.
echo Opening certificate file...
notepad android\app\upload_certificate.pem

pause

