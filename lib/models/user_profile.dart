// ignore_for_file: must_be_immutable
import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  int? id;
  String? name;
  String? email;
  String? emailVerifiedAt;
  int? status;
  int? restaurantId;
  int? userTypeId;
  String? fcmToken;
  String? locationId;
  double? lat;
  double? lng;
  String? image;
  String? contactNumber;
  String? createdAt;
  String? updatedAt;
  int userOnline = 0;
  int riderBusy = 0;
  int verified = 0;
  int isDocumentsVerified = 0;
  int isAddressAdded = 0;
  int isLicenseAdded = 0;
  int isVehicleAdded = 0;

  UserProfile(
    this.userOnline,
    this.riderBusy,
    this.verified,
    this.isDocumentsVerified,
    this.isAddressAdded,
    this.isLicenseAdded,
    this.isVehicleAdded, {
    this.id,
    this.name,
    this.email,
    this.emailVerifiedAt,
    this.status,
    this.restaurantId,
    this.userTypeId,
    this.fcmToken,
    this.locationId,
    this.lat,
    this.lng,
    this.image,
    this.contactNumber,
    this.createdAt,
    this.updatedAt,
  });

  UserProfile.fromJson(Map<String, dynamic> json) {
    id = _toInt(json['id']);
    name = json['name'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    status = _toInt(json['status']);
    restaurantId = _toInt(json['restaurant_id']);
    userTypeId = _toInt(json['user_type_id']);
    fcmToken = json['fcm_token'];
    locationId = json['location_id']?.toString();
    lat = _toDouble(json['lat']);
    lng = _toDouble(json['lng']);
    image = json['image'];
    contactNumber = json['contact_number'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    userOnline = _toInt(json['user_online']) ?? 0;
    riderBusy = _toInt(json['rider_busy']) ?? 0;
    verified = _toInt(json['verified']) ?? 0;
    isDocumentsVerified = _toInt(json['is_documents_verified']) ?? 0;
    isAddressAdded = _toInt(json['is_address_added']) ?? 0;
    isLicenseAdded = _toInt(json['is_license_added']) ?? 0;
    isVehicleAdded = _toInt(json['is_vehicle_added']) ?? 0;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is bool) return value ? 1 : 0;
    return int.tryParse(value.toString());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['email_verified_at'] = emailVerifiedAt;
    data['status'] = status;
    data['restaurant_id'] = restaurantId;
    data['user_type_id'] = userTypeId;
    data['fcm_token'] = fcmToken;
    data['location_id'] = locationId;
    data['lat'] = lat;
    data['lng'] = lng;
    data['image'] = image;
    data['contact_number'] = contactNumber;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['user_online'] = userOnline;
    data['rider_busy'] = riderBusy;
    data['verified'] = verified;
    data['is_documents_verified'] = isDocumentsVerified;
    data['is_license_added'] = isLicenseAdded;
    data['is_address_added'] = isAddressAdded;
    data['is_vehicle_added'] = isVehicleAdded;
    return data;
  }

  @override
  List<Object?> get props => throw UnimplementedError();

  factory UserProfile.dummyObj() => UserProfile(
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        name: "",
        email: "",
        id: -1, // Change id to Agent id
        fcmToken: '',
        createdAt: "",
        updatedAt: "",
      );
}
