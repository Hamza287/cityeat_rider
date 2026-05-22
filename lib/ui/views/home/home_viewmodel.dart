import 'package:rider/services/notification_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/models/address_body.dart';
import 'package:rider/models/job_pool_item.dart';
import 'package:rider/models/user_profile.dart';
import 'package:rider/services/auth_service.dart';
import 'package:rider/services/database_service.dart';
import 'package:rider/services/location_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../../app/app.dialogs.dart';
import '../../../app/app.locator.dart';

class HomeViewModel extends BaseViewModel {
  final _dialogService = locator<DialogService>();
  final _authService = locator<AuthService>();
  final navService = locator<NavigationService>();
  final _dbService = locator<DatabaseService>();
  final _notificationService = locator<NotificationService>();
  UserProfile? userProfile;
  bool isOnline = false;

  bool _isInitialized = false;

  HomeViewModel() {
    // Don't call init() here - it will be called from onViewModelReady
    askNotificationPermissions();
  }

  init() async {
    // Prevent multiple initializations
    if (_isInitialized) return;
    _isInitialized = true;
    
    userProfile = _authService.userProfile ?? await _authService.getUserProfile;
    status = userProfile?.userOnline ?? 0;
    isOnline = (userProfile!.userOnline == 1) ? true : false;
    
    // Defer rebuildUi to after the current build frame
    Future.microtask(() {
    rebuildUi();
    });
    
    getCurrentLocation();
    getHomeData();
    // Only fetch job pool if user is online
    if (status == 1) {
      getJobPool();
    }
  }

  Future<void> toggleStatus(newValue) async {
    isOnline == newValue;
    rebuildUi();
    await toggleOnlineOffline();
    print(isOnline);
  }

  askNotificationPermissions() async {
    await _notificationService.askPermission();
  }

  // showIncomingRequestDialog() {
  //   _dialogService.showCustomDialog(
  //     variant: DialogType.incomnigrequest,
  //     title: 'Error',
  //     description: "",
  //   );
  // }
  bool get notVerified => checkStatus();

  checkStatus() {
    if (_authService.userProfile?.isDocumentsVerified == 0) {
      return true;
    }
    return false;
  }

  showWaitingDialog() {
    _dialogService.showCustomDialog(
      variant: DialogType.notApproved,
    );
  }

  int status = 0;
  bool isSwitching = false;
  bool isHomeDataLoading = true;

  Future<void> toggleOnlineOffline() async {
    isSwitching = true;
    rebuildUi();
    final res = await _dbService.onlineOffline(status == 0 ? 1 : 0);
    if (res['success'] ?? false) {
      if (status == 0) {
        status = 1;
        isOnline = true;
        // Fetch job pool when user goes online
        getJobPool();
      } else {
        status = 0;
        isOnline = false;
        // Clear job pool when user goes offline
        jobPoolItems = [];
      }
    } else {
      ///
    }
    isSwitching = false;
    rebuildUi();
  }

  Future<void> getRequestOrder() async {
    final res = await _dbService.getRequestOrder();
    if (res.success) {
    } else {
      ///
    }

    rebuildUi();
  }

  int activeOrders = 0;
  double earnings = 0;
  int history = 0;
  double ratings = 0;
  List<JobPoolItem> jobPoolItems = [];
  int currentPage = 1;
  bool hasMorePages = false;
  bool isLoadingMore = false;

  Future<void> getHomeData() async {
    print(status);
    isHomeDataLoading = true;
    rebuildUi();
    try {
      final res = await _dbService.getHomeData();
      if (res.success) {
        final body = _dashboardBody(res.data);
        activeOrders = _readInt(body, [
          'active_orders',
          'active_order',
          'activeOrders',
          'active_orders_count',
          'current_orders',
          'ongoing_orders',
        ]);
        earnings = _readDouble(body, [
          'earnings',
          'earning',
          'total_earnings',
          'totalEarnings',
          'rider_earnings',
          'wallet',
          'balance',
        ]);
        history = _readInt(body, [
          'history',
          'total_history',
          'order_history',
          'orders_history',
          'total_orders',
          'completed_orders',
        ]);
        ratings = _readDouble(body, [
          'ratings',
          'rating',
          'average_rating',
          'avg_rating',
          'rider_rating',
        ]);
      } else {
        ///
      }
    } catch (e) {
      print('Error loading home data: $e');
    } finally {
      isHomeDataLoading = false;
      rebuildUi();
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  Map<String, dynamic> _dashboardBody(Map<String, dynamic> response) {
    final body = _asMap(response['body']);
    final data = _asMap(body['data']);
    final dashboard = _asMap(body['dashboard']);
    final stats = _asMap(body['stats']);
    return {
      ...body,
      ...data,
      ...dashboard,
      ...stats,
    };
  }

  int _readInt(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final parsed = _parseInt(data[key]);
      if (parsed != null) return parsed;
    }
    return 0;
  }

  double _readDouble(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final parsed = _parseDouble(data[key]);
      if (parsed != null) return parsed;
    }
    return 0;
  }

  int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Future<void> getJobPool({bool loadMore = false}) async {
    // Only fetch job pool if user is online
    if (status != 1) {
      jobPoolItems = [];
      rebuildUi();
      return;
    }
    
    if (loadMore) {
      if (!hasMorePages || isLoadingMore) return;
      isLoadingMore = true;
      currentPage++;
    } else {
      isLoadingMore = false;
      currentPage = 1;
      jobPoolItems = [];
    }
    
    try {
      // Home screen: Show only 15 requests
      final res = await _dbService.getJobPool(page: currentPage, perPage: 15);
      if (res.success) {
          final allItems = res.body ?? [];
        
         print('📊 Job pool from API (showing all returned jobs):');
        for (var item in allItems.take(5)) { // Log first 5 for debugging
          print('   - Job ${item.type}_${item.id}: status="${item.status ?? 'null (API not providing status)'}"');
        }
        
        // Show all jobs returned by API - no client-side filtering
        // Backend should handle filtering (only return pending/available jobs)
        if (loadMore) {
          jobPoolItems.addAll(allItems);
        } else {
          jobPoolItems = allItems;
        }
        hasMorePages = res.hasMorePages;
        print('✅ Job pool items loaded: ${allItems.length} total (all from API, no client-side filtering), Page: $currentPage, Has more: $hasMorePages');
        print('📋 Response pagination: currentPage=${res.currentPage}, lastPage=${res.lastPage}, perPage=${res.perPage}, total=${res.total}');
      } else {
        if (!loadMore) {
          jobPoolItems = [];
        }
        print('❌ Job pool API failed: ${res.error}');
      }
    } catch (e) {
      if (!loadMore) {
        jobPoolItems = [];
      }
      print('💥 Error loading job pool: $e');
    }
    
    if (loadMore) {
      isLoadingMore = false;
    }
    rebuildUi();
  }

  Future<void> loadMoreJobs() async {
    await getJobPool(loadMore: true);
  }

  navigateToHistoryView() async {
    navService.navigateToMyOrdersView();
  }

  navigateToRideView() {
    // navService.navigateToRideView();
    navService.navigateToActiveOrderView();
  }

  navigateToEarningView() {
    navService.navigateToEarningView();
  }

  navigateToProfileSettingsView() async {
    await navService.navigateToProfileSettingsView();
    userProfile = _authService.userProfile ?? await _authService.getUserProfile;
    rebuildUi();
  }

  navigateToRatingView() {
    navService.navigateToRatingsView();
  }

  final _locationService = locator<LocationService>();
  Address address = Address(
    street: '',
    building: '',
    city: '',
    state: '',
    zipCode: '',
    lat: 0,
    lng: 0,
  );

  Future<void> updateAddress() async {
     final res =
        await _dbService.updateAddressFromHome(address.lat, address.lng);
    if (res['success'] ?? false) {
   
    } else {
     }
   }

  getCurrentLocation() async {
    Position? position = await _locationService.getCurrentLocation();
    if (position != null) {
      address.lat = position.latitude;
      address.lng = position.longitude;
      updateAddress();
    }
    rebuildUi();
  }

  Future<void> showJobDetailsDialog(JobPoolItem job) async {
    final result = await _dialogService.showCustomDialog(
      variant: DialogType.jobDetails,
      data: job,
    );
    
    if (result?.confirmed == true) {
      print('✅ Job accepted, refreshing job pool from API...');
    
      await getJobPool();
      
      print('   - Job pool refreshed. Accepted job should no longer appear (status changed to "assigned" in API)');
    }
  }

  void navigateToJobPoolView() {
    navService.navigateToJobPoolView();
  }

  /// Refreshes home data and job pool when returning to home screen
  Future<void> refreshHomeData() async {
    print('🔄 Refreshing home data...');
    // Use a small delay to ensure we're not in the build phase
    await Future.delayed(const Duration(milliseconds: 100));
    await getHomeData();
    // Only refresh job pool if user is online
    if (status == 1) {
      await getJobPool();
    }
    print('✅ Home data refreshed');
  }
}
