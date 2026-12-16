import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_job_compleat.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/bids/submit_bid.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/bids/worker_booking_detail.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/profile/edit_profile.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/profile/rating_modal.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/profile/worker_rating.dart';

class WorkerBidsNotifier extends Notifier<List<WorkerBidModel>> {
  @override
  List<WorkerBidModel> build() {
    return const [];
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
      name: '',
      phone: '',
      experience: '',
      city: '',
      serviceAreas: '',
      bio: '',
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

final workerReviewsStreamProvider =
    StreamProvider.autoDispose<List<WorkerReviewModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);

  return FirebaseFirestore.instance
      .collection('reviews')
      .where('toUid', isEqualTo: user.uid)
      .snapshots()
      .asyncMap((snap) async {
    final list = snap.docs.map((d) {
      final data = d.data();
      return {'id': d.id, ...data};
    }).where((r) =>
        (r['direction'] ?? 'client_to_worker') == 'client_to_worker'
    ).toList();

    list.sort((a, b) {
      final aTs = a['createdAt'] as Timestamp?;
      final bTs = b['createdAt'] as Timestamp?;
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });

    await ref.read(workerServiceProvider).enrichReviewClientNames(list);

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return list.map((r) {
      final id = (r['id'] as String?) ?? '';
      final name = (r['clientName'] ?? r['customerName'] ?? 'Client').toString().trim();
      final ratingNum = (r['rating'] as num?)?.round() ?? 5;
      final comment = (r['text'] ?? '').toString().trim();
      final tags = (r['tags'] as List?)?.map((t) => t.toString()).toList() ?? [];
      final tag = tags.isNotEmpty ? tags.first : 'Verified Client';

      final ts = r['createdAt'] as Timestamp?;
      String dateStr = 'Recent';
      if (ts != null) {
        final dt = ts.toDate();
        dateStr = '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      }

      final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      final initials = parts.isEmpty
          ? 'C'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());

      return WorkerReviewModel(
        id: id,
        name: name.isNotEmpty ? name : 'Client',
        date: dateStr,
        tag: tag,
        rating: ratingNum,
        comment: comment,
        initials: initials,
      );
    }).toList();
  });
});

final workerReviewsProvider = Provider<List<WorkerReviewModel>>((ref) {
  final allReviews = ref.watch(workerReviewsStreamProvider).value ?? const [];
  final filterIndex = ref.watch(workerReviewsFilterProvider);

  final list = List<WorkerReviewModel>.from(allReviews);
  if (filterIndex == 1) {
    // Recent (already sorted by createdAt descending)
    return list;
  } else if (filterIndex == 2) {
    // Best Rated: highest rating first
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  } else if (filterIndex == 3) {
    // Lowest Rated: lowest rating first
    list.sort((a, b) => a.rating.compareTo(b.rating));
    return list;
  }

  // 0: All
  return list;
});

final workerReviewsFilterProvider = StateProvider<int>((ref) => 0);

final workerRatingBreakdownProvider = Provider<List<RatingBreakdown>>((ref) {
  final allReviews = ref.watch(workerReviewsStreamProvider).value ?? const [];
  final total = allReviews.length;

  int count5 = 0;
  int count4 = 0;
  int count3 = 0;
  int count2 = 0;
  int count1 = 0;

  for (final r in allReviews) {
    if (r.rating >= 5) {
      count5++;
    } else if (r.rating == 4) {
      count4++;
    } else if (r.rating == 3) {
      count3++;
    } else if (r.rating == 2) {
      count2++;
    } else {
      count1++;
    }
  }

  return [
    RatingBreakdown(
      stars: 5,
      progress: total > 0 ? (count5 / total) : 0.0,
      count: '$count5',
    ),
    RatingBreakdown(
      stars: 4,
      progress: total > 0 ? (count4 / total) : 0.0,
      count: '$count4',
    ),
    RatingBreakdown(
      stars: 3,
      progress: total > 0 ? (count3 / total) : 0.0,
      count: '$count3',
    ),
    RatingBreakdown(
      stars: 2,
      progress: total > 0 ? (count2 / total) : 0.0,
      count: '$count2',
    ),
    RatingBreakdown(
      stars: 1,
      progress: total > 0 ? (count1 / total) : 0.0,
      count: '$count1',
    ),
  ];
});

final workerOverallRatingProvider =
    Provider<({double rating, int totalCount})>((ref) {
  final allReviews = ref.watch(workerReviewsStreamProvider).value ?? const [];
  final worker = ref.watch(currentWorkerProfileProvider).value;
  if (allReviews.isEmpty) {
    final r = worker?.rating ?? 0.0;
    final c = (worker?.ratingData?['count'] as num?)?.toInt() ?? 0;
    return (rating: r, totalCount: c);
  }
  final sum = allReviews.fold<double>(0.0, (acc, r) => acc + r.rating);
  final avg = double.parse((sum / allReviews.length).toStringAsFixed(1));
  return (rating: avg, totalCount: allReviews.length);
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
