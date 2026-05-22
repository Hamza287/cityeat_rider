# RideView Complete Flow Documentation

## 📱 Overview
The `RideView` is the main screen where riders manage active delivery orders. It handles the complete order lifecycle from acceptance to completion.

---

## 🔄 Complete Flow Diagram

```
┌─────────────────────┐
│   Home View         │
│  (Active Order)     │
└──────────┬──────────┘
           │
           │ User clicks "Active Orders"
           │ OR Receives Push Notification
           │
           ▼
┌─────────────────────┐
│   RideView          │
│  (Initialization)   │
└──────────┬──────────┘
           │
           │ [Step 1] GET /rider/v1/order/active
           │ ✅ Loads current order if exists
           │
           ▼
┌─────────────────────────────────┐
│   RideStatus: PENDING           │ ◄─── Order received, not accepted yet
│   Button: "Accept order"        │
│   Status: "On the way to Pickup"│
└──────────┬──────────────────────┘
           │
           │ User clicks "Accept order"
           │ [Step 2] GET /rider/v1/order/request/accept/{orderId}
           │ ✅ Order accepted
           │
           ▼
┌─────────────────────────────────┐
│   RideStatus: ON_WAY            │ ◄─── Navigating to restaurant
│   Button: "I have Arrived"      │
│   Status: "On the way to Pickup"│
│   Target: Restaurant Location   │
│   Map: Shows route to restaurant│
└──────────┬──────────────────────┘
           │
           │ User clicks "I have Arrived"
           │ [Step 3] POST /rider/v1/order/update/status
           │ Body: {"order_id": X, "status": "arrived_at_pickup"}
           │ ✅ Status updated
           │
           ▼
┌─────────────────────────────────┐
│   RideStatus: ARRIVED_AT_PICKUP │ ◄─── At restaurant, picking up
│   Button: "Arrived at Dropoff"  │
│   Status: "On the way to dropoff"│
│   Target: Customer Location     │
│   Map: Shows route to customer │
└──────────┬──────────────────────┘
           │
           │ User clicks "Arrived at Dropoff"
           │ [Step 4] POST /rider/v1/order/update/status
           │ Body: {"order_id": X, "status": "arrived_at_dropoff"}
           │ ✅ Status updated
           │
           ▼
┌─────────────────────────────────┐
│   Verification Dialog            │ ◄─── Enter OTP from customer
│   "Please enter verification code"│
└──────────┬──────────────────────┘
           │
           │ User enters correct OTP
           │
           ▼
┌─────────────────────────────────┐
│   RideStatus: COMPLETE          │
│   [Step 5] POST /rider/v1/order/update/status
│   Body: {"order_id": X, "status": "completed"}
│   ✅ Order completed
└──────────┬──────────────────────┘
           │
           ▼
┌─────────────────────────────────┐
│   JobCompletedView              │ ◄─── Shows earnings
│   Displays: Earnings amount      │
└──────────┬──────────────────────┘
           │
           ▼
┌─────────────────────────────────┐
│   HomeView                      │ ◄─── Back to dashboard
└─────────────────────────────────┘
```

---

## 📊 Detailed Step-by-Step Flow

### **STEP 1: View Initialization**

**When RideView Opens:**
- If `order` is passed as parameter → Set `rideStatus = PENDING`
- If no `order` parameter → Call `getCurrentOrderDetail()`

**API Call:**
```http
GET /rider/v1/order/active
Authorization: Bearer {access_token}
```

**Response:**
```json
{
  "success": true,
  "body": {
    "id": 123,
    "order_status": "pending",
    "restaurant": {
      "id": 45,
      "name": "Pizza Palace",
      "address": "123 Main St",
      "latitude": "40.7128",
      "longitude": "-74.0060",
      "phone": "+1234567890",
      "feature_image": "https://..."
    },
    "delivery_address_obj": {
      "address": "456 Oak Ave",
      "lat": 40.7580,
      "lang": -73.9855
    },
    "user": {
      "name": "John Doe",
      "contact_number": "+1987654321",
      "image": "https://..."
    },
    "rider_charges": "15.50",
    "verification_code": "1234"
  }
}
```

**What Happens:**
- ✅ Order data loaded
- ✅ Google Maps initialized
- ✅ Current location fetched
- ✅ Map markers and polyline created
- ✅ Status determined:
  - If `order_status == "pending"` → `RideStatus.pending`
  - If `order_status == "arrived_at_pickup"` → `RideStatus.arrivedAtPickup`
  - Otherwise → `RideStatus.onWay`

---

### **STEP 2: Accept Order (PENDING → ON_WAY)**

**User Action:**
- Clicks "Accept order" button

**API Call:**
```http
GET /rider/v1/order/request/accept/{orderId}
Authorization: Bearer {access_token}
```

**Example:**
```
GET /rider/v1/order/request/accept/123
```

**Response:**
```json
{
  "success": true,
  "message": "Order accepted successfully"
}
```

**What Happens:**
- ✅ `rideStatus = RideStatus.onWay`
- ✅ `statusText = "On the way to Pickup..."`
- ✅ `buttonText = "I have Arrived"`
- ✅ `callButtonText = "Call Restaurant"`
- ✅ Navigation target set to restaurant location
- ✅ Map updated with route to restaurant
- ✅ `getCurrentOrderDetail()` called to refresh order data

**UI Changes:**
- Map shows route from rider location to restaurant
- Distance calculated and displayed
- Directions button enabled
- Call/Message buttons show restaurant contact

---

### **STEP 3: Arrive at Pickup (ON_WAY → ARRIVED_AT_PICKUP)**

**User Action:**
- Clicks "I have Arrived" button when at restaurant

**API Call:**
```http
POST /rider/v1/order/update/status
Authorization: Bearer {access_token}
Content-Type: application/json

Body:
{
  "order_id": 123,
  "status": "arrived_at_pickup"
}
```

**Response:**
```json
{
  "success": true,
  "body": {
    "id": 123,
    "order_status": "arrived_at_pickup",
    ...
  }
}
```

**What Happens:**
- ✅ `rideStatus = RideStatus.arrivedAtPickup`
- ✅ `statusText = "On the way to dropoff..."`
- ✅ `buttonText = "Arrived at Dropoff"`
- ✅ `callButtonText = "Call Receiver"`
- ✅ Navigation target changed to customer location
- ✅ Map updated with route to customer
- ✅ Markers updated (restaurant → customer)

**UI Changes:**
- Map shows route from restaurant to customer
- Address changes from restaurant to customer address
- Profile image changes from restaurant to customer
- Call/Message buttons now show customer contact

---

### **STEP 4: Arrive at Dropoff (ARRIVED_AT_PICKUP → ARRIVED_AT_DROPOFF)**

**User Action:**
- Clicks "Arrived at Dropoff" button when at customer location

**API Call:**
```http
POST /rider/v1/order/update/status
Authorization: Bearer {access_token}
Content-Type: application/json

Body:
{
  "order_id": 123,
  "status": "arrived_at_dropoff"
}
```

**Response:**
```json
{
  "success": true,
  "body": {
    "id": 123,
    "order_status": "arrived_at_dropoff",
    ...
  }
}
```

**What Happens:**
- ✅ `rideStatus = RideStatus.arrivedAtDropDown`
- ✅ Verification dialog automatically shown
- ✅ User must enter OTP from customer

---

### **STEP 5: Verify & Complete (ARRIVED_AT_DROPOFF → COMPLETE)**

**User Action:**
- Enters verification code (OTP) from customer
- Clicks verify/submit

**Verification Dialog:**
- Shows input field for 4-digit code
- Validates against `order.verificationCode`

**API Call (After Verification):**
```http
POST /rider/v1/order/update/status
Authorization: Bearer {access_token}
Content-Type: application/json

Body:
{
  "order_id": 123,
  "status": "completed"
}
```

**Response:**
```json
{
  "success": true,
  "body": {
    "id": 123,
    "order_status": "completed",
    "rider_charges": "15.50",
    ...
  }
}
```

**What Happens:**
- ✅ `rideStatus = RideStatus.complete`
- ✅ Navigate to `JobCompletedView` with earnings
- ✅ Earnings displayed: `order.riderCharges`

**Navigation:**
```dart
_navService.replaceWithJobCompletedView(
  earnings: (order?.riderCharges ?? '5.0').toString(),
);
```

---

## 🗺️ Map & Navigation Features

### **Map Display:**
- **Top Half:** Google Maps showing route
- **Markers:**
  - Marker 1: Rider's current position (blue)
  - Marker 2: Target location (restaurant or customer)
- **Polyline:** Route line between rider and target

### **Navigation Features:**
1. **Directions Button:**
   - Opens bottom sheet with navigation options
   - Options: Google Maps, Apple Maps, Waze
   - Passes target coordinates

2. **Distance Calculation:**
   - Calculates distance between restaurant and customer
   - Displays in kilometers
   - Uses Haversine formula

3. **Real-time Updates:**
   - Current location tracked
   - Map updates as rider moves
   - Route recalculated if needed

---

## 📞 Communication Features

### **Call Button:**
- **When `onWay` or `pending`:** Calls restaurant
- **When `arrivedAtPickup`:** Calls customer
- Uses `url_launcher` to open phone dialer

### **Message Button:**
- Opens SMS app with recipient number
- Pre-filled message (optional)
- **When `onWay`:** Messages restaurant
- **When `arrivedAtPickup`:** Messages customer

---

## 🎯 Ride Status Enum

```dart
enum RideStatus {
  pending,           // Order received, not accepted
  onWay,             // Accepted, going to restaurant
  arrivedAtPickup,   // At restaurant, going to customer
  arrivedAtDropDown, // At customer location
  complete,          // Order completed
}
```

---

## 📡 Complete API Summary

| Step | API Endpoint | Method | Purpose | Request Body | Response |
|------|-------------|--------|---------|--------------|----------|
| 1 | `/rider/v1/order/active` | GET | Get current active order | Headers: Authorization | CurrentRideResponse |
| 2 | `/rider/v1/order/request/accept/{id}` | GET | Accept order | Headers: Authorization | RequestResponse |
| 3 | `/rider/v1/order/update/status` | POST | Update to arrived_at_pickup | Body: order_id, status | OrderModel |
| 4 | `/rider/v1/order/update/status` | POST | Update to arrived_at_dropoff | Body: order_id, status | OrderModel |
| 5 | `/rider/v1/order/update/status` | POST | Update to completed | Body: order_id, status | OrderModel |

---

## 🔄 Status Flow States

### **State 1: PENDING**
- **Button Text:** "Accept order"
- **Status Text:** "On the way to Pickup..."
- **Target:** Restaurant location
- **Call Button:** "Call Restaurant"
- **Directions:** Disabled
- **View Details:** Hidden

### **State 2: ON_WAY**
- **Button Text:** "I have Arrived"
- **Status Text:** "On the way to Pickup..."
- **Target:** Restaurant location
- **Call Button:** "Call Restaurant"
- **Directions:** Enabled
- **View Details:** Visible (link to order details)

### **State 3: ARRIVED_AT_PICKUP**
- **Button Text:** "Arrived at Dropoff"
- **Status Text:** "On the way to dropoff..."
- **Target:** Customer location
- **Call Button:** "Call Receiver"
- **Directions:** Enabled
- **View Details:** Hidden

### **State 4: ARRIVED_AT_DROPOFF**
- **Button Text:** (Verification dialog shown)
- **Status Text:** "On the way to dropoff..."
- **Target:** Customer location
- **Action:** Enter verification code

### **State 5: COMPLETE**
- **Navigation:** To JobCompletedView
- **Shows:** Earnings amount

---

## 🗺️ Map Initialization Flow

1. **Get Current Location:**
   - Uses `LocationService.getCurrentLocation()`
   - Gets GPS coordinates

2. **Initialize Markers:**
   - Marker 1: Current position
   - Marker 2: Target (restaurant or customer)

3. **Create Polyline:**
   - Draws route line between markers
   - Black color, 2px width

4. **Fit Bounds:**
   - Calculates bounds to show both markers
   - Animates camera to fit both locations

5. **Update on Status Change:**
   - Recalculates when status changes
   - Updates target location
   - Redraws polyline

---

## 📱 UI Components

### **Top Section (Map):**
- Google Maps widget
- Height: 50% of screen
- Shows markers and polyline
- Interactive (zoom, pan)

### **Bottom Section (Order Info):**
- Status text
- Distance display
- Directions button
- Pickup/Dropoff address
- Restaurant/Customer profile
- Message & Call buttons
- Action button (Accept/Arrived/Complete)
- View Details link (when onWay)

---

## 🔐 Verification Process

**When rider arrives at dropoff:**
1. Dialog automatically appears
2. Title: "Verify Delivery"
3. Description: "Please enter the verification code from the customer"
4. Input: 4-digit OTP field
5. Validation: Checks against `order.verificationCode`
6. On success: Completes order
7. On failure: Shows error, allows retry

---

## ⚠️ Error Handling

### **Accept Order Fails:**
- Shows error dialog
- Navigates back to HomeView
- Order remains available for other riders

### **Status Update Fails:**
- Shows error dialog
- Allows retry
- Order status remains unchanged

### **No Active Order:**
- Shows error dialog
- Navigates to HomeView

---

## 🔄 Alternative Flows

### **If Order Already Accepted:**
- View loads with `RideStatus.onWay`
- Map shows route to restaurant
- Rider can continue from where they left off

### **If Already at Pickup:**
- View loads with `RideStatus.arrivedAtPickup`
- Map shows route to customer
- Rider can continue to customer

### **View Details:**
- Click "View Details" link (when onWay)
- Navigates to `SpecificOrderView`
- Shows full order information
- Can return to RideView

---

## 📊 Data Flow

```
OrderModel (from API)
    ↓
RideViewModel
    ↓
RideView (UI)
    ↓
User Actions
    ↓
API Calls
    ↓
Status Updates
    ↓
UI Refresh
```

---

## 🎯 Key Features

1. **Real-time Location Tracking**
2. **Google Maps Integration**
3. **Route Visualization**
4. **Status Management**
5. **OTP Verification**
6. **Communication (Call/SMS)**
7. **Navigation Integration**
8. **Distance Calculation**
9. **Earnings Tracking**

---

## 📝 Status Values Sent to Backend

| Status | Value | When Used |
|--------|-------|-----------|
| `arrived_at_pickup` | String | When rider arrives at restaurant |
| `arrived_at_dropoff` | String | When rider arrives at customer |
| `completed` | String | When order is completed |

---

**End of Documentation**

