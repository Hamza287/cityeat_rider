@echo off
setlocal

echo ========================================
echo Verify Keystore Fingerprint
echo ========================================
echo.

if "%~1"=="" (
    echo Usage: verify_keystore_fingerprint.bat [PATH_TO_KEYSTORE] [PASSWORD] [ALIAS]
    echo.
    echo Example: verify_keystore_fingerprint.bat android\app\upload-keystore.jks YOUR_PASSWORD upload
    echo.
    pause
    exit /b
)

set KEYSTORE_PATH=%~1
set STORE_PASS=%~2
set KEY_ALIAS=%~3

if "%KEY_ALIAS%"=="" set KEY_ALIAS=upload

echo Checking keystore: %KEYSTORE_PATH%
echo.

if not exist "%KEYSTORE_PATH%" (
    echo ERROR: Keystore file not found: %KEYSTORE_PATH%
    pause
    exit /b
)

echo Extracting SHA-1 fingerprint...
echo.

if "%STORE_PASS%"=="" (
    keytool -list -v -keystore "%KEYSTORE_PATH%" -alias %KEY_ALIAS% | findstr "SHA1"
) else (
    keytool -list -v -keystore "%KEYSTORE_PATH%" -alias %KEY_ALIAS% -storepass %STORE_PASS% 2>nul | findstr "SHA1"
)

pause
