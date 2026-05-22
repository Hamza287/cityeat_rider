# Complete Signup Flow Navigation & API Documentation

## 📱 Navigation Flow Diagram

```
┌─────────────────┐
│  Authentication │
│      View       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Signup View   │ ◄─── User fills registration form
└────────┬────────┘
         │
         │ [Step 1] API: POST /rider/v1/register
         │ ✅ Success: Account created, access token saved
         │
         ▼
┌─────────────────────────┐
│ Account Created Dialog  │ ◄─── Shows success message
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────┐
│ Email Verification View │ ◄─── OTP sent automatically on signup
└────────┬────────────────┘
         │
         │ [Step 2] API: POST /rider/v1/resend_otp (if resend clicked)
         │ [Step 3] API: POST /rider/v1/verify_otp
         │ ✅ Success: Email verified, user profile updated
         │
         ▼
┌──────────────────────────┐
│ Upload Vehicle Details  │ ◄─── Vehicle information & documents
│        View              │
└────────┬─────────────────┘
         │
         │ [Step 4] API: GET /rider/v1/vehicle_types (loads on view init)
         │ [Step 5] API: POST /rider/v1/vehicle/add
         │ ✅ Success: Vehicle added to profile
         │
         ▼
┌──────────────────────────┐
│ Identity Verification   │ ◄─── License/DL information
│        View              │
└────────┬─────────────────┘
         │
         │ [Step 6] API: POST /rider/v1/license/add
         │ ✅ Success: License added to profile
         │
         ▼
┌──────────────────────────┐
│    Address View          │ ◄─── Location & address details
└────────┬─────────────────┘
         │
         │ [Step 7] API: POST /rider/v1/address/add
         │ ✅ Success: Address added to profile
         │
         ▼
┌──────────────────────────┐
│    Approval View         │ ◄─── Waiting for admin approval
└──────────────────────────┘
         │
         │ (User waits for admin to verify documents)
         │ (App checks user profile status periodically)
         │
         ▼
┌──────────────────────────┐
│      Home View           │ ◄─── Main dashboard (after approval)
└──────────────────────────┘
```

---

## 🔄 Detailed Step-by-Step Flow

### **STEP 1: Signup View → Account Registration**

**Navigation:**
- **From:** `AuthenticationView` → User clicks "Sign Up"
- **To:** `SignupView`
- **Route:** `/signup-view`

**User Actions:**
1. Fill form fields:
   - First Name
   - Last Name
   - Email
   - Phone Number
   - Password
   - Confirm Password
2. Accept Terms & Conditions
3. Click "Create My Account" button

**Validation:**
- All fields are required
- Email format validation
- Phone number validation
- Password validation (min length, etc.)
- Password match validation

**API Call:**

```http
POST /rider/v1/register
Content-Type: application/json

Query Parameters:
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john.doe@example.com",
  "contact_number": "+92345890876",
  "password": "SecurePassword123"
}
```

**Response:**
```json
{
  "success": true,
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9...",
  "auth_response_model": {
    "user": {
      "id": 270,
      "name": "John Doe",
      "email": "john.doe@example.com",
      "verified": 0  // 0 = not verified, 1 = verified
    }
  }
}
```

**What Happens:**
- ✅ Access token saved to `LocalStorageService`
- ✅ User profile fetched automatically via `AuthService._getUserProfile()`
- ✅ FCM token update initiated (if notification permission granted)
- ✅ Success dialog shown: "Account Created Successfully!"
- ✅ Navigate to `EmailVerificationView`

**Additional API Calls (Automatic):**
- `GET /v1/getUser` - Fetches user profile after signup
- `POST /customer/v1/update/fcm` - Updates FCM token (if permission granted)

---

### **STEP 2: Email Verification View → OTP Verification**

**Navigation:**
- **From:** `SignupView` (after successful registration)
- **To:** `EmailVerificationView`
- **Route:** `/email-verification-view`
- **Parameters:** `email: string`, `isRoutedFromForgotView: bool = false`

**User Actions:**
1. View OTP input field (4 digits)
2. Enter OTP received via email
3. Click "Verify Account" button
4. (Optional) Click "Resend" if OTP not received (after 120 seconds)

**Timer:**
- 120-second countdown timer
- "Resend" button enabled when timer reaches 0

**API Calls:**

#### **2a. Generate/Resend OTP (Optional)**
```http
POST /rider/v1/resend_otp
Content-Type: application/json

Body:
{
  "email": "john.doe@example.com"
}
```

**Response:**
```json
{
  "success": true,
  "message": "OTP sent successfully"
}
```

#### **2b. Verify OTP (Required)**
```http
POST /rider/v1/verify_otp
Content-Type: application/json

Body:
{
  "email": "john.doe@example.com",
  "code": "1234"
}
```

**Response:**
```json
{
  "success": true,
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9...",
  "auth_response_model": {
    "user": {
      "id": 270,
      "name": "John Doe",
      "email": "john.doe@example.com",
      "verified": 1  // Now verified
    }
  }
}
```

**What Happens:**
- ✅ Access token updated
- ✅ User profile updated (`verified = 1`)
- ✅ Navigate to `UploadVehicleDetailsView` (clears navigation stack)

**Error Handling:**
- Invalid OTP → Error dialog shown
- Expired OTP → Error dialog shown
- Network error → Error dialog shown

---

### **STEP 3: Upload Vehicle Details View → Vehicle Information**

**Navigation:**
- **From:** `EmailVerificationView` (after OTP verification)
- **To:** `UploadVehicleDetailsView`
- **Route:** `/upload-vehicle-details-view`

**User Actions:**
1. Select Vehicle Type (dropdown)
2. Fill vehicle details:
   - Make (e.g., "Honda")
   - Model (e.g., "Civic")
   - Year (e.g., "2020")
   - License Plate
   - Vehicle Color
3. Upload vehicle images:
   - V5 Document (PDF/Image)
   - MOT Document (PDF/Image)
   - Insurance Document (PDF/Image)
   - (Optional) Left Side Image
   - (Optional) Right Side Image
4. Click "Continue" button

**API Calls:**

#### **3a. Get Vehicle Types (On View Init)**
```http
GET /rider/v1/vehicle_types
Authorization: Bearer {access_token}
```

**Response:**
```json
{
  "success": true,
  "body": [
    {
      "id": 1,
      "name": "Motorcycle",
      "icon": "https://..."
    },
    {
      "id": 2,
      "name": "Car",
      "icon": "https://..."
    },
    {
      "id": 3,
      "name": "Bicycle",
      "icon": "https://..."
    }
  ]
}
```

#### **3b. Add Vehicle Details**
```http
POST /rider/v1/vehicle/add
Authorization: Bearer {access_token}
Content-Type: multipart/form-data

Form Data:
{
  "v5": File (multipart file),
  "mot": File (multipart file),
  "document": File (multipart file - insurance),
  "license_plate": "ABC-123",
  "make": "Honda",
  "model": "Civic",
  "year": 2020,
  "color": "Red"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Vehicle added successfully"
}
```

**What Happens:**
- ✅ Vehicle details saved to user profile
- ✅ User profile updated (`isVehicleAdded = 1`)
- ✅ Navigate to `IdentityVerificationView`

**Error Handling:**
- Validation errors → Error dialog
- File upload errors → Error dialog
- Network errors → Error dialog

---

### **STEP 4: Identity Verification View → License Information**

**Navigation:**
- **From:** `UploadVehicleDetailsView` (after vehicle added)
- **To:** `IdentityVerificationView`
- **Route:** `/identity-verification-view`
- **Parameters:** `document: Document?` (optional, for editing)

**User Actions:**
1. Fill license details:
   - License Number
   - Issue Date
   - Expiry Date
   - Issuing State
2. Upload license images:
   - Front Image (Photo of license front)
   - Back Image (Photo of license back)
3. Click "Continue" button

**API Call:**

```http
POST /rider/v1/license/add
Authorization: Bearer {access_token}
Content-Type: multipart/form-data

Form Data:
{
  "front_image": File (multipart file),
  "back_image": File (multipart file),
  "issue_date": "2020-01-15",
  "expiry_date": "2025-01-15",
  "issuing_state": "California",
  "license_no": "DL123456789"
}
```

**Response:**
```json
{
  "success": true,
  "message": "License added successfully"
}
```

**What Happens:**
- ✅ License details saved to user profile
- ✅ User profile updated (`isLicenseAdded = 1`)
- ✅ Navigate to `AddressView`

**Error Handling:**
- Invalid dates → Error dialog
- Missing images → Error dialog
- Network errors → Error dialog

---

### **STEP 5: Address View → Location & Address**

**Navigation:**
- **From:** `IdentityVerificationView` (after license added)
- **To:** `AddressView`
- **Route:** `/address-view`

**User Actions:**
1. Get current location (GPS) - Click "Get Current Location" button
2. Fill address details:
   - Street
   - Building/Apartment Number
   - City
   - State
   - Zip Code
3. (Optional) Select location on map
4. Click "Continue" button

**Location Service:**
- Uses `Geolocator` package
- Requests location permissions
- Gets GPS coordinates (lat, lng)

**API Call:**

```http
POST /rider/v1/address/add
Authorization: Bearer {access_token}
Content-Type: application/json

Body:
{
  "street": "123 Main Street",
  "building": "Apt 4B",
  "city": "New York",
  "state": "NY",
  "zip_code": "10001",
  "lat": 40.7128,
  "lang": -74.0060
}
```

**Response:**
```json
{
  "success": true,
  "message": "Address added successfully"
}
```

**What Happens:**
- ✅ Address saved to user profile
- ✅ User profile updated (`isAddressAdded = 1`)
- ✅ Navigate to `ApprovalView` (clears navigation stack)

**Error Handling:**
- Location permission denied → Error dialog
- Invalid address → Error dialog
- Network errors → Error dialog

---

### **STEP 6: Approval View → Waiting for Admin Approval**

**Navigation:**
- **From:** `AddressView` (after address added)
- **To:** `ApprovalView`
- **Route:** `/approval-view`

**User Actions:**
- User sees waiting screen
- Cannot proceed until admin approves
- App periodically checks user profile status

**What Happens:**
- ✅ User profile shows `isDocumentsVerified = 0` (pending)
- ✅ User waits for admin to verify:
  - Vehicle documents
  - License documents
  - Address information
- ✅ Once approved, `isDocumentsVerified = 1`
- ✅ User can then access `HomeView`

**Status Check:**
- App checks user profile on app startup
- If `isDocumentsVerified == 1` → Navigate to `HomeView`
- If `isDocumentsVerified == 0` → Stay on `ApprovalView`

---

## 📊 Complete API Summary

| Step | API Endpoint | Method | Purpose | Request Body | Response |
|------|-------------|--------|---------|--------------|----------|
| 1 | `/rider/v1/register` | POST | Create account | Query params: first_name, last_name, email, contact_number, password | AuthResponse with access_token |
| 1a | `/v1/getUser` | GET | Get user profile | Headers: Authorization | ProfileResponse |
| 1b | `/customer/v1/update/fcm` | POST | Update FCM token | Body: device_id, fcm_token | BaseResponse |
| 2a | `/rider/v1/resend_otp` | POST | Resend OTP | Body: email | RequestResponse |
| 2b | `/rider/v1/verify_otp` | POST | Verify OTP | Body: email, code | AuthResponse |
| 3a | `/rider/v1/vehicle_types` | GET | Get vehicle types | Headers: Authorization | VehicleTypeResponse |
| 3b | `/rider/v1/vehicle/add` | POST | Add vehicle | Multipart: v5, mot, document, license_plate, make, model, year, color | RequestResponse |
| 4 | `/rider/v1/license/add` | POST | Add license | Multipart: front_image, back_image, issue_date, expiry_date, issuing_state, license_no | RequestResponse |
| 5 | `/rider/v1/address/add` | POST | Add address | Body: street, building, city, state, zip_code, lat, lang | RequestResponse |

---

## 🔐 Authentication Flow

All API calls after Step 1 require authentication:

```http
Authorization: Bearer {access_token}
```

The access token is:
- Received in Step 1 (signup response)
- Stored in `LocalStorageService`
- Automatically added to all subsequent API requests via `TokenInterceptorService`

---

## 📝 Data Models

### SignUpBody
```dart
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john.doe@example.com",
  "contact_number": "+92345890876",
  "password": "SecurePassword123"
}
```

### VehicleDetails
```dart
{
  "license_plate": "ABC-123",
  "make": "Honda",
  "model": "Civic",
  "year": 2020,
  "color": "Red",
  "v5": File,
  "mot": File,
  "document": File
}
```

### LicenseBody
```dart
{
  "front_image": File,
  "back_image": File,
  "issue_date": "2020-01-15",
  "expiry_date": "2025-01-15",
  "issuing_state": "California",
  "license_no": "DL123456789"
}
```

### Address
```dart
{
  "street": "123 Main Street",
  "building": "Apt 4B",
  "city": "New York",
  "state": "NY",
  "zip_code": "10001",
  "lat": 40.7128,
  "lang": -74.0060
}
```

---

## ⚠️ Error Handling

All API calls handle errors consistently:

1. **Network Errors:**
   - Shows "No Internet" dialog
   - User can retry

2. **Validation Errors:**
   - Shows error dialog with specific message
   - User can correct and retry

3. **Authentication Errors:**
   - Token expired → Logout user
   - Invalid token → Navigate to login

4. **Server Errors:**
   - Shows generic error dialog
   - User can retry

---

## 🎯 Success Criteria

User successfully completes signup when:
- ✅ Account created (Step 1)
- ✅ Email verified (Step 2)
- ✅ Vehicle added (Step 3)
- ✅ License added (Step 4)
- ✅ Address added (Step 5)
- ✅ Admin approval received (Step 6)

After all steps, user can access the `HomeView` and start receiving delivery requests.

---

## 🔄 Alternative Flows

### If User Already Has Account:
- Navigate to `LoginView` from `SignupView`
- Route: `/login-view`

### If User Forgot Password:
- Navigate to `ForgotPasswordView`
- Route: `/forgot-password-view`

### If User Wants to Edit Information:
- Can edit vehicle details later from `MyVehiclesView`
- Can edit license from `MyDocumentsView`
- Can edit address from `EditAddressView`

---

## 📱 Navigation Methods Used

- `replaceWithEmailVerificationView()` - Replaces current route
- `clearStackAndShow()` - Clears navigation stack and shows new route
- `navigateToIdentityVerificationView()` - Pushes new route
- `navigateToAddressView()` - Pushes new route

---

**End of Documentation**

