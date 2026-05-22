import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/form_validations/form_validator.dart';
import 'package:rider/ui/views/bank_details/bank_details_view.form.dart';
import 'package:rider/ui/widgets/validation_widget.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked/stacked_annotations.dart';
import '../../buttons/custom_elevated_button.dart';
import '../../common/app_colors.dart';
import '../../widgets/common/custom_text_field/custom_text_field.dart';
import '../../widgets/common/sort_code_input_widget.dart';
import 'package:rider/app/app.locator.dart';
import 'package:stacked_services/stacked_services.dart';
import 'bank_details_viewmodel.dart';

@FormView(
  fields: [
    FormTextField(
      name: 'bank_name',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
    FormTextField(
      name: 'sort_code',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
    FormTextField(
      name: 'account_number',
      validator: FormFieldsValidator.validateAccountNumber,
    ),
    FormTextField(
      name: 'account_title',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
  ],
)
class BankDetailsView extends StackedView<BankDetailsViewModel> with $BankDetailsView {
  const BankDetailsView({super.key});

  @override
  Widget builder(
      BuildContext context, BankDetailsViewModel viewModel, Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Container(
          padding: EdgeInsets.only(left: 25.w, right: 25.w, top: 70.h),
          child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  locator<NavigationService>().back();
                },
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
              20.verticalSpace,
              Center(
                child: Text(
                  "Add Your Bank Details",
                  textAlign: TextAlign.center,
                style: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w400),
                ),
              ),
              30.verticalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Bank Name",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                  8.verticalSpace,
                  CustomTextField(
                    hintText: "Enter Bank Name",
                    textCapitalization: TextCapitalization.words,
                    onChanged: (val) {
                      viewModel.bankDetails.bankName = val ?? "";
                    },
                    controller: bankNameController,
                    focusNode: bankNameFocusNode,
                  ),
                ],
              ),
              if (viewModel.isButtonClicked && !viewModel.hasBankName)
                const ValidationWidget(
                  message: "This field is required",
                ),
              20.verticalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Sort Code",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                  8.verticalSpace,
                  SortCodeInputWidget(
                    initialValue: viewModel.bankDetails.sortCode,
                    onChanged: (value) {
                      viewModel.bankDetails.sortCode = value;
                    },
                  ),
                ],
              ),
              if (viewModel.isButtonClicked && 
                  (viewModel.bankDetails.sortCode.isEmpty || 
                   viewModel.bankDetails.sortCode.length != 6))
                const ValidationWidget(
                  message: "Sort code must be 6 digits",
                ),
              20.verticalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Account Number",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                  8.verticalSpace,
                  TextFormField(
                    controller: accountNumberController,
                    focusNode: accountNumberFocusNode,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.all(16),
                      fillColor: kcWhitColor,
                      filled: true,
                      hintText: "Enter Account Number (8 digits)",
                      counter: const Offstage(),
                    ),
                    onChanged: (val) {
                      viewModel.bankDetails.accountNumber = val;
                    },
                  ),
                ],
              ),
              if (viewModel.isButtonClicked && 
                  (viewModel.bankDetails.accountNumber.isEmpty || 
                   viewModel.bankDetails.accountNumber.length != 8))
                const ValidationWidget(
                  message: "Account number must be exactly 8 digits",
                ),
              20.verticalSpace,
              Column(
                key: const ValueKey('account_title_field'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Account Title",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12.sp),
                  ),
                  8.verticalSpace,
                  CustomTextField(
                    key: const ValueKey('account_title_input'),
                    hintText: "Enter Account Title",
                    textCapitalization: TextCapitalization.words,
                    controller: accountTitleController,
                    focusNode: accountTitleFocusNode,
                    onChanged: (val) {
                      viewModel.bankDetails.accountTitle = val ?? "";
                    },
                  ),
                ],
              ),
              if (viewModel.isButtonClicked && !viewModel.hasAccountTitle)
                const ValidationWidget(
                  message: "This field is required",
                ),
              40.verticalSpace,
              CustomElevatedButton(
                  onPressed: () {
                    
                    viewModel.buttonClick();
                    
                    // Validate directly from viewModel data instead of form controllers
                    // because sort code uses custom widget that doesn't sync with form
                    final bankNameValid = viewModel.bankDetails.bankName.trim().isNotEmpty;
                    final accountNumberValid = viewModel.bankDetails.accountNumber.trim().isNotEmpty && 
                                               viewModel.bankDetails.accountNumber.length == 8;
                    final sortCodeValid = viewModel.bankDetails.sortCode.length == 6;
                    final accountTitleValid = viewModel.bankDetails.accountTitle.trim().isNotEmpty;
                    
                    final isValid = bankNameValid && accountNumberValid && sortCodeValid && accountTitleValid;
                    
                 
                    if (isValid) {
                      print('✅ All validations passed, calling addBankDetails()');
                      viewModel.addBankDetails();
                    } else {
                 }
                  },
                  text: "Save"),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  void onViewModelReady(BankDetailsViewModel viewModel) {
    syncFormWithViewModel(viewModel);
    super.onViewModelReady(viewModel);
  }

  @override
  void onDispose(BankDetailsViewModel viewModel) {
    disposeForm();
    super.onDispose(viewModel);
  }

  @override
  BankDetailsViewModel viewModelBuilder(BuildContext context) => BankDetailsViewModel();
}

