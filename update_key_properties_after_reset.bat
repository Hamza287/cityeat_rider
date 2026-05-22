@echo off
echo ========================================
echo Updating key.properties for New Upload Key
echo ========================================
echo.
echo This will update your key.properties to use the new upload keystore.
echo.

if not exist "android\app\upload-keystore.jks" (
    echo [ERROR] Upload keystore not found!
    echo Please run create_new_upload_key.bat first.
    pause
    exit /b 1
)

echo Current key.properties will be backed up to key.properties.backup
copy key.properties key.properties.backup >nul

(
echo storePassword=E3Graphy7793
echo keyPassword=E3Graphy7793
echo keyAlias=upload
echo storeFile=android/app/upload-keystore.jks
) > key.properties

echo.
echo ========================================
echo key.properties Updated!
echo ========================================
echo.
echo Old file backed up to: key.properties.backup
echo New configuration:
echo   - Keystore: android/app/upload-keystore.jks
echo   - Alias: upload
echo   - Password: E3Graphy7793
echo.
echo You can now build your AAB with: build_release.bat
echo.
pause

