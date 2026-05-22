import 'package:geolocator/geolocator.dart';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/models/address_body.dart';
import 'package:rider/services/database_service.dart';
import 'package:rider/services/location_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../app/app.locator.dart';
class AddressViewModel extends FormViewModel {
  bool isButtonClicked = false;
  final _navService = locator<NavigationService>();
  final _dbService = locator<DatabaseService>();
  final _dialogService = locator<DialogService>();
  final _locationService = locator<LocationService>();

  Address address = Address(
      street: '',
      building: '',
      city: '',
      state: '',
      zipCode: '',
      lat: 0,
      lng: 0);

  buttonClick() {
    isButtonClicked = true;
    notifyListeners();
  }

  Future<void> addAddress() async {
    setBusy(true);
    try {
      final res = await _dbService.addAddress(address);
      if (res['success']) {
        navigateToWaitingScreen();
      } else {
        final errorMsg = _extractErrorMessage(res);
        showDialog(errorMsg);
      }
    } catch (e) {
      final errorMsg = _extractErrorMessageFromException(e);
      showDialog(errorMsg);
    } finally {
      setBusy(false);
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
      // Format: {"address": ["The address field is required."], "apt": ["The apt field is required."]}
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
    _dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Error',
      description: error,
    );
  }

  navigateToWaitingScreen() {
    // _navService.replaceWithAddressView();
    _navService.navigateToBankDetailsView();
  }

  getCurrentLocation() async {
    Position? position = await _locationService.getCurrentLocation();
    if (position != null) {
      address.lat = position.latitude;
      address.lng = position.longitude;
    }
    rebuildUi();
  }
}
