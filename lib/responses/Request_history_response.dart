import 'package:rider/responses/base_responses/base_response.dart';
import 'package:rider/responses/delivery_request_response.dart';

class RequestHistoryResponse extends BaseResponse {
  DeliveryRequestModel? body;

  // ignore: use_super_parameters
  RequestHistoryResponse(success, error, {this.body})
      : super(success, error: error);

  RequestHistoryResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    if (json['body'] != null) {
      body = json['body'] != null
          ? DeliveryRequestModel.fromJson(json['body'])
          : null;
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}
