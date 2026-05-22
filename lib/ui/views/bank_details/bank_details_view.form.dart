// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// StackedFormGenerator
// **************************************************************************

// ignore_for_file: public_member_api_docs, constant_identifier_names, non_constant_identifier_names,unnecessary_this

import 'package:flutter/material.dart';
import 'package:rider/ui/form_validations/form_validator.dart';
import 'package:stacked/stacked.dart';

const bool _autoTextFieldValidation = true;

const String BankNameValueKey = 'bank_name';
const String SortCodeValueKey = 'sort_code';
const String AccountNumberValueKey = 'account_number';
const String AccountTitleValueKey = 'account_title';

final Map<String, TextEditingController>
    _BankDetailsViewTextEditingControllers = {};

final Map<String, FocusNode> _BankDetailsViewFocusNodes = {};

final Map<String, String? Function(String?)?> _BankDetailsViewTextValidations =
    {
  BankNameValueKey: FormFieldsValidator.validateFieldEmpty,
  SortCodeValueKey: FormFieldsValidator.validateFieldEmpty,
  AccountNumberValueKey: FormFieldsValidator.validateAccountNumber,
  AccountTitleValueKey: FormFieldsValidator.validateFieldEmpty,
};

mixin $BankDetailsView {
  TextEditingController get bankNameController =>
      _getFormTextEditingController(BankNameValueKey);
  TextEditingController get sortCodeController =>
      _getFormTextEditingController(SortCodeValueKey);
  TextEditingController get accountNumberController =>
      _getFormTextEditingController(AccountNumberValueKey);
  TextEditingController get accountTitleController =>
      _getFormTextEditingController(AccountTitleValueKey);

  FocusNode get bankNameFocusNode => _getFormFocusNode(BankNameValueKey);
  FocusNode get sortCodeFocusNode => _getFormFocusNode(SortCodeValueKey);
  FocusNode get accountNumberFocusNode =>
      _getFormFocusNode(AccountNumberValueKey);
  FocusNode get accountTitleFocusNode =>
      _getFormFocusNode(AccountTitleValueKey);

  TextEditingController _getFormTextEditingController(
    String key, {
    String? initialValue,
  }) {
    if (_BankDetailsViewTextEditingControllers.containsKey(key)) {
      return _BankDetailsViewTextEditingControllers[key]!;
    }

    _BankDetailsViewTextEditingControllers[key] =
        TextEditingController(text: initialValue);
    return _BankDetailsViewTextEditingControllers[key]!;
  }

  FocusNode _getFormFocusNode(String key) {
    if (_BankDetailsViewFocusNodes.containsKey(key)) {
      return _BankDetailsViewFocusNodes[key]!;
    }
    _BankDetailsViewFocusNodes[key] = FocusNode();
    return _BankDetailsViewFocusNodes[key]!;
  }

  /// Registers a listener on every generated controller that calls [model.setData()]
  /// with the latest textController values
  void syncFormWithViewModel(FormStateHelper model) {
    bankNameController.addListener(() => _updateFormData(model));
    sortCodeController.addListener(() => _updateFormData(model));
    accountNumberController.addListener(() => _updateFormData(model));
    accountTitleController.addListener(() => _updateFormData(model));

    _updateFormData(model, forceValidate: _autoTextFieldValidation);
  }

  /// Registers a listener on every generated controller that calls [model.setData()]
  /// with the latest textController values
  @Deprecated(
    'Use syncFormWithViewModel instead.'
    'This feature was deprecated after 3.1.0.',
  )
  void listenToFormUpdated(FormViewModel model) {
    bankNameController.addListener(() => _updateFormData(model));
    sortCodeController.addListener(() => _updateFormData(model));
    accountNumberController.addListener(() => _updateFormData(model));
    accountTitleController.addListener(() => _updateFormData(model));

    _updateFormData(model, forceValidate: _autoTextFieldValidation);
  }

  /// Updates the formData on the FormViewModel
  void _updateFormData(FormStateHelper model, {bool forceValidate = false}) {
    model.setData(
      model.formValueMap
        ..addAll({
          BankNameValueKey: bankNameController.text,
          SortCodeValueKey: sortCodeController.text,
          AccountNumberValueKey: accountNumberController.text,
          AccountTitleValueKey: accountTitleController.text,
        }),
    );

    if (_autoTextFieldValidation || forceValidate) {
      updateValidationData(model);
    }
  }

  bool validateFormFields(FormViewModel model) {
    _updateFormData(model, forceValidate: true);
    return model.isFormValid;
  }

  /// Calls dispose on all the generated controllers and focus nodes
  void disposeForm() {
    // The dispose function for a TextEditingController sets all listeners to null

    for (var controller in _BankDetailsViewTextEditingControllers.values) {
      controller.dispose();
    }
    for (var focusNode in _BankDetailsViewFocusNodes.values) {
      focusNode.dispose();
    }

    _BankDetailsViewTextEditingControllers.clear();
    _BankDetailsViewFocusNodes.clear();
  }
}

extension ValueProperties on FormStateHelper {
  bool get hasAnyValidationMessage => this
      .fieldsValidationMessages
      .values
      .any((validation) => validation != null);

  bool get isFormValid {
    if (!_autoTextFieldValidation) this.validateForm();

    return !hasAnyValidationMessage;
  }

  String? get bankNameValue => this.formValueMap[BankNameValueKey] as String?;
  String? get sortCodeValue => this.formValueMap[SortCodeValueKey] as String?;
  String? get accountNumberValue =>
      this.formValueMap[AccountNumberValueKey] as String?;
  String? get accountTitleValue =>
      this.formValueMap[AccountTitleValueKey] as String?;

  set bankNameValue(String? value) {
    this.setData(
      this.formValueMap..addAll({BankNameValueKey: value}),
    );

    if (_BankDetailsViewTextEditingControllers.containsKey(BankNameValueKey)) {
      _BankDetailsViewTextEditingControllers[BankNameValueKey]?.text =
          value ?? '';
    }
  }

  set sortCodeValue(String? value) {
    this.setData(
      this.formValueMap..addAll({SortCodeValueKey: value}),
    );

    if (_BankDetailsViewTextEditingControllers.containsKey(SortCodeValueKey)) {
      _BankDetailsViewTextEditingControllers[SortCodeValueKey]?.text =
          value ?? '';
    }
  }

  set accountNumberValue(String? value) {
    this.setData(
      this.formValueMap..addAll({AccountNumberValueKey: value}),
    );

    if (_BankDetailsViewTextEditingControllers.containsKey(
        AccountNumberValueKey)) {
      _BankDetailsViewTextEditingControllers[AccountNumberValueKey]?.text =
          value ?? '';
    }
  }

  set accountTitleValue(String? value) {
    this.setData(
      this.formValueMap..addAll({AccountTitleValueKey: value}),
    );

    if (_BankDetailsViewTextEditingControllers.containsKey(
        AccountTitleValueKey)) {
      _BankDetailsViewTextEditingControllers[AccountTitleValueKey]?.text =
          value ?? '';
    }
  }

  bool get hasBankName =>
      this.formValueMap.containsKey(BankNameValueKey) &&
      (bankNameValue?.isNotEmpty ?? false);
  bool get hasSortCode =>
      this.formValueMap.containsKey(SortCodeValueKey) &&
      (sortCodeValue?.isNotEmpty ?? false);
  bool get hasAccountNumber =>
      this.formValueMap.containsKey(AccountNumberValueKey) &&
      (accountNumberValue?.isNotEmpty ?? false);
  bool get hasAccountTitle =>
      this.formValueMap.containsKey(AccountTitleValueKey) &&
      (accountTitleValue?.isNotEmpty ?? false);

  bool get hasBankNameValidationMessage =>
      this.fieldsValidationMessages[BankNameValueKey]?.isNotEmpty ?? false;
  bool get hasSortCodeValidationMessage =>
      this.fieldsValidationMessages[SortCodeValueKey]?.isNotEmpty ?? false;
  bool get hasAccountNumberValidationMessage =>
      this.fieldsValidationMessages[AccountNumberValueKey]?.isNotEmpty ?? false;
  bool get hasAccountTitleValidationMessage =>
      this.fieldsValidationMessages[AccountTitleValueKey]?.isNotEmpty ?? false;

  String? get bankNameValidationMessage =>
      this.fieldsValidationMessages[BankNameValueKey];
  String? get sortCodeValidationMessage =>
      this.fieldsValidationMessages[SortCodeValueKey];
  String? get accountNumberValidationMessage =>
      this.fieldsValidationMessages[AccountNumberValueKey];
  String? get accountTitleValidationMessage =>
      this.fieldsValidationMessages[AccountTitleValueKey];
}

extension Methods on FormStateHelper {
  setBankNameValidationMessage(String? validationMessage) =>
      this.fieldsValidationMessages[BankNameValueKey] = validationMessage;
  setSortCodeValidationMessage(String? validationMessage) =>
      this.fieldsValidationMessages[SortCodeValueKey] = validationMessage;
  setAccountNumberValidationMessage(String? validationMessage) =>
      this.fieldsValidationMessages[AccountNumberValueKey] = validationMessage;
  setAccountTitleValidationMessage(String? validationMessage) =>
      this.fieldsValidationMessages[AccountTitleValueKey] = validationMessage;

  /// Clears text input fields on the Form
  void clearForm() {
    bankNameValue = '';
    sortCodeValue = '';
    accountNumberValue = '';
    accountTitleValue = '';
  }

  /// Validates text input fields on the Form
  void validateForm() {
    this.setValidationMessages({
      BankNameValueKey: getValidationMessage(BankNameValueKey),
      SortCodeValueKey: getValidationMessage(SortCodeValueKey),
      AccountNumberValueKey: getValidationMessage(AccountNumberValueKey),
      AccountTitleValueKey: getValidationMessage(AccountTitleValueKey),
    });
  }
}

/// Returns the validation message for the given key
String? getValidationMessage(String key) {
  final validatorForKey = _BankDetailsViewTextValidations[key];
  if (validatorForKey == null) return null;

  String? validationMessageForKey = validatorForKey(
    _BankDetailsViewTextEditingControllers[key]!.text,
  );

  return validationMessageForKey;
}

/// Updates the fieldsValidationMessages on the FormViewModel
void updateValidationData(FormStateHelper model) =>
    model.setValidationMessages({
      BankNameValueKey: getValidationMessage(BankNameValueKey),
      SortCodeValueKey: getValidationMessage(SortCodeValueKey),
      AccountNumberValueKey: getValidationMessage(AccountNumberValueKey),
      AccountTitleValueKey: getValidationMessage(AccountTitleValueKey),
    });
