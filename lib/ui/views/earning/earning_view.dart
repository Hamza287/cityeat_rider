import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/constants/asesets.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/services/auth_service.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/common/date_time_helper.dart';
import 'package:rider/ui/widgets/common/cache_network_image.dart';
import 'package:stacked/stacked.dart';
import 'earning_viewmodel.dart';

class EarningView extends StackedView<EarningViewModel> {
  const EarningView({super.key});

  @override
  Widget builder(
      BuildContext context, EarningViewModel viewModel, Widget? child) {
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
            title: Text(
          "Earnings",
          style: Theme.of(context).textTheme.bodyMedium,
        )),
        body: RefreshIndicator(
          color: kcPrimaryColor,
          onRefresh: () async {
            viewModel.getEarnings();
            viewModel.getRequestEarnings();
            // return true;
          },
          child: Container(
            padding: EdgeInsets.only(left: 25.w, right: 25.w),
            child: ListView(children: [
              ///
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      viewModel.toggleType(EarningType.pending);
                    },
                    child: Container(
                      // height: 50.h,
                      // width: 100.w,
                      decoration: BoxDecoration(
                        color: viewModel.selectedType == EarningType.pending
                            ? kcPrimaryColor
                            : kcWhiteColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: kcDarkGreyColor),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Center(
                        child: Text(
                          "Pending",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: viewModel.selectedType ==
                                          EarningType.pending
                                      ? kcWhitColor
                                      : kcBlackColor.withOpacity(.6),
                                  fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  20.horizontalSpace,
                  InkWell(
                    onTap: () {
                      viewModel.toggleType(EarningType.cleared);
                    },
                    child: Container(
                      // height: 50.h,
                      // width: 100.w,
                      decoration: BoxDecoration(
                        color: viewModel.selectedType == EarningType.cleared
                            ? kcPrimaryColor
                            : kcWhiteColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: kcDarkGreyColor),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Center(
                        child: Text(
                          "Cleared",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  color: viewModel.selectedType ==
                                          EarningType.cleared
                                      ? kcWhitColor
                                      : kcBlackColor.withOpacity(.6),
                                  fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  )
                ],
              ),

              ///
              30.verticalSpace,
              walletCard(context, viewModel),

              ///

              30.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Radio<EarningViewType>(
                        value: EarningViewType.orders,
                        groupValue: viewModel.selectedView,
                        activeColor: kcPrimaryColor,
                        onChanged: (value) {
                          viewModel.toggleView(value!);
                        },
                      ),
                      Text(
                        'Orders',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  20.horizontalSpace,
                  Row(
                    children: [
                      Radio<EarningViewType>(
                        value: EarningViewType.requests,
                        groupValue: viewModel.selectedView,
                        activeColor: kcPrimaryColor,
                        onChanged: (value) {
                          viewModel.toggleView(value!);
                        },
                      ),
                      Text(
                        'Requests',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
              10.verticalSpace,
              viewModel.selectedView == EarningViewType.orders
                  ? viewModel.getCurrentList().isNotEmpty
                      ? orderList(viewModel)
                      : Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Center(
                            child: Text(" No ${viewModel.selectedType == EarningType.pending ? 'pending' : 'cleared'} Orders found!"),
                          ),
                        )
                  : viewModel.getCurrentRequestList().isNotEmpty
                      ? RequestList(viewModel)
                      : Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Center(
                            child: Text(" No ${viewModel.selectedType == EarningType.pending ? 'pending' : 'cleared'} Requests found!"),
                          ),
                        ),
              // orderList(viewModel),
              20.verticalSpace,
            ]),
          ),
        ),
      ),
    );
  }

  Container walletCard(BuildContext context, EarningViewModel viewModel) {
    return Container(
      width: screenWidth(context),
      // height: 300.h,
      decoration: BoxDecoration(
        color: kcPrimaryColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              "Your account from ${viewModel.selectedType == EarningType.pending ? 'pending' : 'cleared'} orders",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kcWhitColor,
                    fontSize: 12.sp,
                  ),
            ),
          ),
          20.verticalSpace,
          Text(
            "Hello",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kcWhitColor,
                ),
          ),
          Text(
            "${locator<AuthService>().userProfile?.name?.toUpperCase()}",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kcWhitColor,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
          ),
          10.verticalSpace,
          // const Icon(Icons.wallet, size: 70),
          Image.asset(
            "$kcStaticImagesPath/wallet_icon.png",
            height: 50.h,
            width: 50.w,
          ),
          10.verticalSpace,
          Text(
            // "£ 329.5",
            " Orders : £ ${viewModel.getTotalAmount().toStringAsFixed(2)}",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kcWhitColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(
            // "£ 329.5",
            " Requests : £ ${viewModel.getTotalRequestAmount().toStringAsFixed(2)}",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kcWhitColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  ListView orderList(EarningViewModel viewModel) {
    return ListView.separated(
      itemCount: viewModel.getCurrentList().length,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        List<OrderModel> list = viewModel.getCurrentList();
        String? localTimeDate = DateTimeHelper()
            .convertTimeToLocal(DateTime.parse(list[index].createdAt ?? ""));
        return orderTile(context, localTimeDate, viewModel, list, index);
      },
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (context, index) => 12.verticalSpace,
    );
  }

  Container orderTile(BuildContext context, String? localTimeDate,
      EarningViewModel viewModel, List<OrderModel> list, int index) {
    return Container(
      width: screenWidth(context),
      // height: 80.h,
      decoration: BoxDecoration(
          color: kcWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: kcGreyColor,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 3),
              // changes position of shadow
            ),
          ]),
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 10.w),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          localTimeDate.toString(),
          // "30-jan-2024 | 02:19 PM",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: kcDarkGreyColor.withOpacity(.7),
              ),
        ),
        ListTile(
          onTap: () {
            viewModel.navigateToSpecificOrderView(list[index]);
          },
          contentPadding: EdgeInsets.zero,
          leading: Container(
              padding: EdgeInsets.all(10.h),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.r),
                  border: Border.all(color: kcGreyColor)),
              child: NetworkImageWidget(
                  height: 35.w,
                  width: 35.w,
                  url: list[index].restaurant?.featureImage ?? "")),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // "Order ID: 215",
                "Order ID: ${list[index].id}",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12.sp),
              ),
              RichText(
                  text: TextSpan(
                      text: "Order item(s): ",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 10.sp,
                          ),
                      children: [
                    TextSpan(
                      text: "${list[index].orderDetail?.first.food?.name}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 10.sp,
                          color: kcDarkGreyColor.withOpacity(.9)),
                    )
                  ])),
              // Row(
              //   children: [
              //     Text(
              //       "Order item(s):",
              //       style: Theme.of(context)
              //           .textTheme
              //           .bodyMedium
              //           ?.copyWith(
              //             fontSize: 10.sp,
              //           ),
              //     ),
              //     Text(
              //       // "Crown Crust",
              //       "${list[index].orderDetail?.first.food?.name}",
              //       style: Theme.of(context)
              //           .textTheme
              //           .bodyMedium
              //           ?.copyWith(
              //               fontSize: 10.sp,
              //               color: kcDarkGreyColor
              //                   .withOpacity(.9)),
              //     ),
              //   ],
              // ),
              3.verticalSpace,
            ],
          ),
          subtitle: Row(
            children: [
              Text(
                "Delivery Changes: ",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 10.sp),
              ),
              Text(
                // "£ 27.00",
                "£ ${list[index].riderCharges ?? 0}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 10.sp, color: kcDarkGreyColor.withOpacity(.9)),
              ),
            ],
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_outlined,
            color: Colors.orangeAccent[400],
            size: 16,
          ),
        ),
      ]),
    );
  }

  Container RequestTile(BuildContext context, String? localTimeDate,
      EarningViewModel viewModel, List<DeliveryRequest> list, int index) {
    return Container(
      width: screenWidth(context),
      // height: 80.h,
      decoration: BoxDecoration(
          color: kcWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: kcGreyColor,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 3),
              // changes position of shadow
            ),
          ]),
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 10.w),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          localTimeDate.toString(),
          // "30-jan-2024 | 02:19 PM",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                color: kcDarkGreyColor.withOpacity(.7),
              ),
        ),
        ListTile(
          onTap: () {
            viewModel.navigateToRequestDetailView(list[index]);
          },
          contentPadding: EdgeInsets.zero,
          leading: Container(
              padding: EdgeInsets.all(10.h),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.r),
                  border: Border.all(color: kcGreyColor)),
              child: NetworkImageWidget(
                  height: 35.w,
                  width: 35.w,
                  url: list[index].restaurant?.featureImage ?? "")),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // "Order ID: 215",
                "Request ID: ${list[index].id}",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12.sp),
              ),
              Text(
                // "Order ID: 215",
                "Requested Deliveries: ${list[index].customerDeliveryInfo?.length ?? 0}",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12.sp),
              ),
              3.verticalSpace,
            ],
          ),
          subtitle: Row(
            children: [
              Text(
                "Rider Charges: ",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 10.sp),
              ),
              Text(
                // "£ 27.00",
                "£ ${list[index].totalEarning?.toStringAsFixed(2) ?? 0}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 10.sp, color: kcDarkGreyColor.withOpacity(.9)),
              ),
            ],
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_outlined,
            color: Colors.orangeAccent[400],
            size: 16,
          ),
        ),
      ]),
    );
  }

  ListView RequestList(EarningViewModel viewModel) {
    return ListView.separated(
      itemCount: viewModel.getCurrentRequestList().length,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        List<DeliveryRequest> list = viewModel.getCurrentRequestList();
        String? localTimeDate = DateTimeHelper()
            .convertTimeToLocal(DateTime.parse(list[index].createdAt ?? ""));
        return RequestTile(context, localTimeDate, viewModel, list, index);
      },
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (context, index) => 12.verticalSpace,
    );
  }

  @override
  void onViewModelReady(EarningViewModel viewModel) {
    viewModel.getEarnings();
    viewModel.getRequestEarnings();
    super.onViewModelReady(viewModel);
  }

  @override
  EarningViewModel viewModelBuilder(BuildContext context) => EarningViewModel();
}

enum EarningViewType {
  orders,
  requests,
}
