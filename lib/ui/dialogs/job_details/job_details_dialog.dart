import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/models/job_pool_item.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/dialogs/job_details/job_details_dialog_model.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class JobDetailsDialog extends StackedView<JobDetailsDialogModel> {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const JobDetailsDialog({
    super.key,
    required this.request,
    required this.completer,
  });

  @override
  Widget builder(
    BuildContext context,
    JobDetailsDialogModel viewModel,
    Widget? child,
  ) {
    JobPoolItem jobItem = request.data as JobPoolItem;
    return CustomProgressIndicator(
      isLoading: viewModel.isBusy,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title and Close Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "New order",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: kcBlackColor,
                          ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: kcBlackColor),
                      onPressed: () => completer(DialogResponse(confirmed: false)),
                    ),
                  ],
                ),
                30.verticalSpace,

                // Circular Timer
                SizedBox(
                  width: 120.w,
                  height: 120.h,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Background circle
                      SizedBox(
                        width: 120.w,
                        height: 120.h,
                        child: CircularProgressIndicator(
                          value: viewModel.remainingSeconds / 60,
                          strokeWidth: 8.w,
                          backgroundColor: kcGreyColor.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(kcPrimaryColor),
                        ),
                      ),
                      // Timer text
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "${viewModel.remainingSeconds}",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  fontSize: 36.sp,
                                  fontWeight: FontWeight.w700,
                                  color: kcBlackColor,
                                ),
                          ),
                       
                        ],
                      ),
                    ],
                  ),
                ),
                    SizedBox(height: 10,)
 ,                  Text(
                            "seconds to accept",
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 12.sp,
                                  color: kcBlackColor.withOpacity(0.6),
                                ),
                          ),
                30.verticalSpace,

                // Pickup Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Pickup:",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              color: kcBlackColor.withOpacity(0.6),
                            ),
                      ),
                      4.verticalSpace,
                      Text(
                        (jobItem.restaurantName?.isEmpty ?? true) 
                            ? "Restaurant Name" 
                            : jobItem.restaurantName!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: kcBlackColor,
                            ),
                      ),
                      4.verticalSpace,
                      Text(
                        (jobItem.restaurantAddress?.isEmpty ?? true) 
                            ? "Address not available" 
                            : jobItem.restaurantAddress!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                              color: kcBlackColor.withOpacity(0.7),
                            ),
                      ),
                    ],
                  ),
                ),
                20.verticalSpace,

                // Dropoff Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Dropoff:",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              color: kcBlackColor.withOpacity(0.6),
                            ),
                      ),
                      4.verticalSpace,
                      Text(
                        (jobItem.customerAddress?.isEmpty ?? true) 
                            ? "Address not available" 
                            : jobItem.customerAddress!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                              color: kcBlackColor,
                            ),
                      ),
                    ],
                  ),
                ),
                30.verticalSpace,

                // Metrics Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetric(
                      context,
                      "ETA",
                      (jobItem.estimatedTime?.isEmpty ?? true) 
                          ? "N/A" 
                          : jobItem.estimatedTime!,
                    ),
                    _buildMetric(
                      context,
                      "Distance",
                      jobItem.distance != null && jobItem.distance! > 0
                          ? "${jobItem.distance!.toStringAsFixed(1)} km"
                          : "N/A",
                    ),
                    _buildMetric(
                      context,
                      "Earnings",
                      "\$${(jobItem.price?.isEmpty ?? true) ? '0.00' : jobItem.price!}",
                    ),
                  ],
                ),
                30.verticalSpace,

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          completer(DialogResponse(confirmed: false));
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          side: BorderSide(color: kcBlackColor, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          "Decline",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: kcBlackColor,
                              ),
                        ),
                      ),
                    ),
                    16.horizontalSpace,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: viewModel.isBusy
                            ? null
                            : () {
                                viewModel.acceptJob(jobItem);
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          backgroundColor: kcPrimaryColor,
                          disabledBackgroundColor: kcGreyColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: viewModel.isBusy
                            ? SizedBox(
                                width: 20.w,
                                height: 20.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(kcWhitColor),
                                ),
                              )
                            : Text(
                                "Accept",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: kcWhitColor,
                                    ),
                              ),
                      ),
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

  Widget _buildMetric(BuildContext context, String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: kcBlackColor.withOpacity(0.6),
              ),
        ),
        4.verticalSpace,
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: kcBlackColor,
              ),
        ),
      ],
    );
  }

  @override
  JobDetailsDialogModel viewModelBuilder(BuildContext context) {
    return JobDetailsDialogModel(request.data as JobPoolItem, completer);
  }
}

