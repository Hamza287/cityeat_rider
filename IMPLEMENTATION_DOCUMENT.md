# Rider App - Feature Implementation Document
## Points 1 & 8: Bank Details & Job Pool System

---

## TABLE OF CONTENTS
1. [Feature 1: Bank Details Integration](#feature-1-bank-details-integration)
2. [Feature 8: Orders/Job Pool System](#feature-8-ordersjob-pool-system)
3. [Technical Architecture](#technical-architecture)
4. [API Integration Details](#api-integration-details)
5. [UI/UX Flow Diagrams](#uiux-flow-diagrams)
6. [Implementation Checklist](#implementation-checklist)

---

## FEATURE 1: BANK DETAILS INTEGRATION

### Overview
Integrate Bank Details API to allow riders to add and manage their bank account information (Bank name, Sort code, and Account number) for receiving payments.

### Navigation Flow
```
Home Screen (Bottom Navigation)
    ↓
My Account (AccountView) - Menu Icon in AppBar
    ↓
Bank Details Screen (NEW) - Add as new menu item in AccountView list
    ↓
Add/Edit Bank Details Form
    ↓
Save → API Call → Success/Error Feedback
```

### Current Implementation Context

**Location in Codebase:**
- **Account Screen:** `lib/ui/views/account/account_view.dart`
- **Account ViewModel:** `lib/ui/views/account/account_viewmodel.dart`
- **API Service:** `lib/services/database_service.dart`
- **Endpoints:** `lib/constants/end_points.dart`

**Current Account Menu Items (from account_viewmodel.dart):**
```dart
List<Map<String, dynamic>> list = [
  {"item": "Vehicle Documents", "icon": Icons.car_crash_outlined},
  {"item": "Driving License", "icon": Icons.file_copy},
  {"item": "Address", "icon": Icons.map},
  {"item": "Order History", "icon": Icons.assignment},
  {"item": "Profile Settings", "icon": Icons.settings},
  {"item": "Customer Support", "icon": Icons.support_agent_outlined},
  {"item": "Terms & Conditions", "icon": Icons.privacy_tip_sharp},
  {"item": "Privacy Policy", "icon": Icons.privacy_tip_sharp},
  {"item": "Delete Account", "icon": Icons.delete},
  {"item": "Logout", "icon": Icons.logout},
];
```

### Implementation Details

#### 1. **Add Bank Details Menu Item**
   - **File:** `lib/ui/views/account/account_viewmodel.dart`
   - **Action:** Insert new item after "Address" (index 2) or before "Order History"
   - **Code:**
   ```dart
   {"item": "Bank Details", "icon": Icons.account_balance},
   ```

#### 2. **Create Bank Details Model**
   - **New File:** `lib/models/bank_details_body.dart`
   - **Structure:**
   ```dart
   class BankDetailsBody {
     String? bankName;
     String? sortCode;
     String? accountNumber;
     
     Map<String, dynamic> toJson() {
       return {
         'bank_name': bankName,
         'sort_code': sortCode,
         'account_number': accountNumber,
       };
     }
   }
   ```

#### 3. **Create Bank Details Response Model**
   - **New File:** `lib/responses/bank_details_response.dart`
   - **Structure:** Similar to other response models in the app

#### 4. **Add API Endpoints**
   - **File:** `lib/constants/end_points.dart`
   - **Add:**
   ```dart
   static const getBankDetails = 'rider/v1/bank/details';
   static const addBankDetails = 'rider/v1/bank/details/add';
   static const updateBankDetails = 'rider/v1/bank/details/update';
   ```

#### 5. **Add API Methods in DatabaseService**
   - **File:** `lib/services/database_service.dart`
   - **Methods to Add:**
   ```dart
   // Get bank details
   Future<BankDetailsResponse> getBankDetails() async {
     final RequestResponse response = 
         await apiServices.get(endPoint: EndPoints.getBankDetails);
     return BankDetailsResponse.fromJson(response.data);
   }
   
   // Add bank details
   Future<BaseResponse> addBankDetails(BankDetailsBody body) async {
     final RequestResponse response = await apiServices.post(
       endPoint: EndPoints.addBankDetails,
       data: body.toJson(),
     );
     return BaseResponse.fromJson(response.data);
   }
   
   // Update bank details
   Future<BaseResponse> updateBankDetails(BankDetailsBody body) async {
     final RequestResponse response = await apiServices.post(
       endPoint: EndPoints.updateBankDetails,
       data: body.toJson(),
     );
     return BaseResponse.fromJson(response.data);
   }
   ```

#### 6. **Create Bank Details View**
   - **New File:** `lib/ui/views/bank_details/bank_details_view.dart`
   - **Features:**
     - Form with 3 text fields: Bank Name, Sort Code, Account Number
     - Validation for all fields
     - Save/Update button
     - Display existing bank details if available
     - Loading indicator during API calls
     - Success/Error snackbars

#### 7. **Create Bank Details ViewModel**
   - **New File:** `lib/ui/views/bank_details/bank_details_viewmodel.dart`
   - **Responsibilities:**
     - Load existing bank details on init
     - Handle form validation
     - Call API to save/update bank details
     - Manage loading states
     - Show success/error messages

#### 8. **Add Navigation Route**
   - **File:** `lib/app/app.router.dart` (Auto-generated from stacked_generator)
   - **Action:** Add route annotation in bank_details_view.dart
   ```dart
   @StackedRoute(page: BankDetailsView)
   ```

#### 9. **Update Account ViewModel Navigation**
   - **File:** `lib/ui/views/account/account_viewmodel.dart`
   - **In `onItemTap` method, add:**
   ```dart
   case 3: // Assuming Bank Details is at index 3
     notVerified
         ? showWaitingDialog()
         : _navigationService.navigateToBankDetailsView();
     break;
   ```

### UI/UX Flow

**Screen 1: My Account**
- User taps menu icon (☰) in Home screen AppBar
- Navigates to AccountView
- Sees list of menu items including "Bank Details"

**Screen 2: Bank Details**
- User taps "Bank Details" menu item
- Navigates to BankDetailsView
- If no bank details exist:
  - Shows empty form with 3 input fields
  - "Save" button at bottom
- If bank details exist:
  - Pre-fills form with existing data
  - "Update" button at bottom

**Screen 3: Form Validation & Submission**
- User enters:
  - Bank Name (required, text input)
  - Sort Code (required, 6 digits, format: XX-XX-XX)
  - Account Number (required, 8-12 digits)
- On Save/Update:
  - Shows loading indicator
  - Calls appropriate API (add/update)
  - On success: Shows success message, navigates back
  - On error: Shows error message, stays on screen

### Validation Rules
- **Bank Name:** Required, minimum 3 characters, alphabetic only
- **Sort Code:** Required, exactly 6 digits, format: XX-XX-XX or XXXXXX
- **Account Number:** Required, 8-12 digits, numeric only

### API Request/Response Format

**Request (POST/PUT):**
```json
{
  "bank_name": "Barclays Bank",
  "sort_code": "20-45-67",
  "account_number": "12345678"
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "Bank details saved successfully",
  "data": {
    "id": 1,
    "bank_name": "Barclays Bank",
    "sort_code": "20-45-67",
    "account_number": "12345678",
    "created_at": "2024-01-15T10:30:00Z"
  }
}
```

**Response (Error):**
```json
{
  "success": false,
  "message": "Invalid sort code format",
  "errors": {
    "sort_code": ["Sort code must be 6 digits"]
  }
}
```

---

## FEATURE 8: ORDERS/JOB POOL SYSTEM

### Overview
Create a job pool system where admin can dispatch orders to a pool, and riders receive real-time notifications with a 60-second timer to accept or reject orders. The pool displays 3 orders at a time in a scrollable banner on the dashboard.

### Navigation Flow
```
Home Screen (Dashboard)
    ↓
Job Pool Banner (NEW) - Horizontal scrollable section
    ↓
User taps on an order card
    ↓
Order Details Dialog with 60-second timer
    ↓
User accepts → Order removed from pool, added to active orders
User rejects → Order returns to pool, API call to reject
Timer expires → Order returns to pool automatically
```

### Current Implementation Context

**Location in Codebase:**
- **Home Screen:** `lib/ui/views/home/home_view.dart`
- **Home ViewModel:** `lib/ui/views/home/home_viewmodel.dart`
- **Notification Service:** `lib/services/notification_service.dart`
- **Order Models:** `lib/responses/order_response.dart`
- **Database Service:** `lib/services/database_service.dart`

**Current Home Screen Structure:**
- AppBar with menu and online/offline toggle
- Active Orders/Requests count card
- Earnings card
- History card
- Ratings card

### Implementation Details

#### 1. **Add Job Pool API Endpoints**
   - **File:** `lib/constants/end_points.dart`
   - **Add:**
   ```dart
   static const getJobPool = 'rider/v1/job/pool';
   static const acceptJobFromPool = 'rider/v1/job/pool/accept';
   static const rejectJobFromPool = 'rider/v1/job/pool/reject';
   ```

#### 2. **Create Job Pool Models**
   - **New File:** `lib/responses/job_pool_response.dart`
   - **Structure:**
   ```dart
   class JobPoolOrder {
     int? id;
     String? pickupAddress;
     String? dropoffAddress;
     double? estimatedEarnings;
     double? distance;
     String? restaurantName;
     DateTime? createdAt;
     // ... other order fields
   }
   
   class JobPoolResponse {
     bool success;
     List<JobPoolOrder> orders;
     String? message;
   }
   ```

#### 3. **Add API Methods in DatabaseService**
   - **File:** `lib/services/database_service.dart`
   - **Methods:**
   ```dart
   // Get job pool orders
   Future<JobPoolResponse> getJobPool() async {
     final RequestResponse response = 
         await apiServices.get(endPoint: EndPoints.getJobPool);
     return JobPoolResponse.fromJson(response.data);
   }
   
   // Accept job from pool
   Future<BaseResponse> acceptJobFromPool(int orderId) async {
     final RequestResponse response = await apiServices.post(
       endPoint: EndPoints.acceptJobFromPool,
       data: {'order_id': orderId},
     );
     return BaseResponse.fromJson(response.data);
   }
   
   // Reject job from pool
   Future<BaseResponse> rejectJobFromPool(int orderId) async {
     final RequestResponse response = await apiServices.post(
       endPoint: EndPoints.rejectJobFromPool,
       data: {'order_id': orderId},
     );
     return BaseResponse.fromJson(response.data);
   }
   ```

#### 4. **Update Notification Service**
   - **File:** `lib/services/notification_service.dart`
   - **Add new notification handler for job pool:**
   ```dart
   // In FirebaseMessaging.onMessage.listen
   if (message.data.containsKey('job_pool')) {
     final jobPoolOrder = JobPoolOrder.fromJson(
       jsonDecode(message.data['job_pool'])
     );
     // Play ringtone
     const alarmAudioPath = "mp3/custom_sound.mp3";
     player.play(AssetSource(alarmAudioPath));
     // Show notification
     showJobPoolNotification(jobPoolOrder);
   }
   ```

#### 5. **Create Job Pool Widget**
   - **New File:** `lib/ui/widgets/job_pool_banner/job_pool_banner.dart`
   - **Features:**
     - Horizontal scrollable ListView
     - Shows 3 cards at a time (viewport)
     - Each card displays:
       - Pickup address
       - Dropoff address
       - Estimated earnings
     - Tap on card opens order details dialog

#### 6. **Create Job Pool Order Card Widget**
   - **New File:** `lib/ui/widgets/job_pool_banner/job_pool_order_card.dart`
   - **Design:**
     - Card with rounded corners
     - 3 columns: Pickup | Dropoff | Est. Earnings
     - Visual indicator for new orders
     - Tap to view details

#### 7. **Create Order Details Dialog with Timer**
   - **New File:** `lib/ui/dialogs/job_pool_order/job_pool_order_dialog.dart`
   - **Features:**
     - Full order details
     - 60-second countdown timer (prominent display)
     - Accept button (green)
     - Reject button (red)
     - Timer expiration handling
     - Auto-dismiss on timer expiry

#### 8. **Create Job Pool Dialog ViewModel**
   - **New File:** `lib/ui/dialogs/job_pool_order/job_pool_order_dialog_viewmodel.dart`
   - **Responsibilities:**
     - Manage 60-second timer countdown
     - Handle accept action
     - Handle reject action
     - Handle timer expiration
     - Call appropriate APIs
     - Update job pool list

#### 9. **Update Home ViewModel**
   - **File:** `lib/ui/views/home/home_viewmodel.dart`
   - **Add:**
   ```dart
   List<JobPoolOrder> jobPoolOrders = [];
   Timer? jobPoolRefreshTimer;
   
   // Load job pool orders
   Future<void> getJobPoolOrders() async {
     setBusy(true);
     final res = await _dbService.getJobPool();
     if (res.success) {
       jobPoolOrders = res.orders;
     }
     setBusy(false);
     rebuildUi();
   }
   
   // Accept job from pool
   Future<void> acceptJobFromPool(int orderId) async {
     final res = await _dbService.acceptJobFromPool(orderId);
     if (res.success) {
       // Remove from pool
       jobPoolOrders.removeWhere((order) => order.id == orderId);
       // Refresh active orders
       await getHomeData();
       rebuildUi();
     }
   }
   
   // Reject job from pool
   Future<void> rejectJobFromPool(int orderId) async {
     final res = await _dbService.rejectJobFromPool(orderId);
     if (res.success) {
       // Order returns to pool (will be refreshed)
       await getJobPoolOrders();
     }
   }
   
   // Setup periodic refresh (every 10 seconds)
   void setupJobPoolRefresh() {
     jobPoolRefreshTimer = Timer.periodic(
       Duration(seconds: 10),
       (_) => getJobPoolOrders(),
     );
   }
   
   @override
   void dispose() {
     jobPoolRefreshTimer?.cancel();
     super.dispose();
   }
   ```

#### 10. **Update Home View**
   - **File:** `lib/ui/views/home/home_view.dart`
   - **Add Job Pool Banner section:**
   ```dart
   // After earnings card, before history section
   if (viewModel.jobPoolOrders.isNotEmpty)
     JobPoolBanner(
       orders: viewModel.jobPoolOrders,
       onOrderTap: (order) {
         viewModel.showJobPoolOrderDialog(order);
       },
     ),
   ```

#### 11. **Add Real-time Updates**
   - **File:** `lib/ui/views/home/home_viewmodel.dart`
   - **Listen to notifications:**
   ```dart
   // In init or constructor
   _notificationService.jobPoolStream.listen((order) {
     // Add new order to pool
     jobPoolOrders.insert(0, order);
     rebuildUi();
   });
   ```

### UI/UX Flow

**Screen 1: Home Dashboard with Job Pool Banner**
```
┌─────────────────────────────────────┐
│  ☰ Menu    [Online/Offline Toggle] │
├─────────────────────────────────────┤
│  Active Orders: 2    Earnings: £50 │
├─────────────────────────────────────┤
│  JOB POOL                            │
│  ┌──────┐ ┌──────┐ ┌──────┐         │
│  │Order1│ │Order2│ │Order3│  ←→     │
│  │Pickup│ │Pickup│ │Pickup│         │
│  │Drop  │ │Drop  │ │Drop  │         │
│  │£12.5 │ │£8.3  │ │£15.0 │         │
│  └──────┘ └──────┘ └──────┘         │
│  (Scrollable - shows 3 at a time)  │
├─────────────────────────────────────┤
│  History: 45    Ratings: 4.5 ⭐    │
└─────────────────────────────────────┘
```

**Screen 2: Order Details Dialog with Timer**
```
┌─────────────────────────────────────┐
│  New Order Available                │
├─────────────────────────────────────┤
│  ⏱️ 00:45                          │
│  (60 second countdown)              │
├─────────────────────────────────────┤
│  Pickup:                            │
│  123 Main Street, London            │
│                                     │
│  Dropoff:                           │
│  456 High Road, Manchester          │
│                                     │
│  Estimated Earnings: £12.50          │
│  Distance: 5.2 km                   │
│  Restaurant: Pizza Palace           │
├─────────────────────────────────────┤
│  [Reject]        [Accept]           │
└─────────────────────────────────────┘
```

### Timer Logic

**60-Second Countdown:**
1. Timer starts immediately when dialog opens
2. Displays in format: `MM:SS` (e.g., `01:00` → `00:00`)
3. Updates every second
4. When timer reaches `00:00`:
   - Automatically calls reject API
   - Closes dialog
   - Order returns to job pool
   - Shows notification: "Order expired"

**Accept Action:**
- User taps "Accept" button
- Immediately calls accept API
- On success:
  - Removes order from job pool
  - Adds to active orders
  - Closes dialog
  - Navigates to active order view
- On error:
  - Shows error message
  - Keeps dialog open (timer continues)

**Reject Action:**
- User taps "Reject" button
- Immediately calls reject API
- Closes dialog
- Order remains in pool (available for other riders)
- Timer is cancelled

### Notification Flow

**When Admin Dispatches Order to Pool:**
1. Admin panel sends FCM notification to topic: `riders`
2. Notification payload:
   ```json
   {
     "type": "job_pool",
     "job_pool": {
       "id": 123,
       "pickup_address": "...",
       "dropoff_address": "...",
       "estimated_earnings": 12.50,
       ...
     }
   }
   ```
3. Rider app receives notification
4. NotificationService plays ringtone (`custom_sound.mp3`)
5. HomeViewModel adds order to jobPoolOrders list
6. UI updates to show new order in banner

**Ringtone Behavior:**
- Same sound as used in Admin panel
- Plays once when notification received
- Does not repeat
- Can be muted if user is in a call (optional)

### Job Pool Display Logic

**Banner Layout:**
- **Columns:** 3 visible cards at a time
- **Scroll:** Horizontal scrolling to see more orders
- **Card Size:** Fixed width (screen width / 3.5)
- **Spacing:** 10px between cards
- **Indicator:** Badge on new orders (red dot or "NEW" label)

**Order Priority:**
- Newest orders appear first (leftmost)
- Orders sorted by `created_at` descending
- Maximum 20 orders in pool (older ones removed)

**Empty State:**
- If no orders in pool:
  - Hide banner section
  - Or show message: "No jobs available in pool"

### API Request/Response Format

**GET Job Pool:**
```
GET /rider/v1/job/pool
Response:
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": 123,
        "pickup_address": "123 Main St, London",
        "dropoff_address": "456 High Rd, Manchester",
        "estimated_earnings": 12.50,
        "distance": 5.2,
        "restaurant_name": "Pizza Palace",
        "created_at": "2024-01-15T10:30:00Z"
      },
      ...
    ]
  }
}
```

**Accept Job:**
```
POST /rider/v1/job/pool/accept
Body: { "order_id": 123 }
Response:
{
  "success": true,
  "message": "Order accepted successfully",
  "data": {
    "order_id": 123,
    "status": "accepted"
  }
}
```

**Reject Job:**
```
POST /rider/v1/job/pool/reject
Body: { "order_id": 123 }
Response:
{
  "success": true,
  "message": "Order rejected",
  "data": {
    "order_id": 123,
    "status": "rejected"
  }
}
```

### State Management

**Job Pool State:**
- `jobPoolOrders`: List of available orders
- `isLoadingPool`: Boolean for loading state
- `selectedOrder`: Currently viewed order (for dialog)

**Timer State:**
- `remainingSeconds`: Countdown value (60 → 0)
- `timerActive`: Boolean to control timer
- `Timer` object for countdown

**Order Status Flow:**
```
Pool → Offered (Dialog Open) → Accepted → Active Orders
                              → Rejected → Returns to Pool
                              → Expired → Returns to Pool
```

---

## TECHNICAL ARCHITECTURE

### State Management Pattern
- **Framework:** Stacked (already used in app)
- **ViewModels:** Extend `BaseViewModel` or `FormViewModel`
- **Reactive Updates:** Use `rebuildUi()` for UI updates

### API Integration Pattern
- **Service Layer:** `DatabaseService` handles all API calls
- **API Service:** `ApiService` handles HTTP requests
- **Response Models:** Separate models for each API response
- **Error Handling:** Try-catch blocks with user-friendly messages

### Notification System
- **FCM:** Firebase Cloud Messaging for push notifications
- **Topics:** Subscribe to `riders` topic
- **Local Notifications:** For foreground notifications
- **Sound:** Custom ringtone (`custom_sound.mp3`)

### Real-time Updates
- **Polling:** Periodic API calls (every 10 seconds) for job pool
- **Push Notifications:** Instant updates when new orders added
- **WebSocket (Optional):** For real-time updates (future enhancement)

---

## IMPLEMENTATION CHECKLIST

### Feature 1: Bank Details
- [ ] Create `BankDetailsBody` model
- [ ] Create `BankDetailsResponse` model
- [ ] Add API endpoints to `EndPoints`
- [ ] Add API methods to `DatabaseService`
- [ ] Create `BankDetailsView` UI
- [ ] Create `BankDetailsViewModel`
- [ ] Add route to app router
- [ ] Add menu item to AccountView
- [ ] Add navigation in AccountViewModel
- [ ] Implement form validation
- [ ] Test API integration
- [ ] Test UI flow

### Feature 8: Job Pool
- [ ] Create `JobPoolOrder` and `JobPoolResponse` models
- [ ] Add API endpoints to `EndPoints`
- [ ] Add API methods to `DatabaseService`
- [ ] Create `JobPoolBanner` widget
- [ ] Create `JobPoolOrderCard` widget
- [ ] Create `JobPoolOrderDialog` with timer
- [ ] Create `JobPoolOrderDialogViewModel` with timer logic
- [ ] Update `HomeViewModel` with job pool methods
- [ ] Update `HomeView` to display banner
- [ ] Update `NotificationService` for job pool notifications
- [ ] Implement timer countdown (60 seconds)
- [ ] Implement accept/reject actions
- [ ] Implement timer expiration handling
- [ ] Add periodic refresh mechanism
- [ ] Test notification flow
- [ ] Test timer functionality
- [ ] Test accept/reject flow
- [ ] Test UI scrolling and display

---

## TESTING SCENARIOS

### Bank Details
1. **Add Bank Details:**
   - Navigate to Bank Details
   - Fill form with valid data
   - Submit and verify success
   - Check data persists

2. **Update Bank Details:**
   - Navigate with existing data
   - Modify fields
   - Submit and verify update

3. **Validation:**
   - Test empty fields
   - Test invalid sort code format
   - Test invalid account number length

### Job Pool
1. **Receive Notification:**
   - Admin dispatches order
   - Verify notification received
   - Verify ringtone plays
   - Verify order appears in pool

2. **Accept Order:**
   - Tap order card
   - Verify dialog opens with timer
   - Tap accept before timer expires
   - Verify order removed from pool
   - Verify order added to active orders

3. **Reject Order:**
   - Tap order card
   - Tap reject
   - Verify order remains in pool
   - Verify API called

4. **Timer Expiration:**
   - Tap order card
   - Wait for timer to expire
   - Verify order returns to pool
   - Verify API called automatically

5. **Multiple Orders:**
   - Receive multiple orders
   - Verify scrolling works
   - Verify 3 cards visible at a time

---

## NOTES & CONSIDERATIONS

1. **Security:**
   - Mask account number in display (show only last 4 digits)
   - Encrypt sensitive bank data in storage
   - Validate sort code format on backend

2. **Performance:**
   - Limit job pool to 20 orders max
   - Implement pagination if needed
   - Cache job pool data locally

3. **User Experience:**
   - Show loading states during API calls
   - Provide clear error messages
   - Confirm before rejecting orders
   - Show success feedback

4. **Edge Cases:**
   - Handle network failures gracefully
   - Handle duplicate notifications
   - Handle order already accepted by another rider
   - Handle app backgrounded during timer

5. **Future Enhancements:**
   - WebSocket for real-time updates
   - Sound settings (mute notifications)
   - Order filtering/sorting
   - Estimated time to pickup/dropoff

---

**Document Version:** 1.0  
**Last Updated:** 2024-01-15  
**Author:** Development Team

