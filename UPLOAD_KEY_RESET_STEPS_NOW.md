# Upload Key Reset - Step by Step Guide

## ✅ You Have Access - Let's Do This!

The certificate file is ready: `android/app/upload_certificate.pem`

## Step 1: Request Upload Key Reset in Google Play Console

1. **Go to Google Play Console:**
   - Navigate to: **Your App** → **Release** → **Setup** → **App Signing**
   - Or direct link: Look for **"App signing"** in the left menu

2. **Find the Upload Key Section:**
   - Scroll down to **"Upload key certificate"** section
   - You should see: **"Request upload key reset"** button
   - Click on it

3. **Upload the Certificate:**
   - Google will ask you to upload a certificate file
   - **File to upload:** `C:\Users\Rimsha\city_eats_rider_app\android\app\upload_certificate.pem`
   - You can either:
     - **Option A:** Upload the file directly
     - **Option B:** Open the file in Notepad, copy all contents, and paste it

4. **Submit the Request:**
   - Review the information
   - Click **"Submit"** or **"Request reset"**
   - Confirm the request

## Step 2: Wait for Google's Approval

- ⏳ **Processing time:** 24-48 hours (usually faster)
- 📧 **Notification:** You'll receive an email when approved
- 📬 **Inbox:** Check Google Play Console Inbox for updates

## Step 3: After Approval - Update Configuration

Once you receive approval notification:

### 3.1 Update `key.properties`

The file needs to point to the new upload keystore:

```properties
storePassword=E3Graphy7793
keyPassword=E3Graphy7793
keyAlias=upload
storeFile=android/app/upload-keystore.jks
```

### 3.2 Build the AAB

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

### 3.3 Upload to Google Play Console

- Go to: **Testing** → **Open testing** → **Create new release**
- Upload: `build/app/outputs/bundle/release/app-release.aab`
- Add release notes
- Review and publish

## Quick Reference

### Certificate File Location:
```
C:\Users\Rimsha\city_eats_rider_app\android\app\upload_certificate.pem
```

### New Upload Keystore:
```
C:\Users\Rimsha\city_eats_rider_app\android\app\upload-keystore.jks
```

### Keystore Details:
- **Alias:** `upload`
- **Password:** `E3Graphy7793`
- **SHA-1:** `8A:36:F1:91:30:54:AB:54:18:8C:FD:6B:A2:BD:E4:B6:CA:2D:B4:FF`

## What Happens After Reset?

1. ✅ Google registers your new upload key
2. ✅ You can sign AABs with the new keystore
3. ✅ Google Play will accept your uploads
4. ✅ Your app signing key (managed by Google) remains unchanged
5. ✅ Existing users are not affected

## Important Notes:

- ⚠️ **Don't update `key.properties` yet** - wait for approval first
- ⚠️ **Don't build AAB yet** - it will still fail until reset is approved
- ✅ **The certificate file is ready** - you can upload it now
- ✅ **New keystore is ready** - will be used after approval

## Need Help?

If you encounter any issues during the reset request:
- Check Google Play Console Help Center
- The reset process is straightforward - just upload the certificate
- Google's support team will review and approve

---

**Next Action:** Go to Google Play Console and click "Request upload key reset" now! 🚀

