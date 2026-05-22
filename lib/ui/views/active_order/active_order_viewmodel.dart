// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'dart:async';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/services/database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class ActiveOrderViewmodel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _dbService = locator<DatabaseService>();
  final _dialogService = locator<DialogService>();
  final log = getLogger("MyOrdersViewModel");

  ActiveOrderViewmodel() {
    getMyOrders();
    getMyDeliveryRequest();
  }

  navigateToDetail(OrderModel order) {
    _navigationService.navigateToSpecificOrderView(order: order);
  }

  navigateToDeliveryRideView(DeliveryRequest? deliveryModel) async {
    await _navigationService.navigateToDeliveryRequestRideView(
      deliveryRequestModel: deliveryModel,
    );

    getMyDeliveryRequest();
  }

  bool hasAssignedDeliveries(DeliveryRequest request) {
    return request.customerDeliveryInfo?.any((delivery) {
          final s = delivery.status?.toLowerCase() ?? "";
          return s == "assigned" || 
                 s == "arrived_at_pickup" || 
                 s == "picked_up" || 
                 s == "arrived_at_dropoff" ||
                 s == "processing";
        }) ??
        false;
  }

  String getDeliveryRequestStatus(DeliveryRequest request) {
    final deliveries = request.customerDeliveryInfo ?? [];
    if (deliveries.any((delivery) {
      return delivery.status?.toLowerCase() == "assigned";
    })) {
      return "Assigned";
    }

    if (deliveries.isNotEmpty &&
        deliveries.every((delivery) {
          return delivery.status?.toLowerCase() == "completed";
        })) {
      return "Completed";
    }

    if (deliveries.isNotEmpty) {
      return getOrderStatus(deliveries.first.status ?? "Active");
    }

    return "Pending";
  }

  void openDeliveryRequest(DeliveryRequest request) {
    if (hasAssignedDeliveries(request)) {
      navigateToDeliveryRideView(request);
    } else {
      navigateToRequestDetail(request);
    }
  }

  navigateToBack() {
    _navigationService.navigateToHomeView();
  }

  OrderResponse? response;
  ActiveRequestResponse? activeRequestResponse;
  List<DeliveryRequest> requestsList = [];

  OrderModel? order;

  Future<void> getMyOrders() async {
    setBusy(true);
    final res = await _dbService.getCurrentRideInfo();

    if (res.success) {
      order = res.body;
      // if (ordersList.isNotEmpty) {
      //   ordersList.sort((a, b) => b.id!.compareTo(a.id!));
      // }
      // checkForCancelOption();
      // } else {
      //   //
      // }
      setBusy(false);
      rebuildUi();
    }
  }

  String getOrderStatus(String status) {
    switch (status) {
      case "arrived_at_pickup":
        return "Arrived At PickUp";
      case "arrived_at_dropoff":
        return "Arrived At DropOff";
      case "completed":
        return "Completed";
      case "cancel_request":
        return "Order Cancelled";
      case "assigned":
        return "Assigned";
      case "pending":
        return "Pending";
      default:
        return "Pending";
    }
  }

  toggleShowMore(DeliveryRequest request) {
    int length = requestsList.length ?? 0;
    log.w('@toggleShowMore');
    request.showMore = !request.showMore;
    rebuildUi();
  }

  navigateToRideView() {
    _navigationService.navigateToRideView();
  }

  navigateToRequestDetail(DeliveryRequest request) {
    _navigationService.navigateToRequestDetailView(request: request);
  }

  Future<void> getMyDeliveryRequest() async {
    setBusy(true);
    activeRequestResponse = await _dbService.getActiveRequests();

    if (activeRequestResponse?.success ?? false) {
      //
      requestsList = activeRequestResponse?.body?.deliveryRequests ?? [];
      if (requestsList.isNotEmpty) {
        requestsList.sort((a, b) => b.id!.compareTo(a.id!));
      }
      // checkForCancelOption();
    } else {
      //
    }
    setBusy(false);
    rebuildUi();
  }

  // void checkForCancelOption() {
  //   ///
  //   ordersList.forEach((element) {
  //     bool diffLessThanTwoMinute = getTimeComparison(element);
  //     if (diffLessThanTwoMinute) {
  //       element.canCancel = true;
  //       rebuildUi();
  //       Timer.periodic(const Duration(seconds: 1), (timer) {
  //         if (element.canCancel == true) {
  //           bool diffLessThanTwoMinute = getTimeComparison(element);
  //           if (!diffLessThanTwoMinute) {
  //             element.canCancel = false;
  //             timer.cancel();
  //             rebuildUi();
  //           }
  //         }
  //       });
  //     }
  //   });
  // }

  // bool getTimeComparison(OrderModel order) {
  //   // String? localTime = DateTimeHelper()
  //   //     .convertTimeToLocal(DateTime.parse(order.createdAt ?? ""));
  //   // log.wtf("local time======> $localTime");
  //   bool diffLessThanTwoMinute = DateTimeHelper()
  //       .differenceLessThanTwoMinutes(DateTime.parse(order.createdAt ?? ""));
  //   return diffLessThanTwoMinute;
  // }
  bool isDialogOpen = false;

  showRequestDialog(DeliveryRequest deliveryRequestModel) async {
    isDialogOpen = true;

    await _dialogService.showCustomDialog(
      variant: DialogType.rideRequestDialog,
      title: 'Delivery Request',
      description: "",
      data: deliveryRequestModel,
    );
    isDialogOpen = false;
    getMyDeliveryRequest();
  }
}
