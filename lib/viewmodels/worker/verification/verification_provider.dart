import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class WorkerVerificationState {
  final String status; // draft | submitted | inReview | approved | rejected
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final String? rejectReason;
  final int attempt;
  final bool isVerified;
  final Map<String, bool> badges;

  const WorkerVerificationState({
    this.status = 'draft',
    this.submittedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.rejectReason,
    this.attempt = 0,
    this.isVerified = false,
    this.badges = const {
      'cnicVerified': false,
      'policeVerified': false,
      'skillVerified': false,
    },
  });

  bool get isApproved => status == 'approved' || isVerified;
  bool get isSubmittedOrInReview => status == 'submitted' || status == 'inReview';
  bool get isRejected => status == 'rejected';
  bool get isDraft => status == 'draft';

  Duration get timeSinceSubmitted {
    if (submittedAt == null) return Duration.zero;
    return DateTime.now().difference(submittedAt!);
  }

  bool get isOver48Hours => timeSinceSubmitted.inHours >= 48;

  String formattedWaitTime({bool isUrdu = false}) {
    if (submittedAt == null) return '';
    final diff = timeSinceSubmitted;
    if (diff.inMinutes < 60) {
      final mins = diff.inMinutes.clamp(1, 60);
      return isUrdu ? '$mins منٹ پہلے' : '$mins mins ago';
    } else if (diff.inHours < 24) {
      return isUrdu ? '${diff.inHours} گھنٹے پہلے' : '${diff.inHours} hours ago';
    } else {
      final days = diff.inDays;
      return isUrdu ? '$days دن پہلے' : '$days days ago';
    }
  }
}

/// Stream provider for workers/{uid} verification details
final workerVerificationStateProvider =
    StreamProvider.autoDispose<WorkerVerificationState>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) {
    return Stream.value(const WorkerVerificationState());
  }

  final repo = ref.read(verificationRepositoryProvider);
  return repo.watchWorker(user.uid).map((doc) {
    if (!doc.exists) return const WorkerVerificationState();
    final data = doc.data() ?? {};
    final v = (data['verification'] as Map<String, dynamic>?) ?? {};
    final rawStatus = ((v['status'] as String?) ??
            (data['verificationStatus'] as String?) ??
            (data['status'] as String?) ??
            'draft')
        .toLowerCase();
    final submittedTimestamp = v['submittedAt'] as Timestamp?;
    final reviewedTimestamp = v['reviewedAt'] as Timestamp?;

    final badgesRaw = (data['badges'] as Map<String, dynamic>?) ?? {};
    final badges = <String, bool>{
      'cnicVerified': badgesRaw['cnicVerified'] == true,
      'policeVerified': badgesRaw['policeVerified'] == true,
      'skillVerified': badgesRaw['skillVerified'] == true,
    };

    final isVerif = data['isVerified'] == true ||
        data['isVerified'] == 'true' ||
        rawStatus == 'approved' ||
        rawStatus == 'verified';

    String? pickReason(dynamic val) {
      final s = val?.toString().trim();
      return (s != null && s.isNotEmpty) ? s : null;
    }

    final resolvedRejectReason = pickReason(v['rejectReason']) ??
        pickReason(v['rejectionReason']) ??
        pickReason(v['reason']) ??
        pickReason(data['rejectReason']) ??
        pickReason(data['rejectionReason']) ??
        pickReason(data['verificationRejectReason']);

    return WorkerVerificationState(
      status: rawStatus,
      submittedAt: submittedTimestamp?.toDate(),
      reviewedAt: reviewedTimestamp?.toDate(),
      reviewedBy: v['reviewedBy'] as String?,
      rejectReason: resolvedRejectReason,
      attempt: (v['attempt'] as num?)?.toInt() ?? 0,
      isVerified: isVerif,
      badges: badges,
    );
  });
});

/// Stream provider for workers/{uid}/documents collection
final workerDocumentsStreamProvider = StreamProvider.autoDispose<
    Map<String, Map<String, dynamic>>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) {
    return Stream.value({});
  }

  final repo = ref.read(verificationRepositoryProvider);
  return repo.watchDocuments(user.uid).map((snap) {
    final docs = <String, Map<String, dynamic>>{};
    for (final doc in snap.docs) {
      docs[doc.id] = doc.data();
    }
    return docs;
  });
});

/// Provider for 5 slots structured state
final verificationSlotsProvider =
    Provider.autoDispose<Map<String, Map<String, dynamic>?>>((ref) {
  final docs = ref.watch(workerDocumentsStreamProvider).value ?? {};
  return VerificationSlots.build(docs);
});

/// Provider for completed slots count out of 5
final completedSlotsCountProvider = Provider.autoDispose<int>((ref) {
  final slots = ref.watch(verificationSlotsProvider);
  return VerificationSlots.completed(slots);
});
