import 'package:rider/responses/delivery_request_response.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rider/app/app.bottomsheets.dart';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/models/job_pool_item.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/services/location_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/app.locator.dart';
import '../../../services/database_service.dart';

class DeliveryRequestRideViewModel extends BaseViewModel {
  final _navService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();
  final dbService = locator<DatabaseService>();
  final _locationService = locator<LocationService>();
  final _bottomSheetService = locator<BottomSheetService>();
  final _log = getLogger("@RideViewModel");
  RideStatus rideStatus = RideStatus.onWay;
  String statusText = "On the way to Pickup...";
  String buttonText = "I'm Arrived";
  String callButtonText = "Call Sender";

  List<Marker> markerList = [];
  List<Polyline> polyLineList = [];
  OrderModel? order;
  bool _isAnimatingCamera = false;
  bool _isInitializingMap = false;
  int _cameraRetryCount = 0;
  static const int _maxCameraRetries = 5;
  CustomerDeliveryInfo? firstCustomer;
  DeliveryRequest? deliveryModel;

  int currentDeliveryIndex = 0;
  List<CustomerDeliveryInfo> deliveries = [];
  List<int> requestIdList = [];

  GoogleMapController? mapController;

  ///
  final Completer<GoogleMapController> controller =
      Completer<GoogleMapController>();

  Position? currentPosition;

  DeliveryRequestRideViewModel(this.deliveryModel) {
    _log.d("RideOrder: ${order?.id}");

    deliveries = deliveryModel?.customerDeliveryInfo ?? [];

    // Log status information from API
    _log.d("📋 Delivery Request Status from API:");
    _log.d("   - DeliveryRequest ID: ${deliveryModel?.id}");
    _log.d("   - rideCompleted (from API): ${deliveryModel?.rideCompleted}");
    _log.d("   - Total deliveries from API: ${deliveries.length}");

    for (int i = 0; i < deliveries.length; i++) {
      final delivery = deliveries[i];
      _log.d(
          "   - Delivery[$i] ID: ${delivery.id}, Status (from API): '${delivery.status}'");
      _log.d(
          "     - Status values: pending=${delivery.status == 'pending'}, assigned=${delivery.status == 'assigned'}, completed=${delivery.status == 'completed'}");
    }

    final List<CustomerDeliveryInfo> newDeliveries = [];

    for (int i = 0; i < deliveries.length; i++) {
      if (deliveries[i].status == "assigned") {
        newDeliveries.add(deliveries[i]);
        _log.d(
            "   ✓ Delivery[$i] with status 'assigned' added to active deliveries");
      } else {
        _log.d(
            "   ✗ Delivery[$i] with status '${deliveries[i].status}' filtered out (not 'assigned')");
      }
    }
    deliveries = newDeliveries;

    _log.d("   - Active deliveries after filtering: ${deliveries.length}");

    // set initial order detail from the first delivery
    firstCustomer = (deliveryModel?.customerDeliveryInfo?.isNotEmpty == true)
        ? deliveryModel!.customerDeliveryInfo![0]
        : null;
    // assuming you still keep a top-level order

    // Initialize navigation coordinates from deliveryModel restaurant location - use actual API data only
    if (deliveryModel != null && deliveryModel!.restaurant != null) {
      final restaurantLat = deliveryModel!.restaurant!.latitude;
      final restaurantLng = deliveryModel!.restaurant!.longitude;
      if (restaurantLat != null && restaurantLng != null) {
        final lat = double.tryParse(restaurantLat.toString());
        final lng = double.tryParse(restaurantLng.toString());
        if (lat != null && lng != null) {
          // Store pickup location from API
          pickupLat = lat;
          pickupLng = lng;
          updateLatLngForNavigation(lat, lng);
          _log.d(
              "Set navigation coordinates from deliveryModel: lat=$navLat, lng=$navLng");
        }
      }
    }

    // Log local rideStatus initialization
    _log.d("🚦 Local RideStatus initialization:");
    _log.d("   - rideCompleted from API: ${deliveryModel?.rideCompleted}");
    _log.d("   - Setting local rideStatus based on API rideCompleted value");

    if (deliveryModel?.rideCompleted == 0) {
      _log.d(
          "   → rideCompleted == 0, setting local rideStatus to: onWay (going to pickup)");
      _setPickupTarget();
    } else {
      _log.d(
          "   → rideCompleted != 0, setting local rideStatus to: arrivedAtPickup (going to dropoff)");
      _setDropoffTarget();
    }

    _log.d("   - Final local rideStatus: $rideStatus");
    _log.d("   - Final local statusText: $statusText");

    getCurrentLocation();
    rebuildUi();
  }
  Duration duration = const Duration();

  void _setPickupTarget() {
    // pickup = restaurant

    rideStatus = RideStatus.onWay;
    statusText = "On the way to Pickup…";
    buttonText = "I'm Arrived";
    callButtonText = "Call Sender";
    // center map on restaurant coordinates - use actual API data only
    if (deliveryModel?.restaurant != null) {
      final restaurantLat = deliveryModel!.restaurant!.latitude;
      final restaurantLng = deliveryModel!.restaurant!.longitude;
      if (restaurantLat != null && restaurantLng != null) {
        final lat = double.tryParse(restaurantLat.toString());
        final lng = double.tryParse(restaurantLng.toString());
        if (lat != null && lng != null) {
          // Store pickup location from API
          pickupLat = lat;
          pickupLng = lng;
          updateLatLngForNavigation(lat, lng);
        }
      }
    }
    initMapMarkerPolylineFitBoundAndAnimate();
  }

  void _setDropoffTarget() {
    if (deliveries.isEmpty || currentDeliveryIndex >= deliveries.length) {
      return;
    }
    final CustomerDeliveryInfo delivery = deliveries[currentDeliveryIndex];
    // update all texts for drop-off leg
    rideStatus = RideStatus.arrivedAtPickup;
    statusText = "On the way to Dropoff…";

    buttonText = currentDeliveryIndex >= deliveries.length - 1
        ? " Complete Ride "
        : "Complete & Start Next";
    callButtonText = "Call Receiver";
    // center map on this delivery's address - use actual API data only
    if (delivery.customerLat != null && delivery.customerLng != null) {
      updateLatLngForNavigation(
        delivery.customerLat!,
        delivery.customerLng!,
      );
    }
    initMapMarkerPolylineFitBoundAndAnimate();
  }

  Future<void> arriveAtPickUp({bool updateDb = true}) async {
    // if (updateDb) await updateRideStatusDatabase("arrived_at_pickup");
    _setDropoffTarget();
    rebuildUi();
  }

  Future<void> arriveAtDropOff(BuildContext context) async {
    final currentDelivery = deliveries[currentDeliveryIndex];
    _log.d("📦 Completing delivery at dropoff:");
    _log.d("   - Current delivery ID: ${currentDelivery.id}");
    _log.d(
        "   - Current delivery status (from API): '${currentDelivery.status}'");
    _log.d("   - Local rideStatus before update: $rideStatus");

    requestIdList.add(currentDelivery.id!);
    // 1. mark this delivery done in your backend
    bool success = await updateRideStatusDatabase("completed", requestIdList);
    if (!success) {
      requestIdList.remove(currentDelivery.id!);
      return;
    }

    _log.d("   - Updated status to 'completed' via API call");
    _log.d("   - DeliveryLength: ${currentDeliveryIndex}/${deliveries.length}");

    // 2. move to next delivery (if any)
    if (currentDeliveryIndex < deliveries.length - 1) {
      requestIdList.clear();
      currentDeliveryIndex++;

      final nextDelivery = deliveries[currentDeliveryIndex];
      _log.d("   - Moving to next delivery:");
      _log.d("     - Next delivery ID: ${nextDelivery.id}");
      _log.d(
          "     - Next delivery status (from API): '${nextDelivery.status}'");
      _log.d("     - Next customer: ${nextDelivery.customerName}");

      if (nextDelivery.status != "completed") {
        _log.d(
            "     - Next delivery status is NOT 'completed', setting dropoff target");
        _setDropoffTarget();
        rebuildUi();
      } else {
        _log.d(
            "     - Next delivery status IS 'completed', skipping (already done)");
      }
    } else {
      // all done!
      _log.d("   - All deliveries completed, finishing ride");
      await completeRide();
    }
  }

  getCurrentLocation() async {
    Position? position = await _locationService.getCurrentLocation();
    if (position != null) {
      currentPosition = position;
    }
    findDuration();
    rebuildUi();
  }

  findDuration() {
    // Always use Restaurant (from API) → Customer (from API)
    if (pickupLat == null || pickupLng == null) {
      rebuildUi();
      return;
    }

    // Get customer location from current delivery
    double? customerLat;
    double? customerLng;

    if (deliveries.isNotEmpty && currentDeliveryIndex < deliveries.length) {
      final delivery = deliveries[currentDeliveryIndex];
      if (delivery.customerLat != null && delivery.customerLng != null) {
        customerLat = delivery.customerLat;
        customerLng = delivery.customerLng;
      }
    }

    if (customerLat != null && customerLng != null) {
      duration = calculateTravelDuration(
        pickupLat!,
        pickupLng!,
        customerLat,
        customerLng,
        40,
      );
    }
    rebuildUi();
  }

  Future<bool> updateRideStatusDatabase(
      String status, List<int> requestIDList) async {
    _log.d("🔄 Updating ride status in database:");
    _log.d("   - Status to set (local): '$status'");
    _log.d("   - Request IDs: $requestIDList");
    _log.d("   - This will update the API with new status");

    setBusy(true);

    final res = await dbService.updateRequestRideStatus(status, requestIDList);

    _log.d("   - Status update completed via API");
    _log.d("   - Note: API will return updated status on next fetch");

    setBusy(false);

    if (!res.success) {
      showDialog(res.error ?? "Failed to update status");
      return false;
    }
    return true;
  }

  updateRideStatusOnArriveAtRestaurant() {
    rideStatus = RideStatus.arrivedAtPickup;
    // Use delivery request customer coordinates instead of order
    if (deliveries.isNotEmpty && currentDeliveryIndex < deliveries.length) {
      final delivery = deliveries[currentDeliveryIndex];
      if (delivery.customerLat != null && delivery.customerLng != null) {
        updateLatLngForNavigation(
          delivery.customerLat!,
          delivery.customerLng!,
        );
      }
    }
    rebuildUi();
  }

  void navigateToDetail() {
    if (deliveryModel != null) {
      // Convert DeliveryRequest to JobPoolItem for job details dialog
      final firstCustomer =
          deliveryModel!.customerDeliveryInfo?.isNotEmpty == true
              ? deliveryModel!.customerDeliveryInfo!.first
              : null;

      // Calculate total distance from all deliveries
      double? totalDistance;
      if (deliveryModel!.customerDeliveryInfo != null) {
        final distances = deliveryModel!.customerDeliveryInfo!
            .map((e) => e.totalDistance != null
                ? double.tryParse(e.totalDistance!.toString())
                : null)
            .whereType<double>()
            .toList();
        if (distances.isNotEmpty) {
          totalDistance = distances.reduce((a, b) => a + b);
        }
      }

      final jobItem = JobPoolItem(
        type: 'request',
        id: deliveryModel!.id,
        restaurantName: deliveryModel!.restaurant?.name,
        restaurantAddress: deliveryModel!.restaurant?.address,
        customerAddress: firstCustomer?.customerAddress,
        customerZipCode: firstCustomer?.customerZipCode,
        distance: totalDistance,
        estimatedTime: '${duration.inMinutes} mins',
        price: deliveryModel!.totalEarning?.toString(),
      );

      _dialogService.showCustomDialog(
        variant: DialogType.jobDetails,
        data: jobItem,
      );
    }
  }

  void onMapCreated(GoogleMapController mapController) {
    controller.complete(mapController);
    this.mapController = mapController;
    // Reset retry count and animation flag when map is created
    _cameraRetryCount = 0;
    _isAnimatingCamera = false;
  }

  initMapMarkerPolylineFitBoundAndAnimate() async {
    // Prevent multiple simultaneous initializations
    if (_isInitializingMap) {
      _log.w("Map initialization already in progress, skipping...");
      return;
    }

    if (navLat == null || navLng == null) {
      _log.w("Cannot initialize map: navLat or navLng is null");
      return;
    }

    _isInitializingMap = true;

    try {
      if (currentPosition == null) await getCurrentLocation();
      initMarkers();
      addPolyLine();
      // Only animate to target location (pickup/drop-off) - don't fit bounds to include current position
      // This ensures the map focuses on the actual job location from API
      _animateToTarget();
      rebuildUi();
    } finally {
      _isInitializingMap = false;
    }
  }

  void initMarkers() {
    markerList.clear();

    // Always show both pickup and dropoff markers
    // Show pickup marker (restaurant location from API)
    if (pickupLat != null && pickupLng != null) {
      markerList.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(pickupLat!, pickupLng!),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(
            title: 'Pickup Location',
            snippet: 'Restaurant',
          ),
        ),
      );
    }

    // Show dropoff marker (customer location from API)
    if (deliveries.isNotEmpty && currentDeliveryIndex < deliveries.length) {
      final delivery = deliveries[currentDeliveryIndex];
      if (delivery.customerLat != null && delivery.customerLng != null) {
        markerList.add(
          Marker(
            markerId: const MarkerId('dropoff'),
            position: LatLng(delivery.customerLat!, delivery.customerLng!),
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(
              title: 'Dropoff Location',
              snippet: delivery.customerName ?? 'Customer',
            ),
          ),
        );
      }
    }

    rebuildUi();
  }

  void addPolyLine() {
    // Always use Restaurant (from API) → Customer (from API)
    if (pickupLat == null || pickupLng == null) return;

    // Get customer location from current delivery
    double? customerLat;
    double? customerLng;

    if (deliveries.isNotEmpty && currentDeliveryIndex < deliveries.length) {
      final delivery = deliveries[currentDeliveryIndex];
      if (delivery.customerLat != null && delivery.customerLng != null) {
        customerLat = delivery.customerLat;
        customerLng = delivery.customerLng;
      }
    }

    if (customerLat != null && customerLng != null) {
      polyLineList.clear();
      Polyline polyline = Polyline(
        polylineId: const PolylineId('polyline'),
        color: Colors.black,
        width: 2,
        points: [
          LatLng(pickupLat!, pickupLng!),
          LatLng(customerLat, customerLng),
        ],
      );
      polyLineList.add(polyline);
    } else {
      polyLineList.clear();
    }
    rebuildUi();
  }

  void _animateToTarget() async {
    // Prevent multiple simultaneous camera movements
    if (_isAnimatingCamera) {
      _log.w("Camera animation already in progress, skipping...");
      return;
    }

    // Wait for map controller to be ready
    if (mapController == null) {
      if (_cameraRetryCount >= _maxCameraRetries) {
        _log.e(
            "Map controller not ready after $_maxCameraRetries retries, giving up");
        _cameraRetryCount = 0;
        return;
      }
      _cameraRetryCount++;
      _log.w(
          "Map controller not ready, retrying in 200ms... (attempt $_cameraRetryCount/$_maxCameraRetries)");
      Future.delayed(const Duration(milliseconds: 200), () {
        _animateToTarget();
      });
      return;
    }

    // Reset retry count on success
    _cameraRetryCount = 0;
    _isAnimatingCamera = true;

    try {
      List<LatLng> pointsToFit = [];

      if (rideStatus == RideStatus.onWay) {
        // Going to pickup: Only show pickup marker (restaurant)
        if (pickupLat != null && pickupLng != null) {
          pointsToFit.add(LatLng(pickupLat!, pickupLng!));
        } else if (navLat != null && navLng != null) {
          // Fallback to navLat/navLng
          pointsToFit.add(LatLng(navLat!, navLng!));
        }
      } else {
        // Going to dropoff: Show both pickup and dropoff markers
        // Add pickup point
        if (pickupLat != null && pickupLng != null) {
          pointsToFit.add(LatLng(pickupLat!, pickupLng!));
        }

        // Add dropoff point
        if (deliveries.isNotEmpty && currentDeliveryIndex < deliveries.length) {
          final delivery = deliveries[currentDeliveryIndex];
          if (delivery.customerLat != null && delivery.customerLng != null) {
            pointsToFit
                .add(LatLng(delivery.customerLat!, delivery.customerLng!));
          }
        }

        // Fallback to navLat/navLng if no points collected
        if (pointsToFit.isEmpty && navLat != null && navLng != null) {
          pointsToFit.add(LatLng(navLat!, navLng!));
        }
      }

      if (pointsToFit.isNotEmpty) {
        if (pointsToFit.length > 1) {
          // Fit bounds to show both pickup and dropoff markers
          final bounds = boundsFromLatLngList(pointsToFit);
          await mapController!.moveCamera(
            CameraUpdate.newLatLngBounds(bounds, 100.0),
          );
          _log.d(
              "Camera fitted to bounds showing ${pointsToFit.length} points");
        } else {
          // Single point, just zoom to it
          await mapController!.moveCamera(
            CameraUpdate.newLatLngZoom(pointsToFit.first, 14.0),
          );
          _log.d("Camera moved to single point: ${pointsToFit.first}");
        }
      }
    } catch (e) {
      _log.e("Error moving camera: $e");
    } finally {
      _isAnimatingCamera = false;
    }
  }

  // LatLngBounds _getBounds() {
  //   LatLngBounds builder = LatLngBounds(northeast: null, southwest: null);
  //   markerList.forEach((marker) {
  //     builder.include(marker.position);
  //   });
  //   return builder.build();
  // }

  LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    assert(list.isNotEmpty);
    double? x0, x1, y0, y1;

    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(
        northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  void openMessagingApp() async {
    String? phoneNumber = rideStatus == RideStatus.onWay
        ? deliveryModel?.restaurant?.phone
        : deliveries[currentDeliveryIndex].customerContact;

    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      String uri = 'sms:$phoneNumber';
      if (await canLaunchUrl(Uri.parse(uri))) {
        await launchUrl(Uri.parse(uri));
      }
    }
  }

  void onCallApp() async {
    String? phoneNumber = rideStatus == RideStatus.onWay
        ? deliveryModel?.restaurant?.phone
        : deliveries[currentDeliveryIndex].customerContact;

    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      String uri = 'tel:$phoneNumber';
      if (await canLaunchUrl(Uri.parse(uri))) {
        await launchUrl(Uri.parse(uri));
      }
    }
  }

  double? navLat;
  double? navLng;
  double? pickupLat;
  double? pickupLng;

  showMapBottomSheet() {
    if (navLat == null || navLng == null) {
      _log.w("Cannot show map bottom sheet: navLat or navLng is null");
      return;
    }
    _bottomSheetService.showCustomSheet(
        variant: BottomSheetType.mapNavigationOption,
        isScrollControlled: true,
        data: {
          'latitude': navLat!,
          'longitude': navLng!,
        });
  }

  // Future<void> getCurrentOrderDetail() async {
  //   setBusy(true);
  //   CurrentRideResponse res = await dbService.getCurrentRideInfo();
  //   if (res.success) {
  //     if (res.body != null) {
  //       order = res.body!;

  //       updateLatLngForNavigation(
  //           double.parse(order?.restaurant?.latitude ?? "0.0"),
  //           double.parse(order?.restaurant?.longitude ?? "0.0"));
  //       getLogger("get current order detail").wtf(order?.orderStatus);
  //       if (order?.orderStatus == "pending") {
  //         //
  //         rideStatus = RideStatus.pending;
  //         rebuildUi();
  //       } else if (order?.orderStatus == "arrived_at_pickup") {
  //         //
  //         arriveAtPickUp(updateDb: false);
  //       }

  //       ///
  //       initMapMarkerPolylineFitBoundAndAnimate();
  //     }
  //   } else {
  //     ///
  //     showDialog(res.error ?? "");
  //   }
  //   getLogger("get current order detail").wtf(rideStatus);
  //   setBusy(false);
  // }

//
  // calculateDuration(String origin, String dest) {
  //   return _locationService.calculateDurationText(origin, dest);
  // }

  //
  double findDistance() {
    if (currentPosition == null || navLat == null || navLng == null) {
      return 0.0;
    }
    GeoLocation location1 =
        GeoLocation(currentPosition!.latitude, currentPosition!.longitude);
    GeoLocation location2 = GeoLocation(navLat!, navLng!);
    return _locationService.findDistance(
        location1: location1, location2: location2);
  }

  showDialog(String error) async {
    await _dialogService.showCustomDialog(
      variant: DialogType.error,
      title: "Error",
      description: error,
    );
  }

  //
  updateLatLngForNavigation(double lat, double lng) {
    navLat = lat;
    navLng = lng;
    rebuildUi();
  }

// Function to calculate travel duration between two locations
  Duration calculateTravelDuration(double startLat, double doubleStartLng,
      double endLat, double endLng, double averageSpeedKmph) {
    double distance =
        calculateDistance(startLat, doubleStartLng, endLat, endLng);
    double timeInHours = distance / averageSpeedKmph;
    int timeInSeconds =
        (timeInHours * 3600).round(); // Convert hours to seconds
    return Duration(seconds: timeInSeconds);
  }

  // Function to calculate distance between two locations
  double calculateDistance(
      double startLat, double doubleStartLng, double endLat, double endLng) {
    const double earthRadius = 6371.0; // Earth's radius in kilometers

    // Convert latitude and longitude from degrees to radians
    double startLatRad = radians(startLat);
    double startLonRad = radians(doubleStartLng);
    double endLatRad = radians(endLat);
    double endLonRad = radians(endLng);

    // Calculate the change in coordinates
    double deltaLat = endLatRad - startLatRad;
    double deltaLon = endLonRad - startLonRad;

    // Haversine formula
    double a = pow(sin(deltaLat / 2), 2) +
        cos(startLatRad) * cos(endLatRad) * pow(sin(deltaLon / 2), 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    // Calculate the distance
    double distance = earthRadius * c;

    return distance;
  }

// Function to convert degrees to radians
  double radians(double degrees) {
    return degrees * pi / 180.0;
  }

  double totalEarningsfromRide() {
    final chargesList = deliveryModel?.customerDeliveryInfo
            ?.map((e) => e.riderCharges != null
                ? double.tryParse(e.riderCharges!.toString())
                : null)
            .whereType<double>()
            .toList() ??
        [];

    return chargesList.fold(0.0, (sum, value) => sum + value);
  }

  Future<void> completeRide() async {
    // Note: status was already updated in arriveAtDropOff before calling this
    rideStatus = RideStatus.complete;
    _navService.replaceWithJobCompletedView(
      earnings: totalEarningsfromRide().toString(),
    );
  }
}

enum RideStatus {
  pending,
  onWay,
  arrivedAtPickup,
  arrivedAtDropDown,
  complete,
}
