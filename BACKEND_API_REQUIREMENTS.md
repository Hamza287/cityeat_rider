# Backend API Requirements for Bank Details Feature

## 📋 Overview
This document outlines the backend API endpoints required to support the Bank Details feature in the City Eats Rider App.

---

## 🔐 Authentication
All API endpoints require authentication via Bearer token in the Authorization header:
```
Authorization: Bearer {access_token}
```

---

## 📡 Required API Endpoints

### 1. **Add Bank Details** (Primary - Currently Used)
**Endpoint:** `POST /rider/v1/bank/add`

**Purpose:** Add bank details for a rider during signup/onboarding flow

**Request Headers:**
```
Content-Type: application/json
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "bank_name": "Barclays Bank",
  "sort_code": "122354",
  "account_number": "12345678"
}
```

**Field Descriptions:**
- `bank_name` (string, required): Name of the bank (e.g., "Barclays Bank", "HSBC", "Lloyds Bank")
- `sort_code` (string, required): 6-digit sort code without dashes (e.g., "122354" not "12-23-54")
- `account_number` (string, required): Bank account number (digits only)

**Success Response (200 OK):**
```json
{
  "success": true,
  "message": "Bank details added successfully",
  "body": {
    "id": 123,
    "bank_name": "Barclays Bank",
    "sort_code": "122354",
    "account_number": "12345678",
    "created_at": "2024-01-15T10:30:00Z"
  }
}
```

**Error Response (400 Bad Request):**
```json
{
  "success": false,
  "error": "Invalid sort code format"
}
```

**Error Response (401 Unauthorized):**
```json
{
  "success": false,
  "error": "Unauthorized. Please login again."
}
```

**Error Response (422 Validation Error):**
```json
{
  "success": false,
  "error": "Bank name is required"
}
```

---

### 2. **Get Bank Details** (Optional - For Future Use)
**Endpoint:** `GET /rider/v1/bank`

**Purpose:** Retrieve the rider's bank details

**Request Headers:**
```
Authorization: Bearer {access_token}
```

**Success Response (200 OK):**
```json
{
  "success": true,
  "body": {
    "id": 123,
    "bank_name": "Barclays Bank",
    "sort_code": "122354",
    "account_number": "12345678",
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-15T10:30:00Z"
  }
}
```

**Error Response (404 Not Found):**
```json
{
  "success": false,
  "error": "Bank details not found"
}
```

---

### 3. **Update Bank Details** (Optional - For Future Use)
**Endpoint:** `POST /rider/v1/bank/update`

**Purpose:** Update existing bank details for a rider

**Request Headers:**
```
Content-Type: application/json
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "bank_name": "HSBC Bank",
  "sort_code": "401234",
  "account_number": "87654321"
}
```

**Success Response (200 OK):**
```json
{
  "success": true,
  "message": "Bank details updated successfully",
  "body": {
    "id": 123,
    "bank_name": "HSBC Bank",
    "sort_code": "401234",
    "account_number": "87654321",
    "updated_at": "2024-01-20T14:45:00Z"
  }
}
```

**Error Response (404 Not Found):**
```json
{
  "success": false,
  "error": "Bank details not found"
}
```

---

## 📝 Data Validation Rules

### Backend Should Validate:

1. **Bank Name:**
   - Required field
   - Minimum length: 2 characters
   - Maximum length: 100 characters
   - Allow letters, spaces, and common bank name characters

2. **Sort Code:**
   - Required field
   - Must be exactly 6 digits
   - Format: `[0-9]{6}`
   - No dashes or spaces (app will send without dashes)

3. **Account Number:**
   - Required field
   - Minimum length: 8 digits (UK standard)
   - Maximum length: 12 digits
   - Must contain only digits
   - Format: `[0-9]{8,12}`

---

## 🔄 Integration Flow

### Current Implementation Flow:
```
1. User completes Address View
2. App navigates to Bank Details View
3. User fills:
   - Bank Name
   - Sort Code (auto-formatted as 12-23-54)
   - Account Number
4. User clicks "Save"
5. App calls: POST /rider/v1/bank/add
6. On success: Navigate to Approval View
7. On error: Show error dialog
```

---

## 🗄️ Database Schema Suggestion

```sql
CREATE TABLE rider_bank_details (
    id INT PRIMARY KEY AUTO_INCREMENT,
    rider_id INT NOT NULL,
    bank_name VARCHAR(100) NOT NULL,
    sort_code VARCHAR(6) NOT NULL,
    account_number VARCHAR(12) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (rider_id) REFERENCES riders(id) ON DELETE CASCADE,
    UNIQUE KEY unique_rider_bank (rider_id)
);
```

**Indexes:**
- Primary key on `id`
- Foreign key on `rider_id`
- Unique constraint on `rider_id` (one bank account per rider)

---

## 🔒 Security Considerations

1. **Data Encryption:**
   - Store account numbers encrypted at rest
   - Use secure hashing for sensitive data
   - Consider PCI-DSS compliance if handling payment data

2. **API Security:**
   - Validate JWT token on every request
   - Rate limiting on bank details endpoints
   - Log all bank detail access for audit trail

3. **Data Privacy:**
   - Mask account numbers in logs (show only last 4 digits)
   - Never return full account number in responses (mask it)
   - Implement GDPR compliance for data deletion

---

## 📊 Response Format Standard

All endpoints should follow this standard response format:

**Success:**
```json
{
  "success": true,
  "message": "Operation successful",
  "body": { /* data object */ }
}
```

**Error:**
```json
{
  "success": false,
  "error": "Error message here"
}
```

---

## 🧪 Testing Requirements

### Test Cases for Backend:

1. **Add Bank Details:**
   - ✅ Valid data submission
   - ✅ Missing required fields
   - ✅ Invalid sort code format (not 6 digits)
   - ✅ Invalid account number (contains letters)
   - ✅ Duplicate bank details for same rider
   - ✅ Unauthorized access (invalid token)

2. **Get Bank Details:**
   - ✅ Retrieve existing bank details
   - ✅ No bank details found
   - ✅ Unauthorized access

3. **Update Bank Details:**
   - ✅ Update existing bank details
   - ✅ Update non-existent bank details
   - ✅ Invalid data validation

---

## 📱 Current App Implementation

### Request Payload Example:
```json
{
  "bank_name": "Barclays Bank",
  "sort_code": "122354",
  "account_number": "12345678"
}
```

### Expected Response:
```json
{
  "success": true,
  "message": "Bank details added successfully"
}
```

---

## 🚀 Priority Implementation

**High Priority (Required Now):**
1. ✅ `POST /rider/v1/bank/add` - **MUST IMPLEMENT**

**Medium Priority (Future Enhancement):**
2. `GET /rider/v1/bank` - For viewing/editing bank details
3. `POST /rider/v1/bank/update` - For updating bank details

---

## 📞 Integration Notes

- The app sends sort code **without dashes** (e.g., "122354" not "12-23-54")
- Account number is sent as plain digits (no formatting)
- All fields are required and validated on the client side
- Backend should perform server-side validation as well

---

**Last Updated:** Based on current implementation in City Eats Rider App

