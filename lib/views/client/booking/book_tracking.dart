import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/firebase/user_model.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/bids/worker_booking_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/book_tracking_provider.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart'
    show clientBookingsProvider;
import 'package:sahulatgher/views/widgets/booking_nav_widget/book_tracking.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/worker_detail_screen.dart';

final _trackingWorkerStreamProvider =
    StreamProvider.autoDispose.family<WorkerModel?, String>((ref, workerId) {
  if (workerId.isEmpty) return Stream.value(null);
  return ref.read(workerServiceProvider).workerStream(workerId);
});

final _trackingWorkerUserStreamProvider =
    StreamProvider.autoDispose.family<UserModel?, String>((ref, workerId) {
  if (workerId.isEmpty) return Stream.value(null);
  return ref.read(firestoreServiceProvider).userStream(workerId);
});

final _bookingEventPhotosProvider =
    Provider.autoDispose.family<List<String>, String>((ref, bookingId) {
  final events =
      ref.watch(bookingEventsStreamProvider(bookingId)).valueOrNull ?? const [];
  final urls = <String>[];
  for (final e in events) {
    final raw = e['photos'];
    if (raw is List) {
      for (final item in raw) {
        final u = item?.toString().trim() ?? '';
        if (u.isNotEmpty && !urls.contains(u)) {
          urls.add(u);
        }
      }
    }
  }
  return urls;
});

class _BookTrackingUiState {
  final bool isFreeCancelling;
  final bool isApproving;

  const _BookTrackingUiState({
    this.isFreeCancelling = false,
    this.isApproving = false,
  });

  _BookTrackingUiState copyWith({
    bool? isFreeCancelling,
    bool? isApproving,
  }) {
    return _BookTrackingUiState(
      isFreeCancelling: isFreeCancelling ?? this.isFreeCancelling,
      isApproving: isApproving ?? this.isApproving,
    );
  }
}

class _BookTrackingNotifier extends AutoDisposeNotifier<_BookTrackingUiState> {
  @override
  _BookTrackingUiState build() => const _BookTrackingUiState();

  void setFreeCancelling(bool value) =>
      state = state.copyWith(isFreeCancelling: value);
  void setApproving(bool value) => state = state.copyWith(isApproving: value);
}

final _bookTrackingUiProvider =
    NotifierProvider.autoDispose<_BookTrackingNotifier, _BookTrackingUiState>(
  _BookTrackingNotifier.new,
);

class BookTrackingScreen extends ConsumerStatefulWidget {
  final String? bookingId;

  const BookTrackingScreen({super.key, this.bookingId});

  @override
  ConsumerState<BookTrackingScreen> createState() => _BookTrackingScreenState();
}

class _BookTrackingScreenState extends ConsumerState<BookTrackingScreen> {
  Future<void> _approveAndRelease(BookingModel booking, bool isUrdu) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null || ref.read(_bookTrackingUiProvider).isApproving) return;
    ref.read(_bookTrackingUiProvider.notifier).setApproving(true);
    try {
      await ref.read(bookingServiceProvider).approveAndReleaseTransaction(
            bookingId: booking.id,
            clientId: user.uid,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'کام کی تصدیق ہو گئی اور ادائیگی جاری کر دی گئی!'
                : 'Work approved & payment released!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      final worker = (booking.workerId != null && booking.workerId!.isNotEmpty)
          ? ref.read(_trackingWorkerStreamProvider(booking.workerId!)).value
          : null;
      final workerUser = (booking.workerId != null &&
              booking.workerId!.isNotEmpty)
          ? ref.read(_trackingWorkerUserStreamProvider(booking.workerId!)).value
          : null;
      final photoUrl = worker?.photoUrl ?? workerUser?.photoUrl;

      var alreadyReviewed = false;
      try {
        final revSnap = await FirebaseFirestore.instance
            .collection('reviews')
            .doc('${booking.id}_client_to_worker')
            .get();
        alreadyReviewed = revSnap.exists;
      } catch (_) {}

      if (!mounted) return;
      if (alreadyReviewed) {
        Navigator.of(context, rootNavigator: true).pushNamed(
          AppRoutes.clientReceipt,
          arguments: booking.id,
        );
      } else {
        Navigator.of(context, rootNavigator: true).pushNamed(
          AppRoutes.clientReview,
          arguments: {
            'bookingId': booking.id,
            'workerId': booking.workerId ?? '',
            'workerName': booking.workerName ?? 'Sahulat Worker',
            'service': booking.service,
            'workerPhoto': photoUrl,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_bookTrackingUiProvider.notifier).setApproving(false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeArgs = ModalRoute.of(context)?.settings.arguments;
      final effectiveId =
          widget.bookingId ?? (routeArgs is String ? routeArgs : null);
      if (effectiveId != null && effectiveId.isNotEmpty) {
        ref.read(bookTrackingProvider.notifier).setBookingId(effectiveId);
      }
    });
  }

  int _stepFromStatus(String rawStatus) {
    switch (rawStatus) {
      case 'accepted':
      case 'confirmed':
        return 1;
      case 'onTheWay':
        return 2;
      case 'arrived':
        return 3;
      case 'inProgress':
        return 4;
      case 'completedByWorker':
      case 'approved':
      case 'paid':
      case 'completed':
        return 5;
      default:
        return 0;
    }
  }

  void _onChatWorker({
    required String name,
    String? workerId,
    String? bookingId,
    String? jobTitle,
  }) {
    Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.clientChat,
      arguments: {
        if (workerId != null && workerId.isNotEmpty) 'otherUserId': workerId,
        'otherName': name,
        if (bookingId != null && bookingId.isNotEmpty) 'bookingId': bookingId,
        if (jobTitle != null && jobTitle.isNotEmpty) 'jobTitle': jobTitle,
      },
    );
  }

  void _onHelpTap(String? bookingId) {
    Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.clientHelp,
      arguments: bookingId,
    );
  }

  void _onCancelOrReschedule(String? bookingId) {
    Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.clientBookingChange,
      arguments: bookingId,
    );
  }

  Future<void> _chooseAnotherWorker(BookingModel booking) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null || ref.read(_bookTrackingUiProvider).isFreeCancelling) {
      return;
    }
    ref.read(_bookTrackingUiProvider.notifier).setFreeCancelling(true);
    try {
      await ref.read(bookingServiceProvider).cancelBookingByClient(
            bookingId: booking.id,
            clientId: user.uid,
            reason: 'Chose another worker after 30 mins',
            freeTimeoutCancel: true,
          );
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushReplacementNamed(
        AppRoutes.clientElectrician,
        arguments: booking.service,
      );
    } finally {
      if (mounted) {
        ref.read(_bookTrackingUiProvider.notifier).setFreeCancelling(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final argId = widget.bookingId ??
        (routeArgs is String && routeArgs.trim().isNotEmpty
            ? routeArgs.trim()
            : '');
    final clientBookingsAsync = ref.watch(clientBookingsProvider);
    final clientBookings = clientBookingsAsync.value ?? const <BookingModel>[];
    final effectiveId = argId.isNotEmpty
        ? argId
        : (clientBookings
                .where((b) {
                  final raw = b.rawStatus;
                  return raw == 'accepted' ||
                      raw == 'confirmed' ||
                      raw == 'onTheWay' ||
                      raw == 'arrived' ||
                      raw == 'inProgress' ||
                      raw == 'completedByWorker' ||
                      raw == 'requested' ||
                      raw == 'pending';
                })
                .firstOrNull
                ?.id ??
            (clientBookings.isNotEmpty ? clientBookings.first.id : ''));
    final liveBookingAsync = effectiveId.isNotEmpty
        ? ref.watch(singleBookingStreamProvider(effectiveId))
        : const AsyncValue<BookingModel?>.data(null);
    final liveBooking = liveBookingAsync.value;

    final workerProfile = (liveBooking?.workerId != null &&
            liveBooking!.workerId!.isNotEmpty)
        ? ref.watch(_trackingWorkerStreamProvider(liveBooking.workerId!)).value
        : null;
    final workerUser =
        (liveBooking?.workerId != null && liveBooking!.workerId!.isNotEmpty)
            ? ref
                .watch(_trackingWorkerUserStreamProvider(liveBooking.workerId!))
                .value
            : null;

    final defaultAddr = ref.watch(defaultAddressProvider);
    final clientLatLng =
        (defaultAddr != null && defaultAddr.lat != 0 && defaultAddr.lng != 0)
            ? LatLng(defaultAddr.lat, defaultAddr.lng)
            : const LatLng(31.5204, 74.3587);
    final workerLatLng = (workerProfile?.lat != null &&
            workerProfile?.lng != null &&
            workerProfile!.lat != 0 &&
            workerProfile.lng != 0)
        ? LatLng(workerProfile.lat!, workerProfile.lng!)
        : clientLatLng;

    final resolvedWorkerName = (liveBooking?.workerName != null &&
            liveBooking!.workerName!.trim().isNotEmpty &&
            liveBooking.workerName!.trim().toLowerCase() != 'worker' &&
            liveBooking.workerName!.trim().toLowerCase() != 'sahulat worker')
        ? liveBooking.workerName!.trim()
        : (workerProfile != null && workerProfile.fullName.trim().isNotEmpty)
            ? workerProfile.fullName.trim()
            : (workerUser?.name != null && workerUser!.name!.trim().isNotEmpty)
                ? workerUser.name!.trim()
                : 'Sahulat Worker';

    final resolvedWorkerPhone = (liveBooking?.workerPhone != null &&
            liveBooking!.workerPhone!.trim().isNotEmpty)
        ? liveBooking.workerPhone!.trim()
        : (workerProfile != null && workerProfile.phone.trim().isNotEmpty)
            ? workerProfile.phone.trim()
            : (workerUser != null && workerUser.phone.trim().isNotEmpty)
                ? workerUser.phone.trim()
                : (liveBooking?.clientPhone ?? '');

    final resolvedRating = (workerProfile != null && workerProfile.rating > 0)
        ? workerProfile.rating.toStringAsFixed(1)
        : (liveBooking?.workerId != null ? '5.0' : '0.0');

    final tracking = liveBooking != null
        ? BookingTrackingModel(
            bookingId: liveBooking.id,
            workerName: resolvedWorkerName,
            workerCategory: liveBooking.service.isNotEmpty
                ? liveBooking.service
                : 'Service',
            workerUrduCategory:
                liveBooking.service.isNotEmpty ? liveBooking.service : 'سروس',
            workerRating: resolvedRating,
            workerPhone: resolvedWorkerPhone,
            workerImage: workerProfile?.photoUrl ?? workerUser?.photoUrl ?? '',
            estimatedTime: liveBooking.rawStatus == 'onTheWay'
                ? '15 mins'
                : (liveBooking.rawStatus == 'arrived'
                    ? 'Arrived'
                    : (liveBooking.rawStatus == 'inProgress'
                        ? 'In Progress'
                        : (liveBooking.rawStatus == 'completedByWorker'
                            ? 'Completed'
                            : '20 mins'))),
            customerLocation: clientLatLng,
            workerLocation: workerLatLng,
            currentStep: _stepFromStatus(liveBooking.rawStatus),
          )
        : const BookingTrackingModel(
            bookingId: '',
            workerName: '',
            workerCategory: '',
            workerUrduCategory: '',
            workerRating: '0.0',
            workerPhone: '',
            workerImage: '',
            workerLocation: LatLng(31.5204, 74.3587),
            customerLocation: LatLng(31.5204, 74.3587),
            currentStep: 0,
            estimatedTime: '20 mins',
          );

    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.horizontalPadding(context);

    final rawStatus = liveBooking?.rawStatus ?? 'requested';
    final isArrivedOrLater = rawStatus == 'arrived' ||
        rawStatus == 'inProgress' ||
        rawStatus == 'completedByWorker' ||
        rawStatus == 'approved' ||
        rawStatus == 'paid';

    final isDigitalUnpaidAfterAccept = liveBooking != null &&
        (rawStatus == 'accepted' ||
            rawStatus == 'confirmed' ||
            rawStatus == 'onTheWay' ||
            rawStatus == 'arrived' ||
            rawStatus == 'inProgress') &&
        (liveBooking.paymentMethod ?? 'cash') != 'cash' &&
        liveBooking.paymentStatus == 'unpaid';

    final isRejected = rawStatus == 'rejected';
    final isTimedOutRequested = liveBooking != null &&
        rawStatus == 'requested' &&
        liveBooking.createdAt != null &&
        DateTime.now().difference(liveBooking.createdAt!.toDate()).inMinutes >=
            30;

    final rawId =
        liveBooking != null ? liveBooking.id.replaceAll('#', '').trim() : '';
    final displayId = rawId.length > 8
        ? rawId.substring(0, 8).toUpperCase()
        : rawId.toUpperCase();
    final title = liveBooking != null && displayId.isNotEmpty
        ? (isUrdu ? 'بکنگ #$displayId' : 'Booking #$displayId')
        : (isUrdu ? 'بکنگ ٹریکنگ' : 'Booking Tracking');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back,
                color: Color(0xFF0F172A), size: 22),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_horiz, color: Color(0xFF0F172A)),
              onPressed: () {},
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: (effectiveId.isNotEmpty && liveBookingAsync.isLoading) ||
                      (argId.isEmpty && clientBookingsAsync.isLoading)
                  ? const Center(child: CircularProgressIndicator())
                  : liveBooking == null
                      ? Center(
                          child: Text(
                            isUrdu
                                ? 'ابھی کوئی فعال بکنگ موجود نہیں ہے'
                                : 'No active booking found',
                            style: const TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isDigitalUnpaidAfterAccept) ...[
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamed(
                                      AppRoutes.clientPayment,
                                      arguments: liveBooking.id,
                                    );
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppColors.orange),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.payment_rounded,
                                            color: AppColors.orange),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            isUrdu
                                                ? 'ادائیگی باقی ہے — ابھی ادائیگی کریں'
                                                : 'Payment Pending — Tap to pay now',
                                            style: const TextStyle(
                                              color: AppColors.navy,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right,
                                            color: AppColors.orange),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              if (isRejected) ...[
                                Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: Colors.red.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isUrdu
                                            ? 'ورکر نے بکنگ قبول نہیں کی'
                                            : 'Worker did not accept',
                                        style: TextStyle(
                                          color: Colors.red.shade800,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pushReplacementNamed(
                                            AppRoutes.clientElectrician,
                                            arguments:
                                                liveBooking.service.isNotEmpty
                                                    ? liveBooking.service
                                                    : 'Electrician',
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.navy,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: Text(isUrdu
                                            ? 'دوسرا کاریگر منتخب کریں'
                                            : 'Dusra worker chunen'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              TrackingEtaMapCard(
                                estimatedTime: tracking.estimatedTime,
                                clientLat:
                                    ref.watch(defaultAddressProvider)?.lat,
                                clientLng:
                                    ref.watch(defaultAddressProvider)?.lng,
                                workerLat: (liveBooking.workerId != null &&
                                        liveBooking.workerId!.isNotEmpty)
                                    ? ref
                                        .watch(_trackingWorkerStreamProvider(
                                            liveBooking.workerId!))
                                        .value
                                        ?.lat
                                    : null,
                                workerLng: (liveBooking.workerId != null &&
                                        liveBooking.workerId!.isNotEmpty)
                                    ? ref
                                        .watch(_trackingWorkerStreamProvider(
                                            liveBooking.workerId!))
                                        .value
                                        ?.lng
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TrackingWorkerCard(
                                tracking: tracking,
                                onChat: () => _onChatWorker(
                                  name: tracking.workerName,
                                  workerId: liveBooking.workerId,
                                  bookingId: liveBooking.id,
                                  jobTitle: liveBooking.serviceTitle,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TrackingJourneyCard(
                                currentStep: tracking.currentStep,
                                category: tracking.workerCategory,
                                urduCategory: tracking.workerUrduCategory,
                              ),
                              Builder(
                                builder: (context) {
                                  final events = ref
                                          .watch(bookingEventsStreamProvider(
                                              liveBooking.id))
                                          .valueOrNull ??
                                      const <Map<String, dynamic>>[];
                                  if (events.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  final timelineItems =
                                      List.generate(events.length, (i) {
                                    final e = events[i];
                                    final st = e['status'] as String? ?? '';
                                    final at = e['at'];
                                    var timeStr = 'Recent';
                                    if (at is Timestamp) {
                                      final dt = at.toDate();
                                      timeStr =
                                          '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
                                    }
                                    final rawLabel =
                                        (e['label'] as String? ?? st).trim();
                                    final (enLabel, urLabel) = switch (
                                        rawLabel.contains('Photo Uploaded') ||
                                                rawLabel.contains(
                                                    'تصویر منسلک کی گئی')
                                            ? '_photo'
                                            : st.trim()) {
                                      '_photo' => (
                                        'Photo Uploaded',
                                        'تصویر منسلک کی گئی',
                                      ),
                                      'requested' => (
                                        'Request Sent',
                                        'درخواست بھیجی گئی',
                                      ),
                                      'accepted' || 'confirmed' => (
                                        'Booking Accepted',
                                        'بکنگ منظور ہو گئی',
                                      ),
                                      'onTheWay' => (
                                        'On The Way',
                                        'پتے کے لیے روانہ',
                                      ),
                                      'arrived' => (
                                        'Arrived at Location',
                                        'پتے پر پہنچ گئے',
                                      ),
                                      'inProgress' => (
                                        'Work in Progress',
                                        'کام جاری ہے',
                                      ),
                                      'completedByWorker' => (
                                        'Completed by Worker',
                                        'کاریگر نے مکمل کیا',
                                      ),
                                      'paid' || 'approved' => (
                                        'Payment Released',
                                        'ادائیگی جاری ہو گئی',
                                      ),
                                      'cancelled' => (
                                        'Booking Cancelled',
                                        'بکنگ منسوخ ہو گئی',
                                      ),
                                      _ => (
                                        rawLabel.isNotEmpty ? rawLabel : st,
                                        rawLabel.isNotEmpty ? rawLabel : st,
                                      ),
                                    };
                                    final rawPhotos = e['photos'];
                                    final eventPhotos = rawPhotos is List
                                        ? rawPhotos
                                            .map((p) =>
                                                p?.toString().trim() ?? '')
                                            .where((u) => u.isNotEmpty)
                                            .toList()
                                        : const <String>[];
                                    return WorkerBookingTimelineModel(
                                      time: timeStr,
                                      label: enLabel,
                                      urduLabel: urLabel,
                                      hasConnector: i < events.length - 1,
                                      photos: eventPhotos,
                                    );
                                  });
                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(top: 12),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: WorkerBookingTimeline(
                                      items: timelineItems,
                                    ),
                                  );
                                },
                              ),
                              Builder(
                                builder: (context) {
                                  final completion = liveBooking.completion;
                                  final before =
                                      (completion?['beforePhotos'] as List?)
                                              ?.map((e) => e.toString())
                                              .where((u) => u.isNotEmpty)
                                              .toList() ??
                                          const <String>[];
                                  final after =
                                      (completion?['afterPhotos'] as List?)
                                              ?.map((e) => e.toString())
                                              .where((u) => u.isNotEmpty)
                                              .toList() ??
                                          const <String>[];
                                  final eventPhotos = ref.watch(
                                    _bookingEventPhotosProvider(liveBooking.id),
                                  );
                                  final allPhotos = <String>{
                                    ...before,
                                    ...after,
                                    ...eventPhotos,
                                  }.toList();
                                  final completionNotes =
                                      (completion?['notes'] as String?)
                                              ?.trim() ??
                                          '';

                                  if (allPhotos.isEmpty &&
                                      completionNotes.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(top: 12),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (allPhotos.isNotEmpty) ...[
                                          Text(
                                            isUrdu
                                                ? 'کاریگر کی اپلوڈ کردہ تصاویر'
                                                : 'Worker Uploaded Photos',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            height: 92,
                                            child: ListView.separated(
                                              scrollDirection: Axis.horizontal,
                                              itemCount: allPhotos.length,
                                              separatorBuilder: (_, __) =>
                                                  const SizedBox(width: 10),
                                              itemBuilder: (context, idx) {
                                                final url = allPhotos[idx];
                                                return GestureDetector(
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (ctx) => Dialog(
                                                        backgroundColor:
                                                            Colors.black,
                                                        insetPadding:
                                                            const EdgeInsets
                                                                .all(12),
                                                        child: Stack(
                                                          children: [
                                                            InteractiveViewer(
                                                              child:
                                                                  Image.network(
                                                                url,
                                                                fit: BoxFit
                                                                    .contain,
                                                              ),
                                                            ),
                                                            Positioned(
                                                              right: 8,
                                                              top: 8,
                                                              child: IconButton(
                                                                icon:
                                                                    const Icon(
                                                                  Icons.close,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                                onPressed: () =>
                                                                    Navigator
                                                                        .pop(
                                                                            ctx),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: Image.network(
                                                      url,
                                                      width: 92,
                                                      height: 92,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (_, __, ___) =>
                                                              Container(
                                                        width: 92,
                                                        height: 92,
                                                        color: const Color(
                                                            0xFFF1F5F9),
                                                        child: const Icon(
                                                          Icons
                                                              .broken_image_outlined,
                                                          color: AppColors
                                                              .textGrey,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                        if (completionNotes.isNotEmpty) ...[
                                          if (allPhotos.isNotEmpty)
                                            const SizedBox(height: 12),
                                          Text(
                                            isUrdu
                                                ? 'کام کی تفصیل'
                                                : 'Work Details',
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            completionNotes,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF475569),
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                              if (rawStatus == 'completedByWorker') ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.green, width: 1.5),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isUrdu
                                            ? 'کام مکمل — تصدیق اور ادائیگی کریں'
                                            : 'Work completed — Approve & Release Payment',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navy,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 46,
                                        child: ElevatedButton(
                                          onPressed: ref
                                                  .watch(
                                                      _bookTrackingUiProvider)
                                                  .isApproving
                                              ? null
                                              : () => _approveAndRelease(
                                                  liveBooking, isUrdu),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.green,
                                            foregroundColor: Colors.white,
                                          ),
                                          child: Text(
                                            ref
                                                    .watch(
                                                        _bookTrackingUiProvider)
                                                    .isApproving
                                                ? 'Processing...'
                                                : (isUrdu
                                                    ? 'منظور کریں اور ادائیگی جاری کریں (Rs ${liveBooking.amount.toInt()})'
                                                    : 'Approve & Release (Rs ${liveBooking.amount.toInt()})'),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (isTimedOutRequested) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: ref
                                            .watch(_bookTrackingUiProvider)
                                            .isFreeCancelling
                                        ? null
                                        : () =>
                                            _chooseAnotherWorker(liveBooking),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.orange,
                                      side: const BorderSide(
                                          color: AppColors.orange),
                                    ),
                                    child: Text(
                                      isUrdu
                                          ? '30 منٹ سے زیادہ ہو گئے — دوسرا کاریگر چنیں (مفت منسوخی)'
                                          : 'Choose another worker (Free cancel)',
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              if (!isArrivedOrLater)
                                TrackingActionButtons(
                                  onHelp: () => _onHelpTap(liveBooking.id),
                                  onCancel: () =>
                                      _onCancelOrReschedule(liveBooking.id),
                                )
                              else
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _onHelpTap(liveBooking.id),
                                        child: Text(isUrdu ? 'مدد' : 'Help'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pushNamed(
                                            AppRoutes.clientComplaint,
                                            arguments: liveBooking.id,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red.shade700,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: Text(isUrdu
                                            ? 'شکایت درج کریں'
                                            : 'File Dispute'),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }
}
