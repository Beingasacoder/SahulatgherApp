import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/bids_model.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';

final _liveWorkerDocProvider = StreamProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, workerId) {
  if (workerId.trim().isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('workers')
      .doc(workerId.trim())
      .snapshots()
      .map((s) => s.data());
});

final _liveBidDocProvider = StreamProvider.autoDispose
    .family<Map<String, dynamic>?, ({String jobId, String workerId})>(
        (ref, arg) {
  if (arg.jobId.trim().isEmpty || arg.workerId.trim().isEmpty) {
    return Stream.value(null);
  }
  return FirebaseFirestore.instance
      .collection('jobs')
      .doc(arg.jobId.trim())
      .collection('bids')
      .doc(arg.workerId.trim())
      .snapshots()
      .map((s) => s.data());
});

class BidDetailScreen extends ConsumerWidget {
  final String jobId;
  final String jobTitle;
  final String jobCategory;
  final String jobLocation;
  final String workerId;
  final AllBidModel bid;

  const BidDetailScreen({
    super.key,
    required this.jobId,
    required this.jobTitle,
    required this.jobCategory,
    required this.jobLocation,
    required this.workerId,
    required this.bid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.horizontalPadding(context);

    final workerData = ref.watch(_liveWorkerDocProvider(workerId)).value;
    final liveBidData = ref
        .watch(_liveBidDocProvider((jobId: jobId, workerId: workerId)))
        .value;

    final liveName = ((workerData?['fullName'] ??
                workerData?['name'] ??
                bid.name)
            .toString()
            .trim())
        .let((v) => v.isNotEmpty ? v : bid.name);
    final livePhoto = (workerData?['photoUrl'] ??
            workerData?['profilePicUrl'] ??
            bid.photoUrl)
        ?.toString()
        .trim();
    final ratingNum =
        (workerData?['ratingData'] is Map
                ? (workerData!['ratingData']['avg'] as num?)?.toDouble()
                : null) ??
            double.tryParse(bid.rating) ??
            0.0;
    final liveRating = ratingNum.toStringAsFixed(1);
    final liveJobs = ((workerData?['jobsCompleted'] ??
                workerData?['totalJobs']) as num?)
            ?.toInt()
            .toString() ??
        bid.jobs;

    final rawStatus =
        (liveBidData?['status'] ?? bid.status).toString().toLowerCase().trim();
    final isNew =
        rawStatus == 'pending' || rawStatus == 'new' || rawStatus == 'نئی';
    final isAccepted =
        rawStatus == 'accepted' || rawStatus == 'hired' || rawStatus == 'منظور';
    final isRejected = rawStatus == 'rejected' ||
        rawStatus == 'withdrawn' ||
        rawStatus == 'مسترد';

    final statusLabel = isAccepted
        ? (isUrdu ? 'منظور شدہ' : 'Accepted')
        : (isRejected
            ? (isUrdu ? 'مسترد شدہ' : 'Rejected')
            : (isUrdu ? 'نئی بولی' : 'New'));
    final statusColor = isAccepted
        ? AppColors.green
        : (isRejected ? Colors.red : AppColors.orange);

    final livePrice = (liveBidData?['price'] as num?)?.toInt() ??
        int.tryParse(bid.amount.replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
    final liveEta =
        (liveBidData?['etaLabel']?.toString().trim().isNotEmpty == true)
            ? liveBidData!['etaLabel'].toString().trim()
            : bid.time;
    final liveMsg =
        (liveBidData?['message']?.toString().trim().isNotEmpty == true)
            ? liveBidData!['message'].toString().trim()
            : bid.description;
    final livePortfolio = (liveBidData?['portfolio'] is List)
        ? (liveBidData!['portfolio'] as List)
            .map((e) => e.toString().trim())
            .where((u) => u.isNotEmpty)
            .toList()
        : bid.portfolio;

    void openWorkerProfile() {
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.clientWorkerDetail,
        arguments: ElectricianModel(
          workerId: workerId,
          name: liveName,
          initial: bid.initial,
          rating: liveRating,
          jobs: liveJobs,
          distance: '',
          price: '$livePrice',
          status: 'Available now',
          category: jobCategory,
          photoUrl: livePhoto,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isUrdu ? 'بولی کی تفصیلات' : 'Bid Details',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Worker Profile Card (Tappable -> Worker Profile)
                        InkWell(
                          onTap: openWorkerProfile,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: AppColors.navy,
                                  backgroundImage: (livePhoto != null &&
                                          livePhoto.isNotEmpty)
                                      ? NetworkImage(livePhoto)
                                      : null,
                                  child: (livePhoto == null || livePhoto.isEmpty)
                                      ? Text(
                                          bid.initial,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        liveName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navy,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '★ $liveRating · $liveJobs ${isUrdu ? 'کام' : 'Jobs'}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isUrdu
                                            ? 'پروفائل دیکھنے کے لیے ٹیپ کریں'
                                            : 'Tap to view worker profile',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.navy,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Bid Summary Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      jobTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0FDF4),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isUrdu
                                                ? 'بولی کی رقم'
                                                : 'Bid Amount',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textGrey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isUrdu
                                                ? '$livePrice روپے'
                                                : 'Rs $livePrice',
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isUrdu
                                                ? 'متوقع وقت'
                                                : 'Estimated Time',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textGrey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            liveEta,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (liveMsg.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Text(
                                  isUrdu ? 'کاریگر کا پیغام' : 'Proposal Message',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  liveMsg,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF475569),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                              if (livePortfolio.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                Text(
                                  isUrdu
                                      ? 'کام کے نمونے'
                                      : 'Portfolio Samples',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                NetworkPhotoGallery(
                                  urls: livePortfolio,
                                  itemSize: 84,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isNew)
                  Container(
                    padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    isUrdu
                                        ? 'بولی مسترد کریں؟'
                                        : 'Reject Bid?',
                                  ),
                                  content: Text(
                                    isUrdu
                                        ? 'کیا آپ $liveName کی بولی مسترد کرنا چاہتے ہیں؟'
                                        : 'Reject bid from $liveName?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child:
                                          Text(isUrdu ? 'نہیں' : 'Cancel'),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(ctx, true),
                                      child: Text(
                                        isUrdu ? 'مسترد کریں' : 'Reject',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && context.mounted) {
                                final uid = ref
                                    .read(firebaseUserProvider)
                                    .value
                                    ?.uid;
                                if (uid == null) return;
                                await ref.read(jobServiceProvider).rejectBid(
                                      jobId: jobId,
                                      workerId: workerId,
                                      clientId: uid,
                                    );
                                if (context.mounted) {
                                  Navigator.maybePop(context);
                                }
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              isUrdu ? 'مسترد کریں' : 'Reject',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(
                                AppRoutes.clientConfirmBooking,
                                arguments: ConfirmBookingModel(
                                  source: 'job',
                                  jobId: jobId,
                                  bidId: workerId,
                                  workerId: workerId,
                                  workerName: liveName,
                                  workerInitials: bid.initial,
                                  workerPhotoUrl: livePhoto,
                                  service: jobCategory,
                                  dateTime: liveEta,
                                  address: jobLocation,
                                  paymentMethod: isUrdu
                                      ? 'کام مکمل ہونے پر نقد (Cash)'
                                      : 'Cash on completion',
                                  serviceCharge: livePrice,
                                  platformFee: 50,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              isUrdu
                                  ? 'بولی قبول کریں'
                                  : 'Accept & Book',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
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

extension _StringLet on String {
  T let<T>(T Function(String) block) => block(this);
}
