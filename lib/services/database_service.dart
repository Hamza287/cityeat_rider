import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/constants/end_points.dart';
import 'package:rider/models/address_body.dart';
import 'package:rider/models/auth_models/login_body.dart';
import 'package:rider/models/auth_models/signup_body.dart';
import 'package:rider/models/bank_details_body.dart';
import 'package:rider/models/license_body.dart';
import 'package:rider/models/location_body.dart';
import 'package:rider/models/update_profile_body.dart';
import 'package:rider/responses/Request_history_response.dart';
import 'package:rider/responses/active_order_response.dart';
import 'package:rider/responses/address_response.dart';
import 'package:rider/responses/base_responses/base_response.dart';
import 'package:rider/responses/auth_response.dart';
import 'package:rider/responses/base_responses/request_response.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/documents_response.dart';
import 'package:rider/responses/earnings_response.dart';
import 'package:rider/responses/job_pool_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/responses/profile_response.dart';
import 'package:rider/responses/ratings_response.dart';
import 'package:rider/responses/request_earning_response.dart';
import 'package:rider/responses/specific_order_response.dart';
import 'package:rider/responses/vehicle_type.dart';
import 'package:rider/responses/vehicles_response.dart';
import 'package:rider/services/api_service.dart';
import 'package:rider/services/auth_service.dart';
import 'package:rider/services/update_profile_response.dart';
import '../models/vehicle_details_body.dart';

class DatabaseService {
  ///log
  var log = getLogger("DatabaseRepoService");

  ///services
  final ApiService _apiServices = locator<ApiService>();
  ApiService get apiServices => _apiServices;

  /// Compress image before uploading
  /// Returns compressed file or original file if compression fails
  Future<File> _compressImage(File imageFile) async {
    try {
      final filePath = imageFile.absolute.path;
      final originalSize = imageFile.lengthSync();
      final originalSizeKB = (originalSize / 1024).toStringAsFixed(2);
      final originalSizeMB = (originalSize / (1024 * 1024)).toStringAsFixed(2);
      
      log.d('📸 Starting image compression');
      log.d('   - File path: $filePath');
      log.d('   - Original size: $originalSize bytes ($originalSizeKB KB / $originalSizeMB MB)');
      
      final lastIndex = filePath.lastIndexOf(RegExp(r'\.(png|jpg|jpeg)'));
      
      if (lastIndex == -1) {
        // If not an image file, return original
        log.d('   - ⚠️ Not an image file, skipping compression');
        return imageFile;
      }

      final extension = filePath.substring(lastIndex);
      final outPath = '${filePath.substring(0, lastIndex)}_compressed$extension';
      
      log.d('   - Compressing with quality: 85%, max dimensions: 1024x1024');
      log.d('   - Output path: $outPath');
      
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        filePath,
        outPath,
        quality: 85, // Quality: 0-100 (85 is a good balance)
        minWidth: 1024, // Max width
        minHeight: 1024, // Max height
      );

      if (compressedFile != null) {
        final compressedFileObj = File(compressedFile.path);
        final compressedSize = compressedFileObj.lengthSync();
        final compressedSizeKB = (compressedSize / 1024).toStringAsFixed(2);
        final compressedSizeMB = (compressedSize / (1024 * 1024)).toStringAsFixed(2);
        final reductionPercent = ((1 - compressedSize / originalSize) * 100).toStringAsFixed(1);
        final sizeReduction = originalSize - compressedSize;
        final sizeReductionKB = (sizeReduction / 1024).toStringAsFixed(2);
        final sizeReductionMB = (sizeReduction / (1024 * 1024)).toStringAsFixed(2);
        
        log.d('✅ Image compression successful!');
        log.d('   - Original size: $originalSize bytes ($originalSizeKB KB / $originalSizeMB MB)');
        log.d('   - Compressed size: $compressedSize bytes ($compressedSizeKB KB / $compressedSizeMB MB)');
        log.d('   - Size reduction: $sizeReduction bytes ($sizeReductionKB KB / $sizeReductionMB MB)');
        log.d('   - Compression ratio: $reductionPercent% reduction');
        return compressedFileObj;
      } else {
        log.w('⚠️ Compression returned null, using original file');
        log.w('   - Original size: $originalSize bytes ($originalSizeKB KB / $originalSizeMB MB)');
        return imageFile;
      }
    } catch (e, stackTrace) {
      log.e('❌ Error compressing image: $e');
      log.e('   - Stack trace: $stackTrace');
      log.e('   - Using original file');
      // Return original file if compression fails
      return imageFile;
    }
  }
  // ///profile
  // @override
  Future<ProfileResponse> getUserProfile() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.userProfile);
    return ProfileResponse.fromJson(response.data);
  }

  // ///token update
  // @override
  Future<BaseResponse> updateFcmToken(String deviceId, String token) async {
    final RequestResponse response = await apiServices.post(
      endPoint: EndPoints.fcmToken,
      data: {
        'device_id': deviceId,
        'fcm_token': token,
      },
    );
    return BaseResponse.fromJson(response.data);
  }

  // ///token clear
  // @override
  Future<BaseResponse> clearFcmToken(String deviceId) async {
    final RequestResponse response = await apiServices.post(
      endPoint: EndPoints.clearFcmToken,
      data: {'device_id': deviceId},
    );
    return BaseResponse.fromJson(response.data);
  }

  ///create account
  // @override
  Future<AuthResponse> createAccount(SignUpBody body) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.signUp, queryParameters: body.toJson());
    return AuthResponse.fromJson(response.data);
  }

  ///login (email,password)
  // @override
  Future<AuthResponse> loginWithEmailAndPassword(LoginBody body) async {
    final RequestResponse response =
        await apiServices.post(endPoint: EndPoints.login, data: body.toJson());
    return AuthResponse.fromJson(response.data);
  }

  ///login (email,password)
  // @override
  Future<RequestResponse> forgotPassword(String email) async {
    final RequestResponse response = await apiServices
        .post(endPoint: EndPoints.forgotPassword, data: {"email": email});
    return response;
  }

  ///reset password
  // @override
  Future<RequestResponse> resetPassword(
      String otp, String email, String newPass) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.resetPassword,
        data: {"email": email, "code": otp, "password": newPass});
    return response;
  }

  ///update location
  // @override
  Future<dynamic> updateLocation(LocationBody body) async {
    final RequestResponse response = await apiServices.post(
        endPoint:
            body.id != null ? EndPoints.updateLocation : EndPoints.location,
        data: body.toJson());
    return response.data;
  }

  ///verify otp
  // @override
  Future<AuthResponse> verifyOTP(String email, String otp) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.verifyOtp, data: {"email": email, "code": otp});
    return AuthResponse.fromJson(response.data);
  }

  ///sent otp
  // @override
  Future<dynamic> generateOTP(String email) async {
    final RequestResponse response = await apiServices
        .post(endPoint: EndPoints.generateOTP, data: {"email": email});
    return response.data;
  }

  ///
  //delete location
  Future<dynamic> deleteAccount() async {
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.deleteAccount,
    );
    return response.data;
  }

  ///
  //add vehicle
  Future<dynamic> addVehicleDetails(VehicleDetails details) async {
    final formData = FormData.fromMap({
      if (details.v5Image != null)
        'v5': await MultipartFile.fromFile(
            (await _compressImage(details.v5Image!)).path),
      if (details.motImage != null)
        'mot': await MultipartFile.fromFile(
            (await _compressImage(details.motImage!)).path),
      if (details.documents != null)
        'document': await MultipartFile.fromFile(details.documents?.path ?? ""),
      if (details.vehicleTypeId != null)
        'vehicle_type_id': details.vehicleTypeId,
    });

    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.addVehicleDetails, data: formData);
    return response.data;
  }

  ///
  //add identity (driving license only - front and back images)
  Future<dynamic> addIdentity(LicenseBody body) async {
    final formData = FormData.fromMap({
      if (body.frontImage != null)
        'front_image': await MultipartFile.fromFile(
            (await _compressImage(body.frontImage!)).path),
      if (body.backImage != null)
        'back_image': await MultipartFile.fromFile(
            (await _compressImage(body.backImage!)).path),
    });
    final RequestResponse response =
        await apiServices.post(endPoint: EndPoints.addIdentity, data: formData);
    return response.data;
  }

  ///
  //add documents (business insurance, vehicle insurance, right to work, national insurance number)
  Future<dynamic> addDocuments({
    File? businessInsuranceImage,
    File? vehicleInsuranceImage,
    String? rightToWork,
    String? nationalInsuranceNumber,
    File? nationalInsuranceImage,
  }) async {
    final formData = FormData.fromMap({
      if (businessInsuranceImage != null)
        'business_insurance': await MultipartFile.fromFile(
            (await _compressImage(businessInsuranceImage)).path),
      if (vehicleInsuranceImage != null)
        'vehicle_insurance': await MultipartFile.fromFile(
            (await _compressImage(vehicleInsuranceImage)).path),
      if (rightToWork != null && rightToWork.isNotEmpty)
        'right_to_work': rightToWork,
      if (nationalInsuranceNumber != null && nationalInsuranceNumber.isNotEmpty)
        'ni_number': nationalInsuranceNumber,
      if (nationalInsuranceImage != null)
        'ni_image': await MultipartFile.fromFile(
            (await _compressImage(nationalInsuranceImage)).path),
    });
    final RequestResponse response =
        await apiServices.post(endPoint: EndPoints.addDocuments, data: formData);
    return response.data;
  }

  //get vehicle type
  Future<VehicleTypeResponse> getVehicleType() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.vehicleType);
    return VehicleTypeResponse.fromJson(response.data);
  }

  //add address
  Future<dynamic> addAddress(Address body) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.addAddress, data: body.toJson());
    return response.data;
  }

  //get bank details
  Future<dynamic> getBankDetails() async {
    log.d('📤 DatabaseService.getBankDetails() called');
    log.d('   - Endpoint: ${EndPoints.getBankDetails}');
    
    try {
      final RequestResponse response = await apiServices.get(
          endPoint: EndPoints.getBankDetails);
      
      log.d('📥 API Response received');
      log.d('   - Response Success: ${response.success}');
      log.d('   - Response Data: ${response.data}');
      
      return response.data;
    } catch (e, stackTrace) {
      log.e('💥 Exception in getBankDetails: $e');
      log.e('📚 Stack Trace: $stackTrace');
      rethrow;
    }
  }

  //update bank details
  Future<dynamic> updateBankDetails(BankDetails body, String accountTitle) async {
    log.d('📤 DatabaseService.updateBankDetails() called');
    log.d('   - Account Title: $accountTitle');
    log.d('   - Bank Details ID: ${body.id}');
    log.d('   - Bank Details: ${body.toJson()}');
    
    if (body.id == null) {
      log.e('❌ Bank Details ID is null, cannot update');
      throw Exception('Bank Details ID is required for update');
    }
    
    try {
      // Format sort code with dashes (e.g., 222211 -> 22-22-11)
      String formattedSortCode = body.sortCode;
      if (formattedSortCode.length == 6 && !formattedSortCode.contains('-')) {
        formattedSortCode = '${formattedSortCode.substring(0, 2)}-${formattedSortCode.substring(2, 4)}-${formattedSortCode.substring(4, 6)}';
      }
      
      // API expects ID in URL path: /rider/v1/bank/{id}
      final endpoint = '${EndPoints.getBankDetails}/${body.id}';
      log.d('   - Endpoint: $endpoint');
      
      // Use JSON body as per API documentation
      final jsonData = {
        'account_title': accountTitle,
         'bank_name': body.bankName,
        'sort_code': formattedSortCode,
        'account_number': body.accountNumber,
      };
      
      log.d('   - JSON Data: account_title=$accountTitle, bank_name=${body.bankName}, sort_code=$formattedSortCode, account_number=${body.accountNumber}');
      log.d('   - Request method: PUT (as required by API)');
      
      final RequestResponse response = await apiServices.put(
          endPoint: endpoint, data: jsonData);
      
      log.d('📥 API Response received');
      log.d('   - Response Success: ${response.success}');
      log.d('   - Response Data: ${response.data}');
      
      return response.data;
    } catch (e, stackTrace) {
      log.e('💥 Exception in updateBankDetails: $e');
      log.e('📚 Stack Trace: $stackTrace');
      rethrow;
    }
  }

  //add bank details
  Future<dynamic> addBankDetails(BankDetails body, String accountTitle) async {
    log.d('📤 DatabaseService.addBankDetails() called');
    log.d('   - Endpoint: ${EndPoints.addBankDetails}');
    log.d('   - Account Title: $accountTitle');
    log.d('   - Bank Details: ${body.toJson()}');
    
    try {
      // Format sort code with dashes (e.g., 222211 -> 22-22-11)
      String formattedSortCode = body.sortCode;
      if (formattedSortCode.length == 6 && !formattedSortCode.contains('-')) {
        formattedSortCode = '${formattedSortCode.substring(0, 2)}-${formattedSortCode.substring(2, 4)}-${formattedSortCode.substring(4, 6)}';
      }
      
      // Use FormData as required by the API
      final formData = FormData.fromMap({
        'account_title': accountTitle,
         'bank_name': body.bankName,
        'sort_code': formattedSortCode,
        'account_number': body.accountNumber,
      });
      
      log.d('   - FormData: account_title=$accountTitle, bank_name=${body.bankName}, sort_code=$formattedSortCode, account_number=${body.accountNumber}');
      
      final RequestResponse response = await apiServices.post(
          endPoint: EndPoints.addBankDetails, data: formData);
      
      log.d('📥 API Response received');
      log.d('   - Response Success: ${response.success}');
      log.d('   - Response Data Type: ${response.data.runtimeType}');
      log.d('   - Response Data: ${response.data}');
      
      final responseData = response.data;
      log.d('   - Response Success (from data): ${responseData['success']}');
      log.d('   - Response Error: ${response.error}');
      log.d('   - Response Error (from data): ${responseData['error']}');
      log.d('   - Response Message (from data): ${responseData['message']}');
      log.d('   - Response Body (from data): ${responseData['body']}');
      
      // Ensure we always return a Map with consistent structure
      return {
        'success': responseData['success'] ?? response.success,
        'error': responseData['error'] ?? response.error,
        'message': responseData['message'],
        ...responseData, // Include all other fields
      };
    } catch (e, stackTrace) {
      log.e('💥 Exception in addBankDetails: $e');
      log.e('📚 Stack Trace: $stackTrace');
      rethrow;
    }
  }

  //dispute
  Future<dynamic> dispute(String obj, String title, String desc) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.dispute,
        data: {
          "feedback_for": title,
          "feedback_title": title,
          "feedback_description": desc
        });
    return response.data;
  }

  ///
  //update profile
  Future<UpdateProfileResponse> updateProfile(UpdateProfileBody body) async {
    log.wtf(body.profileImage?.path);
    final formData = FormData.fromMap({
      if (body.profileImage?.path != null)
        'image': await MultipartFile.fromFile(
            (await _compressImage(body.profileImage!)).path),
      'name': body.name,
      'contact_number': body.phone,
    });
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateProfile, data: formData);
    if (response.success) {
      await locator<AuthService>().getUserProfile;
    }

    return UpdateProfileResponse.fromJson(response.data);
  }

//change my password
  Future<dynamic> changeMyPassword(String oldPass, String newPass) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.changePassword,
        data: {"old_password": oldPass, "new_password": newPass});
    return response.data;
  }

  //fetch my orders
  Future<OrderResponse> fetchMyOrders() async {
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.allOrder,
    );
    // return CartResponse.fromJson(response.data);
    return OrderResponse.fromJson(response.data);
  }

  // fetch  request History

  Future<RequestHistoryResponse> fetchMyRequestsHistory() async {
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.allRequest,
    );
    // return CartResponse.fromJson(response.data);
    return RequestHistoryResponse.fromJson(response.data);
  }

  //fetch order details
  Future<SpecificOrderResponse> fetchOrderDetails(int id) async {
    final RequestResponse response = await apiServices.get(
      endPoint: "${EndPoints.specificOrder}/$id",
    );
    // return CartResponse.fromJson(response.data);
    return SpecificOrderResponse.fromJson(response.data);
  }

  //fetch my documents
  Future<DocumentsResponse> fetchMyDocuments() async {
    // Call both APIs to get complete document data
    // API 1: Get identity/license data (rider/v1/license)
    final RequestResponse identityResponse = await apiServices.get(
      endPoint: EndPoints.getIdentity,
    );
    
    // API 2: Get documents data (rider/v1/documents) - business_insurance, vehicle_insurance, right_to_work, ni_number
    final RequestResponse documentsResponse = await apiServices.get(
      endPoint: EndPoints.getDocuments,
    );
    
    // Parse both responses
    final DocumentsResponse identityData = DocumentsResponse.fromJson(identityResponse.data);
    final DocumentsResponse documentsData = DocumentsResponse.fromJson(documentsResponse.data);
    
    // Merge the data: license data from identity API, documents data from documents API
    final Map<String, dynamic> mergedBody = {};
    
    // Add license/identity data from getIdentity API
    if (identityData.body != null) {
      final identityBody = identityData.body!;
      if (identityBody.id != null) mergedBody['id'] = identityBody.id;
      if (identityBody.userId != null) mergedBody['user_id'] = identityBody.userId;
      if (identityBody.frontImage != null) mergedBody['front_image'] = identityBody.frontImage;
      if (identityBody.backImage != null) mergedBody['back_image'] = identityBody.backImage;
      if (identityBody.issueDate != null) mergedBody['issue_date'] = identityBody.issueDate;
      if (identityBody.expiryDate != null) mergedBody['expiry_date'] = identityBody.expiryDate;
      if (identityBody.licenseNo != null) mergedBody['license_no'] = identityBody.licenseNo;
      if (identityBody.issuingState != null) mergedBody['issuing_state'] = identityBody.issuingState;
      if (identityBody.createdAt != null) mergedBody['created_at'] = identityBody.createdAt;
      if (identityBody.updatedAt != null) mergedBody['updated_at'] = identityBody.updatedAt;
    }
    
    // Add documents data from getDocuments API (business_insurance, vehicle_insurance, right_to_work, ni_number)
    if (documentsData.body != null) {
      final documentsBody = documentsData.body!;
      if (documentsBody.businessInsurance != null) mergedBody['business_insurance'] = documentsBody.businessInsurance;
      if (documentsBody.vehicleInsurance != null) mergedBody['vehicle_insurance'] = documentsBody.vehicleInsurance;
      if (documentsBody.rightToWork != null) mergedBody['right_to_work'] = documentsBody.rightToWork;
      if (documentsBody.niNumber != null) mergedBody['ni_number'] = documentsBody.niNumber;
      if (documentsBody.niImage != null) mergedBody['ni_image'] = documentsBody.niImage;
    }
    
    // Create merged response
    // Consider success if at least one API succeeded
    final bool isSuccess = identityResponse.success || documentsResponse.success;
    final String? errorMessage = !identityResponse.success && !documentsResponse.success
        ? (identityResponse.error ?? documentsResponse.error)
        : null;
    
    final mergedResponse = DocumentsResponse(
      success: isSuccess,
      error: errorMessage,
      body: mergedBody.isNotEmpty ? Document.fromJson(mergedBody) : null,
    );
    
    return mergedResponse;
  }

  ///
  //update identity (driving license only - front and back images)
  Future<dynamic> updateIdentity(LicenseBody body) async {
    final formData = FormData.fromMap({
      if (body.frontImage != null)
        'front_image': await MultipartFile.fromFile(
            (await _compressImage(body.frontImage!)).path),
      if (body.backImage != null)
        'back_image': await MultipartFile.fromFile(
            (await _compressImage(body.backImage!)).path),
    });
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateIdentity, data: formData);
    return response.data;
  }

  ///
  //update documents (business insurance, vehicle insurance, right to work, national insurance number)
  Future<dynamic> updateDocuments({
    File? businessInsuranceImage,
    File? vehicleInsuranceImage,
    String? rightToWork,
    String? nationalInsuranceNumber,
    File? nationalInsuranceImage,
  }) async {
    final formData = FormData.fromMap({
      if (businessInsuranceImage != null)
        'business_insurance': await MultipartFile.fromFile(
            (await _compressImage(businessInsuranceImage)).path),
      if (vehicleInsuranceImage != null)
        'vehicle_insurance': await MultipartFile.fromFile(
            (await _compressImage(vehicleInsuranceImage)).path),
      if (rightToWork != null && rightToWork.isNotEmpty)
        'right_to_work': rightToWork,
      if (nationalInsuranceNumber != null && nationalInsuranceNumber.isNotEmpty)
        'ni_number': nationalInsuranceNumber,
      if (nationalInsuranceImage != null)
        'ni_image': await MultipartFile.fromFile(
            (await _compressImage(nationalInsuranceImage)).path),
    });
    final RequestResponse response =
        await apiServices.post(endPoint: EndPoints.updateDocuments, data: formData);
    return response.data;
  }

  //fetch my vehicle details
  Future<VehicleResponse> fetchMyVehicle() async {
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.getVehicleDetails,
    );
    return VehicleResponse.fromJson(response.data);
  }

  ///
  //update vehicle
  Future<dynamic> updateVehicleDetails(VehicleDetails details) async {
    final formData = FormData.fromMap({
      if (details.v5Image != null)
        'v5': await MultipartFile.fromFile(
            (await _compressImage(details.v5Image!)).path),
      if (details.motImage != null)
        'mot': await MultipartFile.fromFile(
            (await _compressImage(details.motImage!)).path),
      // if (details.leftSideImage != null)
      //   'left_side_image':
      //       await MultipartFile.fromFile(details.leftSideImage?.path ?? ""),
      // if (details.rightSideImage != null)
      //   'ride_side_image':
      //       await MultipartFile.fromFile(details.rightSideImage?.path ?? ""),
      if (details.documents != null)
        'document': await MultipartFile.fromFile(details.documents!.path),
      if (details.vehicleTypeId != null)
        'vehicle_type_id': details.vehicleTypeId,
    });

    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateVehicleDetails, data: formData);
    return response.data;
  }

  //fetch my vehicle details
  Future<AddressResponse> fetchMyAddress() async {
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.getAddress,
    );
    return AddressResponse.fromJson(response.data);
  }

  //update address
  Future<dynamic> updateAddress(Address body) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateAddress, data: body.toJson());
    return response.data;
  }

  //update address
  Future<dynamic> updateAddressFromHome(double lat, double lng) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateAddress, data: {"lat": lat, "lang": lng});
    return response.data;
  }

  //update address
  Future<dynamic> onlineOffline(int status) async {
    final RequestResponse response = await apiServices.get(
        endPoint: "${EndPoints.toggleOnlineOffline}/$status");
    return response.data;
  }

  //accept order
  Future<dynamic> acceptOrder(int id) async {
    log.d('📤 Accepting order:');
    log.d('   - Order ID: $id');
    log.d('   - Endpoint: ${EndPoints.acceptOrder}/$id');
    
    final RequestResponse response =
        await apiServices.get(endPoint: "${EndPoints.acceptOrder}/$id");
    
    log.d('📥 Accept order response received:');
    log.d('   - Success: ${response.success}');
    log.d('   - Error: ${response.error}');
    log.d('   - Body: ${response.data}');
    
    return response.data;
  }

  //current ride info
  Future<CurrentRideResponse> getCurrentRideInfo() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.currentRide);
    return CurrentRideResponse.fromJson(response.data);
  }

  // current request info
  Future<ActiveRequestResponse> getActiveRequests() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.currentRequest);
    return ActiveRequestResponse.fromJson(response.data);
  }

  //update ride status
  Future<OrderModel?> updateRideStatus(int orderId, String status) async {
    final RequestResponse response = await apiServices.post(
        endPoint: EndPoints.updateRideStatus,
        data: {"order_id": orderId, "status": status});
    if (response.success && response.data['body'] != null) {
      return OrderModel.fromJson(response.data['body']);
    }
    throw Exception(response.error ?? "Failed to update ride status");
  }

  //update Request Ride Status
  //update ride status
  Future<RequestResponse> updateRequestRideStatus(
      String status, List<int> requestId) async {
    log.d('📤 Updating request ride status:');
    log.d('   - Status: $status');
    log.d('   - Request IDs: $requestId');
    log.d('   - Endpoint: ${EndPoints.updateRequestRideStatus}');
    
    // API expects form-data format with request_id[] field name
    // Build FormData manually to ensure array fields are sent correctly
    final formData = FormData();
    formData.fields.add(MapEntry("status", status));
    
 
    for (int id in requestId) {
      formData.fields.add(MapEntry("request_id[]", id.toString()));
    }
    
    log.d('   - Request format: Form-data');
    log.d('   - Form-data fields: status=$status');
    for (int id in requestId) {
      log.d('     - request_id[]=$id');
    }
    
    final RequestResponse response = await apiServices
        .post(endPoint: EndPoints.updateRequestRideStatus, data: formData);
    
    log.d('📥 Response received:');
    log.d('   - Success: ${response.success}');
    log.d('   - Error: ${response.error}');
    log.d('   - Body: ${response.data}');
    
    return response;
  }

  //get home data
  Future<RequestResponse> getHomeData() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.getHomeData);
    return response;
  }

  //get job pool
  // Default: 15 items per page
  // To change items per page, pass perPage parameter (e.g., perPage: 20)
  Future<JobPoolResponse> getJobPool({int? page, int? perPage = 15}) async {
    Map<String, dynamic>? params = {};
    if (page != null) params['page'] = page;
    if (perPage != null) params['per_page'] = perPage;
    final RequestResponse response = await apiServices.get(
      endPoint: EndPoints.jobPool,
      params: params.isNotEmpty ? params : null,
    );
    return JobPoolResponse.fromJson(response.data);
  }

  //get earnings
  Future<EarningsResponse> getEarnings() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.wallet);
    return EarningsResponse.fromJson(response.data);
  }

  Future<EarningsRequestResponse> getRequestEarnings() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.requestWallet);
    return EarningsRequestResponse.fromJson(response.data);
  }

  //get ratings
  Future<RatingsResponse> getRatings() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.ratings);
    return RatingsResponse.fromJson(response.data);
  }

  //get Request Order
  Future<RatingsResponse> getRequestOrder() async {
    final RequestResponse response =
        await apiServices.get(endPoint: EndPoints.ratings);
    return RatingsResponse.fromJson(response.data);
  }
}
