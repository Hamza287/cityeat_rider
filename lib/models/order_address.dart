class OrderAddress {
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  int? id;
  String? lat;
  String? lang;
  String? type;
  String? address;
  String? zipCode;
  int? userId;
  String? updatedAt;
  String? createdAt;
  dynamic deletedAt;

  OrderAddress(
      {this.id,
      this.lat,
      this.lang,
      this.type,
      this.address,
      this.zipCode,
      this.userId,
      this.updatedAt,
      this.createdAt,
      this.deletedAt});

  OrderAddress.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    lat = _parseString(json['lat']);
    lang = _parseString(json['lang']);
    type = _parseString(json['type']);
    address = _parseString(json['address']);
    zipCode = _parseString(json['zip_code']);
    userId = _parseInt(json['user_id']);
    updatedAt = _parseString(json['updated_at']);
    createdAt = _parseString(json['created_at']);
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['lat'] = lat;
    data['lang'] = lang;
    data['type'] = type;
    data['address'] = address;
    data['zip_code'] = zipCode;
    data['user_id'] = userId;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
