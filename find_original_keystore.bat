@echo off
echo ========================================
echo Searching for Original Keystore
echo ========================================
echo.
echo Looking for keystore files with SHA-1: B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53
echo.

REM Search for .jks, .keystore files in common locations
echo Searching in current directory and subdirectories...
echo.

REM Check current keystore first
echo Checking current keystore: android\app\keystore.jks
if exist android\app\keystore.jks (
    echo Found keystore.jks - checking fingerprint...
    keytool -list -v -keystore android\app\keystore.jks -storepass E3Graphy7793 2>nul | findstr "SHA1"
    echo.
)

REM Check for other common keystore names
echo Checking for other keystore files...
dir /s /b *.jks 2>nul
dir /s /b *.keystore 2>nul

echo.
echo ========================================
echo Instructions:
echo ========================================
echo 1. If you find a keystore file, verify its SHA-1 fingerprint:
echo    keytool -list -v -keystore PATH_TO_KEYSTORE -storepass YOUR_PASSWORD
echo.
echo 2. If the SHA-1 matches: B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53
echo    That's your original keystore!
echo.
echo 3. Replace android\app\keystore.jks with the original keystore
echo    and update key.properties if needed.
echo.
pause

