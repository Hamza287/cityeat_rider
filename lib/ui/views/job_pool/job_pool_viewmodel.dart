import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/models/job_pool_item.dart';
import 'package:rider/services/database_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class JobPoolViewModel extends BaseViewModel {
  final _dbService = locator<DatabaseService>();
  final _dialogService = locator<DialogService>();
  final _navService = locator<NavigationService>();

  List<JobPoolItem> jobPoolItems = [];
  int currentPage = 1;
  bool hasMorePages = false;
  bool isLoadingMore = false;

  void init() {
    getJobPool();
  }

  Future<void> getJobPool({bool loadMore = false}) async {
    if (loadMore) {
      if (!hasMorePages || isLoadingMore) return;
      isLoadingMore = true;
      currentPage++;
    } else {
      setBusy(true);
      currentPage = 1;
      jobPoolItems = [];
    }
    
    try {
       final res = await _dbService.getJobPool(page: currentPage, perPage: 15);
      if (res.success) {
          final allItems = res.body ?? [];
        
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
    } else {
      setBusy(false);
    }
    rebuildUi();
  }

  Future<void> loadMoreJobs() async {
    await getJobPool(loadMore: true);
  }

  Future<void> showJobDetailsDialog(JobPoolItem job) async {
    final result = await _dialogService.showCustomDialog(
      variant: DialogType.jobDetails,
      data: job,
    );
    
    if (result?.confirmed == true) {
      print('✅ Job accepted, refreshing job pool from API...');
      print('   - Job ID: ${job.id}, Type: ${job.type}');
      
      // Refresh the job pool to get updated list from API
      // Backend should remove accepted jobs from the job-pool response
      await getJobPool();
      
      print('   - Job pool refreshed. Accepted job should no longer appear (backend should filter it out)');
    }
  }

  void goBack() {
    _navService.back();
  }
}

