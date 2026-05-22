# Step-by-Step: Request Upload Key Reset

## Step 1: Request Reset in Google Play Console

1. Go to: https://play.google.com/console
2. Select your app: **City Eats | Rider**
3. Navigate to: **Release** → **Setup** → **App Signing**
4. Scroll down to **"Upload key certificate"** section
5. Click **"Request upload key reset"** button
6. Follow Google's instructions:
   - You may need to verify your identity
   - Google will review your request (usually takes 24-48 hours)
   - You'll receive an email when approved

## Step 2: After Reset is Approved

Once Google approves the reset:
1. You'll receive an email notification
2. Go back to: **Release** → **Setup** → **App Signing**
3. You'll see instructions to upload your new upload key certificate
4. Run the script: `create_new_upload_key.bat` (I'll create this for you)
5. Upload the certificate to Google Play Console
6. Update your `key.properties` file
7. Build and upload your AAB

## What Happens Next

- ✅ You'll create a new upload key keystore
- ✅ Google will accept your new upload key
- ✅ You can build and upload with the new keystore
- ✅ Google will still use the App Signing Key for final APKs (users won't notice any change)

## Important Notes

⚠️ **You need account owner/admin permissions** to request the reset
⚠️ **The reset process takes 24-48 hours** for Google to review
⚠️ **After reset, you MUST use the new upload key** - old one won't work

