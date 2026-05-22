import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/models/bank_details_body.dart';
import 'package:rider/services/database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

import '../../../app/app.locator.dart';

class BankDetailsViewModel extends FormViewModel {
  final _log = getLogger('BankDetailsViewModel');
  bool isButtonClicked = false;
  final _navService = locator<NavigationService>();
  final _dbService = locator<DatabaseService>();
  final _dialogService = locator<DialogService>();

  BankDetails bankDetails = BankDetails(
    bankName: '',
    sortCode: '',
    accountNumber: '',  
    accountTitle: '',
   );

  buttonClick() {
    _log.d('🔵 Button clicked - isButtonClicked set to true');
    isButtonClicked = true;
    notifyListeners();
  }

  Future<void> addBankDetails() async {
    _log.d('🚀 addBankDetails() called');
    _log.d('📝 Bank Details Data:');
    _log.d('   - Bank Name: ${bankDetails.bankName}');
    _log.d('   - Sort Code: ${bankDetails.sortCode}');
     _log.d('   - Account Number: ${bankDetails.accountNumber}');
    _log.d('   - Sort Code Length: ${bankDetails.sortCode.length}');
    
    try {
      setBusy(true);
      
      // Get account title from bank details (user input)
      final accountTitle = bankDetails.accountTitle.trim();
      _log.d('   - Account Title: $accountTitle');
      
      if (accountTitle.isEmpty) {
        _log.e('❌ Account title is empty');
        showDialog('Account title is required.');
        setBusy(false);
        return;
      }
      
      _log.d('⏳ Calling API: POST /rider/v1/bank');
      _log.d('📤 Request Body: ${bankDetails.toJson()}');
      
      final res = await _dbService.addBankDetails(bankDetails, accountTitle);
      
      _log.d('📥 API Response received');
      _log.d('   - Response Type: ${res.runtimeType}');
      _log.d('   - Response Data: $res');
      
      // Ensure res is a Map before accessing keys
      if (res is! Map) {
        _log.e('❌ Response is not a Map, type: ${res.runtimeType}');
        showDialog('Invalid response format from server. Please try again.');
        setBusy(false);
        return;
      }
      
      _log.d('   - Success Key: ${res['success']}');
      _log.d('   - Success Type: ${res['success']?.runtimeType}');
      _log.d('   - Error Key: ${res['error']}');
      _log.d('   - Message Key: ${res['message']}');
      
      if (res['success'] == true || res['success'] == 'true') {
        _log.d('✅ API call successful');
        _log.d('🧭 Navigating to ApprovalView');
        navigateToWaitingScreen();
      } else {
        _log.e('❌ API call failed');
        _log.e('   - Error: ${res['error']}');
        _log.e('   - Message: ${res['message']}');
        // Try to get error message from multiple possible fields
        final errorMessage = _extractErrorMessage(res);
        _log.d('📢 Showing error dialog: $errorMessage');
        showDialog(errorMessage);
      }
    } catch (e, stackTrace) {
      _log.e('💥 Exception in addBankDetails: $e');
      _log.e('📚 Stack Trace: $stackTrace');
      final errorMessage = _extractErrorMessageFromException(e);
      showDialog(errorMessage);
    } finally {
      setBusy(false);
      _log.d('🏁 addBankDetails() completed');
    }
  }

  /// Safely extracts error message from response, handling both String and Map types
  String _extractErrorMessage(dynamic res) {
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
      
      return 'Unknown error occurred';
    } catch (e) {
      _log.e('Error extracting error message: $e');
      return 'An error occurred while processing the response';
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
      // Format: {"account_title": ["The account title field is required."]}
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
  String _extractErrorMessageFromException(dynamic e) {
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
      return 'An error occurred';
    }
  }

  showDialog(String error) {
    _log.d('📢 showDialog() called with error: $error');
    _dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Error',
      description: error,
    );
  }

  navigateToWaitingScreen() {
    _log.d('🧭 navigateToWaitingScreen() called');
    _log.d('   - Current Route: ${_navService.currentRoute}');
    _log.d('   - Navigating to: ${Routes.approvalView}');
    _navService.clearStackAndShow(Routes.approvalView);
    _log.d('✅ Navigation completed');
  }
}

