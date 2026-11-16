import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/booking_nav_model/job_detail.dart';

final jobDetailsProvider = Provider<JobDetailsModel>((ref) {
  return jobDetailsData;
});


