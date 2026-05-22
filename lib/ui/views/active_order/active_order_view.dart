import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/ui/views/active_order/active_order_viewmodel.dart';

import 'package:stacked/stacked.dart';
import 'package:rider/ui/common/date_time_helper.dart';

class ActiveOrderView extends StatelessWidget {
  const ActiveOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ActiveOrderViewmodel>.reactive(
      viewModelBuilder: () => ActiveOrderViewmodel(),
      onViewModelReady: (model) {
        model.getMyOrders();
        model.getMyDeliveryRequest();
      },
      builder: (context, model, child) {
        return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? result) {
              if (!didPop) {
                model.navigateToBack();
              }
            },
            child: DefaultTabController(
                length: 2,
                child: Scaffold(
                  appBar: AppBar(
                    shadowColor: kcWhiteColor,
                    automaticallyImplyLeading: false,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_outlined,
                          size: 22, color: kcBlackColor),
                      onPressed: () {
                        model.navigateToBack();
                      },
                    ),
                    title: Text(
                      "My  Active Orders",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    bottom: const TabBar(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      labelColor: kcPrimaryColor,
                      unselectedLabelColor: kcBlackColor,
                      indicatorColor: kcPrimaryColor,

                      // indicatorWeight: 3.h,
                      dividerColor: kcLightGrey,
                      indicatorSize: TabBarIndicatorSize.tab,
                      tabs: [
                        Tab(text: "Orders"),
                        Tab(text: "Delivery Requests"),
                      ],
                    ),
                  ),
                  body: model.isBusy
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: kcPrimaryColor,
                          ),
                        )
                      : TabBarView(
                          children: [
                            // Orders Tab
                            RefreshIndicator(
                              color: kcPrimaryColor,
                              onRefresh: () async {
                                await model.getMyOrders();
                              },
                              child: model.order != null
                                  ? ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: [
                                        _buildOrderCard(
                                            context, model, model.order!)
                                      ],
                                    )
                                  : const Center(
                                      child: Text("No active orders.")),
                            ),

                            // Delivery Requests Tab
                            RefreshIndicator(
                              color: kcPrimaryColor,
                              onRefresh: () async {
                                await model.getMyDeliveryRequest();
                              },
                              child: model.requestsList.isNotEmpty
                                  ? ListView.separated(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 15.w, vertical: 8.h),
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: 10.h),
                                      itemCount: model.requestsList.length,
                                      itemBuilder: (context, index) {
                                        final request =
                                            model.requestsList[index];
                                        return _item(context, model, request);
                                      },
                                    )
                                  : const Center(
                                      child: Text("No delivery requests.")),
                            ),
                          ],
                        ),
                )));
      },
    );
  }

  _buildOrderCard(
      BuildContext context, ActiveOrderViewmodel viewModel, OrderModel order) {
    String? localTime = DateTimeHelper()
        .convertTimeToLocal(DateTime.parse(order.createdAt ?? ""));
    return Column(
      children: [
        5.verticalSpace,
        InkWell(
          onTap: () {
            viewModel.navigateToRideView();
          },
          child: Container(
            width: screenWidth(context),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: kcWhitColor,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.add_business),
                      12.horizontalSpace,
                      Text(
                        // "Restaurant Name",
                        order.restaurant?.name ?? "",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                            ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: InkWell(
                      onTap: () {
                        viewModel.navigateToDetail(order);
                      },
                      child: Text(
                        "View Details",
                        style: TextStyle(
                          color: kcPrimaryColor,
                          decorationStyle: TextDecorationStyle.solid,
                          decorationColor: kcPrimaryColor,
                        ),
                      ),
                    ),
                  )
                ],
              ),
              12.verticalSpace,
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // "Order ID: 12345678",
                        "Order ID: ${order.id}",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12.sp,
                            ),
                      ),
                      6.verticalSpace,
                      Text(
                        // "07-04-2022, 12:30 pm",
                        // formattedDateTime,
                        (localTime).toString(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12.sp,
                            color: kcBlackColor.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ],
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
                    // "In Progress",
                    viewModel.getOrderStatus(order.orderStatus ?? ''),

                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          color: order.orderStatus == "pending"
                              ? kcPrimaryColor
                              : order.orderStatus == "completed"
                                  ? kGreenColor
                                  : Colors.red,
                        ),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

// }

  Widget _item(BuildContext context, ActiveOrderViewmodel viewModel,
      DeliveryRequest delivery) {
    String? localTime = DateTimeHelper()
        .convertTimeToLocal(DateTime.parse(delivery.createdAt ?? ""));

    return InkWell(
      onTap: () {
        viewModel.openDeliveryRequest(delivery);
      },
      child: Container(
        width: screenWidth(context),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: kcWhitColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Name
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.restaurant, color: kcPrimaryColor),
                    8.horizontalSpace,
                    Text(
                      delivery.restaurant?.name ?? "",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    viewModel.navigateToRequestDetail(delivery);
                  },
                  child: Text(
                    "View Details",
                    style: TextStyle(
                      color: kcPrimaryColor,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.solid,
                      decorationColor: kcPrimaryColor,
                      decorationThickness: 2.h,
                      fontSize: 14.sp,
                    ),
                  ),
                )
              ],
            ),
            12.verticalSpace,
            // Request ID
            Row(
              children: [
                const Icon(Icons.confirmation_number,
                    size: 20, color: kcPrimaryColor),
                8.horizontalSpace,
                Text(
                  "Request ID: ${delivery.id}",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12.sp),
                ),
              ],
            ),
            6.verticalSpace,
            Row(
              children: [
                const Icon(Icons.location_on, size: 20, color: kcPrimaryColor),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    "Pickup Location: ${delivery.restaurant?.address ?? "Address not available"}",
                    style: TextStyle(fontSize: 13.sp),
                  ),
                ),
              ],
            ),
            6.verticalSpace,
            // Created At
            Row(
              children: [
                const Icon(Icons.access_time, size: 20, color: kcPrimaryColor),
                8.horizontalSpace,
                Text(
                  localTime ?? "",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.sp,
                        color: kcBlackColor.withOpacity(0.7),
                      ),
                ),
              ],
            ),

            10.verticalSpace,

            if (delivery.customerDeliveryInfo!.isNotEmpty ?? false)
              showMoreButton(viewModel, delivery, context),
            delivery.showMore ?? false
                ? GestureDetector(
                    onTap: () {
                      viewModel.navigateToRequestDetail(delivery);
                    },
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: delivery.customerDeliveryInfo?.length ?? 0,
                      separatorBuilder: (_, __) => Divider(height: 24),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            Container(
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
                                      const Icon(Icons.person,
                                          size: 20, color: kcPrimaryColor),
                                      8.horizontalSpace,
                                      Text(
                                        delivery.customerDeliveryInfo?[index]
                                                .customerName ??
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
                                          delivery.customerDeliveryInfo?[index]
                                                  .customerAddress ??
                                              "Address not available",
                                          style: TextStyle(fontSize: 13.sp),
                                        ),
                                      ),
                                    ],
                                  ),
                                  6.verticalSpace,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Distance:",
                                        style:
                                            TextStyle(color: Colors.grey[700]),
                                      ),
                                      Text(
                                        "${delivery.customerDeliveryInfo?[index].totalDistance ?? '0'} km",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: kcPrimaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  3.verticalSpace,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Estd.Earnings:",
                                        style:
                                            TextStyle(color: Colors.grey[700]),
                                      ),
                                      Text(
                                        " £${delivery.customerDeliveryInfo?[index].riderCharges ?? '0'}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: kcPrimaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          ],
                        );
                      },
                    ),
                  )
                : SizedBox(),

            6.verticalSpace,

            12.verticalSpace,
            // Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info, size: 20, color: kcPrimaryColor),
                    8.horizontalSpace,
                    Text(
                      "Status",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                            color: kcBlackColor.withOpacity(0.7),
                          ),
                    ),
                  ],
                ),
                Container(
                  height: 30.h,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(12).r),
                    color: kcPrimaryColor.withOpacity(0.2),
                  ),
                  child: Text(
                    viewModel.getDeliveryRequestStatus(delivery),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          color: kcPrimaryColor,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  GestureDetector showMoreButton(ActiveOrderViewmodel viewModel,
      DeliveryRequest delivery, BuildContext context) {
    return GestureDetector(
        onTap: () {
          viewModel.toggleShowMore(
            delivery,
          );
        },
        child: Wrap(
          children: [
            Text(
              delivery.showMore ?? false
                  ? "Hide Delivery Details"
                  : " View Delivery Details",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: kcPrimaryColor,
                    decoration: TextDecoration.underline,
                    decorationColor: kcPrimaryColor,
                  ),
            ),
            Icon(
              delivery.showMore ?? false
                  ? Icons.keyboard_arrow_up_outlined
                  : Icons.keyboard_arrow_down_outlined,
              color: kcPrimaryColor,
              size: 20.sp,
            )
          ],
        ));
  }

  @override
  ActiveOrderViewmodel viewModelBuilder(BuildContext context) =>
      ActiveOrderViewmodel();
}
