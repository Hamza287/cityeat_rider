import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/responses/delivery_request_response.dart';

import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/dialogs/ride_request_dialog/ride_request_dialog_dialog_model.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

const double _graphicSize = 60;
Timer? timerObj;

class RideRequestDialogDialog
    extends StackedView<RideRequestDialogDialogModel> {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const RideRequestDialogDialog({
    super.key,
    required this.request,
    required this.completer,
  });
  @override
  Widget builder(BuildContext context, RideRequestDialogDialogModel viewModel,
      Widget? child) {
    DeliveryRequest deliveryRequestModel = request.data as DeliveryRequest;
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Close Button
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () =>
                        completer(DialogResponse(confirmed: false)),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      " Incoming Delivery Request!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: kcPrimaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

                15.verticalSpace,

                /// Restaurant Info
                Text(
                  deliveryRequestModel.restaurant?.name ?? "Unknown Restaurant",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: kcBlackColor,
                  ),
                ),
                4.verticalSpace,
                Text(
                  deliveryRequestModel.restaurant?.address ?? "Unknown Address",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[600],
                  ),
                ),

                Text(
                  "Requested Deliveries: ${deliveryRequestModel.customerDeliveryInfo?.length ?? 0}",
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: kcBlackColor,
                  ),
                ),

                Text(
                  " Total Earning: £${viewModel.totalEarningsfromRide().toStringAsFixed(2) ?? "0"}",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[600],
                  ),
                ),
                16.verticalSpace,

                /// Delivery List
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount:
                      deliveryRequestModel.customerDeliveryInfo?.length ?? 0,
                  separatorBuilder: (_, __) => Divider(height: 24),
                  itemBuilder: (context, index) {
                    final delivery =
                        deliveryRequestModel.customerDeliveryInfo?[index] ?? 0;
                    return Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            deliveryRequestModel.customerDeliveryInfo?[index]
                                    .customerName ??
                                "customer",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            deliveryRequestModel.customerDeliveryInfo?[index]
                                    .customerAddress ??
                                "Address not available",
                            style: TextStyle(fontSize: 13.sp),
                          ),
                          6.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Distance:",
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              Text(
                                "${deliveryRequestModel.customerDeliveryInfo?[index].totalDistance ?? '0'} km",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: kcPrimaryColor,
                                ),
                              ),
                            ],
                          ),
                          3.verticalSpace,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Estd.Earnings:",
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              Text(
                                " £${deliveryRequestModel.customerDeliveryInfo?[index].riderCharges ?? '0'}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: kcPrimaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                24.verticalSpace,

                /// Accept/Reject Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            completer(DialogResponse(confirmed: false)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: kcPrimaryColor),
                        ),
                        child: Text(
                          "Reject",
                          style: TextStyle(color: kcPrimaryColor),
                        ),
                      ),
                    ),
                    16.horizontalSpace,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Accept
                          if (deliveryRequestModel
                                  .customerDeliveryInfo?[0].id !=
                              null) {
                            final idList = deliveryRequestModel
                                    .customerDeliveryInfo
                                    ?.map((e) => e.id)
                                    .whereType<int>() // removes nulls if any
                                    .toList() ??
                                [];

                            final res = await viewModel.acceptRide(idList);

                            if (res) {
                              completer(DialogResponse(confirmed: true));
                              viewModel.navigateToDeliveryRideView(
                                  deliveryRequestModel);
                            } else {
                              completer(DialogResponse(confirmed: true));
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kcPrimaryColor,
                        ),
                        child: Text(
                          "Accept",
                          style: TextStyle(color: kcWhitColor),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),

      //
    );
  }

  void dispose(RideRequestDialogDialogModel viewModel) {
    timerObj?.cancel();
  }

  @override
  void onViewModelReady(RideRequestDialogDialogModel viewModel) {
    Timer.periodic(1.minutes, (timer) {
      if (timerObj?.isActive ?? false) {
        locator<NavigationService>().back();
        // completer(DialogResponse(confirmed: true));
        timerObj?.cancel();
      }
    });
    super.onViewModelReady(viewModel);
  }

  @override
  RideRequestDialogDialogModel viewModelBuilder(BuildContext context) =>
      RideRequestDialogDialogModel(request.data as DeliveryRequest);
}
