import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/booking/job_detail.dart';

class JobDetailsNotifier extends Notifier<JobDetailsModel> {
  @override
  JobDetailsModel build() {
    return jobDetailsData;
  }

  void updateJob(JobDetailsModel newJob) {
    state = newJob;
  }

  void updateFromPost({
    required String category,
    required String title,
    required String description,
    String budget = 'Rs 2,500 – 4,000',
    String location = 'Lahore, Pakistan',
  }) {
    state = JobDetailsModel(
      status: 'Pending',
      postedTime: 'Posted: Just now',
      title: title.isNotEmpty ? title : '$category Work Required',
      description: description.isNotEmpty
          ? description
          : 'Need professional $category for home repair work.',
      budget: budget,
      location: location,
      bids: const [
        JobBidModel(
          name: 'Sajid Mahmood',
          rating: '4.8',
          jobs: '124',
          price: '2,800',
          time: 'Today Evening',
        ),
        JobBidModel(
          name: 'Irfan Ali',
          rating: '4.6',
          jobs: '89',
          price: '2,500',
          time: 'Tomorrow Morning',
        ),
      ],
    );
  }
}

final jobDetailsProvider =
    NotifierProvider<JobDetailsNotifier, JobDetailsModel>(
  JobDetailsNotifier.new,
);


