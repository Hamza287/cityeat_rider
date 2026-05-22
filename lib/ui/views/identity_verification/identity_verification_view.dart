// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:rider/responses/documents_response.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/form_validations/form_validator.dart';
import 'package:rider/ui/views/identity_verification/identity_verification_view.form.dart';
import 'package:rider/ui/widgets/validation_widget.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked/stacked_annotations.dart';
import '../../../constants/asesets.dart';
import '../../buttons/custom_elevated_button.dart';
import '../../common/app_colors.dart';
import '../../widgets/common/custom_text_field/custom_text_field.dart';
import 'identity_verification_viewmodel.dart';

@FormView(
  fields: [
    FormTextField(
      name: 'issue_date',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
    FormTextField(
      name: 'expiry',
      // Optional - can be text or image
    ),
    FormTextField(
      name: 'license',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
    FormTextField(
      name: 'issuing_date',
      validator: FormFieldsValidator.validateFieldEmpty,
    ),
  ],
)
class IdentityVerificationView
    extends StackedView<IdentityVerificationViewModel>
    with $IdentityVerificationView {
  const IdentityVerificationView({super.key, this.document});
  final Document? document;

  @override
  Widget builder(BuildContext context, IdentityVerificationViewModel viewModel,
      Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Container(
          padding: EdgeInsets.only(left: 25.w, right: 25.w, top: 50.h),
          child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  viewModel.back();
                },
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
              // 20.verticalSpace,
              Center(
                child: Text(
"Upload Your Documents",
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: kcPrimaryColor),
                ),
              ),
              30.verticalSpace,
              SizedBox(
                width: screenWidth(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                              Text("Front Image",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12.sp)),
                          8.verticalSpace,
                          InkWell(
                            onTap: () async {
                              XFile? file =
                                  await viewModel.getImageFromGallery(context);
                              if (file != null) {
                                final res = await _showFullScreenImage(
                                    context, File(file.path));
                                if (res) {
                                  viewModel.licenseBody.frontImage =
                                      File(file.path);
                                  viewModel.notifyListeners();
                                }
                              }
                            },
                            child: Container(
                              height: 112.h,
                              width: screenWidth(context) / 2.5,
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                  image: const DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(
                                        "$kcStaticImagesPath/identity.png"),
                                  ),
                                  border: Border.all(color: kcGreyColor),
                                  borderRadius: BorderRadius.circular(10.r)),
                              child: viewModel.licenseBody.frontImage != null
                                  ? Image.file(File(
                                      viewModel.licenseBody.frontImage!.path),
                                      fit: BoxFit.contain)
                                  : document != null && document?.frontImage != null && document!.frontImage!.isNotEmpty
                                      ? Image.network(
                                          document!.frontImage!,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) => Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                " Upload Driving License Front Image",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(fontSize: 12.sp, color: kcDarkGreyColor),
                                              ),
                                            ]),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(child: CircularProgressIndicator(color: kcPrimaryColor));
                                          },
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(
                                                    Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                " Upload Driving License Front Image",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 12.sp,
                                                        color: kcDarkGreyColor),
                                              ),
                                            ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    20.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Back Image",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12.sp)),
                          8.verticalSpace,
                          InkWell(
                            onTap: () async {
                              XFile? file =
                                  await viewModel.getImageFromGallery(context);
                              if (file != null) {
                                final res = await _showFullScreenImage(
                                    context, File(file.path));
                                if (res) {
                                  viewModel.licenseBody.backImage =
                                      File(file.path);
                                  viewModel.notifyListeners();
                                }
                              }
                            },
                            child: Container(
                              height: 112.h,
                              width: screenWidth(context) / 2.5,
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                  image: const DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(
                                        "$kcStaticImagesPath/identity.png"),
                                  ),
                                  border: Border.all(color: kcGreyColor),
                                  borderRadius: BorderRadius.circular(10.r)),
                              child: viewModel.licenseBody.backImage != null
                                  ? Image.file(File(
                                      viewModel.licenseBody.backImage!.path),
                                      fit: BoxFit.contain)
                                  : document != null && document?.backImage != null && document!.backImage!.isNotEmpty
                                      ? Image.network(
                                          document!.backImage!,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) => Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                " Upload Driving License Back Image",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(fontSize: 11.sp, color: kcDarkGreyColor),
                                              ),
                                            ]),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(child: CircularProgressIndicator(color: kcPrimaryColor));
                                          },
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(
                                                    Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                  " Upload Driving License Back Image",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 11.sp,
                                                        color: kcDarkGreyColor),
                                              ),
                                            ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ), 20.verticalSpace,
              SizedBox(
                width: screenWidth(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Business Insurance",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12.sp)),
                          8.verticalSpace,
                          InkWell(
                            onTap: () async {
                              XFile? file =
                                   await viewModel.getImageFromGallery(context);
                              if (file != null) {
                                final res = await _showFullScreenImage(
                                    context, File(file.path));
                                if (res) {
                                  viewModel.businessInsuranceImage =
                                      File(file.path);
                                  viewModel.notifyListeners();
                                }
                              }
                            },
                            child: Container(
                              height: 112.h,
                              width: screenWidth(context) / 2.5,
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                  image: const DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(
                                        "$kcStaticImagesPath/identity.png"),
                                  ),
                                  border: Border.all(color: kcGreyColor),
                                  borderRadius: BorderRadius.circular(10.r)),
                              child: viewModel.businessInsuranceImage != null
                                  ? Image.file(File(
                                      viewModel.businessInsuranceImage!.path),
                                      fit: BoxFit.contain)
                                  : viewModel.existingBusinessInsuranceUrl != null && viewModel.existingBusinessInsuranceUrl!.isNotEmpty
                                      ? Image.network(
                                          viewModel.existingBusinessInsuranceUrl!,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) => Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                "Upload Image of Business Insurance",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(fontSize: 12.sp, color: kcDarkGreyColor),
                                              ),
                                            ]),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(child: CircularProgressIndicator(color: kcPrimaryColor));
                                          },
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(
                                                    Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                "Upload Image of Business Insurance",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 12.sp,
                                                        color: kcDarkGreyColor),
                                              ),
                                            ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    20.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Driver insurance",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12.sp)),
                          8.verticalSpace,
                          InkWell(
                            onTap: () async {
                              XFile? file =
                                  await viewModel.getImageFromGallery(context);
                              if (file != null) {
                                final res = await _showFullScreenImage(
                                    context, File(file.path));
                                if (res) {
                                  viewModel.vehicleInsuranceImage =
                                      File(file.path);
                                  viewModel.notifyListeners();
                                }
                              }
                            },
                            child: Container(
                              height: 112.h,
                              width: screenWidth(context) / 2.5,
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                  image: const DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(
                                        "$kcStaticImagesPath/identity.png"),
                                  ),
                                  border: Border.all(color: kcGreyColor),
                                  borderRadius: BorderRadius.circular(10.r)),
                              child: viewModel.vehicleInsuranceImage != null
                                  ? Image.file(File(
                                      viewModel.vehicleInsuranceImage!.path),
                                      fit: BoxFit.contain)
                                  : viewModel.existingVehicleInsuranceUrl != null && viewModel.existingVehicleInsuranceUrl!.isNotEmpty
                                      ? Image.network(
                                          viewModel.existingVehicleInsuranceUrl!,
                                            fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) => Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                "Upload Image of Driver insurance",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(fontSize: 11.sp, color: kcDarkGreyColor),
                                              ),
                                            ]),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(child: CircularProgressIndicator(color: kcPrimaryColor));
                                          },
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(
                                                    Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                "Upload Image of Driver insurance",
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 11.sp,
                                                        color: kcDarkGreyColor),
                                              ),
                                            ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

             
              20.verticalSpace,
                    Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
              Text("Right to work",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp)),
              8.verticalSpace,
              CustomTextField(
                hintText: "Right to work",
                textCapitalization: TextCapitalization.none,
                enabled: true,
                readOnly: false,
                controller: issueDateController,
                focusNode: issueDateFocusNode,
              ),  
         
                              ],
                            ),
              20.verticalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("National Insurance Number (Text or Image)",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 12.sp)),
                  8.verticalSpace,
                  Column(
                    children: [
                      CustomTextField(
                        hintText: "Enter National Insurance Number",
                        textCapitalization: TextCapitalization.none,
                        enabled: true,
                        readOnly: false,
                        controller: expiryController,
                        focusNode: expiryFocusNode,
                      ),
                      8.verticalSpace,
                      Text("OR",
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontSize: 12.sp)),
                      8.verticalSpace,
                      InkWell(
                        onTap: () async {
                          XFile? file =
                              await viewModel.getImageFromGallery(context);
                          if (file != null) {
                            final res = await _showFullScreenImage(
                                context, File(file.path));
                            if (res) {
                              viewModel.nationalInsuranceImage =
                                  File(file.path);
                              viewModel.notifyListeners();
                            }
                          }
                        },
                        child: Container(
                          height: 121.h,
                          width: screenWidth(context) / 1,
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                              border: Border.all(color: kcGreyColor),
                              borderRadius: BorderRadius.circular(10.r)),
                          child: viewModel.nationalInsuranceImage != null
                              ? Image.file(File(
                                  viewModel.nationalInsuranceImage!.path),
                                  fit: BoxFit.contain)
                              : viewModel.existingNationalInsuranceUrl != null && viewModel.existingNationalInsuranceUrl!.isNotEmpty
                                  ? Image.network(
                                      viewModel.existingNationalInsuranceUrl!,
                                        fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) => Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.camera_alt_outlined, color: kcPrimaryColor),
                                          Text(
                                            "Upload Image",
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(fontSize: 10.sp, color: kcDarkGreyColor),
                                          ),
                                        ]),
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return const Center(child: CircularProgressIndicator(color: kcPrimaryColor));
                                      },
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.camera_alt_outlined,
                                            color: kcPrimaryColor),
                                        Text(
                                          "Upload Image",
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  fontSize: 10.sp,
                                                  color: kcDarkGreyColor),
                                        ),
                                      ]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              8.verticalSpace,
              if (viewModel.isButtonClicked) ...[
                Builder(
                  builder: (context) {
                    List<String> missingFields = [];
                    
                    // Check license front image (new upload OR existing)
                    final hasFrontImage = viewModel.licenseBody.frontImage != null ||
                        (document != null && document!.frontImage != null && document!.frontImage!.isNotEmpty);
                    if (!hasFrontImage) {
                      missingFields.add("License front image");
                    }
                    
                    // Check license back image (new upload OR existing)
                    final hasBackImage = viewModel.licenseBody.backImage != null ||
                        (document != null && document!.backImage != null && document!.backImage!.isNotEmpty);
                    if (!hasBackImage) {
                      missingFields.add("License back image");
                    }
                    
                    // Check business insurance (new upload OR existing)
                    final hasBusinessInsurance = viewModel.businessInsuranceImage != null ||
                        (viewModel.existingBusinessInsuranceUrl != null && viewModel.existingBusinessInsuranceUrl!.isNotEmpty);
                    if (!hasBusinessInsurance) {
                      missingFields.add("Business insurance");
                    }
                    
                    // Check vehicle insurance (new upload OR existing)
                    final hasVehicleInsurance = viewModel.vehicleInsuranceImage != null ||
                        (viewModel.existingVehicleInsuranceUrl != null && viewModel.existingVehicleInsuranceUrl!.isNotEmpty);
                    if (!hasVehicleInsurance) {
                      missingFields.add("Vehicle insurance");
                    }
                    
                    // Check right to work (required text field)
                    if (!viewModel.hasIssueDate) {
                      missingFields.add("Right to work");
                    }
                    
                    // Check National Insurance Number - either text OR image (new or existing)
                    final hasNationalInsuranceText = viewModel.hasExpiry;
                    final hasNationalInsuranceImage = viewModel.nationalInsuranceImage != null ||
                        (viewModel.existingNationalInsuranceUrl != null && viewModel.existingNationalInsuranceUrl!.isNotEmpty);
                    if (!hasNationalInsuranceText && !hasNationalInsuranceImage) {
                      missingFields.add("National Insurance Number (text or image)");
                    }
                    
                    if (missingFields.isNotEmpty) {
                      return ValidationWidget(
                        message: "${missingFields.join(", ")} ${missingFields.length == 1 ? 'is' : 'are'} required",
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
              // 20.verticalSpace,
              // Row(
              //   children: [
              //     Expanded(
              //         child: Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text("Issue Date",
              //             style: Theme.of(context)
              //                 .textTheme
              //                 .bodyMedium
              //                 ?.copyWith(fontSize: 12.sp)),
              //         8.verticalSpace,
              //         CustomTextField(
              //           hintText: "Issue Date",
              //           textCapitalization: TextCapitalization.words,
              //           onChanged: (val) {
              //             viewModel.licenseBody.issueDate = val ?? "";
              //           },
              //           onTap: () async {
              //             issueDateFocusNode.canRequestFocus = false;
              //             issueDateFocusNode.unfocus();
              //             String? date = await selectDateOfBirth(context);
              //             print(date);
              //             if (date != null) {
              //               viewModel.licenseBody.issueDate = date;
              //               issueDateController.text = date;
              //             }
              //           },
              //           controller: issueDateController,
              //           focusNode: issueDateFocusNode,
              //         ),
              //       ],
              //     )),
              //     if (viewModel.isButtonClicked && !viewModel.hasIssueDate)
              //       const ValidationWidget(
              //         message: "This field is required",
              //         // "S.of(getContext).fieldRequiredText",
              //       ),
              //     20.horizontalSpace,
              //     Expanded(
              //         child: Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text("Expiry",
              //             style: Theme.of(context)
              //                 .textTheme
              //                 .bodyMedium
              //                 ?.copyWith(fontSize: 12.sp)),
              //         8.verticalSpace,
              //         CustomTextField(
              //           hintText: "Expiry",
              //           textCapitalization: TextCapitalization.words,
              //           onChanged: (val) {
              //             viewModel.licenseBody.expiryDate = val ?? "";
              //           },
              //           onTap: () async {
              //             expiryFocusNode.canRequestFocus = false;
              //             expiryFocusNode.unfocus();
              //             String? date = await selectDateOfBirth(context);
              //             print(date);
              //             if (date != null) {
              //               viewModel.licenseBody.expiryDate = date;
              //               expiryController.text = date;
              //             }
              //           },
              //           controller: expiryController,
              //           focusNode: expiryFocusNode,
              //         ),
              //       ],
              //     )),
              //   ],
              // ),
              //      20.verticalSpace,
            

              // 20.verticalSpace,
              // Column(
              //   crossAxisAlignment: CrossAxisAlignment.start,
              //   children: [
              // Text("License No",
              //     style: Theme.of(context)
              //         .textTheme
              //         .bodyMedium
              //         ?.copyWith(fontSize: 12.sp)),
              // 8.verticalSpace,
              // CustomTextField(
              //   hintText: "License No",
              //   textCapitalization: TextCapitalization.words,
              //   onChanged: (val) {
              //     viewModel.licenseBody.licenseNo = val ?? "";
              //   },
              //   controller: licenseController,
              //   focusNode: licenseFocusNode,
              // ),
              //   ],
              // ),
              // if (viewModel.isButtonClicked && !viewModel.hasLicense)
              //   const ValidationWidget(
              //     message: "This field is required",

              //     // "S.of(getContext).fieldRequiredText",
              //   ),
             
              CustomElevatedButton(
                  onPressed: () {
                    print(viewModel.licenseBody.toJson());
                    viewModel.buttonClicked();
                    if (document == null) {
                      // Required: Driving License front and back images, Business Insurance, Vehicle Insurance, Right to work, National Insurance Number (text or image)
                      if (viewModel.licenseBody.frontImage != null &&
                              viewModel.licenseBody.backImage != null &&
                              viewModel.businessInsuranceImage != null &&
                              viewModel.vehicleInsuranceImage != null &&
                              viewModel.hasIssueDate &&
                              (viewModel.hasExpiry || viewModel.nationalInsuranceImage != null)) {
                        viewModel.addIdentity();
                      }
                    } else {
                      // For update, check required fields
                      // License images: either new upload OR existing from API
                      final hasFrontImage = viewModel.licenseBody.frontImage != null || 
                          (document != null && document!.frontImage != null && document!.frontImage!.isNotEmpty);
                      final hasBackImage = viewModel.licenseBody.backImage != null || 
                          (document != null && document!.backImage != null && document!.backImage!.isNotEmpty);
                      // Business insurance: either new upload OR existing from API
                      final hasBusinessInsurance = viewModel.businessInsuranceImage != null || 
                          (viewModel.existingBusinessInsuranceUrl != null && viewModel.existingBusinessInsuranceUrl!.isNotEmpty);
                      // Vehicle insurance: either new upload OR existing from API
                      final hasVehicleInsurance = viewModel.vehicleInsuranceImage != null || 
                          (viewModel.existingVehicleInsuranceUrl != null && viewModel.existingVehicleInsuranceUrl!.isNotEmpty);
                      // Right to work: required text field
                      final hasRightToWork = viewModel.hasIssueDate;
                      // National Insurance: either text OR image (new or existing)
                      final hasNationalInsurance = viewModel.hasExpiry || 
                          viewModel.nationalInsuranceImage != null ||
                          (viewModel.existingNationalInsuranceUrl != null && viewModel.existingNationalInsuranceUrl!.isNotEmpty);
                      
                      if (hasFrontImage &&
                          hasBackImage &&
                          hasBusinessInsurance &&
                          hasVehicleInsurance &&
                          hasRightToWork &&
                          hasNationalInsurance) {
                        viewModel.updateIdentity();
                      }
                    }
                  },
                  text: document != null ? "Submit" : "Submit for Review"),
                        10.verticalSpace,
  ]),
          ),
        ),
      ),
    );
  }

  Future<String?> selectDateOfBirth(context, {DateTime? initialDate}) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.day,
      keyboardType: TextInputType.datetime,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2050),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kcPrimaryColor, // header background color
              onPrimary: kcCetaceanBlueColor, // header text color
              onSurface: kcBlackColor, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
                // button text color
                style: TextButton.styleFrom(foregroundColor: kcPrimaryColor))),
        child: child!,
      ),
    );
    return pickedDate != null
        ? DateFormat('yyyy-MM-dd').format(pickedDate)
        : null;
  }

  _showFullScreenImage(BuildContext context, File imageFile) async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            backgroundColor: kcPrimaryColor,
            child: const Icon(Icons.play_arrow),
          ),
          body: Center(child: Image.file(imageFile, fit: BoxFit.cover)),
        ),
      ),
    );
    return res;
  }

  @override
  void onViewModelReady(IdentityVerificationViewModel viewModel) {
    syncFormWithViewModel(viewModel);
    syncData();
    super.onViewModelReady(viewModel);
  }

  syncData() {
    // Set license fields
    issuingDateController.text = document?.issuingState ?? "";
    licenseController.text = document?.licenseNo ?? "";
    
    // Set additional document fields if available
    if (document?.rightToWork != null && document!.rightToWork!.isNotEmpty) {
      issueDateController.text = document!.rightToWork!;
    }
    if (document?.niNumber != null && document!.niNumber!.isNotEmpty) {
      expiryController.text = document!.niNumber!;
    }
  }

  @override
  void onDispose(IdentityVerificationViewModel viewModel) {
    disposeForm();
    super.onDispose(viewModel);
  }

  @override
  IdentityVerificationViewModel viewModelBuilder(BuildContext context) =>
      IdentityVerificationViewModel(document);
}
