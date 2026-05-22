import 'package:rider/responses/base_responses/base_response.dart';
import 'package:rider/responses/delivery_request_response.dart';


class EarningsRequestResponse extends BaseResponse {
  Body? body;

  EarningsRequestResponse(success, error, {this.body})
      : super(success, error: error);

  EarningsRequestResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'];
    error = json['error'];
    body = json['body'] != null ? Body.fromJson(json['body']) : null;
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

class Body {
  List<DeliveryRequest>? pendingAmounts;
  List<DeliveryRequest>? clearedAmounts;

  Body({this.pendingAmounts, this.clearedAmounts});

  Body.fromJson(Map<String, dynamic> json) {
    if (json['pending_amounts'] != null) {
      pendingAmounts = <DeliveryRequest>[];
      json['pending_amounts'].forEach((v) {
        pendingAmounts!.add(DeliveryRequest.fromJson(v));
      });
    }
    if (json['cleared_amounts'] != null) {
      clearedAmounts = <DeliveryRequest>[];
      json['cleared_amounts'].forEach((v) {
        clearedAmounts!.add(DeliveryRequest.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pendingAmounts != null) {
      data['pending_amounts'] = pendingAmounts!.map((v) => v.toJson()).toList();
    }
    if (clearedAmounts != null) {
      data['cleared_amounts'] = clearedAmounts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
