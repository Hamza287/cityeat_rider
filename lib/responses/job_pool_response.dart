import 'package:rider/models/job_pool_item.dart';
import 'package:rider/responses/base_responses/base_response.dart';

class JobPoolResponse extends BaseResponse {
  List<JobPoolItem>? body;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  bool hasMorePages = false;

  JobPoolResponse(success, error, {this.body, this.currentPage, this.lastPage, this.perPage, this.total, this.hasMorePages = false}) 
      : super(success, error: error);

  JobPoolResponse.fromJson(Map<String, dynamic> json) : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    if (json['body'] != null) {
      final bodyData = json['body'];
      if (bodyData is Map && bodyData['data'] != null && bodyData['data'] is List) {
        // Handle paginated response: body.data is the array
        body = <JobPoolItem>[];
        bodyData['data'].forEach((v) {
          body?.add(JobPoolItem.fromJson(v));
        });
        currentPage = bodyData['current_page'] != null 
            ? (bodyData['current_page'] is int 
                ? bodyData['current_page'] as int 
                : int.tryParse(bodyData['current_page'].toString()))
            : null;
        lastPage = bodyData['last_page'] != null
            ? (bodyData['last_page'] is int
                ? bodyData['last_page'] as int
                : int.tryParse(bodyData['last_page'].toString()))
            : null;
        perPage = bodyData['per_page'] != null
            ? (bodyData['per_page'] is int
                ? bodyData['per_page'] as int
                : int.tryParse(bodyData['per_page'].toString()))
            : null;
        total = bodyData['total'] != null
            ? (bodyData['total'] is int
                ? bodyData['total'] as int
                : int.tryParse(bodyData['total'].toString()))
            : null;
        
        // Calculate hasMorePages: check last_page first, then calculate from total/per_page
        if (currentPage != null && lastPage != null) {
          // Use last_page from API if available
          hasMorePages = currentPage! < lastPage!;
        } else if (currentPage != null && total != null && perPage != null && perPage! > 0) {
          // Calculate last page from total and per_page
          final calculatedLastPage = (total! / perPage!).ceil();
          hasMorePages = currentPage! < calculatedLastPage;
          // Set lastPage if it wasn't provided
          lastPage ??= calculatedLastPage;
        } else if (body != null && perPage != null) {
          // If we got exactly per_page items, assume there might be more
          // This handles cases where API doesn't return last_page or total
          hasMorePages = body!.length >= perPage!;
        } else {
          hasMorePages = false;
        }
        
        // Debug logging
        print('📊 Pagination Info:');
        print('   - Current Page: $currentPage');
        print('   - Last Page: $lastPage');
        print('   - Per Page: $perPage');
        print('   - Total: $total');
        print('   - Items in response: ${body?.length ?? 0}');
        print('   - Has More Pages: $hasMorePages');
      } else if (bodyData is List) {
        // Handle direct array response
        body = <JobPoolItem>[];
        for (var v in bodyData) {
          body?.add(JobPoolItem.fromJson(v));
        }
        hasMorePages = false;
      }
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = {
        'data': body!.map((v) => v.toJson()).toList(),
        'current_page': currentPage,
        'last_page': lastPage,
        'per_page': perPage,
        'total': total,
      };
    }
    return data;
  }
}

