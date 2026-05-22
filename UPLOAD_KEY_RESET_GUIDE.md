# Upload Key Reset Guide

## Current Situation
- ✅ Google Play App Signing is ENABLED
- ❌ Your current keystore doesn't match the upload key
- ✅ You can request an upload key reset

## Option 1: Find Original Upload Key (Try This First)

### Search for keystore with SHA-1: `B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53`

**Check these locations:**
1. Backup folders
2. Other development machines
3. Cloud storage (Google Drive, Dropbox, OneDrive)
4. Email attachments
5. Team members
6. Old project folders

**To verify a keystore matches:**
```bash
keytool -list -v -keystore <path-to-keystore> -alias <alias-name>
```
Look for SHA-1: `B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53`

## Option 2: Request Upload Key Reset

### Steps:

1. **Go to Google Play Console:**
   - Your App → Release → Setup → App Signing
   - Scroll to "Upload key certificate" section
   - Click "Request upload key reset"

2. **Follow the reset process:**
   - Google will guide you through the process
   - You'll need to create a new upload key
   - Google will verify your identity/ownership

3. **After reset is approved:**
   - Create a new keystore for upload key
   - Update your `key.properties` file
   - Build and upload your AAB

### Creating New Upload Key After Reset:

```bash
# Create new keystore
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Update key.properties to point to new keystore
# storeFile=android/app/upload-keystore.jks
# keyAlias=upload
```

## Important Notes:

⚠️ **Upload Key Reset:**
- Requires account owner/admin permissions
- May take time for Google to process
- Once reset, you MUST use the new upload key
- Old upload key will no longer work

✅ **After Reset:**
- You can use a new keystore going forward
- Google will still use the App Signing Key for final APKs
- Your app's signature to users won't change

## Recommendation:

1. **First:** Spend 30-60 minutes searching for the original upload key
2. **If not found:** Request upload key reset
3. **After reset:** Create new upload key and update configuration

## Next Steps:

1. Search for original keystore (SHA-1: B3:F3:37:26:7E:1E:7E:B3:69:83:30:B5:0D:58:4E:BE:36:2A:89:53)
2. If found: Replace `android/app/keystore.jks` and rebuild
3. If not found: Request upload key reset in Google Play Console
4. After reset: Create new upload key and update `key.properties`

