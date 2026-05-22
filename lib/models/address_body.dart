class Address {
  String street;
  String building;
  String city;
  String state;
  String zipCode;
  double lat;
  double lng;

  Address({
    required this.street,
    required this.building,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.lat,
    required this.lng,
  });

  // Factory method to create an instance of the model from JSON
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: _parseString(json['address'] ?? json['street']),
      building: _parseString(json['apt'] ?? json['building']),
      city: _parseString(json['city']),
      state: _parseString(json['state']),
      zipCode: _parseString(json['zip_code']),
      lat: _parseDouble(json['lat']),
      lng: _parseDouble(json['lang']),
    );
  }

  // Method to convert the model to JSON
  Map<String, dynamic> toJson() {
    return {
      'address': street,  // API expects 'address' not 'street'
      'apt': building,    // API expects 'apt' not 'building'
      'city': city,
      'state': state,
      'zip_code': zipCode,
      'lat': lat,
      'lang': lng,
    };
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
