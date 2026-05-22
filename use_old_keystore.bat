@echo off
setlocal

echo ========================================
echo Replace with Old Keystore
echo ========================================
echo.

if "%~1"=="" (
    echo Usage: use_old_keystore.bat [PATH_TO_OLD_KEYSTORE] [PASSWORD] [ALIAS]
    echo.
    echo Example: use_old_keystore.bat "C:\backup\old_keystore.jks" E3Graphy7793 android
    echo.
    echo Or run without parameters to use interactive mode:
    use_old_keystore.bat
    echo.
    pause
    exit /b
)

set OLD_KEYSTORE=%~1
set STORE_PASS=%~2
set KEY_ALIAS=%~3

if "%STORE_PASS%"=="" set STORE_PASS=E3Graphy7793
if "%KEY_ALIAS%"=="" set KEY_ALIAS=android

echo Step 1: Verifying old keystore fingerprint...
echo.

if not exist "%OLD_KEYSTORE%" (
    echo ERROR: Keystore file not found: %OLD_KEYSTORE%
    pause
    exit /b
)

echo Checking SHA-1 fingerprint...
keytool -list -v -keystore "%OLD_KEYSTORE%" -alias %KEY_ALIAS% -storepass %STORE_PASS% 2>nul | findstr "SHA1"

echo.
echo Expected SHA-1: B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53
echo.
echo Does the SHA-1 match? (Y/N)
set /p MATCH="> "

if /i not "%MATCH%"=="Y" (
    echo ERROR: SHA-1 fingerprint does not match. This is not the correct keystore.
    pause
    exit /b
)

echo.
echo Step 2: Backing up current keystore...
if exist android\app\keystore.jks (
    copy android\app\keystore.jks android\app\keystore.jks.backup
    echo Current keystore backed up to: android\app\keystore.jks.backup
) else (
    echo No existing keystore to backup.
)

echo.
echo Step 3: Copying old keystore to project...
copy "%OLD_KEYSTORE%" android\app\keystore.jks
if errorlevel 1 (
    echo ERROR: Failed to copy keystore file.
    pause
    exit /b
)
echo Old keystore copied successfully!

echo.
echo Step 4: Verifying new keystore in project...
keytool -list -v -keystore android\app\keystore.jks -alias %KEY_ALIAS% -storepass %STORE_PASS% 2>nul | findstr "SHA1"

echo.
echo ========================================
echo SUCCESS! Old keystore is now in place.
echo ========================================
echo.
echo Next steps:
echo 1. Verify key.properties has correct password and alias
echo 2. Run: flutter clean
echo 3. Run: flutter pub get
echo 4. Run: flutter build appbundle --release
echo 5. Upload the AAB to Google Play Console
echo.
pause

