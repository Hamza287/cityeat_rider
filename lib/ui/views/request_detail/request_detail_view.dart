import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/common/date_time_helper.dart';
import 'package:rider/ui/views/request_detail/request_detail_viewmodel.dart';
import 'package:stacked/stacked.dart';

class RequestDetailView extends StackedView<RequestDetailViewModel> {
  // ignore: use_super_parameters
  const RequestDetailView(
      {Key? key, this.isRouteFromRide = false, required this.request})
      : super(key: key);

  final DeliveryRequest request;
  final bool isRouteFromRide;

  @override
  Widget builder(
      BuildContext context, RequestDetailViewModel viewModel, Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        appBar: AppBar(
          shadowColor: kcWhiteColor,
          title: Text(
            "Delivery Request Details",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        backgroundColor: kcLightGreyColor,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 20.h),
            child: Column(
              children: [
                _restaurantDetails(context, viewModel, request),
                12.verticalSpace,
                _deliveryAddress(context, viewModel),
                12.verticalSpace,
                12.verticalSpace,
                12.verticalSpace,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total Earnings",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 18.sp),
                    ),
                    Text(
                      "£ ${totalEarningsfromRide().toStringAsFixed(2) ?? 0}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double totalEarningsfromRide() {
    final chargesList = request.customerDeliveryInfo
            ?.map((e) => double.tryParse(e.riderCharges?.toString() ?? '0'))
            .whereType<double>()
            .toList() ??
        [];

    return chargesList.fold(0.0, (sum, value) => sum + value);
  }

  // Row _priceRowWidget(BuildContext context, String title, String price) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Text(
  //         title,
  //         style:
  //             Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.sp),
  //       ),
  //       Text(
  //         "£ $price",
  //         style: Theme.of(context)
  //             .textTheme
  //             .bodyMedium
  //             ?.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600),
  //       ),
  //     ],
  //   );
  // }

  // Container _reviewSection(
  //     BuildContext context, SpecificOrderViewModel viewModel) {
  //   return Container(
  //     width: screenWidth(context),
  //     padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
  //     decoration: BoxDecoration(
  //         color: kcWhitColor, borderRadius: BorderRadius.circular(12.r)),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Expanded(
  //               child: Text(
  //                 (request.riderReview?.reviewRemarks.toString()) ??
  //                     "Review not added",
  //                 style: Theme.of(context)
  //                     .textTheme
  //                     .bodyMedium
  //                     ?.copyWith(fontSize: 12.sp),
  //               ),
  //             ),
  //             RatingBar.builder(
  //               itemSize: 20,
  //               initialRating: double.parse(
  //                   (order.riderReview?.reviewStar ?? 0).toString()),
  //               // minRating: 0,
  //               direction: Axis.horizontal,
  //               tapOnlyMode: true,
  //               ignoreGestures: true,
  //               updateOnDrag: false,
  //               allowHalfRating: true,
  //               itemCount: 5,
  //               unratedColor: kcGreyColor,
  //               itemPadding: const EdgeInsets.symmetric(horizontal: 1),
  //               itemBuilder: (context, _) =>
  //                   const Icon(Icons.star, color: Colors.amber),
  //               onRatingUpdate: (rating) {},
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Container _deliveryAddress(
      BuildContext context, RequestDetailViewModel viewModel) {
    return Container(
      width: screenWidth(context),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: kcWhitColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Deliveries Info",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            Text(
              "Total (${request.customerDeliveryInfo?.length ?? 0}) ",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: kcPrimaryColor),
            ),
          ],
        ),
        12.verticalSpace,
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: request.customerDeliveryInfo?.length ?? 0,
          separatorBuilder: (_, __) => SizedBox(
            height: 5.h,
          ),
          itemBuilder: (context, index) {
            return Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 20, color: kcPrimaryColor),
                      8.horizontalSpace,
                      Text(
                        request.customerDeliveryInfo?[index].customerName ??
                            "customer",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  4.verticalSpace,
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 20, color: kcPrimaryColor),
                      8.horizontalSpace,
                      Expanded(
                        child: Text(
                          request.customerDeliveryInfo?[index]
                                  .customerAddress ??
                              "Address not available",
                          style: TextStyle(fontSize: 13.sp),
                        ),
                      ),
                    ],
                  ),
                  // Text(
                  //   delivery.customerDeliveryInfo?[index].customerAddress ??
                  //       "Address not available",
                  //   style: TextStyle(fontSize: 13.sp),
                  // ),
                  6.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Distance:",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        "${request.customerDeliveryInfo?[index].totalDistance ?? '0'} km",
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
                        " £${request.customerDeliveryInfo?[index].riderCharges ?? '0'}",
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
                        "Status:",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        request.customerDeliveryInfo?[index].status != null ? "${request.customerDeliveryInfo![index].status![0].toUpperCase()}${request.customerDeliveryInfo![index].status!.substring(1).replaceAll('_', ' ')}" : 'Pending',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (request.customerDeliveryInfo?[index].status == "delivered" || request.customerDeliveryInfo?[index].status == "completed") ? kGreenColor : kcPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ]),
    );
  }

  Container _restaurantDetails(BuildContext context,
      RequestDetailViewModel viewModel, DeliveryRequest request) {
    String localTime = "";
    if (request.createdAt != null && request.createdAt!.isNotEmpty) {
      try {
        localTime = DateTimeHelper()
            .convertTimeToLocal(DateTime.parse(request.createdAt!));
      } catch (e) {
        localTime = "Invalid Date";
      }
    } else {
      localTime = "N/A";
    }

    return Container(
      width: screenWidth(context),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: kcWhitColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          children: [
            const Icon(Icons.add_business),
            12.horizontalSpace,
            Text(
              // "Yasir Broast",
              request.restaurant?.name ?? "",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                  ),
            ),
          ],
        ),
        12.verticalSpace,
        Text(
          // "Order ID: 12345678",
          "Request ID : ${request.id}",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
              ),
        ),
        6.verticalSpace,
        Text(
          // "Order ID: 12345678",
          "Pickup Location : ${request.restaurant?.address ?? ''}",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
              ),
        ),
        6.verticalSpace,
        Text(
          // "07-04-2022, 12:30 pm",
          "$localTime",
          // formattedDateTime,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontSize: 12.sp, color: kcBlackColor.withOpacity(0.7)),
        ),
        12.verticalSpace,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Status",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp, color: kcBlackColor.withOpacity(0.7)),
            ),
            Text(
              request.rideCompleted == 1 ? "Completed" : "Pending",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  color: request.rideCompleted == 1
                      ? kGreenColor
                      : kcPrimaryColor),
            ),
          ],
        ),
      ]),
    );
  }

  @override
  RequestDetailViewModel viewModelBuilder(BuildContext context) =>
      RequestDetailViewModel();
}
