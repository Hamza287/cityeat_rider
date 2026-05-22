import 'package:flutter/gestures.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/responses/request_notification_model.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/ui/views/active_order/active_order_viewmodel.dart';
import 'package:rider/ui/views/my_orders/my_orders_viewmodel.dart';

import 'package:stacked/stacked.dart';
import 'package:rider/ui/common/date_time_helper.dart';

class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MyOrdersViewModel>.reactive(
      viewModelBuilder: () => MyOrdersViewModel(),
      onModelReady: (model) {
        model.initialise();
      },
      builder: (context, model, child) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              shadowColor: kcWhiteColor,
              title: Text(
                "My Orders",
                style: Theme.of(context).textTheme.titleSmall,
              ),
              bottom: const TabBar(
                padding: EdgeInsets.symmetric(horizontal: 10),
                labelColor: kcPrimaryColor,
                unselectedLabelColor: kcBlackColor,
                indicatorColor: kcPrimaryColor,
                // indicatorWeight: 3.h,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: [
                  Tab(text: "Orders"),
                  Tab(text: " Requests"),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // Orders Tab
                model.isOrdersLoading || !model.hasOrdersLoaded
                    ? const Center(child: CircularProgressIndicator())
                    : Container(
                        padding: EdgeInsets.only(
                            left: 20.w,
                            right: 20.w,
                            top: 20.h,
                            bottom: 20.h),
                        child: ListView.separated(
                          shrinkWrap: true,
                          // physics: const BouncingScrollPhysics(),
                          itemCount: model.ordersList.length,
                          itemBuilder: (context, index) =>
                              _buildOrderCard(
                                  context, model, model.ordersList[index]),
                          separatorBuilder:
                              (BuildContext context, int index) {
                            return 15.verticalSpace;
                          },
                        ),
                      ),

                // Delivery Requests Tab
                model.isRequestsLoading ||
                        !model.hasRequestsLoaded ||
                        model.requestList.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: ListView.separated(
                          separatorBuilder: (context, index) => SizedBox(
                            height: 10.h,
                          ),
                          itemCount: model.requestList.length,
                          itemBuilder: (context, index) {
                            return _item(
                                context, model, model.requestList[index]);
                          },
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  _buildOrderCard(
      BuildContext context, MyOrdersViewModel viewModel, OrderModel order) {
    String? localTime = DateTimeHelper()
        .convertTimeToLocal(DateTime.parse(order.createdAt ?? ""));
    return InkWell(
      onTap: () {
        viewModel.navigateToDetail(order);
      },
      child: Container(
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
                // "Restaurant Name",
                order.restaurant?.name ?? "",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
              ),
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
                        fontSize: 12.sp, color: kcBlackColor.withOpacity(0.7)),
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
                order.orderStatus == 'cancel_request'
                    ? "cancel request"
                    : "${order.orderStatus}",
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
    );
  }

  Widget _item(BuildContext context, MyOrdersViewModel viewModel,
      DeliveryRequest delivery) {
    String? localTime = DateTimeHelper()
        .convertTimeToLocal(DateTime.parse(delivery.createdAt ?? ""));

    return InkWell(
      onTap: () {
        viewModel.navigateToRequestDetail(delivery);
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
              children: [
                const Icon(Icons.restaurant, color: kcPrimaryColor),
                8.horizontalSpace,
                Expanded(
                  child: Text(
                    delivery.restaurant?.name ?? "",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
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
                    "Completed",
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

  @override
  MyOrdersViewModel viewModelBuilder(BuildContext context) =>
      MyOrdersViewModel();
}
