import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/constants/asesets.dart';
import 'package:rider/ui/buttons/custom_elevated_button.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/common/ui_helpers.dart';
import 'package:rider/ui/dialogs/progress_indicator/progress.dart';
import 'package:rider/ui/widgets/common/cache_network_image.dart';
import 'package:stacked/stacked.dart';
import 'home_viewmodel.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    return _RouteAwareWrapper(
        viewModel: viewModel,
        child: CustomProgressIndicator(
          isLoading: viewModel.isSwitching,
          child: WillPopScope(
            onWillPop: () async {
              // Show a dialog to confirm exit
              bool exitConfirmed = await showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text(
                      'Confirm Exit',
                      // S.of(context).confirmExitText,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    content: Text(
                      'Do you really want to exit the app?',
                      // S.of(context).exitAppText,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    actions: <Widget>[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          surfaceTintColor: Colors.transparent,
                          backgroundColor: kcPrimaryColor,
                        ),
                        child: Text(
                          'Cancel',
                          // S.of(context).cancelText,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.sp,
                                    color: kcWhiteColor,
                                  ),
                        ),
                        onPressed: () {
                          // GoRouter.of(context).pop(false);
                          /// Return false to cancel the pop-up
                          Navigator.of(context).pop(false);
                        },
                      ),
                      TextButton(
                        style: ElevatedButton.styleFrom(
                          surfaceTintColor: Colors.transparent,
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          'Exit',
                          // S.of(context).exitText,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.sp,
                                    color: kcWhiteColor,
                                  ),
                        ),
                        onPressed: () {
                          // GoRouter.of(context).pop(true);
                          /// Return true to confirm exit
                          Navigator.of(context).pop(true);
                        },
                      ),
                    ],
                  );
                },
              );

              return exitConfirmed; // If the user dismisses the dialog, default to false
            },
            child: Scaffold(
              backgroundColor: Theme.of(context).colorScheme.surface,
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    viewModel.navService.navigateToAccountView();
                  },
                ),
                actions: [
                  // viewModel.isSwitching
                  //     ? const SpinKitFadingCircle(color: kcPrimaryColor, size: 30)
                  //     :
                  SizedBox(
                    height: 20.h,
                    child: MySwitch(
                      viewModel: viewModel,
                      switchValue: viewModel.userProfile?.userOnline == 1,
                    ),
                  ),
                  10.horizontalSpace,
                  InkWell(
                    onTap: viewModel.notVerified
                        ? () {
                            viewModel.showWaitingDialog();
                          }
                        : () async {
                            viewModel.navigateToProfileSettingsView();
                          },
                    child: Padding(
                      padding: EdgeInsets.only(right: 18.w),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Hero(
                            tag: "profile",
                            child: NetworkImageWidget(
                              url: viewModel.userProfile?.image ?? "",
                              isProfilePic: true,
                              radius: 20.r,
                              height: 30.h,
                              width: 30.w,
                            ),
                          ),
                          if (viewModel.status == 1)
                            Positioned(
                              left: -1,
                              bottom: 0,
                              child: CircleAvatar(
                                backgroundColor: kcPrimaryColor,
                                radius: 5.r,
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: kcPrimaryColor,
                      onRefresh: () async {
                        print("refresh");
                        await viewModel.getHomeData();
                        await viewModel.getJobPool();
                      },
                      child: ListView(
                          // crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: 40.h,
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              width: screenWidth(context),
                              color: viewModel.status == 1
                                  ? kcPrimaryColor
                                  : kcGreyColor,
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    viewModel.status == 0
                                        ? const Icon(Icons.wifi_off_outlined,
                                            color: kcWhitColor)
                                        : const Icon(Icons.wifi,
                                                color: kcWhitColor)
                                            .animate(
                                                onPlay: (controller) =>
                                                    controller.repeat(
                                                      reverse: true,
                                                    ))
                                            .fadeOut(
                                                curve: Curves.easeInOut,
                                                delay: const Duration(
                                                    milliseconds: 200)),
                                    10.horizontalSpace,
                                    Text(
                                      viewModel.status == 0
                                          ? "You are currently offline"
                                          : "You are online",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: kcWhitColor),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            20.verticalSpace,
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hi, ${viewModel.userProfile?.name ?? ""}",
                                    textAlign: TextAlign.start,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                            color: kcBlackColor,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 30.sp),
                                  ),
                                  8.verticalSpace,
                                  Text(
                                    "Here is how you are doing!",
                                    textAlign: TextAlign.start,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(fontSize: 14.sp),
                                  ),
                                  20.verticalSpace,
                                  !viewModel.isHomeDataLoading
                                      ? Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: buildItems(
                                                      viewModel,
                                                      context,
                                                      "Active Orders",
                                                      "orderimg.png",
                                                      viewModel.activeOrders
                                                          .toString(),
                                                      onTap: () {
                                                    viewModel
                                                        .navigateToRideView();
                                                  }),
                                                ),
                                                SizedBox(width: 12.w),
                                                Expanded(
                                                  child: buildItems(
                                                      viewModel,
                                                      context,
                                                      "Earnings",
                                                      "earningimg.png",
                                                      "£${formatCompactNumber(viewModel.earnings)}",
                                                      onTap: () {
                                                    viewModel
                                                        .navigateToEarningView();
                                                  }),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 12.h),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: buildItems(
                                                      viewModel,
                                                      context,
                                                      "History",
                                                      "historyimg.png",
                                                      viewModel.history
                                                          .toString(),
                                                      onTap: () {
                                                    viewModel
                                                        .navigateToHistoryView();
                                                  }),
                                                ),
                                                SizedBox(width: 12.w),
                                                Expanded(
                                                  child: buildItems(
                                                      viewModel,
                                                      context,
                                                      "Ratings",
                                                      "ratingimg.png",
                                                      viewModel.ratings
                                                          .toStringAsFixed(1),
                                                      isRating: true,
                                                      onTap: () {
                                                    viewModel
                                                        .navigateToRatingView();
                                                  }),
                                                ),
                                              ],
                                            ),
                                          ],
                                        )
                                      : const Center(
                                          child: SpinKitFadingCircle(
                                              color: kcPrimaryColor, size: 60)),
                                  20.verticalSpace,
                                  // Job Pool Section - Only show when user is online
                                  if (!viewModel.isHomeDataLoading &&
                                      viewModel.status == 1 &&
                                      viewModel.jobPoolItems.isNotEmpty) ...[
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Orders/Job Pool",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: kcBlackColor,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 18.sp,
                                              ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            viewModel.navigateToJobPoolView();
                                          },
                                          child: Row(
                                            children: [
                                              Text(
                                                "See all",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      decorationColor:
                                                          kcPrimaryColor,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      color: kcPrimaryColor,
                                                      fontSize: 14.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    17.verticalSpace,
                                    ...viewModel.jobPoolItems.map((job) {
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 12.h),
                                        padding: EdgeInsets.all(16.w),
                                        decoration: BoxDecoration(
                                          border:
                                              Border.all(color: kcGreyColor),
                                          color: Color(0xffF4F5FA),
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Image.asset(
                                                          "$kcStaticImagesPath/pin.png",
                                                          fit:
                                                              BoxFit.scaleDown),
                                                      6.horizontalSpace,
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  right: 10.w),
                                                          child: Text(
                                                            (job.restaurantAddress ==
                                                                        null ||
                                                                    (job.restaurantAddress
                                                                            ?.isEmpty ??
                                                                        true))
                                                                ? 'Restaurant Address'
                                                                : job
                                                                    .restaurantAddress!,
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodyMedium
                                                                ?.copyWith(
                                                                  fontSize:
                                                                      14.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color:
                                                                      kcBlackColor,
                                                                ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  8.verticalSpace,
                                                  Row(
                                                    children: [
                                                      Image.asset(
                                                        "$kcStaticImagesPath/price.png",
                                                      ),
                                                      6.horizontalSpace,
                                                      Text(
                                                        "£${(job.price == null || (job.price?.isEmpty ?? true)) ? '0.00' : job.price!}",
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                              fontSize: 14.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  kcBlackColor,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Image.asset(
                                                        "$kcStaticImagesPath/Direction.png"),
                                                    6.horizontalSpace,
                                                    Text(
                                                      (job.customerZipCode ==
                                                                  null ||
                                                              (job.customerZipCode
                                                                      ?.isEmpty ??
                                                                  true))
                                                          ? 'N/A'
                                                          : job
                                                              .customerZipCode!,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontSize: 12.sp,
                                                            color: kcBlackColor
                                                                .withOpacity(
                                                                    0.6),
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                8.verticalSpace,
                                                InkWell(
                                                  onTap: () {
                                                    // Show job details dialog
                                                    viewModel
                                                        .showJobDetailsDialog(
                                                            job);
                                                  },
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 16.w,
                                                      vertical: 8.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: kcPrimaryColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6.r),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Image.asset(
                                                            "$kcStaticImagesPath/eye.png"),
                                                        6.horizontalSpace,
                                                        Text(
                                                          "Bid",
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                    fontSize:
                                                                        12.sp,
                                                                    color:
                                                                        kcWhitColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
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
                                    }),
                                  ],
                                ],
                              ),
                            )
                          ]),
                    ),
                  ),
                  // Bottom button fixed at the bottom
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(top: BorderSide(color: kcGreyColor)),
                    ),
                    child: CustomElevatedButton(
                      borderRadius: BorderRadius.circular(24.r),
                      backgroundColor: viewModel.status == 0
                          ? kcPrimaryColor
                          : Color(0xffE6E7EB),
                      size: Size(double.infinity, 58.h),
                      text: viewModel.status == 0 ? "Go Online" : "Go Offline",
                      textStyle: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: viewModel.status == 0
                                  ? kcWhitColor
                                  : kcBlackColor),
                      onPressed: () {
                        viewModel.toggleOnlineOffline();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        )).animate().fade(duration: 500.ms).scale(delay: 500.ms);
  }

  Widget buildItems(HomeViewModel viewModel, BuildContext context, String title,
      String imageUrl, String value,
      {required void Function()? onTap, bool isRating = false}) {
    // Get screen height for responsive sizing
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Adaptive sizing based on screen dimensions
    // Use shortestSide to detect tablet (approx > 600)
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final isSmallScreen = screenHeight < 700 || screenWidth < 360;

    // adaptive values
    final double iconSize = isTablet ? 45.h : (isSmallScreen ? 30.h : 38.h);
    final double titleFontSize =
        isTablet ? 9.sp : (isSmallScreen ? 11.sp : 13.sp);
    // For value, avoid too large font on tablets since usage of .sp might scale it up too much.
    // If we use .sp on tablet, it's often too big. We might want to cap it.
    final double valueFontSize =
        isTablet ? 14.sp : (isSmallScreen ? 16.sp : 20.sp);

    return InkWell(
      onTap: viewModel.notVerified
          ? () {
              viewModel.showWaitingDialog();
            }
          : onTap,
      child: Container(
        constraints: BoxConstraints(
          minHeight: isTablet ? 90.h : (isSmallScreen ? 75 : 85),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12.w : (isSmallScreen ? 8.w : 10.w),
          vertical: isTablet ? 12.h : (isSmallScreen ? 10.h : 14.h),
        ),
        decoration: BoxDecoration(
            border: Border.all(color: kcGreyColor),
            color: kcWhitColor,
            borderRadius: BorderRadius.circular(10.r)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            isRating
                ? SingleRatingIcon(
                    icon: Icons.star_outline,
                    size: iconSize,
                    iconColor: kcBlackColor,
                    rating: double.parse(value))
                : Image.asset(
                    "$kcStaticImagesPath/$imageUrl",
                    color: kcBlackColor,
                    height: iconSize,
                    width: iconSize,
                  ),
            SizedBox(width: isSmallScreen ? 8.w : 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w400,
                          color: kcBlackColor.withOpacity(0.6),
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isSmallScreen ? 2.h : 4.h),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: valueFontSize,
                          fontWeight: FontWeight.w700,
                          color: kcBlackColor,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(duration: 500.ms).scale(delay: 500.ms);
  }

  @override
  void onViewModelReady(HomeViewModel viewModel) {
    viewModel.askNotificationPermissions();
    viewModel.init();
    super.onViewModelReady(viewModel);
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();
}

// Wrapper widget to handle route observation for refreshing home data
class _RouteAwareWrapper extends StatefulWidget {
  final HomeViewModel viewModel;
  final Widget child;

  const _RouteAwareWrapper({
    required this.viewModel,
    required this.child,
  });

  @override
  State<_RouteAwareWrapper> createState() => _RouteAwareWrapperState();
}

class _RouteAwareWrapperState extends State<_RouteAwareWrapper> {
  bool _wasVisible = false;
  bool _hasRefreshed = false;

  @override
  void initState() {
    super.initState();
    // Mark as not refreshed initially
    _hasRefreshed = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final isCurrentlyVisible = route?.isCurrent ?? false;

    // If route becomes visible and wasn't before, schedule a refresh
    if (isCurrentlyVisible && !_wasVisible) {
      _hasRefreshed = false;
      // Schedule refresh after the current build frame is complete
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Double-check we're still mounted and visible
        if (mounted && !_hasRefreshed) {
          final currentRoute = ModalRoute.of(context);
          if (currentRoute?.isCurrent ?? false) {
            _hasRefreshed = true;
            // Use a small delay to ensure build is completely finished
            Future.delayed(const Duration(milliseconds: 50), () {
              if (mounted) {
                widget.viewModel.refreshHomeData();
              }
            });
          }
        }
      });
    }

    _wasVisible = isCurrentlyVisible;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class MySwitch extends StatefulWidget {
  const MySwitch(
      {super.key, required this.viewModel, required this.switchValue});
  final HomeViewModel viewModel;
  final bool switchValue;

  @override
  State<MySwitch> createState() => _MySwitchState();
}

class _MySwitchState extends State<MySwitch> {
  bool _switchValue = false;

  @override
  void initState() {
    print("widget.switchValue");
    print(widget.switchValue);
    _switchValue = widget.viewModel.isOnline;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: _switchValue,
      // activeColor: kcPrimaryColor,
      trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return kcPrimaryColor;
          // Color when the switch is on and selected
        }
        return Colors.transparent;
        // Default color when the switch is on
      }),
      onChanged: (newValue) async {
        if (widget.viewModel.notVerified) {
          widget.viewModel.showWaitingDialog();
        } else {
          await widget.viewModel.toggleStatus(newValue);
          setState(() {
            _switchValue = !_switchValue;
          });
        }
      },
    );
  }
}

class SingleRatingIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color iconColor;
  final double rating;

  const SingleRatingIcon(
      {super.key,
      required this.icon,
      required this.size,
      required this.iconColor,
      required this.rating});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (Rect rect) {
        return LinearGradient(
          stops: [0, rating / 5, rating / 5],
          colors: [iconColor, iconColor, iconColor.withOpacity(0)],
        ).createShader(rect);
      },
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: size, color: iconColor),
      ),
    );
  }
}
