import 'dart:io';

class VehicleDetails {
  // List<File> images;
  File? v5Image;
  File? motImage;
  File? leftSideImage;
  File? rightSideImage;
  File? documents;
  int? vehicleTypeId;

  VehicleDetails({
    this.vehicleTypeId,
    this.v5Image,
    this.motImage,
    this.leftSideImage,
    this.rightSideImage,
    this.documents,
  });

  factory VehicleDetails.fromJson(Map<String, dynamic> json) {
    return VehicleDetails(
        vehicleTypeId: json['vehicle_type_id'],
        // images: (json['images'] as List).map((path) => File(path)).toList(),
        v5Image: json['v5'] != null ? File(json['v5']) : null,
        motImage: json['mot'] != null ? File(json['mot']) : null,
        leftSideImage: json['left_side_image'] != null ? File(json['left_side_image']) : null,
        rightSideImage: json['ride_side_image'] != null ? File(json['ride_side_image']) : null,
        documents: json['documents'] != null ? File(json['documents']) : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'documents': documents?.path,
    };
  }

  static List<VehicleDetails> listFromJson(
      List<Map<String, dynamic>> jsonList) {
    return jsonList.map((json) => VehicleDetails.fromJson(json)).toList();
  }

  static List<Map<String, dynamic>> listToJson(List<VehicleDetails> vehicles) {
    return vehicles.map((vehicle) => vehicle.toJson()).toList();
  }
}
