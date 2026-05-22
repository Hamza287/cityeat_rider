import 'package:stacked/stacked.dart';

class VerificationDialogDialogModel extends BaseViewModel {
  String? validationError;

  void showValidationError() {
    validationError = 'Incorrect code. Please try again.';
    notifyListeners();
  }
}
