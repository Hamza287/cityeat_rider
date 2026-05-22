import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/ui/buttons/custom_elevated_button.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/widgets/common/custom_text_field/custom_text_field.dart';
import 'package:rider/ui/widgets/common/sort_code_input_widget.dart';
import 'package:rider/ui/widgets/validation_widget.dart';
import 'package:stacked/stacked.dart';
import 'bank_details_manage_viewmodel.dart';

class BankDetailsManageView extends StackedView<BankDetailsManageViewModel> {
  const BankDetailsManageView({super.key});

  @override
  Widget builder(BuildContext context, BankDetailsManageViewModel viewModel,
      Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        appBar: AppBar(
          shadowColor: kcWhitColor,
          title: Text(
            viewModel.HeaderText,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 20.sp, fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: kcWhitColor,
        body: _BankDetailsForm(viewModel: viewModel),
      ),
    );
  }

  @override
  BankDetailsManageViewModel viewModelBuilder(BuildContext context) =>
      BankDetailsManageViewModel();
}

class _BankDetailsForm extends StatefulWidget {
  final BankDetailsManageViewModel viewModel;

  const _BankDetailsForm({required this.viewModel});

  @override
  State<_BankDetailsForm> createState() => _BankDetailsFormState();
}

class _BankDetailsFormState extends State<_BankDetailsForm> {
  late TextEditingController bankNameController;
  late TextEditingController accountTitleController;
  late TextEditingController accountNumberController;
  String? currentSortCode;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with current values (or empty if null)
    bankNameController = TextEditingController(
        text: widget.viewModel.bankDetails?.bankName ?? '');
    accountTitleController = TextEditingController(
        text: widget.viewModel.bankDetails?.accountTitle ?? '');
    accountNumberController = TextEditingController(
        text: widget.viewModel.bankDetails?.accountNumber ?? '');
    currentSortCode = widget.viewModel.bankDetails?.sortCode ?? '';

    // Listen to viewModel changes to update controllers when bank details are loaded
    widget.viewModel.addListener(_updateControllers);

    // Update controllers if bank details are already loaded (after frame)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateControllers();
      }
    });
  }

  @override
  void didUpdateWidget(_BankDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_updateControllers);
      widget.viewModel.addListener(_updateControllers);
    }
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateControllers();
    });
  }

  void _updateControllers() {
    if (!mounted) return;
    
    if (widget.viewModel.bankDetails != null) {
      final details = widget.viewModel.bankDetails!;

      // Only update if the value has changed to avoid cursor jumping
      if (bankNameController.text != details.bankName) {
        bankNameController.text = details.bankName;
      }
      if (accountTitleController.text != details.accountTitle) {
        accountTitleController.text = details.accountTitle;
      }
      if (accountNumberController.text != details.accountNumber) {
        accountNumberController.text = details.accountNumber;
      }
      if (currentSortCode != details.sortCode) {
        setState(() {
          currentSortCode = details.sortCode;
        });
      }
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_updateControllers);
    bankNameController.dispose();
    accountTitleController.dispose();
    accountNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.only(left: 25.0, right: 25.0, top: 15.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.viewModel.hasBankDetails)
              Container(
                padding: EdgeInsets.all(16.w),
                margin: EdgeInsets.only(bottom: 20.h),
                decoration: BoxDecoration(
                  color: kcPrimaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: kcPrimaryColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: kcPrimaryColor,
                      size: 20.sp,
                    ),
                    10.horizontalSpace,
                    Expanded(
                      child: Text(
                        "Your bank details are saved. You can update them below.",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kcPrimaryColor,
                              fontSize: 12.sp,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            20.verticalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bank Name",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp),
                ),
                8.verticalSpace,
                CustomTextField(
                  hintText: "Enter Bank Name",
                  textCapitalization: TextCapitalization.words,
                  controller: bankNameController,
                  onChanged: (val) {
                    widget.viewModel.bankDetails?.bankName = val ?? "";
                    widget.viewModel.notifyListeners();
                  },
                ),
              ],
            ),
            if (widget.viewModel.showValidation &&
                widget.viewModel.bankDetails != null &&
                (widget.viewModel.bankDetails!.bankName.isEmpty))
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: const ValidationWidget(
                  message: "This field is required",
                ),
              ),
            20.verticalSpace,
            // Account Title field - always visible (no conditions)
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
                  onChanged: (val) {
                    // Ensure bankDetails exists before updating
                    if (widget.viewModel.bankDetails == null) {
                      return;
                    }
                    widget.viewModel.bankDetails!.accountTitle = val ?? "";
                    widget.viewModel.notifyListeners();
                  },
                ),
              ],
            ),
            if (widget.viewModel.showValidation &&
                widget.viewModel.bankDetails != null &&
                (widget.viewModel.bankDetails!.accountTitle.isEmpty))
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: const ValidationWidget(
                  message: "This field is required",
                ),
              ),
            20.verticalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Sort Code",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp),
                ),
                8.verticalSpace,
                SortCodeInputWidget(
                  key: const ValueKey('sort_code_input'), // Use stable key to prevent widget recreation
                  initialValue: currentSortCode ??
                      widget.viewModel.bankDetails?.sortCode ??
                      '',
                  onChanged: (value) {
                    widget.viewModel.bankDetails?.sortCode = value;
                    // Update currentSortCode without setState to avoid unnecessary rebuilds
                    if (currentSortCode != value) {
                      currentSortCode = value;
                    }
                    // Use post-frame callback to avoid setState during build
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      widget.viewModel.notifyListeners();
                    });
                  },
                ),
              ],
            ),
            if (widget.viewModel.showValidation &&
                widget.viewModel.bankDetails?.sortCode != null &&
                (widget.viewModel.bankDetails!.sortCode.isEmpty ||
                    widget.viewModel.bankDetails!.sortCode.length != 6))
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: const ValidationWidget(
                  message: "Sort code must be 6 digits",
                ),
              ),
            20.verticalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Account Number",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp),
                ),
                8.verticalSpace,
                TextFormField(
                  controller: accountNumberController,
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
                    widget.viewModel.bankDetails?.accountNumber = val;
                    widget.viewModel.notifyListeners();
                  },
                ),
              ],
            ),
            if (widget.viewModel.showValidation &&
                widget.viewModel.bankDetails?.accountNumber != null &&
                (widget.viewModel.bankDetails!.accountNumber.isEmpty ||
                    widget.viewModel.bankDetails!.accountNumber.length != 8))
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: const ValidationWidget(
                  message: "Account number must be exactly 8 digits",
                ),
              ),
            40.verticalSpace,
            CustomElevatedButton(
              backgroundColor:
                  widget.viewModel.isBusy ? kcGreyColor : kcPrimaryColor,
              onPressed: widget.viewModel.isBusy
                  ? null
                  : () {
                      widget.viewModel.updateBankDetails(context);
                    },
              text: widget.viewModel.buttonText,
            ),
            20.verticalSpace,
          ],
        ),
      ),
    );
  }
}
