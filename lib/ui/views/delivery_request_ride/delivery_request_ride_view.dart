import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/ui/buttons/custom_elevated_button.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/widgets/common/cache_network_image.dart';
import 'package:stacked/stacked.dart';

import 'delivery_request_ride_viewmodel.dart';

class DeliveryRequestRideView
    extends StackedView<DeliveryRequestRideViewModel> {
  const DeliveryRequestRideView({super.key, this.deliveryRequestModel});
  final DeliveryRequest? deliveryRequestModel;

  @override
  Widget builder(BuildContext context, DeliveryRequestRideViewModel viewModel,
      Widget? child) {
    // Guard against empty deliveries list
    if (viewModel.deliveries.isEmpty ||
        viewModel.currentDeliveryIndex >= viewModel.deliveries.length) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text("Delivery Details"),
        ),
        body: const Center(
          child: Text("No active deliveries found."),
        ),
      );
    }

    final delivery = viewModel.deliveries[viewModel.currentDeliveryIndex];
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Column(
          children: [
            ///map section
            Container(
              height: screenHeight(context) / 2.4,
              color: kcGreyColor,
              child: viewModel.navLat != null && viewModel.navLng != null
                  ? GoogleMap(
                      mapType: MapType.normal,
                      markers: viewModel.markerList.toSet(),
                      polylines: viewModel.polyLineList.toSet(),
                      initialCameraPosition: CameraPosition(
                          target: LatLng(viewModel.navLat!, viewModel.navLng!),
                          zoom: 14),
                      onMapCreated: (GoogleMapController controller) {
                        viewModel.onMapCreated(controller);
                        // Immediately move camera to target location when map is created
                        // This ensures the map shows the correct location from the start
                        if (viewModel.navLat != null &&
                            viewModel.navLng != null) {
                          // Use a small delay to ensure controller is fully ready
                          Future.delayed(const Duration(milliseconds: 100), () {
                            viewModel.initMapMarkerPolylineFitBoundAndAnimate();
                          });
                        }
                      },
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),

            ///
            Expanded(
              child: Container(
                // height: screenHeight(context) / 1.3,
                // height: 515.h,
                width: screenWidth(context),
                color: kcPrimaryColor,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      15.verticalSpace,
                      Text(
                        viewModel.statusText,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(fontSize: 20.sp, color: kcWhitColor),
                      ),

                      ///
                      15.verticalSpace,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ETA",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        fontSize: 14.sp,
                                        color: const Color(0xff444444)),
                              ),
                              5.verticalSpace,
                              Text(
                                "${viewModel.duration.inMinutes.toInt()} mins",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        fontSize: 16.sp, color: kcWhitColor),
                              ),
                            ],
                          ),
                          CustomElevatedButton(
                            size: Size(130.w, 40.h),
                            text: "Directions",
                            onPressed:
                                viewModel.rideStatus == RideStatus.pending
                                    ? null
                                    : () {
                                        viewModel.showMapBottomSheet();
                                      },
                            backgroundColor: const Color(0xff444444),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.send,
                                  color: kcWhitColor,
                                  size: 12,
                                ),
                                10.horizontalSpace,
                                Text(
                                  "Directions",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          color: kcWhitColor, fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          // 12.horizontalSpace,
                        ],
                      ),
                      15.verticalSpace,
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              viewModel.rideStatus == RideStatus.onWay
                                  ? "Pickup from"
                                  : "Drop off",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontSize: 14.sp,
                                      color: const Color(0xff444444)),
                            ),
                            8.verticalSpace,
                            Text(
                              viewModel.rideStatus == RideStatus.onWay
                                  ? viewModel
                                          .deliveryModel?.restaurant?.address ??
                                      ''
                                  : "${delivery.customerAddress ?? ''}${delivery.customerZipCode != null ? ', ${delivery.customerZipCode}' : ''}",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      fontSize: 16.sp, color: kcWhitColor),
                            ),
                          ],
                        ),
                      ),
                      20.verticalSpace,
                      Row(
                        children: [
                          CircleAvatar(
                              radius: 20.r,
                              backgroundColor: const Color(0xff444444),
                              foregroundColor: const Color(0xff444444),
                              child: NetworkImageWidget(
                                url: viewModel.rideStatus == RideStatus.onWay ||
                                        viewModel.rideStatus ==
                                            RideStatus.pending
                                    ? viewModel.deliveryModel?.restaurant
                                            ?.featureImage ??
                                        ""
                                    : viewModel.deliveryModel?.restaurant
                                            ?.featureImage ??
                                        "",
                                isProfilePic: true,
                              )),
                          20.horizontalSpace,
                          Text(
                            viewModel.rideStatus == RideStatus.onWay ||
                                    viewModel.rideStatus == RideStatus.pending
                                ? viewModel.deliveryModel?.restaurant?.name ??
                                    ""
                                : delivery.customerName ?? "",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    fontSize: 16.sp,
                                    color: const Color(0xff444444)),
                          ),
                        ],
                      ),
                      20.verticalSpace,
                      Row(
                        children: [
                          Expanded(
                            child: CustomElevatedButton(
                              side: const BorderSide(color: Color(0xff444444)),
                              borderRadius: BorderRadius.circular(10.r),
                              text: "Message",
                              onPressed: () {
                                viewModel.openMessagingApp();
                              },
                              size: const Size(150, 40),
                              child: Center(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.chat_bubble,
                                        color: Color(0xff444444)),
                                    10.horizontalSpace,
                                    Text("Message",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                color: const Color(0xff444444)))
                                  ],
                                ),
                              ),
                            ),
                          ),

                          //
                          10.horizontalSpace,

                          //
                          Expanded(
                            child: CustomElevatedButton(
                              side: const BorderSide(color: Color(0xff444444)),
                              borderRadius: BorderRadius.circular(10.r),
                              text: viewModel.callButtonText,
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: const Color(0xff444444)),
                              onPressed: () {
                                ///
                                viewModel.onCallApp();
                              },
                              // size: const Size(150, 40),
                              child: Center(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.call,
                                        color: Color(0xff444444)),
                                    3.horizontalSpace,
                                    Text(viewModel.callButtonText,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                                color: const Color(0xff444444)))
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),

                      //

                      30.verticalSpace,

                      ///
                      CustomElevatedButton(
                        text:
                            // viewModel.rideStatus == RideStatus.pending
                            // ? "Accept order"
                            viewModel.buttonText,
                        onPressed: () {
                          // viewModel.rideStatus == RideStatus.pending
                          //     ? viewModel.acceptRide(viewModel.order?.id ?? 0)

                          viewModel.rideStatus == RideStatus.onWay
                              ? viewModel.arriveAtPickUp()
                              : viewModel.arriveAtDropOff(context);
                        },
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: kcPrimaryColor, fontSize: 18.sp),
                        backgroundColor: kcWhitColor,
                      ),

                      10.verticalSpace,

                      // ///
                      // if (viewModel.rideStatus == RideStatus.onWay)
                      //   Align(
                      //     alignment: Alignment.centerRight,
                      //     child: TextButton(
                      //       style: TextButton.styleFrom(
                      //         padding: EdgeInsets.zero,
                      //         visualDensity: const VisualDensity(vertical: -4),
                      //       ),
                      //       onPressed: () {
                      //         //
                      //         viewModel.navigateToDetail();
                      //       },
                      //       child: Text(
                      //         "View Details",
                      //         style: Theme.of(context)
                      //             .textTheme
                      //             .bodyMedium
                      //             ?.copyWith(fontWeight:FontWeight.w500 ,

                      //                 color: const Color(0xff444444),
                      //                 decoration: TextDecoration.underline),
                      //       ),
                      //     ),
                      //   ),

                      100.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onViewModelReady(DeliveryRequestRideViewModel viewModel) {
    super.onViewModelReady(viewModel);
  }

  @override
  DeliveryRequestRideViewModel viewModelBuilder(BuildContext context) =>
      DeliveryRequestRideViewModel(deliveryRequestModel!);
}
