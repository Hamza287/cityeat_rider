# Backend API Requirement: Customer Delivery Info ID in Job Pool

## Issue
When accepting a request from the job pool, the status update API requires the **`customer_delivery_info` ID**, not the top-level request ID.

## Current Problem
The job pool API (`/rider/v1/job-pool`) currently returns:
- `id`: Top-level request ID (e.g., `2118`)
- Missing: `customer_delivery_info_id` (e.g., `2254`)

## Required Change

### Job Pool API Response
The `/rider/v1/job-pool` endpoint should include the `customer_delivery_info_id` field for request-type jobs:

**Current Response:**
```json
{
  "type": "request",
  "id": 2118,
  "restaurant_name": "Smash44",
  "restaurant_address": "101 Meadow St, Preston PR1 1TS, UK",
  "customer_address": "Kingswood Rd, Leyland PR25 2UN, UK",
  "distance": "7.58",
  "estimated_time": "15-20 min",
  "price": "6.75"
}
```

**Required Response:**
```json
{
  "type": "request",
  "id": 2118,
  "customer_delivery_info_id": 2254,  // ← ADD THIS FIELD
  "restaurant_name": "Smash44",
  "restaurant_address": "101 Meadow St, Preston PR1 1TS, UK",
  "customer_address": "Kingswood Rd, Leyland PR25 2UN, UK",
  "distance": "7.58",
  "estimated_time": "15-20 min",
  "price": "6.75"
}
```

## Why This Is Needed

The status update API (`POST /rider/v1/ride-request/update/status`) expects:
- `request_id[]`: Array of **customer_delivery_info IDs**, not top-level request IDs

**Example:**
```json
{
  "status": "assigned",
  "request_id[]": [2254]  // ← This is customer_delivery_info.id, not delivery_request.id
}
```

## Client-Side Implementation

The client-side code has been updated to:
1. ✅ Parse `customer_delivery_info_id` from the job pool response (if provided)
2. ✅ Use `customer_delivery_info_id` when accepting requests
3. ✅ Fall back to top-level `id` if `customer_delivery_info_id` is not available (for backward compatibility)

However, **the fallback will not work correctly** because the API requires the customer_delivery_info ID.

## Backend Implementation Suggestion

When building the job pool response for requests, include the first (or primary) customer_delivery_info ID:

```php
// Pseudo-code example
$jobPoolItem = [
    'type' => 'request',
    'id' => $deliveryRequest->id,
    'customer_delivery_info_id' => $deliveryRequest->customerDeliveryInfo[0]->id, // ← Add this
    'restaurant_name' => $restaurant->name,
    // ... other fields
];
```

## Additional Missing Fields

### Issue: Missing `rider_charges` and `customer_zip_code` in Job Pool API

The job pool API response is missing two important fields:

1. **`rider_charges`** (price/earnings): Currently `null` or missing from `customer_delivery_info` array
2. **`customer_zip_code`**: Currently `null` in the API response (though postcode may be embedded in address string)

**Current API Response:**
```json
{
  "customer_delivery_info": [{
    "id": 2259,
    "customer_address": "Liverpool Rd., Hutton, Preston PR4 5FE, UK",
    "customer_zip_code": null,  // ← Missing
    "total_distance": "6.25",
    "status": "pending",
    // rider_charges field is completely missing
  }]
}
```

**Expected API Response:**
```json
{
  "customer_delivery_info": [{
    "id": 2259,
    "customer_address": "Liverpool Rd., Hutton, Preston PR4 5FE, UK",
    "customer_zip_code": "PR4 5FE",  // ← Should be extracted from address or stored separately
    "rider_charges": "6.75",  // ← Should be included if available
    "total_distance": "6.25",
    "status": "pending"
  }]
}
```

**Impact:**
- UI displays "£0.00" for price/earnings (fallback value)
- Customer zip code is not available for filtering or display

**Note:** If `rider_charges` is calculated after job acceptance, this is acceptable. However, if it's available at the job pool stage, it should be included.

## Bank Details API: Missing `account_holder` in GET Response

### Issue
The bank details GET endpoint (`GET /rider/v1/bank`) does not return the `account_holder` field, even though:
1. The PUT endpoint (`PUT /rider/v1/bank/{id}`) accepts `account_holder` in the request body
2. The update operation succeeds
3. The field is likely stored in the database

### Current Problem

**PUT Request (Update) - ✅ Works:**
```json
{
  "account_title": "Numan",
  "account_holder": "Gdhsgshs",  // ← Sent successfully
  "bank_name": "Fyfugjvj",
  "sort_code": "28-85-68",
  "account_number": "88888888"
}
```

**PUT Response - ✅ Success:**
```json
{
  "success": true,
  "error": null,
  "body": "Bank details updated successfully."
}
```

**GET Response - ❌ Missing Field:**
```json
{
  "success": true,
  "error": null,
  "body": {
    "bank_details": {
      "id": 3,
      "user_id": 845,
      "account_title": "Numan",  // ✅ Present
      "bank_name": "Fyfugjvj",
      "account_number": "88888888",
      "sort_code": "28-85-68",
      "created_at": "2025-12-09T17:58:40.000000Z",
      "updated_at": "2025-12-17T16:01:45.000000Z"
      // ❌ account_holder is MISSING!
    }
  }
}
```

### Required Change

The GET `/rider/v1/bank` endpoint should include the `account_holder` field in the response:

**Expected GET Response:**
```json
{
  "success": true,
  "error": null,
  "body": {
    "bank_details": {
      "id": 3,
      "user_id": 845,
      "account_title": "Numan",
      "account_holder": "Gdhsgshs",  // ← ADD THIS FIELD
      "bank_name": "Fyfugjvj",
      "account_number": "88888888",
      "sort_code": "28-85-68",
      "created_at": "2025-12-09T17:58:40.000000Z",
      "updated_at": "2025-12-17T16:01:45.000000Z"
    }
  }
}
```

### Impact
- Users cannot see the account holder name they entered after updating bank details
- The field appears empty in the UI after reloading bank details
- User experience is degraded as the data appears to be lost

### Client-Side Status
- ✅ Frontend correctly sends `account_holder` in PUT requests
- ✅ Frontend correctly parses `account_holder` from GET responses (when present)
- ❌ Cannot display `account_holder` because API doesn't return it

## Testing

After the backend is updated:
1. Accept a request from the job pool
2. Verify the status update API receives the correct `customer_delivery_info_id`
3. Verify the request is properly assigned and appears in active requests
4. Verify `rider_charges` and `customer_zip_code` are populated in the job pool response (if available)

