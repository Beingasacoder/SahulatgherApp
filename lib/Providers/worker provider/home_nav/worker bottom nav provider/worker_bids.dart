import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_job_compleat.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/bids%20modal/submit_bid.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/bids%20modal/worker_booking_detail.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/profile%20modal/edit_profile.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/profile%20modal/rating_modal.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/profile%20modal/worker_rating.dart';

class WorkerBidsNotifier extends Notifier<List<WorkerBidModel>> {
  @override
  List<WorkerBidModel> build() {
    return const [
      WorkerBidModel(
        id: '1',
        clientInitials: 'AK',
        clientName: 'Ahmed Khan',
        rating: 4.8,
        isVerified: true,
        status: WorkerBidStatus.newBid,
        amount: 'Rs 3,200',
        submittedTime: 'Submitted 2 hours ago',
        note: 'DHA Phase 5 — available for immediate start',
      ),
      WorkerBidModel(
        id: '2',
        clientInitials: 'AK',
        clientName: 'Ahmed Khan',
        rating: 4.8,
        isVerified: true,
        status: WorkerBidStatus.newBid,
        amount: 'Rs 1,100',
        submittedTime: 'Submitted yesterday morning',
        note: 'Gulshan area — can visit tomorrow for inspection',
      ),
      WorkerBidModel(
        id: '3',
        clientInitials: 'AK',
        clientName: 'Ahmed Khan',
        rating: 4.8,
        isVerified: true,
        status: WorkerBidStatus.accepted,
        amount: 'Rs 8,500',
        submittedTime: 'Submitted 12 Oct',
        note: 'Gulberg III — 5 years commercial AC experience',
      ),
    ];
  }

  void updateBidStatus(String id, WorkerBidStatus status) {
    state = [
      for (final bid in state)
        if (bid.id == id) bid.copyWith(status: status) else bid,
    ];
  }
}

final workerBidsProvider =
    NotifierProvider<WorkerBidsNotifier, List<WorkerBidModel>>(
  WorkerBidsNotifier.new,
);

final workerBidsFilterProvider = StateProvider<int>((ref) => 0);

final filteredWorkerBidsProvider = Provider<List<WorkerBidModel>>((ref) {
  final bids = ref.watch(workerBidsProvider);
  final selectedFilter = ref.watch(workerBidsFilterProvider);

  final status = switch (selectedFilter) {
    0 => WorkerBidStatus.newBid,
    1 => WorkerBidStatus.accepted,
    _ => WorkerBidStatus.rejected,
  };

  return bids.where((bid) => bid.status == status).toList();
});

final workerBidsStatsProvider = Provider<Map<String, int>>((ref) {
  final bids = ref.watch(workerBidsProvider);

  return {
    'total': bids.length,
    'accepted': bids.where((b) => b.status == WorkerBidStatus.accepted).length,
    'pending': bids.where((b) => b.status == WorkerBidStatus.newBid).length,
  };
});

// worker edit profile

class WorkerProfileEditNotifier extends Notifier<WorkerProfileEditModel> {
  @override
  WorkerProfileEditModel build() {
    return const WorkerProfileEditModel(
      name: 'Muhammad Asif',
      phone: '+92 300 1234567',
      experience: '5 Years',
      city: 'Lahore',
      serviceAreas: 'DHA Phase 5, Gulberg, Model Town',
      bio: 'I have 5 years of experience in domestic and commercial '
          'wiring, DB fitting, and short circuit repair.',
    );
  }

  void updateProfile(WorkerProfileEditModel profile) {
    state = profile;
  }
}

final workerProfileEditProvider =
    NotifierProvider<WorkerProfileEditNotifier, WorkerProfileEditModel>(
  WorkerProfileEditNotifier.new,
);

// rating provider

final workerReviewsProvider = Provider<List<WorkerReviewModel>>((ref) {
  return const [
    WorkerReviewModel(
      id: '1',
      name: 'Ahmed Khan',
      date: '15 Aug 2024',
      tag: 'Electrician',
      rating: 4,
      comment:
          'He did a great job and fixed the wiring issue. He arrived on time and worked neatly.',
      initials: 'AK',
    ),
    WorkerReviewModel(
      id: '2',
      name: 'Saima Malik',
      date: '12 Aug 2024',
      tag: 'Electrician',
      rating: 4,
      comment:
          'The work was good, but he arrived a little late. Overall, I am satisfied.',
      initials: 'SM',
    ),
  ];
});

final workerReviewsFilterProvider = StateProvider<int>((ref) => 2);

final workerRatingBreakdownProvider = Provider<List<RatingBreakdown>>((ref) {
  return const [
    RatingBreakdown(stars: 5, progress: 0.85, count: '108'),
    RatingBreakdown(stars: 4, progress: 0.15, count: '13'),
    RatingBreakdown(stars: 3, progress: 0.05, count: '4'),
    RatingBreakdown(stars: 2, progress: 0.02, count: '1'),
    RatingBreakdown(stars: 1, progress: 0.02, count: '1'),
  ];
});

class RatingBreakdown {
  final int stars;
  final double progress;
  final String count;

  const RatingBreakdown({
    required this.stars,
    required this.progress,
    required this.count,
  });
}

//submit bid provider

class WorkerSubmitBidNotifier extends Notifier<WorkerSubmitBidModel> {
  static const List<String> durationOptions = [
    'Same Day',
    '1 to 2 Days',
    '3 to 5 Days',
    '1 Week',
  ];

  @override
  WorkerSubmitBidModel build() {
    return const WorkerSubmitBidModel();
  }

  void updatePrice(String value) {
    state = state.copyWith(price: value);
  }

  void updateMessage(String value) {
    state = state.copyWith(message: value);
  }

  void updateDuration(String value) {
    state = state.copyWith(duration: value);
  }

  void resetForm() {
    state = const WorkerSubmitBidModel();
  }
}

final workerSubmitBidProvider =
    NotifierProvider<WorkerSubmitBidNotifier, WorkerSubmitBidModel>(
  WorkerSubmitBidNotifier.new,
);

// worker job completed provider

final workerJobCompletedProvider = Provider<WorkerJobCompletedModel>((ref) {
  return const WorkerJobCompletedModel();
});

// worker rating provider

class WorkerRateClientNotifier extends Notifier<WorkerRateClientModel> {
  static const List<String> feedbackTags = [
    'Punctual',
    'Agreed on Price',
    'Respectful Behavior',
    'Correct Address',
  ];

  @override
  WorkerRateClientModel build() {
    return const WorkerRateClientModel();
  }

  void updateRating(int rating) {
    state = state.copyWith(rating: rating);
  }

  void toggleTag(String tag) {
    final updatedTags = Set<String>.from(state.selectedTags);

    if (updatedTags.contains(tag)) {
      updatedTags.remove(tag);
    } else {
      updatedTags.add(tag);
    }

    state = state.copyWith(selectedTags: updatedTags);
  }

  void updateFeedback(String feedback) {
    state = state.copyWith(feedback: feedback);
  }

  void resetRating() {
    state = const WorkerRateClientModel();
  }
}

final workerRateClientProvider =
    NotifierProvider<WorkerRateClientNotifier, WorkerRateClientModel>(
  WorkerRateClientNotifier.new,
);
