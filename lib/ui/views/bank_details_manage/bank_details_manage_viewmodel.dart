import 'package:rider/app/app.logger.dart';
import 'package:rider/models/bank_details_body.dart';
import 'package:rider/services/database_service.dart';
import 'package:rider/ui/snackbars/custom_snackbar.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import '../../../app/app.locator.dart';

class BankDetailsManageViewModel extends BaseViewModel {
  final _log = getLogger('BankDetailsManageViewModel');
  final _dbService = locator<DatabaseService>();
   final _navigationService = locator<NavigationService>();

  BankDetails? bankDetails;
  bool isLoading = false;
  bool hasBankDetails = false;
  bool showValidation = false; // Only show validation after user tries to submit

  // Getter for button text
  String get buttonText => hasBankDetails ? "Update" : "Save";
   String get HeaderText => hasBankDetails ? "Update Bank Details" : "Add Bank Details";
 
  BankDetailsManageViewModel() {
    // Initialize with empty bank details so form can be displayed
    // Don't set accountTitle from profile here - wait for API response
    // If no bank details exist, we'll set it from profile when user starts adding
    bankDetails = BankDetails(
      bankName: '',
      sortCode: '',
      accountNumber: '',
      accountTitle: '', // Start empty, will be populated from API or profile
    );
    loadBankDetails();
  }

  Future<void> loadBankDetails() async {
    try {
      setBusy(true);
      _log.d('📥 Loading bank details...');
      
      final res = await _dbService.getBankDetails();
      
      _log.d('📥 Bank details response: $res');
      
      if (res['success'] == true && res['body'] != null) {
        final body = res['body'];
        if (body is Map<String, dynamic>) {
          // API returns bank details nested in 'bank_details' key
          final bankDetailsData = body['bank_details'];
          if (bankDetailsData is Map<String, dynamic>) {
            // Use only what API actually returns - no fallbacks or preservation logic
            bankDetails = BankDetails.fromJson(bankDetailsData);
            
            // Remove dashes from sort code for display/editing (API returns "35-45-57", we store as "354557")
            if (bankDetails?.sortCode != null && bankDetails!.sortCode.contains('-')) {
              bankDetails!.sortCode = bankDetails!.sortCode.replaceAll('-', '');
            }
            hasBankDetails = true;
            _log.d('✅ Bank details loaded successfully');
            _log.d('   - ID: ${bankDetails?.id}');
            _log.d('   - Bank Name: ${bankDetails?.bankName}');
            _log.d('   - Sort Code: ${bankDetails?.sortCode}');
            _log.d('   - Account Number: ${bankDetails?.accountNumber}');
            _log.d('   - Account Title: ${bankDetails?.accountTitle}');
          } else {
            _log.w('⚠️ Bank details data is not a Map');
            hasBankDetails = false;
             bankDetails = BankDetails(
              bankName: '',
              sortCode: '',
              accountNumber: '',
              accountTitle: "",
            );
          }
        } else {
          _log.w('⚠️ Bank details body is not a Map');
          hasBankDetails = false;
          // If no bank details exist, use profile name as default for new entry
           bankDetails = BankDetails(
            bankName: '',
            sortCode: '',
            accountNumber: '',
            accountTitle: "", // Use profile name as default for new entry
          );
        }
      } else {
        _log.w('⚠️ No bank details found or API returned error');
        hasBankDetails = false;
        // If no bank details exist, use profile name as default for new entry
        bankDetails = BankDetails(
          bankName: '',
          sortCode: '',
          accountNumber: '',
            accountTitle: "", // Use profile name as default for new entry
        );
      }
    } catch (e, stackTrace) {
      _log.e('💥 Error loading bank details: $e');
      _log.e('📚 Stack Trace: $stackTrace');
      hasBankDetails = false;
      // If error loading, use profile name as default for new entry
       bankDetails = BankDetails(
        bankName: '',
        sortCode: '',
        accountNumber: '',
        accountTitle: "", // Use profile name as default for new entry
      );
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  Future<void> updateBankDetails(BuildContext context) async {
    if (bankDetails == null) return;
    
    // Disable button immediately when clicked
    setBusy(true);
    
    // Show validation messages when user tries to submit
    showValidation = true;
    notifyListeners();
    
    // Determine if we're adding new or updating existing (outside try block for catch access)
    final isAddingNew = !hasBankDetails;
    
    try {
      _log.d(isAddingNew ? '🚀 Adding new bank details...' : '🚀 Updating bank details...');
      _log.d('📝 Bank Details Data:');
      if (!isAddingNew) {
        _log.d('   - ID: ${bankDetails!.id}');
      }
      _log.d('   - Bank Name: ${bankDetails!.bankName}');
      _log.d('   - Sort Code: ${bankDetails!.sortCode}');
      _log.d('   - Account Number: ${bankDetails!.accountNumber}');
      _log.d('   - Account Title: ${bankDetails!.accountTitle}');
      
      // Validate fields
      if (bankDetails!.bankName.trim().isEmpty) {
        showSnackBar(context, message: 'Bank name is required');
        setBusy(false);
        return;
      }
      
      if (bankDetails!.sortCode.length != 6) {
        showSnackBar(context, message: 'Sort code must be 6 digits');
        setBusy(false);
        return;
      }
      
      if (bankDetails!.accountNumber.length != 8) {
        showSnackBar(context, message: 'Account number must be 8 digits');
        setBusy(false);
        return;
      }
      
      if (bankDetails!.accountTitle.trim().isEmpty) {
        showSnackBar(context, message: 'Account title is required');
        setBusy(false);
        return;
      }
      
      dynamic res;
      
      if (isAddingNew) {
        // Add new bank details using POST
        _log.d('⏳ Calling API: POST /rider/v1/bank (Add new bank details)');
        res = await _dbService.addBankDetails(bankDetails!, bankDetails!.accountTitle);
      } else {
        // Update existing bank details using PUT
        _log.d('⏳ Calling API: PUT /rider/v1/bank/update (Update existing bank details)');
        res = await _dbService.updateBankDetails(bankDetails!, bankDetails!.accountTitle);
      }
      
      _log.d('📥 API Response received');
      _log.d('   - Response: $res');
      
      if (res['success'] == true || res['success'] == 'true') {
        _log.d(isAddingNew 
          ? '✅ Bank details added successfully' 
          : '✅ Bank details updated successfully');
        hasBankDetails = true;
        
        showSnackBar(
          context, 
          message: isAddingNew 
            ? 'Bank details saved successfully' 
            : 'Bank details updated successfully'
        );
        await loadBankDetails(); // Reload to get updated data from API
        
        // Wait a bit for snackbar to show, then pop the screen
        await Future.delayed(const Duration(milliseconds: 800));
        _log.d('🧭 Navigating back after successful save/update');
        _navigationService.back();
      } else {
        _log.e('❌ API call failed');
        final errorMessage = _extractErrorMessage(res, isAddingNew);
        showSnackBar(context, message: errorMessage);
      }
    } catch (e, stackTrace) {
      _log.e('💥 Exception in updateBankDetails: $e');
      _log.e('📚 Stack Trace: $stackTrace');
      final errorMessage = _extractErrorMessageFromException(e, isAddingNew);
      showSnackBar(context, message: errorMessage);
    } finally {
      setBusy(false);
      notifyListeners();
    }
  }

  /// Safely extracts error message from response, handling both String and Map types
  String _extractErrorMessage(dynamic res, bool isAddingNew) {
    try {
      // First try to get message field
      if (res['message'] != null) {
        final message = res['message'];
        if (message is String) {
          return message;
        } else if (message is Map) {
          // If message is a Map, try to extract the first error
          return _extractStringFromMap(message);
        }
      }
      
      // Then try error field
      if (res['error'] != null) {
        final error = res['error'];
        if (error is String) {
          return error;
        } else if (error is Map) {
          // If error is a Map (validation errors), extract meaningful message
          return _extractStringFromMap(error);
        }
      }
      
      return isAddingNew 
        ? 'Failed to save bank details' 
        : 'Failed to update bank details';
    } catch (e) {
      _log.e('Error extracting error message: $e');
      return isAddingNew 
        ? 'An error occurred while processing the response' 
        : 'An error occurred while processing the response';
    }
  }

  /// Extracts a string message from a Map (handles validation errors)
  String _extractStringFromMap(Map<dynamic, dynamic> map) {
    try {
      // If map has a 'message' key with string value
      if (map['message'] is String) {
        return map['message'] as String;
      }
      
      // If map has field-specific errors (like validation errors)
      // Format: {"account_number": ["The account number has already been taken."]}
      final List<String> errorMessages = [];
      map.forEach((key, value) {
        if (value is List) {
          for (var item in value) {
            if (item is String) {
              errorMessages.add(item);
            } else {
              errorMessages.add(item.toString());
            }
          }
        } else if (value is String) {
          errorMessages.add(value);
        } else {
          errorMessages.add(value.toString());
        }
      });
      
      if (errorMessages.isNotEmpty) {
        return errorMessages.join(', ');
      }
      
      // Fallback: convert entire map to string
      return map.toString();
    } catch (e) {
      _log.e('Error extracting string from map: $e');
      return 'An error occurred';
    }
  }

  /// Extracts error message from exception, handling type errors
  String _extractErrorMessageFromException(dynamic e, bool isAddingNew) {
    try {
      final errorString = e.toString();
      
      // Check if it's a type error related to Map/String
      if (errorString.contains('is not a subtype of type') && 
          errorString.contains('String')) {
        return 'An error occurred while processing the server response. Please try again.';
      }
      
      // Otherwise return the exception message
      return 'An error occurred: $errorString';
    } catch (ex) {
      return isAddingNew 
        ? 'An error occurred' 
        : 'An error occurred';
    }
  }
}

