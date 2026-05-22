import 'package:http/http.dart';
import 'package:rider/app/app.logger.dart';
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

class DeliveryNotificationModel {
  List<RequestModel>? deliveryRequests;
  Restaurant? restaurant;

  DeliveryNotificationModel({
    this.deliveryRequests,
    this.restaurant,
  });

  DeliveryNotificationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    if (json['delivery_requests'] != null) {
      deliveryRequests = <RequestModel>[];
      json['delivery_requests'].forEach((v) {
        deliveryRequests?.add(RequestModel.fromJson(v));
      });
    }
    if (json['restaurant'] != null) {
      getLogger("").wtf(json['restaurant']);
      restaurant = Restaurant.fromJson(json['restaurant']);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['delivery_requests'] = deliveryRequests;
    data['restaurant'] = restaurant;

    return data;
  }
}

class RequestModel {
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
  double? riderCharges;
  String? restaurantCharges;
  String? totalDistance;
  String? status;
  int? isPaidToRider;
  int? receivedFromRestaurant;
  String? createdAt;
  String? updatedAt;
  RestaurantDeliveryRequest? restaurantDeliveryRequest;

  RequestModel(
      {this.id,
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
      this.restaurantDeliveryRequest});

  RequestModel.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']) ?? 0;
    restaurantDeliveryRequestId =
        _parseInt(json['restaurant_delivery_request_id']);
    riderId = _parseInt(json['rider_id']);
    customerName = _parseString(json['customer_name']);
    customerContact = _parseString(json['customer_contact']);
    customerAddress = _parseString(json['customer_address']);
    customerLat = _parseDouble(json['customer_lat']) ?? 0;
    customerLng = _parseDouble(json['customer_lng']) ?? 0;
    customerCity = _parseString(json['customer_city']);
    customerState = _parseString(json['customer_state']);
    customerZipCode = _parseString(json['customer_zip_code']);
    customerApt = _parseString(json['customer_apt']);
    customerAddressType = _parseString(json['customer_address_type']);
    riderCharges = _parseDouble(json['rider_charges']);
    restaurantCharges = _parseString(json['restaurant_charges']);
    totalDistance = _parseString(json['total_distance']);
    status = _parseString(json['status']);
    isPaidToRider = _parseInt(json['is_paid_to_rider']);
    receivedFromRestaurant = _parseInt(json['received_from_restaurant']);
    createdAt = _parseString(json['created_at']);
    updatedAt = _parseString(json['updated_at']);
    restaurantDeliveryRequest = json['restaurant_delivery_request'] != null
        ? RestaurantDeliveryRequest.fromJson(
            json['restaurant_delivery_request'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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
    data['data[rider_charges'] = riderCharges;
    data['restaurant_charges'] = restaurantCharges;
    data['total_distance'] = totalDistance;
    data['status'] = status;
    data['is_paid_to_rider'] = isPaidToRider;
    data['received_from_restaurant'] = receivedFromRestaurant;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (restaurantDeliveryRequest != null) {
      data['restaurant_delivery_request'] =
          restaurantDeliveryRequest!.toJson();
    }

    return data;
  }
}

class RestaurantDeliveryRequest {
  int? id;
  int? restaurantId;
  String? createdAt;
  String? updatedAt;
  Restaurant? restaurant;

  RestaurantDeliveryRequest(
      {this.id,
      this.restaurantId,
      this.createdAt,
      this.updatedAt,
      this.restaurant});

  RestaurantDeliveryRequest.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    restaurantId = _parseInt(json['restaurant_id']);
    createdAt = _parseString(json['created_at']);
    updatedAt = _parseString(json['updated_at']);
    restaurant = json['restaurant'] != null
        ? Restaurant.fromJson(json['restaurant'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['restaurant_id'] = restaurantId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (restaurant != null) {
      data['restaurant'] = restaurant!.toJson();
    }
    return data;
  }
}
