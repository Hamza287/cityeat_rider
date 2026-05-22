@echo off
echo ========================================
echo Searching Entire System for Keystore Files
echo ========================================
echo.
echo This will search for .jks and .keystore files on your system.
echo It may take a few minutes...
echo.

REM Search in common locations
echo Searching in common locations...
echo.

REM User's home directory
echo Checking: %USERPROFILE%\Desktop
dir /s /b "%USERPROFILE%\Desktop\*.jks" 2>nul
dir /s /b "%USERPROFILE%\Desktop\*.keystore" 2>nul

echo.
echo Checking: %USERPROFILE%\Documents
dir /s /b "%USERPROFILE%\Documents\*.jks" 2>nul
dir /s /b "%USERPROFILE%\Documents\*.keystore" 2>nul

echo.
echo Checking: %USERPROFILE%\Downloads
dir /s /b "%USERPROFILE%\Downloads\*.jks" 2>nul
dir /s /b "%USERPROFILE%\Downloads\*.keystore" 2>nul

echo.
echo Checking: C:\ (root drive - may take longer)
dir /s /b "C:\*.jks" 2>nul | findstr /v "node_modules" | findstr /v "\.gradle" | findstr /v "build"
dir /s /b "C:\*.keystore" 2>nul | findstr /v "node_modules" | findstr /v "\.gradle" | findstr /v "build"

echo.
echo ========================================
echo Search Complete!
echo ========================================
echo.
echo If you found any keystore files, verify them with:
echo .\verify_keystore_fingerprint.bat "PATH_TO_KEYSTORE" "PASSWORD" "ALIAS"
echo.
pause

