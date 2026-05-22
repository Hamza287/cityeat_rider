import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/earnings_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/responses/request_earning_response.dart';
import 'package:rider/services/database_service.dart';
import 'package:rider/ui/views/earning/earning_view.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class EarningViewModel extends BaseViewModel {
  EarningType selectedType = EarningType.pending;
  final _dbService = locator<DatabaseService>();
  final _navService = locator<NavigationService>();

  void toggleType(EarningType type) {
    selectedType = type;
    rebuildUi();
  }

  List<OrderModel> pendingList = [];
  List<OrderModel> clearedList = [];
  EarningViewType selectedView = EarningViewType.orders;

  List<DeliveryRequest> pendingRequestsList = [];
  List<DeliveryRequest> clearedRequestsList = [];

  List<OrderModel> getCurrentList() {
    return selectedType == EarningType.pending ? pendingList : clearedList;
  }

  List<DeliveryRequest> getCurrentRequestList() {
    return selectedType == EarningType.pending
        ? pendingRequestsList
        : clearedRequestsList;
  }

  void toggleView(EarningViewType type) {
    selectedView = type;
    notifyListeners();
  }

  double pendingListAmount = 0;
  double clearedListAmount = 0;

  double pendingRequestListAmount = 0;
  double clearedRequestListAmount = 0;

  void calculateDeliveryCharges() {
    pendingListAmount = 0;
    clearedListAmount = 0;
    for (var element in pendingList) {
      pendingListAmount += double.parse((element.riderCharges ?? 0).toString());
    }

    for (var element in clearedList) {
      clearedListAmount += double.parse((element.riderCharges ?? 0).toString());
    }

    rebuildUi();
  }

  void calculateDeliveryChargesForRequest() {
    pendingRequestListAmount = 0;
    clearedRequestListAmount = 0;
    for (var element in pendingRequestsList) {
      pendingRequestListAmount +=
          double.parse((element.totalEarning ?? 0).toString());
    }

    for (var element in clearedRequestsList) {
      clearedRequestListAmount +=
          double.parse((element.totalEarning ?? 0).toString());
    }

    rebuildUi();
  }

  double getTotalAmount() {
    return selectedType == EarningType.pending
        ? pendingListAmount
        : clearedListAmount;
  }

  double getTotalRequestAmount() {
    return selectedType == EarningType.pending
        ? pendingRequestListAmount
        : clearedRequestListAmount;
  }

  Future<void> getEarnings() async {
    setBusy(true);
    EarningsResponse res = await _dbService.getEarnings();
    if (res.success) {
      List<OrderModel> allOrders = [
        ...(res.body?.pendingAmounts ?? []),
        ...(res.body?.clearedAmounts ?? [])
      ];

      var uniqueOrders = <int, OrderModel>{};
      for (var order in allOrders) {
        if (order.id != null) uniqueOrders[order.id!] = order;
      }
      allOrders = uniqueOrders.values.toList();

      pendingList = allOrders
          .where((element) =>
              element.orderStatus != 'completed' &&
              element.orderStatus != 'delivered')
          .toList();
      clearedList = allOrders
          .where((element) =>
              element.orderStatus == 'completed' ||
              element.orderStatus == 'delivered')
          .toList();

      calculateDeliveryCharges();
      // Sort myList in descending order based on the id property
      pendingList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      clearedList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }
    setBusy(false);
  }

  Future<void> getRequestEarnings() async {
    setBusy(true);
    EarningsRequestResponse res = await _dbService.getRequestEarnings();
    if (res.success) {
      List<DeliveryRequest> allRequests = [
        ...(res.body?.pendingAmounts ?? []),
        ...(res.body?.clearedAmounts ?? [])
      ];

      var uniqueRequests = <int, DeliveryRequest>{};
      for (var req in allRequests) {
        if (req.id != null) uniqueRequests[req.id!] = req;
      }
      allRequests = uniqueRequests.values.toList();

      pendingRequestsList = allRequests
          .where((element) => element.rideCompleted != 1)
          .toList();
      clearedRequestsList = allRequests
          .where((element) => element.rideCompleted == 1)
          .toList();

      calculateDeliveryChargesForRequest();
      // Sort myList in descending order based on the id property
      pendingRequestsList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      clearedRequestsList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }
    setBusy(false);
  }

  navigateToRequestDetailView(DeliveryRequest request) {
    _navService.navigateToRequestDetailView(request: request);
  }

  navigateToSpecificOrderView(OrderModel order) {
    _navService.navigateToSpecificOrderView(order: order);
  }
}

enum EarningType {
  pending,
  cleared,
}
