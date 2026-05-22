import 'package:image_picker/image_picker.dart';
import 'package:rider/responses/documents_response.dart';
import 'package:rider/ui/views/identity_verification/identity_verification_view.form.dart';
import 'package:stacked/stacked.dart';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/services/database_service.dart';
import 'package:rider/services/filepicker_service.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../models/license_body.dart';

class IdentityVerificationViewModel extends FormViewModel {
  ///
  LicenseBody licenseBody = LicenseBody(
      expiryDate: '', issueDate: '', issuingState: '', licenseNo: '');

  // Separate fields for documents API
  File? businessInsuranceImage;
  File? vehicleInsuranceImage; // This is the vehicle insurance (previously called driver insurance)
  File? nationalInsuranceImage; // National Insurance Number can be text or image

  final _filePickerService = locator<FilepickerService>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();
  final _dbService = locator<DatabaseService>();

  bool isButtonClicked = false;
  File? imageFile;
  bool isUpdate = false;

  Document? document;

  IdentityVerificationViewModel(this.document) {
    if (document != null) {
      isUpdate = true;
      syncData();
      syncControllersData();
    }
  }

  syncData() {
    // licenseBody.frontImage = File(document?.frontImage ?? "");
    // licenseBody.backImage = File(document?.backImage ?? "");
    licenseBody.expiryDate = document?.expiryDate ?? "";
    licenseBody.issueDate = document?.issueDate ?? "";
    licenseBody.licenseNo = document?.licenseNo ?? "";
    licenseBody.issuingState = document?.issuingState ?? "";
    licenseBody.id = document?.id;
    rebuildUi();
  }

  syncControllersData() {
    // Set license fields
    licenseValue = document?.licenseNo ?? "";
    issuingDateValue = document?.issuingState ?? "";
    
    // Set additional document fields if available
    if (document?.rightToWork != null && document!.rightToWork!.isNotEmpty) {
      issueDateValue = document!.rightToWork;
    }
    if (document?.niNumber != null && document!.niNumber!.isNotEmpty) {
      expiryValue = document!.niNumber;
    }
    
    // Load image URLs for display
    existingBusinessInsuranceUrl = document?.businessInsurance;
    existingVehicleInsuranceUrl = document?.vehicleInsurance;
    existingNationalInsuranceUrl = document?.niImage;
    existingRightToWork = document?.rightToWork;
    existingNationalInsuranceNumber = document?.niNumber;
    
    rebuildUi();
  }

  // Store URLs for existing images that aren't in File format
  String? existingBusinessInsuranceUrl;
  String? existingVehicleInsuranceUrl;
  String? existingNationalInsuranceUrl;
  String? existingRightToWork;
  String? existingNationalInsuranceNumber;


  buttonClicked() {
    isButtonClicked = true;
    notifyListeners();
  }

  /// Get image from Gallery
  getImageFromGallery(BuildContext context) async {
    XFile? pickedFile = await _filePickerService.pickSingleImage();
    print(pickedFile?.path);
    return pickedFile;
  }

  back() {
    _navigationService.back();
  }

  navigateToLocationView() {
    _navigationService.navigateToAddressView();
  }

  Future<void> addIdentity() async {
    setBusy(true);
    
    // Sync form data before reading values
    notifyListeners();
    
    // Get values from form controllers
    final rightToWorkValue = issueDateValue?.trim() ?? "";
    final nationalInsuranceValue = expiryValue?.trim() ?? "";
    
    // First API: Add driving license (front and back images only)
    final licenseRes = await _dbService.addIdentity(licenseBody);
    if (licenseRes['success'] ?? false) {
      // Second API: Add documents (business insurance, vehicle insurance, right to work (required), national insurance number (text or image))
      final documentsRes = await _dbService.addDocuments(
        businessInsuranceImage: businessInsuranceImage,
        vehicleInsuranceImage: vehicleInsuranceImage,
        rightToWork: rightToWorkValue, // Required field
        nationalInsuranceNumber: nationalInsuranceValue.isNotEmpty ? nationalInsuranceValue : null,
        nationalInsuranceImage: nationalInsuranceImage,
      );
      
      if (documentsRes['success'] ?? false) {
        navigateToLocationView();
      } else {
        final errorMsg = _extractErrorMessage(documentsRes['error']);
        showDialog(errorMsg);
      }
    } else {
      final errorMsg = _extractErrorMessage(licenseRes['error']);
      showDialog(errorMsg);
    }
    setBusy(false);
  }

  Future<void> updateIdentity() async {
    setBusy(true);
    
    print('🔄 updateIdentity() called');
    print('   - licenseBody.frontImage: ${licenseBody.frontImage?.path}');
    print('   - licenseBody.backImage: ${licenseBody.backImage?.path}');
    print('   - businessInsuranceImage: ${businessInsuranceImage?.path}');
    print('   - vehicleInsuranceImage: ${vehicleInsuranceImage?.path}');
    print('   - nationalInsuranceImage: ${nationalInsuranceImage?.path}');
    
    // Sync form data before reading values
    notifyListeners();
    
    // Get values from form controllers
    final rightToWorkValue = issueDateValue?.trim() ?? "";
    final nationalInsuranceValue = expiryValue?.trim() ?? "";
    
    print('   - rightToWorkValue: $rightToWorkValue');
    print('   - nationalInsuranceValue: $nationalInsuranceValue');
    
    // First API: Update driving license (front and back images only)
    print('📤 Calling updateIdentity API...');
    final licenseRes = await _dbService.updateIdentity(licenseBody);
    print('📥 updateIdentity API response: $licenseRes');
    
    if (licenseRes['success'] ?? false) {
      // Second API: Update documents (business insurance, vehicle insurance, right to work (required), national insurance number (text or image))
      print('📤 Calling updateDocuments API...');
      final documentsRes = await _dbService.updateDocuments(
        businessInsuranceImage: businessInsuranceImage,
        vehicleInsuranceImage: vehicleInsuranceImage,
        rightToWork: rightToWorkValue, // Required field
        nationalInsuranceNumber: nationalInsuranceValue.isNotEmpty ? nationalInsuranceValue : null,
        nationalInsuranceImage: nationalInsuranceImage,
      );
      print('📥 updateDocuments API response: $documentsRes');
      
      if (documentsRes['success'] ?? false) {
        print('✅ Both APIs succeeded - navigating back');
        
        // Merge the updateDocuments response data with the existing document
        // This ensures the additional document fields are available when navigating back
        if (documentsRes['body'] != null && document != null) {
          final updatedBody = documentsRes['body'] as Map<String, dynamic>;
          // Update the document object with the additional fields from updateDocuments response
          document!.businessInsurance = updatedBody['business_insurance'];
          document!.vehicleInsurance = updatedBody['vehicle_insurance'];
          document!.rightToWork = updatedBody['right_to_work'];
          document!.niNumber = updatedBody['ni_number'];
          document!.niImage = updatedBody['ni_image'];
          print('📝 Merged document data with updateDocuments response');
        }
        
        _navigationService.back();
      } else {
        print('❌ updateDocuments API failed: ${documentsRes['error']}');
        final errorMsg = _extractErrorMessage(documentsRes['error']);
        showDialog(errorMsg);
      }
    } else {
      final errorMsg = _extractErrorMessage(licenseRes['error']);
      showDialog(errorMsg);
    }
    setBusy(false);
  }

  showDialog(String error) {
    _dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Error',
      description: error,
    );
  }

  String _extractErrorMessage(dynamic error) {
    if (error == null) return 'An error occurred';
    if (error is String) return error;
    if (error is Map<String, dynamic>) {
      // Handle error map - extract first error message
      for (var key in error.keys) {
        final value = error[key];
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        } else if (value is String) {
          return value;
        }
      }
      return 'An error occurred';
    }
    return error.toString();
  }
}
