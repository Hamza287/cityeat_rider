// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'dart:async';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/responses/Request_history_response.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/services/database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class MyOrdersViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _dbService = locator<DatabaseService>();
  final log = getLogger("MyOrdersViewModel");

  static Future<List<DeliveryRequest>>? _requestHistoryFuture;
  static List<DeliveryRequest> _cachedRequestHistory = [];

  bool isOrdersLoading = true;
  bool isRequestsLoading = true;
  bool hasOrdersLoaded = false;
  bool hasRequestsLoaded = false;
  Future<void>? _initialiseFuture;
  Future<void>? _ordersFuture;
  Future<void>? _requestsFuture;

  Future<void> initialise() async {
    _initialiseFuture ??= Future.wait([
      getMyOrders(),
      getDeliveryRequestHistory(),
    ]);
    return _initialiseFuture;
  }

  navigateToDetail(OrderModel order) {
    _navigationService.navigateToSpecificOrderView(order: order);
  }

  navigateToRequestDetail(DeliveryRequest request) {
    _navigationService.navigateToRequestDetailView(request: request);
  }

  OrderResponse? response;
  List<OrderModel> ordersList = [];
  List<DeliveryRequest> requestList = List.of(_cachedRequestHistory);
  RequestHistoryResponse? activeRequestResponse;

  Future<void> getMyOrders() async {
    if (_ordersFuture != null) return _ordersFuture;
    _ordersFuture = _loadMyOrders();
    await _ordersFuture;
    _ordersFuture = null;
  }

  Future<void> _loadMyOrders() async {
    isOrdersLoading = true;
    rebuildUi();
    try {
      final res = await _dbService.fetchMyOrders();

      if (res.success) {
        ordersList = res.body ?? [];
        if (ordersList.isNotEmpty) {
          ordersList.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        }
        // checkForCancelOption();
      } else {
        //
      }
    } catch (e) {
      log.e("Failed to load orders: $e");
    } finally {
      hasOrdersLoaded = true;
      isOrdersLoading = false;
      rebuildUi();
    }
  }

  Future<void> getDeliveryRequestHistory() async {
    if (_requestsFuture != null) return _requestsFuture;
    _requestsFuture = _loadDeliveryRequestHistory();
    await _requestsFuture;
    _requestsFuture = null;
  }

  Future<void> _loadDeliveryRequestHistory() async {
    log.wtf("@getDeliveryRequestHistory");
    if (requestList.isNotEmpty) {
      hasRequestsLoaded = true;
    }
    isRequestsLoading = requestList.isEmpty;
    rebuildUi();
    try {
      _requestHistoryFuture ??= _fetchRequestHistory();
      requestList = await _requestHistoryFuture!;
      _cachedRequestHistory = List.of(requestList);
      log.wtf("Size of Request List: ${requestList.length}");
      if (requestList.isNotEmpty) {
        hasRequestsLoaded = true;
      }
    } catch (e) {
      log.e("Failed to load delivery request history: $e");
    } finally {
      _requestHistoryFuture = null;
      isRequestsLoading = requestList.isEmpty;
      rebuildUi();
    }
  }

  Future<List<DeliveryRequest>> _fetchRequestHistory() async {
    activeRequestResponse = await _dbService.fetchMyRequestsHistory();
    if (activeRequestResponse?.success ?? false) {
      final requests = activeRequestResponse?.body?.deliveryRequests ?? [];
      requests.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return requests;
    }
    return [];
  }
}
