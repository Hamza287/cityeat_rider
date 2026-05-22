import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/constants/asesets.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:stacked/stacked.dart';
import 'job_pool_viewmodel.dart';

class JobPoolView extends StackedView<JobPoolViewModel> {
  const JobPoolView({super.key});

  @override
  Widget builder(BuildContext context, JobPoolViewModel viewModel, Widget? child) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: kcBlackColor),
          onPressed: () => viewModel.goBack(),
        ),
        centerTitle: true,
        title: Text(
          "Orders/Job Pool",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: kcBlackColor,
              ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: kcPrimaryColor,
        onRefresh: () async {
          viewModel.getJobPool();
        },
        child: viewModel.isBusy
            ? Center(
                child: CircularProgressIndicator(color: kcPrimaryColor),
              )
            : viewModel.jobPoolItems.isEmpty
                ? Center(
                    child: Text(
                      "No jobs available",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: kcBlackColor.withOpacity(0.6),
                          ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(20.w),
                    itemCount: viewModel.jobPoolItems.length + (viewModel.hasMorePages ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show load more button at the end
                      if (index == viewModel.jobPoolItems.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Center(
                            child: viewModel.isLoadingMore
                                ? CircularProgressIndicator(color: kcPrimaryColor)
                                : ElevatedButton(
                                    onPressed: () {
                                      viewModel.loadMoreJobs();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kcPrimaryColor,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 32.w,
                                        vertical: 12.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                    ),
                                    child: Text(
                                      "Load More",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: kcWhitColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                          ),
                        );
                      }
                      
                      final job = viewModel.jobPoolItems[index];
                       return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: kcGreyColor),
                          color: Color(0xffF4F5FA),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset("$kcStaticImagesPath/pin.png", fit: BoxFit.scaleDown),
                                      6.horizontalSpace,
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(right: 10.w),
                                          child: Text(
                                            (job.restaurantAddress == null || (job.restaurantAddress?.isEmpty ?? true)) 
                                                ? 'Restaurant Address' 
                                                : job.restaurantAddress!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: kcBlackColor,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.verticalSpace,
                                  Row(
                                    children: [
                                        Image.asset("$kcStaticImagesPath/price.png", ),
                                      6.horizontalSpace,
                                      Text(
                                        "£${(job.price == null || (job.price?.isEmpty ?? true)) ? '0.00' : job.price!}",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: kcBlackColor,
                                            ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                Row(
                                  children: [
                                    Image.asset("$kcStaticImagesPath/Direction.png"),
                                    6.horizontalSpace,
                                    Text(
                                      (job.customerZipCode == null || (job.customerZipCode?.isEmpty ?? true)) 
                                          ? 'N/A' 
                                          : job.customerZipCode!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontSize: 12.sp,
                                            color: kcBlackColor.withOpacity(0.6),
                                          ),
                                    ),
                                  ],
                                ),
                                8.verticalSpace,
                                InkWell(
                                  onTap: () {
                                    viewModel.showJobDetailsDialog(job);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kcPrimaryColor,
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                       Image.asset("$kcStaticImagesPath/eye.png"),
                                        6.horizontalSpace,
                                        Text(
                                          "Bid",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontSize: 12.sp,
                                                color: kcWhitColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  @override
  void onViewModelReady(JobPoolViewModel viewModel) {
    viewModel.init();
    super.onViewModelReady(viewModel);
  }

  @override
  JobPoolViewModel viewModelBuilder(BuildContext context) => JobPoolViewModel();
}

