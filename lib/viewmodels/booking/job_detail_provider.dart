import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/booking/job_detail.dart';

final jobDetailsProvider = Provider<JobDetailsModel>((ref) {
  return jobDetailsData;
});


