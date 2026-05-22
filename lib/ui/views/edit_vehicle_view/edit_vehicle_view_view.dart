// ignore_for_file: avoid_function_literals_in_foreach_calls, library_private_types_in_public_api, use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider/constants/asesets.dart';
import 'package:rider/responses/vehicle_type.dart';
import 'package:rider/ui/buttons/custom_elevated_button.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/views/edit_vehicle_view/edit_vehicle_view_view.form.dart';
import 'package:rider/ui/widgets/validation_widget.dart';
import 'package:stacked/stacked.dart';
import 'package:rider/responses/vehicles_response.dart';
import 'package:stacked/stacked_annotations.dart';
import 'edit_vehicle_view_viewmodel.dart';

@FormView(
  fields: [],
)
class EditVehicleViewView extends StackedView<EditVehicleViewViewModel>
    with $EditVehicleViewView {
  const EditVehicleViewView({super.key, required this.vehicleObject});
  final VehicleObject vehicleObject;

  @override
  Widget builder(
      BuildContext context, EditVehicleViewViewModel viewModel, Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: WillPopScope(
        onWillPop: () async {
          bool? shouldPop = !viewModel.makeChanges
              ? true
              : await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text(
                        'Discard Changes',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      content: Text(
                        'Are you sure you want to discard changes?',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: Text(
                            'Yes',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: kcBlackColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: Text(
                            'No',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.red),
                          ),
                        ),
                      ],
                    );
                  },
                );
          return shouldPop ?? true;
        },
        child: Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 0.h),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () async {
                          bool? shouldPop = !viewModel.makeChanges
                              ? true
                              : await showDialog<bool>(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text(
                                        'Discard Changes',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold),
                                      ),
                                      content: Text(
                                        'Are you sure you want to discard changes?',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context, true);
                                          },
                                          child: Text(
                                            'Yes',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(color: kcBlackColor),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context, false);
                                          },
                                          child: Text(
                                            'No',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                          if (shouldPop ?? false) {
                            viewModel.back();
                          }
                        },
                        icon: const Icon(Icons.arrow_back_ios_new),
                      ),
                      12.verticalSpace,
                      Center(
                        child: Text(
                          "Upload your Vehicle Details",
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: kcPrimaryColor),
                        ),
                      ),
                      30.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "V5 Cover Page",
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 10.sp),
                                ),
                                8.verticalSpace,
                                InkWell(
                                  onTap: () async {
                                    // Allow selecting new image even if existing image is shown
                                    XFile? image =
                                        await viewModel.getImageFromGallery();
                                    if (image != null) {
                                      final isSelected =
                                          await _showFullScreenImage(
                                              context, File(image.path));
                                      if (isSelected ?? false) {
                                        viewModel.vehicleDetails.v5Image =
                                            File(image.path);
                                        viewModel.rebuildUi();
                                      }
                                    }
                                  },
                                  onLongPress: () async {
                                    // Long press to view existing image in full screen
                                    if (viewModel.vehicleDetails.v5Image ==
                                            null &&
                                        vehicleObject.v5Image != null) {
                                      await _showFullScreenNetworkImage(
                                          context, vehicleObject.v5Image ?? "");
                                    } else if (viewModel
                                            .vehicleDetails.v5Image !=
                                        null) {
                                      await _showFullScreenImage(context,
                                          viewModel.vehicleDetails.v5Image!);
                                    }
                                  },
                                  child: Container(
                                    height: 112.h,
                                    width: double.infinity,
                                    padding: EdgeInsets.all(10.w),
                                    decoration: BoxDecoration(
                                        image: const DecorationImage(
                                          fit: BoxFit.contain,
                                          image: AssetImage(
                                              "$kcStaticImagesPath/motor.png"),
                                        ),
                                        border: Border.all(color: kcGreyColor),
                                        borderRadius:
                                            BorderRadius.circular(10.r)),
                                    child: viewModel.vehicleDetails.v5Image !=
                                            null
                                        ? Image.file(
                                            File(viewModel.vehicleDetails
                                                    .v5Image?.path ??
                                                ""),
                                            fit: BoxFit.contain)
                                        : vehicleObject.v5Image != null &&
                                                vehicleObject
                                                    .v5Image!.isNotEmpty
                                            ? Image.network(
                                                vehicleObject.v5Image ?? "",
                                                fit: BoxFit.contain,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceEvenly,
                                                      children: [
                                                        const CircleAvatar(
                                                          backgroundColor:
                                                              kcPrimaryColor,
                                                          child: Icon(Icons
                                                              .camera_alt_outlined),
                                                        ),
                                                        Text(
                                                          "V5 Cover Page",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      12.sp),
                                                        ),
                                                      ]);
                                                },
                                                loadingBuilder: (context, child,
                                                    loadingProgress) {
                                                  if (loadingProgress == null)
                                                    return child;
                                                  return const Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            color:
                                                                kcPrimaryColor),
                                                  );
                                                },
                                              )
                                            : Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                    const CircleAvatar(
                                                      backgroundColor:
                                                          kcPrimaryColor,
                                                      child: Icon(Icons
                                                          .camera_alt_outlined),
                                                    ),
                                                    Text(
                                                      "V5 Cover Page",
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                              fontSize: 12.sp),
                                                    ),
                                                  ]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "V5 Inside Cover/Document",
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 10.sp),
                                ),
                                8.verticalSpace,
                                InkWell(
                                  onTap: () async {
                                    // Allow selecting new image even if existing image is shown
                                    XFile? image =
                                        await viewModel.getImageFromGallery();
                                    if (image != null) {
                                      final isSelected =
                                          await _showFullScreenImage(
                                              context, File(image.path));
                                      if (isSelected) {
                                        viewModel.vehicleDetails.motImage =
                                            File(image.path);
                                        viewModel.rebuildUi();
                                      }
                                    }
                                  },
                                  onLongPress: () async {
                                    // Long press to view existing image in full screen
                                    if (viewModel.vehicleDetails.motImage ==
                                            null &&
                                        vehicleObject.motImage != null) {
                                      await _showFullScreenNetworkImage(context,
                                          vehicleObject.motImage ?? "");
                                    } else if (viewModel
                                            .vehicleDetails.motImage !=
                                        null) {
                                      await _showFullScreenImage(context,
                                          viewModel.vehicleDetails.motImage!);
                                    }
                                  },
                                  child: Container(
                                    height: 112.h,
                                    width: double.infinity,
                                    margin: EdgeInsets.only(
                                        left: 10.h, right: 10.h),
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.all(10.w),
                                    decoration: BoxDecoration(
                                        image: const DecorationImage(
                                          fit: BoxFit.contain,
                                          image: AssetImage(
                                              "$kcStaticImagesPath/motor.png"),
                                        ),
                                        border: Border.all(color: kcGreyColor),
                                        borderRadius:
                                            BorderRadius.circular(10.r)),
                                    child: viewModel.vehicleDetails.motImage !=
                                            null
                                        ? Image.file(
                                            File(viewModel.vehicleDetails
                                                    .motImage?.path ??
                                                ""),
                                            fit: BoxFit.contain)
                                        : vehicleObject.motImage != null &&
                                                vehicleObject
                                                    .motImage!.isNotEmpty
                                            ? Image.network(
                                                vehicleObject.motImage ?? "",
                                                fit: BoxFit.contain,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceEvenly,
                                                      children: [
                                                        const CircleAvatar(
                                                          backgroundColor:
                                                              kcPrimaryColor,
                                                          child: Icon(Icons
                                                              .camera_alt_outlined),
                                                        ),
                                                        8.verticalSpace,
                                                        Text(
                                                          "V5 Inside Cover/Document",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      12.sp,
                                                                  color:
                                                                      kcDarkGreyColor),
                                                        ),
                                                      ]);
                                                },
                                                loadingBuilder: (context, child,
                                                    loadingProgress) {
                                                  if (loadingProgress == null)
                                                    return child;
                                                  return const Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            color:
                                                                kcPrimaryColor),
                                                  );
                                                },
                                              )
                                            : Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                    const CircleAvatar(
                                                      backgroundColor:
                                                          kcPrimaryColor,
                                                      child: Icon(Icons
                                                          .camera_alt_outlined),
                                                    ),
                                                    8.verticalSpace,
                                                    Text(
                                                      "V5 Inside Cover/Document",
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                              fontSize: 12.sp,
                                                              color:
                                                                  kcDarkGreyColor),
                                                    ),
                                                  ]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      8.verticalSpace,
                      if (viewModel.isButtonClicked &&
                          ((viewModel.vehicleDetails.v5Image == null &&
                                  vehicleObject.v5Image == null) ||
                              (viewModel.vehicleDetails.motImage == null &&
                                  vehicleObject.motImage == null) ||
                              (viewModel.vehicleDetails.vehicleTypeId == null &&
                                  vehicleObject.vehicleTypeId == null)))
                        const ValidationWidget(
                            message:
                                "Please select vehicle images and vehicle type"),
                      if (viewModel.vehicleTypeResponse != null) ...[
                        20.verticalSpace,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            VehicleTypeDropdown(
                              list: viewModel.vehicleTypeResponse?.body ?? [],
                              initialValue:
                                  viewModel.selectedType?.id.toString(),
                              onChanged: (String? newValue) {
                                viewModel.vehicleDetails.vehicleTypeId =
                                    int.parse(newValue ?? "");
                                int? index = viewModel.vehicleTypeResponse?.body
                                    ?.indexWhere((element) =>
                                        element.id.toString() == newValue);
                                viewModel.selectedType = viewModel
                                    .vehicleTypeResponse?.body?[index ?? 0];
                                if (vehicleObject.vehicleTypeId !=
                                    viewModel.selectedType?.id) {
                                  viewModel.updateChangesBool();
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.info),
                              onPressed: () {
                                final RenderBox button =
                                    context.findRenderObject()! as RenderBox;
                                final Offset targetGlobal =
                                    button.localToGlobal(Offset.zero);

                                showTooltip(
                                    context,
                                    targetGlobal,
                                    viewModel.selectedType?.description ??
                                        "Type description");
                              },
                            ),
                          ],
                        ),
                      ],
                      20.verticalSpace,
                      Text(
                        "Extra",
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 10.sp),
                      ),
                      10.verticalSpace,
                      Container(
                        height: 112.h,
                        width: double.infinity,
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                            image: const DecorationImage(
                              fit: BoxFit.contain,
                              image: AssetImage("$kcStaticImagesPath/doc.png"),
                            ),
                            border: Border.all(color: kcGreyColor),
                            borderRadius: BorderRadius.circular(10.r)),
                        child: viewModel.isLoading
                            ? Container()
                            : viewModel.vehicleDetails.documents != null
                                ? Stack(
                                    children: [
                                      PDFView(
                                        filePath: viewModel
                                            .vehicleDetails.documents!.path,
                                        enableSwipe: true,
                                        swipeHorizontal: true,
                                        autoSpacing: false,
                                        pageFling: true,
                                        pageSnap: true,
                                        fitPolicy: FitPolicy.BOTH,
                                        preventLinkNavigation: false,
                                        onViewCreated: (PDFViewController
                                            pdfViewController) {
                                          viewModel.oldController =
                                              pdfViewController;
                                        },
                                        onLinkHandler: (String? uri) {
                                          print('goto uri: $uri');
                                        },
                                        onPageChanged: (int? page, int? total) {
                                          print('page change: $page/$total');
                                        },
                                      ),
                                      Positioned.fill(
                                        child: GestureDetector(
                                          onTap: () async {
                                            // Allow selecting new document
                                            File? documentFile = await viewModel
                                                .getDocumentFile();
                                            if (documentFile != null) {
                                              final res =
                                                  await _showPdfFullScreen(
                                                      context, documentFile);
                                              if (res ?? false) {
                                                viewModel
                                                    .updateInsuranceDocumentFile(
                                                        documentFile);
                                              }
                                            }
                                          },
                                          onLongPress: () async {
                                            // Long press to view existing document in full screen
                                            await _showPdfFullScreen(
                                                context,
                                                viewModel
                                                    .vehicleDetails.documents!);
                                          },
                                          child: Container(
                                            color: Colors.transparent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : viewModel.pFile != null
                                    ? Stack(
                                        children: [
                                          PDFView(
                                            filePath: viewModel.pFile?.path,
                                            enableSwipe: true,
                                            swipeHorizontal: true,
                                            autoSpacing: false,
                                            pageFling: true,
                                            pageSnap: true,
                                            fitPolicy: FitPolicy.BOTH,
                                            preventLinkNavigation: false,
                                            onViewCreated: (PDFViewController
                                                pdfViewController) {
                                              viewModel.oldController =
                                                  pdfViewController;
                                            },
                                            onLinkHandler: (String? uri) {
                                              print('goto uri: $uri');
                                            },
                                            onPageChanged:
                                                (int? page, int? total) {
                                              print(
                                                  'page change: $page/$total');
                                            },
                                          ),
                                          Positioned.fill(
                                            child: GestureDetector(
                                              onTap: () async {
                                                // Allow selecting new document
                                                File? documentFile =
                                                    await viewModel
                                                        .getDocumentFile();
                                                if (documentFile != null) {
                                                  final res =
                                                      await _showPdfFullScreen(
                                                          context,
                                                          documentFile);
                                                  if (res ?? false) {
                                                    viewModel
                                                        .updateInsuranceDocumentFile(
                                                            documentFile);
                                                  }
                                                }
                                              },
                                              onLongPress: () async {
                                                // Long press to view existing document in full screen
                                                await _showPdfFullScreen(
                                                    context, viewModel.pFile!);
                                              },
                                              child: Container(
                                                color: Colors.transparent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : InkWell(
                                        onTap: () async {
                                          // Allow selecting new document
                                          File? documentFile =
                                              await viewModel.getDocumentFile();
                                          if (documentFile != null) {
                                            final res =
                                                await _showPdfFullScreen(
                                                    context, documentFile);
                                            if (res ?? false) {
                                              viewModel
                                                  .updateInsuranceDocumentFile(
                                                      documentFile);
                                            }
                                          }
                                        },
                                        child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: kcPrimaryColor,
                                                child: Icon(
                                                    Icons.camera_alt_outlined),
                                              ),
                                              Text(
                                                "Upload Extra Documents",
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
                      20.verticalSpace,
                      CustomElevatedButton(
                          onPressed: () {
                            viewModel.buttonClicked();
                            // Check if images exist (either new uploads or existing ones)
                            bool hasV5Image =
                                viewModel.vehicleDetails.v5Image != null ||
                                    vehicleObject.v5Image != null;
                            bool hasMotImage =
                                viewModel.vehicleDetails.motImage != null ||
                                    vehicleObject.motImage != null;
                            bool hasVehicleType =
                                viewModel.vehicleDetails.vehicleTypeId !=
                                        null ||
                                    vehicleObject.vehicleTypeId != null;

                            if (hasV5Image && hasMotImage && hasVehicleType) {
                              viewModel.updateVehicleDetails(context);
                            }
                          },
                          text: "Submit"),
                      12.verticalSpace,
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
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
          body: Center(child: Image.file(imageFile, fit: BoxFit.contain)),
        ),
      ),
    );
    return res;
  }

  _showFullScreenNetworkImage(BuildContext context, String imageUrl) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.pop(context);
            },
            backgroundColor: kcPrimaryColor,
            child: const Icon(Icons.close),
          ),
          body: Center(
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Center(
                  child: Text(
                    'Failed to load image',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  _showPdfFullScreen(BuildContext context, File file) async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: kcPrimaryColor,
            child: const Icon(Icons.play_arrow),
            onPressed: () {
              Navigator.pop(context, true);
            },
          ),
          body: Center(
            child: PDFView(
              filePath: file.path, // Replace with your PDF file path
              onPageChanged: (int? page, int? total) {},
              onViewCreated: (PDFViewController vc) {},
              onRender: (int? pages) {},
              onError: (error) {},
            ),
          ),
        ),
      ),
    );
    return res;
  }

  void showTooltip(BuildContext context, Offset target, String message) {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;

    final RenderBox button = context.findRenderObject()! as RenderBox;

    final Offset targetGlobal =
        button.localToGlobal(Offset.zero, ancestor: overlay);

    final RenderBox overlayBox = overlay;
    final Size screenSize = overlayBox.size;
    const Size tooltipSize = Size(200, 50);
    // Adjust this according to your content size

    double top = targetGlobal.dy + button.size.height + 100; // 10 is padding
    double left = targetGlobal.dx + (button.size.width - tooltipSize.width) / 2;

    if (top + tooltipSize.height > screenSize.height) {
      top = targetGlobal.dy - tooltipSize.height - 10; // 10 is padding
    }

    if (left < 0) {
      left = 0;
    } else if (left + tooltipSize.width > screenSize.width) {
      left = screenSize.width - tooltipSize.width;
    }

    final OverlayEntry entry = OverlayEntry(
      maintainState: true,
      builder: (context) => Positioned(
        top: 460.h,
        right: 10.w,
        child: Material(
          color: Colors.transparent,
          child: Tooltip(
            message: 'This is some information.',
            child: Container(
              width: tooltipSize.width,
              // height: tooltipSize.height,
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: kcWhitColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3), // changes position of shadow
                  ),
                ],
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text(
                  message,
                  style: const TextStyle(color: kcBlackColor),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(entry);

    Future.delayed(const Duration(seconds: 3), () {
      entry.remove();
    });
  }

  @override
  void onViewModelReady(EditVehicleViewViewModel viewModel) {
    syncFormWithViewModel(viewModel);
    viewModel.getVehicleType(vehicleObject.vehicleTypeId);
    // Only load document if it exists and is not empty
    if (vehicleObject.document != null && vehicleObject.document!.isNotEmpty) {
      viewModel.loadDocumentInPdf(vehicleObject.document!);
    }
    super.onViewModelReady(viewModel);
  }

  @override
  void onDispose(EditVehicleViewViewModel viewModel) {
    disposeForm();
    super.onDispose(viewModel);
  }

  @override
  EditVehicleViewViewModel viewModelBuilder(BuildContext context) =>
      EditVehicleViewViewModel(vehicleObject);
}

class VehicleTypeDropdown extends StatefulWidget {
  const VehicleTypeDropdown(
      {super.key,
      required this.list,
      required this.onChanged,
      this.initialValue});
  final List<VehicleType> list;
  final String? initialValue;
  final void Function(String?) onChanged;

  @override
  _VehicleTypeDropdownState createState() => _VehicleTypeDropdownState();
}

class _VehicleTypeDropdownState extends State<VehicleTypeDropdown> {
  String? _selectedItemId;

  @override
  void initState() {
    super.initState();
    _selectedItemId = widget.initialValue;
  }

  @override
  void didUpdateWidget(VehicleTypeDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _selectedItemId = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      isExpanded: false,
      decoration: InputDecoration(
        constraints: BoxConstraints(maxHeight: 50.h, maxWidth: 280.w),
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
        border: _inputBorder(context).border,
        focusedBorder: _inputBorder(context).border,
        enabledBorder: _inputBorder(context).border,
        hintText: 'Vehicle Type',
        hintStyle: _inputBorder(context).hintStyle,
        fillColor: kWhiteColor,
      ),
      dropdownColor: kWhiteColor,
      hint: Text(
        'Select a vehicle type',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      value: _selectedItemId,
      onChanged: (String? newValue) {
        setState(() {
          _selectedItemId = newValue;
        });
        widget.onChanged(newValue);
      },
      items: widget.list.map((VehicleType item) {
        return DropdownMenuItem<String>(
          value: item.id.toString(),
          child: Text(
            item.name ?? "",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        );
      }).toList(),
    );
  }

  InputDecorationThemeData _inputBorder(_) =>
      Theme.of(_).inputDecorationTheme.copyWith();
}
