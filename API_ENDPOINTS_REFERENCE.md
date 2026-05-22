# City Eats API Endpoints Reference

Based on the Postman collection, here are all the API endpoints used in the application.

## 🔐 Authentication

### Login
- **Method**: `POST`
- **URL**: `/rider/v1/login`
- **Body**: `formdata`
  - `email`: string
  - `password`: string
- **Response**: Auth token

---

## 💰 Bank Details

### Get Bank Details
- **Method**: `GET`
- **URL**: `/rider/v1/bank`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: application/json`

### Add Bank Details
- **Method**: `POST`
- **URL**: `/rider/v1/bank`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: application/json` (Note: Postman shows this, but body is formdata)
- **Body**: `formdata`
  - `account_title`: string
  - `bank_name`: string
  - `sort_code`: string (format: "XX-XX-XX")
  - `account_number`: string

### Update Bank Details
- **Method**: `PUT`
- **URL**: `/rider/v1/bank/{id}`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: application/json`
- **Body**: `JSON`
  ```json
  {
    "account_title": "string",
    "bank_name": "string",
    "account_number": "string",
    "sort_code": "string"
  }
  ```

---

## 📦 Orders & Requests

### Active Request
- **Method**: `GET`
- **URL**: `/rider/v1/request/active`
- **Headers**: 
  - `Authorization: Bearer {token}`
- **Response**: Current active delivery requests assigned to the rider

### Active Order
- **Method**: `GET`
- **URL**: `/rider/v1/order/active`
- **Headers**: 
  - `Authorization: Bearer {token}`
- **Response**: Current active order assigned to the rider

### Order History
- **Method**: `GET`
- **URL**: `/rider/v1/orders/history`
- **Headers**: 
  - `Authorization: Bearer {token}`
- **Response**: Historical list of completed orders

---

## 💼 Job Pool

### Get All Jobs
- **Method**: `GET`
- **URL**: `/rider/v1/job-pool`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: application/json`
- **Query Parameters** (not shown in Postman, but used in app):
  - `page`: integer (default: 1)
  - `per_page`: integer (default: 15)
- **Response**: Paginated list of available jobs (both `order` and `request` types)
- **Response Format**:
  ```json
  {
    "success": true,
    "error": null,
    "body": {
      "current_page": 1,
      "data": [
        {
          "type": "request|order",
          "id": 123,
          "restaurant_name": "string",
          "restaurant_address": "string",
          "customer_address": "string",
          "customer_zip_code": "string|null",
          "distance": "string",
          "estimated_time": "string",
          "price": "string",
          "status": "string|null"
        }
      ]
    }
  }
  ```

---

## 🔄 Status Updates

### Request Status Update
- **Method**: `POST`
- **URL**: `/rider/v1/ride-request/update/status`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: multipart/form-data` (automatically set by Dio when using FormData)
- **Body**: `formdata`
  - `request_id[]`: array of integers (e.g., `["2260"]` or `["2260", "2261"]`)
  - `status`: string (`"assigned"` or `"completed"`)
- **Response**:
  ```json
  {
    "success": true,
    "error": null,
    "body": "request status changed successfully!"
  }
  ```
- **Error Response**:
  ```json
  {
    "success": false,
    "error": "Some of the selected deliveries have already been completed.",
    "body": null
  }
  ```

### Order Status Update / Accept Order
- **Method**: `GET` ⚠️ (Note: Postman shows GET, but body has formdata - this seems incorrect)
- **URL**: `/rider/v1/order/request/accept/{orderId}`
- **Headers**: 
  - `Authorization: Bearer {token}`
  - `Accept: application/json`
  - `Content-Type: application/json`
- **Body**: None (GET request, orderId in URL path)
- **Response**: Order acceptance confirmation

**Note**: The Postman collection shows formdata in the body, but it's disabled. The actual implementation uses GET with orderId in the URL path, which matches the current app code.

---

## 📋 Implementation Status

### ✅ Correctly Implemented

1. **Request Status Update** (`updateRequestRideStatus`)
   - ✅ Uses `POST` method
   - ✅ Uses `FormData` with `request_id[]` array field
   - ✅ Sends `status` field
   - ✅ Content-Type automatically set to `multipart/form-data`

2. **Order Accept** (`acceptOrder`)
   - ✅ Uses `GET` method
   - ✅ Order ID in URL path: `/rider/v1/order/request/accept/{id}`
   - ✅ No body required

3. **Job Pool** (`getJobPool`)
   - ✅ Uses `GET` method
   - ✅ Supports pagination with `page` and `per_page` query parameters
   - ✅ Returns both `order` and `request` types

4. **Active Requests** (`getActiveRequests`)
   - ✅ Uses `GET` method
   - ✅ Returns current active delivery requests

5. **Active Orders** (`getCurrentRideInfo`)
   - ✅ Uses `GET` method
   - ✅ Returns current active order

### 🔍 Observations

1. **Job Pool Filtering Issue**:
   - The `/rider/v1/job-pool` endpoint returns jobs with `status: null`
   - Backend should filter to only return jobs with `status: "pending"` or no status (meaning available)
   - Currently, the backend is returning already-assigned/completed jobs

2. **Order Status Update**:
   - The Postman collection shows a confusing setup (GET with formdata body)
   - The actual implementation correctly uses GET with orderId in URL
   - There might be a separate endpoint for updating order status (not just accepting)

3. **Request Status Update**:
   - ✅ Correctly implemented with FormData
   - ✅ Array field `request_id[]` is properly formatted
   - ✅ Content-Type is correctly set to `multipart/form-data`

---

## 🐛 Known Issues

1. **Backend Job Pool Filtering**:
   - The job pool API returns jobs that are already assigned/completed
   - Backend should filter these out before returning the response
   - **Workaround**: Client-side error handling removes unavailable jobs from UI

2. **Status Field in Job Pool**:
   - Many jobs have `status: null` in the response
   - Backend should provide explicit status values (`"pending"`, `"assigned"`, `"completed"`)

---

## 📝 Recommendations

1. **Backend Updates Needed**:
   - Filter job pool to only return available (pending) jobs
   - Provide explicit status values in job pool response
   - Ensure status updates are immediately reflected in job pool

2. **Client-Side**:
   - Current implementation correctly handles both order and request types
   - Error handling correctly removes unavailable jobs from UI
   - FormData implementation is correct

---

## 🔗 Related Files

- `lib/services/database_service.dart` - API service implementations
- `lib/services/api_service.dart` - HTTP client with FormData support
- `lib/constants/end_points.dart` - Endpoint constants
- `lib/ui/dialogs/job_details/job_details_dialog_model.dart` - Job acceptance logic

