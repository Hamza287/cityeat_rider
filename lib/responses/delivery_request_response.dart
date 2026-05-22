import 'package:rider/responses/base_responses/base_response.dart';
import 'package:rider/responses/cart_response.dart';

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

String? _parseString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

class ActiveRequestResponse extends BaseResponse {
  DeliveryRequestModel? body;

  // ignore: use_super_parameters
  ActiveRequestResponse(success, error, {this.body})
      : super(success, error: error);

  ActiveRequestResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null
        ? DeliveryRequestModel.fromJson(json['body'])
        : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}

class DeliveryRequestModel {
  List<DeliveryRequest>? deliveryRequests;

  DeliveryRequestModel({
    this.deliveryRequests,
  });

  DeliveryRequestModel.fromJson(
    Map<String, dynamic> json,
  ) {
    if (json['delivery_requests'] != null) {
      deliveryRequests = <DeliveryRequest>[];
      json['delivery_requests'].forEach((v) {
        deliveryRequests?.add(DeliveryRequest.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['delivery_requests'] = deliveryRequests;

    return data;
  }
}

class DeliveryRequest {
  int? id;
  int? restaurantId;
  String? createdAt;
  String? updatedAt;
  Restaurant? restaurant;
  List<CustomerDeliveryInfo>? customerDeliveryInfo;
  double? totalEarning;
  bool showMore = false;
  int rideCompleted = 0;
  DeliveryRequest({
    this.id,
    this.restaurantId,
    this.createdAt,
    this.updatedAt,
    this.restaurant,
    this.customerDeliveryInfo,
    this.totalEarning,
    this.rideCompleted = 0,
  });

  DeliveryRequest.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    restaurantId = _parseInt(json['restaurant_id']);
    createdAt = _parseString(json['created_at']);
    updatedAt = _parseString(json['updated_at']);
    restaurant = json['restaurant'] != null
        ? Restaurant.fromJson(json['restaurant'])
        : null;
    if (json['customer_delivery_info'] != null) {
      customerDeliveryInfo = (json['customer_delivery_info'] as List)
          .map((e) => CustomerDeliveryInfo.fromJson(e))
          .toList();
    }
    totalEarning = totalEarningsfromRide();
    rideCompleted = _parseInt(json['is_rider_completed']) ?? 0;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['restaurant_id'] = restaurantId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (restaurant != null) {
      data['restaurant'] = restaurant!.toJson();
    }
    if (customerDeliveryInfo != null) {
      data['customer_delivery_info'] =
          customerDeliveryInfo!.map((e) => e.toJson()).toList();
    }
    data['is_rider_completed'] = rideCompleted;
    return data;
  }

  double totalEarningsfromRide() {
    final chargesList = customerDeliveryInfo
            ?.map((e) => double.tryParse(e.riderCharges?.toString() ?? '0'))
            .whereType<double>()
            .toList() ??
        [];

    return chargesList.fold(0.0, (sum, value) => sum + value);
  }
}

class CustomerDeliveryInfo {
  int? id;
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

  CustomerDeliveryInfo({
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

  CustomerDeliveryInfo.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    restaurantDeliveryRequestId =
        _parseInt(json['restaurant_delivery_request_id']);
    riderId = _parseInt(json['rider_id']);
    customerName = _parseString(json['customer_name']);
    customerContact = _parseString(json['customer_contact']);
    customerAddress = _parseString(json['customer_address']);
    customerLat = _parseDouble(json['customer_lat']);
    customerLng = _parseDouble(json['customer_lng']);
    customerCity = _parseString(json['customer_city']);
    customerState = _parseString(json['customer_state']);
    customerZipCode = _parseString(json['customer_zip_code']);
    customerApt = _parseString(json['customer_apt']);
    customerAddressType = _parseString(json['customer_address_type']);
    riderCharges = _parseString(json['rider_charges']);
    restaurantCharges = _parseString(json['restaurant_charges']);
    totalDistance = _parseString(json['total_distance']);
    status = _parseString(json['status']);
    isPaidToRider = _parseInt(json['is_paid_to_rider']);
    receivedFromRestaurant = _parseInt(json['received_from_restaurant']);
    createdAt = _parseString(json['created_at']);
    updatedAt = _parseString(json['updated_at']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['restaurant_delivery_request_id'] = restaurantDeliveryRequestId;
    data['rider_id'] = riderId;
    data['customer_name'] = customerName;
    data['customer_contact'] = customerContact;
    data['customer_address'] = customerAddress;
    data['customer_lat'] = customerLat;
    data['customer_lng'] = customerLng;
    data['customer_city'] = customerCity;
    data['customer_state'] = customerState;
    data['customer_zip_code'] = customerZipCode;
    data['customer_apt'] = customerApt;
    data['customer_address_type'] = customerAddressType;
    data['rider_charges'] = riderCharges;
    data['restaurant_charges'] = restaurantCharges;
    data['total_distance'] = totalDistance;
    data['status'] = status;
    data['is_paid_to_rider'] = isPaidToRider;
    data['received_from_restaurant'] = receivedFromRestaurant;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
