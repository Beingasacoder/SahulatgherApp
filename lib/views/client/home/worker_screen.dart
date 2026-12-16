import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/saved_workers_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/firebase/saved_worker_model.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';
import 'package:sahulatgher/views/widgets/worker_detail_widget.dart';

final _liveWorkerStreamProvider = StreamProvider.autoDispose
    .family<WorkerModel?, String>((ref, workerId) {
  final id = workerId.trim();
  if (id.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('workers')
      .doc(id)
      .snapshots()
      .map((snap) =>
          (snap.exists && snap.data() != null)
              ? WorkerModel.fromFirestore(snap)
              : null);
});

final _liveWorkerReviewsProvider = StreamProvider.autoDispose
    .family<List<Map<String, dynamic>>, ({String workerId, int limit})>(
        (ref, arg) {
  final id = arg.workerId.trim();
  if (id.isEmpty) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('reviews')
      .where('toUid', isEqualTo: id)
      .snapshots()
      .map((snap) {
    final list = snap.docs
        .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
        .where((r) {
          final dir = (r['direction'] ?? '').toString().trim();
          return dir.isEmpty || dir == 'client_to_worker';
        })
        .toList();
    list.sort((a, b) {
      final aTs = a['createdAt'];
      final bTs = b['createdAt'];
      final aMs = aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
      final bMs = bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
      return bMs.compareTo(aMs);
    });
    return list.take(arg.limit).toList();
  });
});

class _WorkerDetailUiState {
  final bool isSavingToggle;
  final int reviewsLimit;

  const _WorkerDetailUiState({
    this.isSavingToggle = false,
    this.reviewsLimit = 10,
  });

  _WorkerDetailUiState copyWith({
    bool? isSavingToggle,
    int? reviewsLimit,
  }) {
    return _WorkerDetailUiState(
      isSavingToggle: isSavingToggle ?? this.isSavingToggle,
      reviewsLimit: reviewsLimit ?? this.reviewsLimit,
    );
  }
}

class _WorkerDetailNotifier extends AutoDisposeNotifier<_WorkerDetailUiState> {
  @override
  _WorkerDetailUiState build() => const _WorkerDetailUiState();

  void loadMoreReviews() =>
      state = state.copyWith(reviewsLimit: state.reviewsLimit + 10);

  void setSavingToggle(bool value) =>
      state = state.copyWith(isSavingToggle: value);
}

final _workerDetailStateProvider =
    NotifierProvider.autoDispose<_WorkerDetailNotifier, _WorkerDetailUiState>(
  _WorkerDetailNotifier.new,
);

class WorkerDetailScreen extends ConsumerStatefulWidget {
  final WorkerDetailModel? worker;
  final bool hideActions;

  const WorkerDetailScreen({
    super.key,
    this.worker,
    this.hideActions = false,
  });

  @override
  ConsumerState<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends ConsumerState<WorkerDetailScreen> {
  WorkerDetailModel? _resolveActiveWorker() {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (widget.worker != null) return widget.worker!;
    if (routeArgs is WorkerDetailModel) return routeArgs;
    if (routeArgs is Map && routeArgs['worker'] is WorkerDetailModel) {
      return routeArgs['worker'] as WorkerDetailModel;
    }
    if (routeArgs is ElectricianModel) {
      return WorkerDetailModel.fromElectrician(routeArgs);
    }
    return null;
  }

  bool _shouldHideActions() {
    if (widget.hideActions) return true;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    return routeArgs is Map && routeArgs['hideActions'] == true;
  }

  Future<void> _toggleSave(
    WorkerDetailModel activeWorker,
    WorkerModel? liveWorker,
  ) async {
    final wId = activeWorker.workerId;
    final user = ref.read(firebaseUserProvider).value;
    final uiState = ref.read(_workerDetailStateProvider);
    if (wId == null ||
        wId.isEmpty ||
        user == null ||
        uiState.isSavingToggle) {
      return;
    }

    ref.read(_workerDetailStateProvider.notifier).setSavingToggle(true);
    try {
      final fee =
          int.tryParse(activeWorker.price.replaceAll(RegExp(r'[^0-9]'), '')) ??
              0;
      final saved =
          await ref.read(savedWorkersServiceProvider).toggleSaveWorker(
                user.uid,
                SavedWorkerModel(
                  workerId: wId,
                  name: activeWorker.name,
                  photoUrl: liveWorker?.photoUrl ?? activeWorker.photoUrl,
                  categoryName: activeWorker.profession,
                  rating: double.tryParse(activeWorker.rating) ?? 0.0,
                  visitFee: fee,
                ),
              );
      if (mounted) {
        final isUrdu = ref.read(appStringsProvider).isUrdu;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            backgroundColor: saved ? AppColors.green : AppColors.navy,
            content: Text(
              saved
                  ? (isUrdu
                      ? 'کاریگر کو پسندیدہ میں شامل کر دیا گیا'
                      : 'Added to favorite workers')
                  : (isUrdu
                      ? 'کاریگر کو پسندیدہ سے ہٹا دیا گیا'
                      : 'Removed from favorite workers'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_workerDetailStateProvider.notifier).setSavingToggle(false);
      }
    }
  }

  String _getInitials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _formatReviewDate(Timestamp? ts, bool isUrdu) {
    if (ts == null) return isUrdu ? 'حالیہ' : 'Recent';
    final dt = ts.toDate();
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return isUrdu ? 'آج' : 'Today';
    } else if (diff.inDays == 1) {
      return isUrdu ? 'کل' : 'Yesterday';
    } else if (diff.inDays < 30) {
      return isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays} days ago';
    } else {
      const enMonths = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      const urMonths = [
        'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون',
        'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر'
      ];
      final mIdx = dt.month - 1;
      return isUrdu
          ? '${dt.day} ${urMonths[mIdx]} ${dt.year}'
          : '${dt.day} ${enMonths[mIdx]} ${dt.year}';
    }
  }

  String _localizeProfession(String profession, bool isUrdu) {
    if (!isUrdu) {
      if (profession.toLowerCase().contains('electrician')) return 'Electrician';
      if (profession.toLowerCase().contains('plumber')) return 'Plumber';
      if (profession.toLowerCase().contains('carpenter')) return 'Carpenter';
      if (profession.toLowerCase().contains('painter')) return 'Painter';
      if (profession.toLowerCase().contains('ac')) return 'AC Technician';
      if (profession.toLowerCase().contains('clean')) return 'Cleaning Service';
      if (profession.toLowerCase().contains('mason') || profession.toLowerCase().contains('mistri')) return 'Mason';
      return profession;
    }
    final p = profession.toLowerCase();
    if (p.contains('electrician') || p.contains('bijli')) return 'بجلی مستری (الیکٹریشن)';
    if (p.contains('plumber') || p.contains('nal')) return 'پلمبر (نل کا کام)';
    if (p.contains('carpenter') || p.contains('wood') || p.contains('barhai')) return 'بڑھئی (کارپینٹر)';
    if (p.contains('paint') || p.contains('rang')) return 'رنگ ساز (پینٹر)';
    if (p.contains('ac')) return 'اے سی سروس و مرمت';
    if (p.contains('clean') || p.contains('safai')) return 'صفائی سروس';
    if (p.contains('mason') || p.contains('mistri')) return 'راج مستری';
    return profession;
  }

  List<String> _localizeBadges(List<String> badges, bool isUrdu) {
    if (!isUrdu) return badges;
    return badges.map((b) {
      final bl = b.toLowerCase();
      if (bl.contains('cnic')) return 'شناختی کارڈ تصدیق شدہ';
      if (bl.contains('police')) return 'پولیس تصدیق شدہ';
      if (bl.contains('skill')) return 'مہارت کی تصدیق';
      return b;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.horizontalPadding(context);
    final uiState = ref.watch(_workerDetailStateProvider);

    final resolved = _resolveActiveWorker();
    if (resolved == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Text(
            isUrdu ? 'کاریگر کی پروفائل دستیاب نہیں ہے' : 'Worker profile not found',
            style: const TextStyle(color: AppColors.textGrey),
          ),
        ),
      );
    }

    final wId = resolved.workerId?.trim() ?? '';
    final liveWorker = wId.isNotEmpty
        ? ref.watch(_liveWorkerStreamProvider(wId)).valueOrNull
        : null;
    final liveReviewsAsync = wId.isNotEmpty
        ? ref.watch(_liveWorkerReviewsProvider(
            (workerId: wId, limit: uiState.reviewsLimit),
          ))
        : null;
    final reviews = liveReviewsAsync?.valueOrNull ?? const <Map<String, dynamic>>[];
    final hasMoreReviews = reviews.length >= uiState.reviewsLimit;
    final savedWorkers =
        ref.watch(savedWorkersStreamProvider).valueOrNull ?? const [];
    final isSaved =
        wId.isNotEmpty && savedWorkers.any((sw) => sw.workerId == wId);

    var activeWorker = resolved;
    if (liveWorker != null) {
      final lw = liveWorker;
      final fee = lw.visitFee > 0
          ? lw.visitFee.toInt()
          : (lw.dailyRate > 0
              ? lw.dailyRate.toInt()
              : ((lw.monthlyRate ?? 0) > 0 ? lw.monthlyRate!.toInt() : 0));
      final rCount = (lw.ratingData?['count'] as num?)?.toInt() ?? 0;
      final rawProf = lw.categoryIds.isNotEmpty
          ? lw.categoryIds.join(' · ')
          : (lw.primaryCategoryId.isNotEmpty
              ? lw.primaryCategoryId
              : activeWorker.profession);

      activeWorker = WorkerDetailModel(
        workerId: lw.uid,
        name: lw.fullName.isNotEmpty ? lw.fullName : activeWorker.name,
        initials: activeWorker.initials,
        profession: _localizeProfession(rawProf, isUrdu),
        rating: lw.rating > 0 ? lw.rating.toStringAsFixed(1) : '0.0',
        totalReviews: '$rCount',
        experience: '${lw.experienceYears} yrs',
        completedJobs: '${lw.jobsCompleted}',
        price: '$fee',
        photoUrl: lw.photoUrl ?? activeWorker.photoUrl,
        verificationBadges: _localizeBadges([
          if ((lw.badges?['cnicVerified'] as bool?) ?? lw.isVerified)
            'CNIC Verified',
          if ((lw.badges?['policeVerified'] as bool?) ?? lw.isVerified)
            'Police Certified',
          if (lw.badges?['skillVerified'] == true) 'Skill Verified',
        ], isUrdu),
        review: activeWorker.review,
      );
    } else {
      activeWorker = WorkerDetailModel(
        workerId: activeWorker.workerId,
        name: activeWorker.name,
        initials: activeWorker.initials,
        profession: _localizeProfession(activeWorker.profession, isUrdu),
        rating: activeWorker.rating,
        totalReviews: activeWorker.totalReviews,
        experience: activeWorker.experience,
        completedJobs: activeWorker.completedJobs,
        price: activeWorker.price,
        photoUrl: activeWorker.photoUrl,
        verificationBadges:
            _localizeBadges(activeWorker.verificationBadges, isUrdu),
        review: activeWorker.review,
      );
    }

    final isWorkerAvailableForBooking = liveWorker == null ||
        (liveWorker.isVerified ||
            liveWorker.verificationStatus == 'approved');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WorkerProfileHeader(
                          worker: activeWorker,
                          onBack: () => Navigator.pop(context),
                          onShare: () {},
                          isSaved: isSaved,
                          onToggleSave: activeWorker.workerId != null
                              ? () => _toggleSave(activeWorker, liveWorker)
                              : null,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: 20,
                          ),
                          child: WorkerStats(worker: activeWorker),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: WorkerPriceCard(
                            price: activeWorker.price,
                          ),
                        ),
                        if ((liveWorker?.portfolio ?? const [])
                            .any((item) =>
                                (item['url'] ?? item['imageUrl'] ?? '')
                                    .toString()
                                    .trim()
                                    .isNotEmpty)) ...[
                          const SizedBox(height: 24),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            child: Text(
                              isUrdu ? 'کام کا پورٹ فولیو' : 'Work Portfolio',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            child: NetworkPhotoGallery(
                              urls: (liveWorker?.portfolio ?? const [])
                                  .map((item) =>
                                      (item['url'] ?? item['imageUrl'] ?? '')
                                          .toString()
                                          .trim())
                                  .where((u) => u.isNotEmpty)
                                  .toList(),
                              itemSize: 92,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Text(
                            strings.customerReviews,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        if (reviews.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            child: Text(
                              isUrdu
                                  ? 'ابھی کوئی کسٹمر ریویو نہیں ہے'
                                  : 'No customer reviews yet',
                              style: const TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 13.5,
                              ),
                            ),
                          )
                        else ...[
                          ...reviews.map((r) {
                            final rawName = (r['customerName'] ??
                                    r['clientName'] ??
                                    r['userName'] ??
                                    r['name'])
                                ?.toString()
                                .trim();
                            final customerName = (rawName != null &&
                                    rawName.isNotEmpty &&
                                    rawName.toLowerCase() != 'verified client')
                                ? rawName
                                : (isUrdu ? 'کلائنٹ' : 'Client');
                            final initials = _getInitials(customerName);
                            final comment =
                                (r['text'] as String?)?.trim() ?? '';
                            final rating =
                                (r['rating'] as num?)?.toStringAsFixed(1) ??
                                    '0.0';
                            final ts = r['createdAt'] as Timestamp?;
                            final dateStr = _formatReviewDate(ts, isUrdu);

                            return Padding(
                              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
                              child: WorkerReviewCard(
                                review: WorkerReviewModel(
                                  customerName: customerName,
                                  initials: initials,
                                  rating: rating,
                                  date: dateStr,
                                  comment: comment,
                                  isUrdu: isUrdu,
                                ),
                              ),
                            );
                          }),
                          if (hasMoreReviews && activeWorker.workerId != null)
                            Center(
                              child: TextButton(
                                onPressed: liveReviewsAsync?.isLoading == true
                                    ? null
                                    : () => ref
                                        .read(_workerDetailStateProvider
                                            .notifier)
                                        .loadMoreReviews(),
                                child: Text(
                                  liveReviewsAsync?.isLoading == true
                                      ? (isUrdu
                                          ? 'لوڈ ہو رہا ہے...'
                                          : 'Loading...')
                                      : (isUrdu ? 'مزید دیکھیں' : 'Load more'),
                                  style:
                                      const TextStyle(color: AppColors.orange),
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                if (!_shouldHideActions())
                  Container(
                    padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: !isWorkerAvailableForBooking
                        ? Container(
                            width: double.infinity,
                            height: Responsive.buttonHeight(context),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isUrdu
                                  ? 'ورکر فی الحال دستیاب نہیں ہے'
                                  : 'Worker is not available',
                              style: const TextStyle(
                                color: AppColors.textGrey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientChat,
                                    arguments: {
                                      'otherUserId': activeWorker.workerId,
                                      'otherName': activeWorker.name,
                                    },
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(
                                      52, Responsive.buttonHeight(context)),
                                  side: const BorderSide(color: AppColors.navy),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: Responsive.buttonHeight(context),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pushNamed(
                                        AppRoutes.clientConfirmBooking,
                                        arguments: ConfirmBookingModel(
                                          workerId: activeWorker.workerId,
                                          workerName: activeWorker.name,
                                          workerInitials: activeWorker.initials,
                                          workerPhotoUrl: activeWorker.photoUrl,
                                          service: activeWorker.profession,
                                          dateTime: strings.isUrdu
                                              ? 'آج · فوری دستیاب'
                                              : 'Today · Available Now',
                                          address: strings.isUrdu
                                              ? 'آپ کا پتہ'
                                              : 'Your Address',
                                          paymentMethod: strings.isUrdu
                                              ? 'کام مکمل ہونے پر نقد (Cash)'
                                              : 'Cash on completion',
                                          serviceCharge: int.tryParse(
                                                  activeWorker.price.replaceAll(
                                                      RegExp(r'[^0-9]'), '')) ??
                                              0,
                                          platformFee: 50,
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.green,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      strings.bookNow,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
