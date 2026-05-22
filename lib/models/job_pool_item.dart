/// Job Pool Item Model
/// 
/// This model matches the actual job pool API response structure which can be:
/// 1. Nested structure (full object with restaurant and customer_delivery_info array)
/// 2. Flattened structure (direct fields for backward compatibility)
/// 
/// For requests, the customer_delivery_info[0].id is automatically extracted
/// and stored in customerDeliveryInfoId for use in status update API calls.
class JobPoolItem {
  String? type;
  int? id; // Top-level request/order ID
  int? restaurantId;
  String? createdAt;
  String? updatedAt;
  int? isRiderCompleted;
  
  // Restaurant information (nested object from API)
  RestaurantInfo? restaurant;
  
  // Customer delivery info (array from API - for requests)
  // The first item's ID is extracted as customerDeliveryInfoId for status updates
  List<CustomerDeliveryInfoItem>? customerDeliveryInfo;
  
  // Flattened fields for backward compatibility and easy access in UI
  int? customerDeliveryInfoId; // First customer_delivery_info ID (for status updates) - AUTO-EXTRACTED
  String? restaurantName;
  String? restaurantAddress;
  String? customerAddress;
  String? customerZipCode;
  double? distance;
  String? estimatedTime;
  String? price;
  String? status;

  JobPoolItem({
    this.type,
    this.id,
    this.restaurantId,
    this.createdAt,
    this.updatedAt,
    this.isRiderCompleted,
    this.restaurant,
    this.customerDeliveryInfo,
    this.customerDeliveryInfoId,
    this.restaurantName,
    this.restaurantAddress,
    this.customerAddress,
    this.customerZipCode,
    this.distance,
    this.estimatedTime,
    this.price,
    this.status,
  });

  factory JobPoolItem.fromJson(Map<String, dynamic> json) {
    // Parse restaurant object if present
    RestaurantInfo? restaurantObj;
    if (json['restaurant'] != null && json['restaurant'] is Map) {
      restaurantObj = RestaurantInfo.fromJson(json['restaurant'] as Map<String, dynamic>);
    }
    
    // Parse customer_delivery_info array if present
    List<CustomerDeliveryInfoItem>? customerDeliveryInfoList;
    if (json['customer_delivery_info'] != null && json['customer_delivery_info'] is List) {
      customerDeliveryInfoList = (json['customer_delivery_info'] as List)
          .map((e) => CustomerDeliveryInfoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    
    // Extract first customer_delivery_info ID for status updates
    int? firstCustomerDeliveryInfoId;
    if (customerDeliveryInfoList != null && customerDeliveryInfoList.isNotEmpty) {
      firstCustomerDeliveryInfoId = customerDeliveryInfoList.first.id;
    }
    
    // Extract flattened fields for backward compatibility
    // Priority: nested object > direct field > null
    String? restaurantName = restaurantObj?.name ?? json['restaurant_name'] as String?;
    String? restaurantAddress = restaurantObj?.address ?? json['restaurant_address'] as String?;
    
    // For customer info, use first item from array if available
    String? customerAddress;
    String? customerZipCode;
    String? status;
    double? distance;
    String? price;
    
    if (customerDeliveryInfoList != null && customerDeliveryInfoList.isNotEmpty) {
      final firstDelivery = customerDeliveryInfoList.first;
      customerAddress = firstDelivery.customerAddress ?? json['customer_address'] as String?;
      customerZipCode = firstDelivery.customerZipCode ?? json['customer_zip_code'] as String?;
      // Extract postcode from address if zip code is null
      if (customerZipCode == null && customerAddress != null) {
        customerZipCode = _extractPostcodeFromAddress(customerAddress);
      }
      status = firstDelivery.status ?? json['status'] as String?;
      distance = firstDelivery.totalDistance != null
          ? double.tryParse(firstDelivery.totalDistance.toString())
          : (json['distance'] != null
              ? (json['distance'] is double
                  ? json['distance'] as double
                  : json['distance'] is int
                      ? (json['distance'] as int).toDouble()
                      : double.tryParse(json['distance'].toString()))
              : null);
      price = firstDelivery.riderCharges ?? json['price'] as String?;
      
      // Debug logging for missing fields
      if (customerZipCode == null && firstDelivery.customerZipCode == null) {
        print('⚠️  customer_zip_code is null in API response for job ${json['id']}');
        print('   - Address contains: $customerAddress');
        // Note: UK postcodes like "PR4 5FE" might be embedded in the address string
      }
      if (price == null && firstDelivery.riderCharges == null) {
        print('⚠️  rider_charges/price is null in API response for job ${json['id']}');
        print('   - This field might not be available in job pool API (may be calculated after acceptance)');
      }
    } else {
      // Fallback to direct fields if array not available
      customerAddress = json['customer_address'] as String?;
      customerZipCode = json['customer_zip_code'] as String?;
      // Extract postcode from address if zip code is null
      if (customerZipCode == null && customerAddress != null) {
        customerZipCode = _extractPostcodeFromAddress(customerAddress);
      }
      status = json['status'] as String?;
      distance = json['distance'] != null
          ? (json['distance'] is double
              ? json['distance'] as double
              : json['distance'] is int
                  ? (json['distance'] as int).toDouble()
                  : double.tryParse(json['distance'].toString()))
          : null;
      price = json['price'] as String?;
    }
    
    return JobPoolItem(
      type: json['type'] as String?,
      id: json['id'] != null
          ? (json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()))
          : null,
      restaurantId: json['restaurant_id'] != null
          ? (json['restaurant_id'] is int ? json['restaurant_id'] as int : int.tryParse(json['restaurant_id'].toString()))
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      isRiderCompleted: json['is_rider_completed'] != null
          ? (json['is_rider_completed'] is int ? json['is_rider_completed'] as int : int.tryParse(json['is_rider_completed'].toString()))
          : null,
      restaurant: restaurantObj,
      customerDeliveryInfo: customerDeliveryInfoList,
      customerDeliveryInfoId: firstCustomerDeliveryInfoId ?? 
          (json['customer_delivery_info_id'] != null
              ? (json['customer_delivery_info_id'] is int
                  ? json['customer_delivery_info_id'] as int
                  : int.tryParse(json['customer_delivery_info_id'].toString()))
              : null),
      restaurantName: restaurantName,
      restaurantAddress: restaurantAddress,
      customerAddress: customerAddress,
      customerZipCode: customerZipCode,
      distance: distance,
      estimatedTime: _calculateEstimatedTime(json['estimated_time'] as String?, distance),
      price: price,
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'id': id,
      'restaurant_id': restaurantId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_rider_completed': isRiderCompleted,
      'restaurant': restaurant?.toJson(),
      'customer_delivery_info': customerDeliveryInfo?.map((e) => e.toJson()).toList(),
      'customer_delivery_info_id': customerDeliveryInfoId,
      'restaurant_name': restaurantName,
      'restaurant_address': restaurantAddress,
      'customer_address': customerAddress,
      'customer_zip_code': customerZipCode,
      'distance': distance,
      'estimated_time': estimatedTime,
      'price': price,
      'status': status,
    };
  }
  
  /// Extract UK postcode from address string
  /// UK postcode format: [A-Z]{1,2}[0-9]{1,2} [0-9][A-Z]{2}
  /// Examples: "PR4 5FE", "PR25 2UN", "SW1A 1AA"
  static String? _extractPostcodeFromAddress(String address) {
    if (address.isEmpty) return null;
    
    // UK postcode regex pattern: 1-2 letters, 1-2 digits, space, 1 digit, 2 letters
    final postcodePattern = RegExp(r'\b([A-Z]{1,2}[0-9]{1,2}\s?[0-9][A-Z]{2})\b', caseSensitive: false);
    
    // Try to find postcode in the address
    final match = postcodePattern.firstMatch(address);
    if (match != null) {
      String postcode = match.group(1) ?? '';
      // Ensure there's a space in the postcode (some might be without space)
      if (!postcode.contains(' ')) {
        // Insert space before last 3 characters (e.g., "PR45FE" -> "PR4 5FE")
        if (postcode.length >= 5) {
          postcode = '${postcode.substring(0, postcode.length - 3)} ${postcode.substring(postcode.length - 3)}';
        }
      }
      return postcode.toUpperCase();
    }
    
    return null;
  }
  
  /// Calculate estimated time from distance if not provided by API
  /// Uses average speed of 35 km/h for city delivery
  static String? _calculateEstimatedTime(String? apiEstimatedTime, double? distance) {
    // If API provides estimated time, use it
    if (apiEstimatedTime != null && apiEstimatedTime.isNotEmpty) {
      return apiEstimatedTime;
    }
    
    // If distance is available, calculate estimated time
    if (distance != null && distance > 0) {
      const double averageSpeedKmph = 35.0; // Average speed for city delivery in km/h
      double timeInHours = distance / averageSpeedKmph;
      int timeInMinutes = (timeInHours * 60).round();
      
      // Minimum 5 minutes, maximum 120 minutes
      if (timeInMinutes < 5) {
        timeInMinutes = 5;
      } else if (timeInMinutes > 120) {
        timeInMinutes = 120;
      }
      
      return '$timeInMinutes mins';
    }
    
    // Return null if neither API time nor distance is available
    return null;
  }
  
  // Check if job is pending - only return true if status is explicitly 'pending' from API
  bool get isPending {
    return status != null && 
           status!.toLowerCase() == 'pending';
  }
}

// Restaurant information nested object
class RestaurantInfo {
  int? id;
  String? name;
  String? address;
  String? phone;
  String? restaurantEmail;
  String? logo;
  String? latitude;
  String? longitude;
  String? highestDiscountPercentage;
  String? expectedDeliveryCharges;

  RestaurantInfo({
    this.id,
    this.name,
    this.address,
    this.phone,
    this.restaurantEmail,
    this.logo,
    this.latitude,
    this.longitude,
    this.highestDiscountPercentage,
    this.expectedDeliveryCharges,
  });

  factory RestaurantInfo.fromJson(Map<String, dynamic> json) {
    return RestaurantInfo(
      id: json['id'] != null
          ? (json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()))
          : null,
      name: json['name'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      restaurantEmail: json['restaurant_email'] as String?,
      logo: json['logo'] as String?,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      highestDiscountPercentage: json['highest_discount_percentage'] as String?,
      expectedDeliveryCharges: json['expected_delivery_charges'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'restaurant_email': restaurantEmail,
      'logo': logo,
      'latitude': latitude,
      'longitude': longitude,
      'highest_discount_percentage': highestDiscountPercentage,
      'expected_delivery_charges': expectedDeliveryCharges,
    };
  }
}

// Customer delivery info item (from the array)
class CustomerDeliveryInfoItem {
  int? id; // This is the ID we need for status updates!
  int? restaurantDeliveryRequestId;
  int? riderId;
  String? customerName;
  String? customerContact;
  String? customerAddress;
  double? customerLat;
  double? customerLng;
  String? customerCity;
  String? customerState;
  String? customerZipCode;
  String? customerApt;
  String? customerAddressType;
  String? riderCharges;
  String? restaurantCharges;
  String? totalDistance;
  String? status;
  int? isPaidToRider;
  int? receivedFromRestaurant;
  String? createdAt;
  String? updatedAt;

  CustomerDeliveryInfoItem({
    this.id,
    this.restaurantDeliveryRequestId,
    this.riderId,
    this.customerName,
    this.customerContact,
    this.customerAddress,
    this.customerLat,
    this.customerLng,
    this.customerCity,
    this.customerState,
    this.customerZipCode,
    this.customerApt,
    this.customerAddressType,
    this.riderCharges,
    this.restaurantCharges,
    this.totalDistance,
    this.status,
    this.isPaidToRider,
    this.receivedFromRestaurant,
    this.createdAt,
    this.updatedAt,
  });

  factory CustomerDeliveryInfoItem.fromJson(Map<String, dynamic> json) {
    return CustomerDeliveryInfoItem(
      id: json['id'] != null
          ? (json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()))
          : null,
      restaurantDeliveryRequestId: json['restaurant_delivery_request_id'] != null
          ? (json['restaurant_delivery_request_id'] is int
              ? json['restaurant_delivery_request_id'] as int
              : int.tryParse(json['restaurant_delivery_request_id'].toString()))
          : null,
      riderId: json['rider_id'] != null
          ? (json['rider_id'] is int ? json['rider_id'] as int : int.tryParse(json['rider_id'].toString()))
          : null,
      customerName: json['customer_name'] as String?,
      customerContact: json['customer_contact'] as String?,
      customerAddress: json['customer_address'] as String?,
      customerLat: json['customer_lat'] != null
          ? (json['customer_lat'] is double
              ? json['customer_lat'] as double
              : json['customer_lat'] is int
                  ? (json['customer_lat'] as int).toDouble()
                  : double.tryParse(json['customer_lat'].toString()))
          : null,
      customerLng: json['customer_lng'] != null
          ? (json['customer_lng'] is double
              ? json['customer_lng'] as double
              : json['customer_lng'] is int
                  ? (json['customer_lng'] as int).toDouble()
                  : double.tryParse(json['customer_lng'].toString()))
          : null,
      customerCity: json['customer_city'] as String?,
      customerState: json['customer_state'] as String?,
      customerZipCode: json['customer_zip_code'] as String?,
      customerApt: json['customer_apt'] as String?,
      customerAddressType: json['customer_address_type'] as String?,
      riderCharges: json['rider_charges'] as String?,
      restaurantCharges: json['restaurant_charges'] as String?,
      totalDistance: json['total_distance'] as String?,
      status: json['status'] as String?,
      isPaidToRider: json['is_paid_to_rider'] != null
          ? (json['is_paid_to_rider'] is int ? json['is_paid_to_rider'] as int : int.tryParse(json['is_paid_to_rider'].toString()))
          : null,
      receivedFromRestaurant: json['received_from_restaurant'] != null
          ? (json['received_from_restaurant'] is int ? json['received_from_restaurant'] as int : int.tryParse(json['received_from_restaurant'].toString()))
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_delivery_request_id': restaurantDeliveryRequestId,
      'rider_id': riderId,
      'customer_name': customerName,
      'customer_contact': customerContact,
      'customer_address': customerAddress,
      'customer_lat': customerLat,
      'customer_lng': customerLng,
      'customer_city': customerCity,
      'customer_state': customerState,
      'customer_zip_code': customerZipCode,
      'customer_apt': customerApt,
      'customer_address_type': customerAddressType,
      'rider_charges': riderCharges,
      'restaurant_charges': restaurantCharges,
      'total_distance': totalDistance,
      'status': status,
      'is_paid_to_rider': isPaidToRider,
      'received_from_restaurant': receivedFromRestaurant,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
