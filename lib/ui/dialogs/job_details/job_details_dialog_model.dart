import 'dart:async';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/models/job_pool_item.dart';
import 'package:rider/services/database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class JobDetailsDialogModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final _dialogService = locator<DialogService>();
  final _navService = locator<NavigationService>();
  final Function(DialogResponse) completer;
  final JobPoolItem jobItem;

  Timer? _timer;
  int remainingSeconds = 60;

  JobDetailsDialogModel(this.jobItem, this.completer) {
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        notifyListeners();
      } else {
        _timer?.cancel();
        // Auto decline when timer runs out
        completer(DialogResponse(confirmed: false));
      }
    });
  }

  Future<void> acceptJob(JobPoolItem job) async {
    setBusy(true);
    _timer?.cancel(); // Stop timer immediately when accept is pressed
    try {
      print('🚀 Accepting job: type=${job.type}, id=${job.id}');
      // Call accept API based on job type
      if (job.type == 'order') {
        // Accept order
        final res = await _dbService.acceptOrder(job.id ?? 0);
        print('📥 Accept order response: $res');
        if (res['success'] ?? false) {
          print('✅ Order accepted successfully');
          completer(DialogResponse(confirmed: true, data: job));
          _navService.navigateToJobAcceptView();
        } else {
          print('❌ Failed to accept order: ${res['error']}');
          final errorMessage = res['error']?.toString() ?? res['message']?.toString() ?? 'Failed to accept order';
          
          // Check if the error indicates the job is no longer available
          // If so, remove it from the pool anyway
          final shouldRemoveFromPool = errorMessage.toLowerCase().contains('already been completed') ||
                                      errorMessage.toLowerCase().contains('already completed') ||
                                      errorMessage.toLowerCase().contains('not available') ||
                                      errorMessage.toLowerCase().contains('already assigned') ||
                                      errorMessage.toLowerCase().contains('already accepted');
          
          if (shouldRemoveFromPool) {
            print('⚠️ Order is no longer available, removing from pool anyway');
            // Remove from pool even though acceptance failed
            completer(DialogResponse(confirmed: true, data: job));
          } else {
            _dialogService.showCustomDialog(
              variant: DialogType.error,
              title: 'Error',
              description: errorMessage,
            );
            completer(DialogResponse(confirmed: false));
          }
        }
      } else if (job.type == 'request') {
        // Accept request - use updateRequestRideStatus with status 'assigned'
        // IMPORTANT: Use customer_delivery_info ID, not the top-level request ID
        print('📋 Accepting request:');
        print('   - Top-level request ID: ${job.id}');
        print('   - Customer delivery info ID: ${job.customerDeliveryInfoId}');
        
        // Use customer_delivery_info ID if available, otherwise fall back to top-level ID
        final idToUse = job.customerDeliveryInfoId ?? job.id;
        
        if (idToUse == null) {
          print('❌ Both request ID and customer delivery info ID are null');
          _dialogService.showCustomDialog(
            variant: DialogType.error,
            title: 'Error',
            description: 'Invalid request ID',
          );
          completer(DialogResponse(confirmed: false));
          return;
        }
        
        print('   - Using ID for status update: $idToUse (${job.customerDeliveryInfoId != null ? "customer_delivery_info ID" : "top-level ID (fallback)"})');
        final res = await _dbService.updateRequestRideStatus('assigned', [idToUse]);
        print('📥 Accept request response: success=${res.success}, error=${res.error}');
        if (res.success) {
          print('✅ Request accepted successfully');
          // Fetch active requests to get the full DeliveryRequest object
          try {
            final activeRequestsResponse = await _dbService.getActiveRequests();
            if (activeRequestsResponse.body?.deliveryRequests != null &&
                activeRequestsResponse.body!.deliveryRequests!.isNotEmpty) {
              // Find the accepted request by ID
              final acceptedRequest = activeRequestsResponse.body!.deliveryRequests!
                  .firstWhere(
                    (req) => req.id == job.id,
                    orElse: () => activeRequestsResponse.body!.deliveryRequests!.first,
                  );
              completer(DialogResponse(confirmed: true, data: job));
              // Navigate to DeliveryRequestRideView
              _navService.navigateToDeliveryRequestRideView(
                deliveryRequestModel: acceptedRequest,
              );
            } else {
              // If we can't find the request, just complete the dialog
              print('⚠️ No active requests found after acceptance');
              completer(DialogResponse(confirmed: true, data: job));
            }
          } catch (e) {
            print('⚠️ Error fetching active requests: $e');
            // Still complete the dialog even if we can't fetch the request
            completer(DialogResponse(confirmed: true, data: job));
          }
        } else {
          print('❌ Failed to accept request: ${res.error}');
          final errorMessage = res.error?.toString() ?? 'Failed to accept request';
          
          // Check if the error indicates the job is no longer available
          // If so, remove it from the pool anyway
          final shouldRemoveFromPool = errorMessage.toLowerCase().contains('already been completed') ||
                                      errorMessage.toLowerCase().contains('already completed') ||
                                      errorMessage.toLowerCase().contains('not available') ||
                                      errorMessage.toLowerCase().contains('already assigned');
          
          if (shouldRemoveFromPool) {
            print('⚠️ Job is no longer available, removing from pool anyway');
            // Remove from pool even though acceptance failed
            completer(DialogResponse(confirmed: true, data: job));
          } else {
            _dialogService.showCustomDialog(
              variant: DialogType.error,
              title: 'Error',
              description: errorMessage,
            );
            completer(DialogResponse(confirmed: false));
          }
        }
      } else {
        print('⚠️ Unknown job type: ${job.type}');
        _dialogService.showCustomDialog(
          variant: DialogType.error,
          title: 'Error',
          description: 'Unknown job type: ${job.type}',
        );
        completer(DialogResponse(confirmed: false));
      }
    } catch (e, stackTrace) {
      print('💥 Error accepting job: $e');
      print('📚 Stack trace: $stackTrace');
      _dialogService.showCustomDialog(
        variant: DialogType.error,
        title: 'Error',
        description: 'An error occurred: $e',
      );
      completer(DialogResponse(confirmed: false));
    } finally {
      setBusy(false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

