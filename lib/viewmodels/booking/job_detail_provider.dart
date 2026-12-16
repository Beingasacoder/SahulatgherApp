import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/booking/job_detail.dart';

class JobDetailsNotifier extends Notifier<JobDetailsModel> {
  @override
  JobDetailsModel build() {
    return const JobDetailsModel(
      status: 'Open',
      postedTime: '',
      title: '',
      description: '',
      budget: '',
      location: '',
      bids: [],
    );
  }

  void updateJob(JobDetailsModel newJob) {
    state = newJob;
  }

  void updateFromPost({
    required String category,
    required String title,
    required String description,
    String budget = '',
    String location = '',
  }) {
    state = JobDetailsModel(
      status: 'Open',
      postedTime: 'Posted: Just now',
      title: title.isNotEmpty ? title : category,
      description: description,
      budget: budget,
      location: location,
      bids: const [],
    );
  }
}

final jobDetailsProvider =
    NotifierProvider<JobDetailsNotifier, JobDetailsModel>(
  JobDetailsNotifier.new,
);


