# Android 15 (API 35) Fixes Applied

## Issues Fixed:

### 1. ✅ Edge-to-Edge Display Support
- **Problem**: Apps targeting SDK 35 display edge-to-edge by default, requiring proper inset handling
- **Solution**: 
  - Updated `MainActivity.kt` to enable edge-to-edge using `WindowCompat.setDecorFitsSystemWindows()`
  - Updated `styles.xml` and `styles.xml` (night) to include `windowLayoutInDisplayCutoutMode`
  - Added `androidx.core:core-ktx` dependency

### 2. ✅ Deprecated APIs Warning
- **Problem**: Using deprecated window APIs (`setStatusBarColor`, `setNavigationBarColor`, etc.)
- **Solution**: 
  - Enabled edge-to-edge properly which reduces reliance on deprecated APIs
  - Note: Some deprecated API usage comes from Flutter's embedding layer, which will be updated in future Flutter versions

### 3. ✅ 16 KB Memory Page Size Support
- **Problem**: Native libraries not aligned for 16 KB page sizes
- **Solution**: 
  - Already enabled in `gradle.properties`: `android.experimental.enable16KbPageSizeSupport=true`
  - Added NDK ABI filters in `build.gradle` to ensure proper native library compilation
  - Native libraries will be recompiled with 16 KB alignment when building the AAB

## Files Modified:

1. **android/app/src/main/kotlin/com/example/rider/MainActivity.kt**
   - Added edge-to-edge support in `onCreate()`

2. **android/app/src/main/res/values/styles.xml**
   - Added `windowLayoutInDisplayCutoutMode` for edge-to-edge

3. **android/app/src/main/res/values-night/styles.xml**
   - Added `windowLayoutInDisplayCutoutMode` for edge-to-edge (dark mode)

4. **android/app/build.gradle**
   - Added NDK ABI filters for 16 KB support
   - Added `androidx.core:core-ktx` dependency

## Next Steps:

1. **Build the AAB**:
   ```bash
   flutter clean
   flutter pub get
   flutter build appbundle --release
   ```

2. **Test on Android 15 device** (if available) to verify edge-to-edge display

3. **Upload to Google Play Console**:
   - The warnings should be reduced or eliminated
   - 16 KB support will be enabled in the new build

## Notes:

- The deprecated API warnings from Flutter's embedding layer may still appear until Flutter updates its Android embedding
- Edge-to-edge is now properly configured, which should resolve most display issues
- 16 KB support is enabled and native libraries will be properly aligned in the new build

