# API Response vs Model Verification

## ✅ Correctly Matched Fields

### Top-Level Fields
| API Field | Model Field | Status |
|-----------|-------------|--------|
| `id` | `id` | ✅ Matches |
| `restaurant_id` | `restaurantId` | ✅ Matches |
| `created_at` | `createdAt` | ✅ Matches |
| `updated_at` | `updatedAt` | ✅ Matches |
| `type` | `type` | ✅ Matches |
| `is_rider_completed` | `isRiderCompleted` | ✅ Matches |

### Restaurant Object
| API Field | Model Field | Status |
|-----------|-------------|--------|
| `restaurant.id` | `restaurant.id` | ✅ Matches |
| `restaurant.name` | `restaurant.name` | ✅ Matches |
| `restaurant.address` | `restaurant.address` | ✅ Matches |
| `restaurant.highest_discount_percentage` | `restaurant.highestDiscountPercentage` | ✅ Matches |
| `restaurant.expected_delivery_charges` | `restaurant.expectedDeliveryCharges` | ✅ Matches |

### Customer Delivery Info Array
| API Field | Model Field | Status |
|-----------|-------------|--------|
| `customer_delivery_info[].id` | `customerDeliveryInfo[].id` | ✅ Matches (EXTRACTED as `customerDeliveryInfoId`) |
| `customer_delivery_info[].restaurant_delivery_request_id` | `customerDeliveryInfo[].restaurantDeliveryRequestId` | ✅ Matches |
| `customer_delivery_info[].rider_id` | `customerDeliveryInfo[].riderId` | ✅ Matches |
| `customer_delivery_info[].customer_address` | `customerDeliveryInfo[].customerAddress` | ✅ Matches |
| `customer_delivery_info[].customer_zip_code` | `customerDeliveryInfo[].customerZipCode` | ✅ Matches (but null in API) |
| `customer_delivery_info[].total_distance` | `customerDeliveryInfo[].totalDistance` | ✅ Matches |
| `customer_delivery_info[].status` | `customerDeliveryInfo[].status` | ✅ Matches |
| `customer_delivery_info[].is_paid_to_rider` | `customerDeliveryInfo[].isPaidToRider` | ✅ Matches |

## ⚠️ Missing Fields in API Response

### Fields Expected by Model but Not in API Response

1. **Top-Level Missing:**
   - `estimated_time` → Model expects `estimatedTime` but API doesn't provide it
   - `price` → Model expects `price` but API doesn't provide it at top level

2. **Restaurant Object Missing (but model handles gracefully):**
   - `phone` → Will be `null` (not in API response)
   - `restaurant_email` → Will be `null` (not in API response)
   - `logo` → Will be `null` (not in API response)
   - `latitude` → Will be `null` (not in API response)
   - `longitude` → Will be `null` (not in API response)

3. **Customer Delivery Info Missing:**
   - `rider_charges` → Model expects `riderCharges` but API doesn't provide it
   - `customer_name` → Will be `null` (not in API response)
   - `customer_contact` → Will be `null` (not in API response)
   - `customer_lat` → Will be `null` (not in API response)
   - `customer_lng` → Will be `null` (not in API response)
   - `customer_city` → Will be `null` (not in API response)
   - `customer_state` → Will be `null` (not in API response)
   - `customer_apt` → Will be `null` (not in API response)
   - `customer_address_type` → Will be `null` (not in API response)
   - `restaurant_charges` → Will be `null` (not in API response)
   - `created_at` → Will be `null` (not in API response)
   - `updated_at` → Will be `null` (not in API response)
   - `received_from_restaurant` → Will be `null` (not in API response)

## ✅ Model Behavior

The model correctly:
1. ✅ Parses nested `restaurant` object
2. ✅ Parses `customer_delivery_info` array
3. ✅ Extracts `customer_delivery_info[0].id` as `customerDeliveryInfoId` (for status updates)
4. ✅ Handles missing fields gracefully (all nullable)
5. ✅ Extracts `total_distance` as `distance` (double)
6. ✅ Extracts `status` from `customer_delivery_info[0]`

## ⚠️ Known Issues (Backend Data)

1. **`customer_zip_code` is `null`** in API but postcodes are embedded in address strings
   - Example: `"Liverpool Rd., Hutton, Preston PR4 5FE, UK"` contains `PR4 5FE`
   - Backend should extract and populate `customer_zip_code` field

2. **`rider_charges` is missing** from `customer_delivery_info`
   - This causes `price` to be `null` in the model
   - UI shows "£0.00" as fallback

3. **`estimated_time` is missing** from top-level response
   - Model expects it but API doesn't provide it
   - Will be `null` in model

## ✅ Conclusion

**The model structure is CORRECT and matches the API response structure.**

All missing fields are handled gracefully with nullable types. The only issues are:
- Backend not providing `rider_charges` (price)
- Backend not providing `estimated_time`
- Backend not extracting `customer_zip_code` from address strings

These are **backend data issues**, not model structure issues.

