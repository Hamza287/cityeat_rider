# Complete Upload Key Reset Process

## Overview
Your current keystore doesn't match the upload key. Since Google Play App Signing is enabled, you can request an upload key reset.

## Complete Process (Follow in Order)

### Phase 1: Request Reset (Do This First)

1. **Go to Google Play Console:**
   - https://play.google.com/console
   - Select: **City Eats | Rider**
   - Navigate: **Release** → **Setup** → **App Signing**

2. **Request Upload Key Reset:**
   - Scroll to **"Upload key certificate"** section
   - Click **"Request upload key reset"**
   - Follow Google's instructions
   - Submit the request

3. **Wait for Approval:**
   - Google will review (24-48 hours)
   - You'll receive an email when approved
   - ⚠️ **DO NOT proceed to Phase 2 until approved!**

### Phase 2: After Google Approves (Run These Scripts)

**Step 1: Create New Upload Key**
```bash
create_new_upload_key.bat
```
- Creates: `android/app/upload-keystore.jks`
- Alias: `upload`
- Password: `E3Graphy7793` (or enter your own)

**Step 2: Extract Certificate**
```bash
extract_upload_certificate.bat
```
- Creates: `android/app/upload_certificate.pem`
- Opens the file for you to copy

**Step 3: Upload Certificate to Google Play**
- Go back to: **Release** → **Setup** → **App Signing**
- Find **"Upload key certificate"** section
- Upload the certificate from `upload_certificate.pem`
- Copy the entire contents (including BEGIN/END lines)
- Paste and submit

**Step 4: Update Configuration**
```bash
update_key_properties_after_reset.bat
```
- Updates `key.properties` to use new keystore
- Backs up old file to `key.properties.backup`

**Step 5: Build and Upload**
```bash
build_release.bat
```
- Builds signed AAB with new upload key
- Upload to Google Play Console

## Quick Reference

### Files Created:
- ✅ `create_new_upload_key.bat` - Create new keystore
- ✅ `extract_upload_certificate.bat` - Extract certificate
- ✅ `update_key_properties_after_reset.bat` - Update config
- ✅ `build_release.bat` - Build signed AAB

### Expected Timeline:
- **Request Reset:** 5 minutes
- **Google Review:** 24-48 hours
- **After Approval:** 15-30 minutes (run scripts + upload)

## Important Notes

⚠️ **You need owner/admin permissions** to request reset
⚠️ **Wait for Google's approval** before creating new keystore
⚠️ **Backup your old keystore** (just in case)
⚠️ **After reset, old upload key won't work** - must use new one

## Troubleshooting

**"I don't have permission"**
- Ask account owner to grant you access
- Or have owner request the reset

**"Reset request was denied"**
- Contact Google Play Support
- They may need additional verification

**"Certificate upload failed"**
- Make sure you copied the ENTIRE certificate (including BEGIN/END)
- Check that the certificate file is valid
- Try extracting again with `extract_upload_certificate.bat`

## Next Steps

1. **Right Now:** Go to Google Play Console and request upload key reset
2. **Wait:** For Google's approval email (24-48 hours)
3. **After Approval:** Run the scripts in Phase 2 above

