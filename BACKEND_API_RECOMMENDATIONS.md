# Backend API Recommendations for Job Pool

## Required Backend Changes

### 1. **GET /rider/v1/job-pool Endpoint**

#### Current Expected Response Format:
```json
{
  "success": true,
  "body": {
    "data": [
      {
        "type": "order",
        "id": 123,
        "restaurant_name": "Pizza Palace",
        "restaurant_address": "123 Main St",
        "customer_address": "456 High Rd",
        "customer_zip_code": "12345",
        "distance": 5.2,
        "estimated_time": "25 mins",
        "price": "12.50"
      }
    ],
    "current_page": 1,
    "last_page": 5,
    "per_page": 15,
    "total": 75
  }
}
```

#### Recommended Changes:

**1. Add `status` field to each job item:**
```json
{
  "type": "order",
  "id": 123,
  "status": "pending",  // ← ADD THIS FIELD
  "restaurant_name": "Pizza Palace",
  "restaurant_address": "123 Main St",
  "customer_address": "456 High Rd",
  "customer_zip_code": "12345",
  "distance": 5.2,
  "estimated_time": "25 mins",
  "price": "12.50"
}
```

**2. Server-side filtering (RECOMMENDED):**
- **Filter jobs on the backend to only return pending jobs**
- This is more efficient than client-side filtering
- Reduces data transfer and processing on the client
- Ensures data consistency

**Recommended SQL Query:**
```sql
-- For orders
SELECT * FROM orders 
WHERE status = 'pending' 
  AND delivery_man_id IS NULL
ORDER BY created_at DESC;

-- For requests
SELECT * FROM ride_requests 
WHERE status = 'pending' 
  AND rider_id IS NULL
ORDER BY created_at DESC;
```

**3. Status Values:**
- `"pending"` - Job is available for acceptance
- `"assigned"` - Job has been assigned to a rider
- `"accepted"` - Job has been accepted by a rider
- `"completed"` - Job has been completed
- `"cancelled"` - Job has been cancelled

---

### 2. **POST /rider/v1/ride-request/update/status Endpoint**

#### Current Request:
```json
{
  "status": "assigned",
  "request_id": [2125]
}
```

#### Recommended Improvements:

**1. Better Error Handling:**
When a request is already completed/assigned, return a clear error:
```json
{
  "success": false,
  "error": "Some of the selected deliveries have already been completed.",
  "body": null
}
```

**2. Return which specific IDs failed:**
```json
{
  "success": false,
  "error": "Some deliveries are no longer available",
  "unavailable_ids": [2125, 2126],  // ← ADD THIS
  "body": null
}
```

**3. Atomic Operations:**
- Check all request IDs before updating any
- If any are unavailable, return error without updating any
- OR: Update only available ones and return which ones were updated

---

### 3. **POST /rider/v1/order/accept Endpoint**

#### Recommended Improvements:

**1. Return clear error messages:**
```json
{
  "success": false,
  "error": "Order has already been accepted by another rider",
  "order_id": 123,
  "current_status": "accepted"  // ← ADD THIS
}
```

**2. Handle race conditions:**
- Use database transactions/locks
- Check status before updating
- Return specific error if order is no longer available

---

### 4. **Automatic Job Removal**

**Recommended Backend Behavior:**
- When a job is accepted → automatically remove from job pool
- When a job is completed → automatically remove from job pool
- When a job is cancelled → automatically remove from job pool
- The GET job pool endpoint should NOT return these jobs

**This ensures:**
- Job pool always shows only available jobs
- No need for client-side filtering (though we have it as backup)
- Better performance and data consistency

---

## Summary of Required Changes

### ✅ **MUST HAVE (Critical):**

1. **Add `status` field to job pool API response**
   - Include status for each job item
   - Values: "pending", "assigned", "accepted", "completed", "cancelled"

2. **Filter pending jobs on backend**
   - Only return jobs with status = "pending"
   - This is the primary filtering mechanism

3. **Automatic job removal**
   - Remove jobs from pool when accepted/completed
   - Ensure GET job pool never returns non-pending jobs

### ⚠️ **SHOULD HAVE (Recommended):**

4. **Better error messages**
   - Include which specific job IDs are unavailable
   - Include current status in error responses

5. **Race condition handling**
   - Use database locks/transactions
   - Check status before updating
   - Prevent double-assignment

### 💡 **NICE TO HAVE (Optional):**

6. **Real-time updates**
   - WebSocket/SSE for job pool updates
   - Automatically remove jobs when accepted by other riders

---

## Current Frontend Implementation

The frontend currently:
- ✅ Filters jobs client-side by `status` field (if available)
- ✅ Tracks accepted job IDs locally and filters them out (backup safeguard)
- ✅ Handles errors gracefully
- ✅ Removes jobs from UI when accepted
- ✅ Refreshes job pool after acceptance

**Frontend Safeguard:**
- When a job is accepted, its ID is tracked in a local `Set<String>` (format: `"type_id"`)
- Even if the API still returns the job, the frontend filters it out
- This prevents completed/assigned jobs from appearing in the UI

**With the recommended backend changes:**
- Backend filtering becomes primary (more efficient)
- Client-side filtering remains as safety net
- Better error handling and user experience
- Reduced API calls and data transfer
- No need for local ID tracking (but it remains as backup)

---

## Testing Checklist

After backend changes, verify:
- [ ] GET job pool only returns pending jobs
- [ ] Status field is included in response
- [ ] Accepted jobs are removed from pool
- [ ] Completed jobs are removed from pool
- [ ] Error messages are clear and specific
- [ ] Race conditions are handled properly
- [ ] Pagination works correctly with filtered results

