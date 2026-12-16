import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/bids/worker_booking_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/worker_detail_screen.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/chat_screen.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_job_compleat.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile/worker_rating_client.dart';

class _WorkerBookingTransitionNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setTransitioning(bool value) => state = value;
}

final _workerBookingTransitionProvider =
    NotifierProvider.autoDispose<_WorkerBookingTransitionNotifier, bool>(
  _WorkerBookingTransitionNotifier.new,
);

final _workerHasReviewedProvider =
    StreamProvider.autoDispose.family<bool, String>((ref, bookingId) {
  final id = bookingId.trim();
  if (id.isEmpty) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('reviews')
      .doc('${id}_worker_to_client')
      .snapshots()
      .map((snap) => snap.exists);
});

class WorkerBookingDetailScreen extends ConsumerStatefulWidget {
  final String? bookingId;

  const WorkerBookingDetailScreen({super.key, this.bookingId});

  @override
  ConsumerState<WorkerBookingDetailScreen> createState() =>
      _WorkerBookingDetailScreenState();
}

class _WorkerBookingDetailScreenState
    extends ConsumerState<WorkerBookingDetailScreen> {
  (String, String) _timelineLabelsForStatus(String st, String rawLabel) {
    final trimmed = rawLabel.trim();
    if (trimmed.contains('Photo Uploaded') ||
        trimmed.contains('تصویر منسلک کی گئی')) {
      return ('Photo Uploaded', 'تصویر منسلک کی گئی');
    }
    switch (st.trim()) {
      case 'requested':
        return ('Request Sent', 'درخواست بھیجی گئی');
      case 'accepted':
      case 'confirmed':
        return ('Booking Accepted', 'بکنگ منظور ہو گئی');
      case 'onTheWay':
        return ('On The Way', 'پتے کے لیے روانہ');
      case 'arrived':
        return ('Arrived at Location', 'پتے پر پہنچ گئے');
      case 'inProgress':
        return ('Work in Progress', 'کام جاری ہے');
      case 'completedByWorker':
        return ('Completed by Worker', 'کاریگر نے مکمل کیا');
      case 'paid':
      case 'approved':
        return ('Payment Released', 'ادائیگی جاری ہو گئی');
      case 'cancelled':
        return ('Booking Cancelled', 'بکنگ منسوخ ہو گئی');
      default:
        final clean = rawLabel.trim();
        return (clean.isNotEmpty ? clean : st, clean.isNotEmpty ? clean : st);
    }
  }

  List<WorkerBookingTimelineModel> _buildTimeline(
    String rawStatus,
    List<Map<String, dynamic>> events,
    bool isUrdu,
  ) {
    if (events.isNotEmpty) {
      return List.generate(events.length, (i) {
        final e = events[i];
        final st = e['status'] as String? ?? '';
        final at = e['at'];
        String timeStr = 'Recent';
        if (at != null && at.toString().contains('Timestamp')) {
          try {
            final dt = at.toDate();
            timeStr = '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
          } catch (_) {}
        }
        final rawLabel = e['label'] as String? ?? st;
        final (enLabel, urLabel) = _timelineLabelsForStatus(st, rawLabel);
        final rawPhotos = e['photos'];
        final eventPhotos = rawPhotos is List
            ? rawPhotos
                .map((p) => p?.toString().trim() ?? '')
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
    }

    // Default timeline if events empty
    return [
      WorkerBookingTimelineModel(
        time: '10:00 AM',
        label: 'Booking Accepted',
        urduLabel: 'بکنگ منظور ہو گئی',
        hasConnector: true,
      ),
      if (rawStatus == 'onTheWay' ||
          rawStatus == 'arrived' ||
          rawStatus == 'inProgress' ||
          rawStatus == 'completedByWorker')
        WorkerBookingTimelineModel(
          time: '10:15 AM',
          label: 'On The Way',
          urduLabel: 'پتے کے لیے روانہ',
          hasConnector: true,
        ),
      if (rawStatus == 'arrived' ||
          rawStatus == 'inProgress' ||
          rawStatus == 'completedByWorker')
        WorkerBookingTimelineModel(
          time: '10:35 AM',
          label: 'Arrived at Location',
          urduLabel: 'پتے پر پہنچ گئے',
          hasConnector: true,
        ),
      if (rawStatus == 'inProgress' || rawStatus == 'completedByWorker')
        WorkerBookingTimelineModel(
          time: '10:40 AM',
          label: 'Work in Progress',
          urduLabel: 'کام جاری ہے',
          hasConnector: true,
        ),
      if (rawStatus == 'completedByWorker')
        WorkerBookingTimelineModel(
          time: '11:45 AM',
          label: 'Completed by Worker',
          urduLabel: 'کاریگر نے مکمل کیا',
          hasConnector: false,
        ),
    ];
  }

  Future<void> _handlePrimaryAction(
    BuildContext context,
    String bookingId,
    String clientId,
    String rawStatus,
    int price,
    AppStrings strings,
  ) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    final bookingService = ref.read(bookingServiceProvider);

    if (rawStatus == 'requested' || rawStatus == 'pending') {
      ref
          .read(_workerBookingTransitionProvider.notifier)
          .setTransitioning(true);
      try {
        await bookingService.transitionStatus(
          bookingId: bookingId,
          newStatus: 'accepted',
          byUid: user.uid,
          label: 'Booking Accepted',
          clientId: clientId,
        );
      } finally {
        if (mounted)
          ref
              .read(_workerBookingTransitionProvider.notifier)
              .setTransitioning(false);
      }
    } else if (rawStatus == 'accepted' || rawStatus == 'confirmed') {
      ref
          .read(_workerBookingTransitionProvider.notifier)
          .setTransitioning(true);
      try {
        await bookingService.transitionStatus(
          bookingId: bookingId,
          newStatus: 'onTheWay',
          byUid: user.uid,
          label: 'On The Way',
          clientId: clientId,
        );
      } finally {
        if (mounted)
          ref
              .read(_workerBookingTransitionProvider.notifier)
              .setTransitioning(false);
      }
    } else if (rawStatus == 'onTheWay') {
      ref
          .read(_workerBookingTransitionProvider.notifier)
          .setTransitioning(true);
      try {
        await bookingService.transitionStatus(
          bookingId: bookingId,
          newStatus: 'arrived',
          byUid: user.uid,
          label: 'Arrived at Location',
          clientId: clientId,
        );
      } finally {
        if (mounted)
          ref
              .read(_workerBookingTransitionProvider.notifier)
              .setTransitioning(false);
      }
    } else if (rawStatus == 'arrived') {
      ref
          .read(_workerBookingTransitionProvider.notifier)
          .setTransitioning(true);
      try {
        await bookingService.transitionStatus(
          bookingId: bookingId,
          newStatus: 'inProgress',
          byUid: user.uid,
          label: 'Work in Progress',
          clientId: clientId,
        );
      } finally {
        if (mounted)
          ref
              .read(_workerBookingTransitionProvider.notifier)
              .setTransitioning(false);
      }
    } else if (rawStatus == 'inProgress') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WorkerKaamMukammalScreen(
            bookingId: bookingId,
            clientId: clientId,
            agreedPrice: price,
          ),
        ),
      );
    } else if (rawStatus == 'completedByWorker') {
      final alreadyReviewed =
          ref.read(_workerHasReviewedProvider(bookingId)).valueOrNull ?? false;
      if (alreadyReviewed) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WorkerRateClientScreen(
            bookingId: bookingId,
            clientId: clientId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    if (widget.bookingId == null || widget.bookingId!.trim().isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Text(
              isUrdu ? 'بکنگ دستیاب نہیں ہے' : 'Booking not found',
              style: const TextStyle(color: AppColors.textGrey),
            ),
          ),
        ),
      );
    }

    final bookingAsync =
        ref.watch(singleBookingStreamProvider(widget.bookingId!));
    final eventsAsync =
        ref.watch(bookingEventsStreamProvider(widget.bookingId!));

    return bookingAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.green),
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text('Error: $err'),
        ),
      ),
      data: (bookingData) {
        if (bookingData == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Text(isUrdu ? 'بکنگ نہیں ملی' : 'Booking not found'),
            ),
          );
        }

        final events = eventsAsync.value ?? [];
        final timelineItems =
            _buildTimeline(bookingData.rawStatus, events, isUrdu);
        final priceInt = bookingData.serviceCharge ??
            bookingData.totalPrice ??
            bookingData.amount.toInt();

        final displayNumber = (bookingData.number != null &&
                bookingData.number!.trim().isNotEmpty)
            ? bookingData.number!.trim()
            : bookingData.id;

        final detailModel = WorkerBookingDetailModel(
          bookingId: displayNumber,
          customerName:
              bookingData.clientName ?? (isUrdu ? 'کلائنٹ' : 'Customer'),
          urduCustomerName: bookingData.clientName,
          customerPhone: bookingData.clientPhone ?? '0300-1234567',
          location: bookingData.address.isNotEmpty
              ? bookingData.address
              : 'DHA Phase 5, Lahore',
          urduLocation: bookingData.address,
          service: bookingData.serviceTitle.isNotEmpty
              ? bookingData.serviceTitle
              : (bookingData.service.isNotEmpty
                  ? bookingData.service
                  : 'General Service'),
          scheduledTime:
              '${bookingData.date} ${bookingData.time}'.trim().isNotEmpty
                  ? '${bookingData.date} · ${bookingData.time}'
                  : 'Today · Immediate',
          agreedPrice: isUrdu ? '$priceInt روپے' : 'Rs $priceInt',
          timeline: timelineItems,
        );

        String btnLabel = isUrdu ? 'روانہ ہو جائیں' : 'On The Way';
        if (bookingData.rawStatus == 'requested' ||
            bookingData.rawStatus == 'pending') {
          btnLabel = isUrdu ? 'بکنگ قبول کریں' : 'Accept Booking';
        } else if (bookingData.rawStatus == 'onTheWay') {
          btnLabel = isUrdu ? 'پہنچ گیا ہوں' : 'Mark as Arrived';
        } else if (bookingData.rawStatus == 'arrived') {
          btnLabel = isUrdu ? 'کام شروع کریں' : 'Start Job';
        } else if (bookingData.rawStatus == 'inProgress') {
          btnLabel = isUrdu ? 'کام مکمل کریں' : 'Complete Job';
        } else if (bookingData.rawStatus == 'completedByWorker') {
          final hasReviewed = ref
                  .watch(_workerHasReviewedProvider(bookingData.id))
                  .valueOrNull ??
              false;
          btnLabel = hasReviewed
              ? (isUrdu ? 'ریٹنگ دی جا چکی ہے' : 'Client Rated')
              : (isUrdu ? 'کلائنٹ کو ریٹنگ دیں' : 'Rate Client');
        } else if (bookingData.rawStatus == 'approved' ||
            bookingData.rawStatus == 'paid') {
          btnLabel = isUrdu ? 'کام مکمل شدہ' : 'Job Completed';
        }

        return _buildScaffold(
          context: context,
          booking: detailModel,
          bookingData: bookingData,
          maxWidth: maxWidth,
          horizontalPadding: horizontalPadding,
          strings: strings,
          isUrdu: isUrdu,
          primaryButtonText: btnLabel,
          isLoading: ref.watch(_workerBookingTransitionProvider),
          onPrimary: () => _handlePrimaryAction(
            context,
            bookingData.id,
            bookingData.clientId,
            bookingData.rawStatus,
            priceInt,
            strings,
          ),
          onUploadPhoto: () async {
            final file = await ImagePickerHelper.pickImageWithDialog(context);
            if (file != null && context.mounted) {
              final user = ref.read(firebaseUserProvider).value;
              if (user != null) {
                final storage = ref.read(storageServiceProvider);
                final res = await storage.uploadToCloudinaryWithResult(
                  File(file.path),
                  folder: 'bookings/completion',
                );
                if (res.url.trim().isEmpty) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isUrdu
                              ? 'تصویر اپ لوڈ نہیں ہو سکی، دوبارہ کوشش کریں۔'
                              : 'Could not upload photo. Please try again.',
                        ),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                  }
                  return;
                }
                await ref.read(bookingServiceProvider).transitionStatus(
                      bookingId: bookingData.id,
                      newStatus: bookingData.rawStatus,
                      byUid: user.uid,
                      label: 'تصویر منسلک کی گئی (Photo Uploaded)',
                      photos: [res.url],
                      clientId: bookingData.clientId,
                    );
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isUrdu
                          ? 'کام کی تصویر کامیابی سے منسلک ہو گئی!'
                          : 'Work photo uploaded successfully!',
                    ),
                    backgroundColor: AppColors.green,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  Widget _buildScaffold({
    required BuildContext context,
    required WorkerBookingDetailModel booking,
    BookingModel? bookingData,
    required double maxWidth,
    required double horizontalPadding,
    required AppStrings strings,
    required bool isUrdu,
    required String primaryButtonText,
    required VoidCallback onPrimary,
    VoidCallback? onUploadPhoto,
    bool isLoading = false,
  }) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: WorkerBookingHeader(
                      bookingId: booking.bookingId,
                      onBack: () => Navigator.maybePop(context),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [
                        WorkerBookingCustomerCard(
                          booking: booking,
                          onChat: () async {
                            final myUid =
                                ref.read(firebaseUserProvider).value?.uid ??
                                    bookingData?.workerId ??
                                    '';
                            final clientId = bookingData?.clientId ?? '';
                            final bId = bookingData?.id ?? booking.bookingId;

                            if (clientId.isNotEmpty && myUid.isNotEmpty) {
                              final chatSvc = ref.read(chatServiceProvider);
                              final cId = await chatSvc.getOrCreateChatRoom(
                                myUid,
                                clientId,
                                bookingId: bId,
                                otherName: booking.customerName,
                                myName: bookingData?.workerName,
                                jobTitle: booking.service,
                                myRole: 'worker',
                                otherRole: 'client',
                              );

                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WorkerChatDetailScreen(
                                    chatId: cId,
                                    otherUserId: clientId,
                                    bookingId: bId,
                                    clientName: booking.customerName,
                                    jobTitle: booking.service,
                                  ),
                                ),
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WorkerChatDetailScreen(
                                    bookingId: bId,
                                    clientName: booking.customerName,
                                    jobTitle: booking.service,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        WorkerBookingInfoCard(booking: booking),
                        const SizedBox(height: 22),
                        WorkerBookingTimeline(items: booking.timeline),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: 16,
                      top: 8,
                    ),
                    child: (bookingData?.rawStatus == 'completedByWorker' ||
                            bookingData?.rawStatus == 'approved' ||
                            bookingData?.rawStatus == 'paid')
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFBBF7D0),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: AppColors.green,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      bookingData?.rawStatus ==
                                              'completedByWorker'
                                          ? (isUrdu
                                              ? 'کام مکمل ہو گیا — کلائنٹ کی تصدیق جاری ہے'
                                              : 'Job Completed • Awaiting Client Approval')
                                          : (isUrdu
                                              ? 'کام مکمل ہو چکا ہے'
                                              : 'Job Completed'),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.maybePop(context),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isUrdu
                                        ? 'میری بڈز پر واپس جائیں'
                                        : 'Back to My Bids',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.navy,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : WorkerBookingBottomActions(
                            onUploadPhoto: onUploadPhoto ?? () {},
                            onMarkArrived: onPrimary,
                            primaryButtonText: primaryButtonText,
                            isLoading: isLoading,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
