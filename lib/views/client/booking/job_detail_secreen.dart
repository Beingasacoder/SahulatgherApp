import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/bids_model.dart';
import 'package:sahulatgher/models/booking/job_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/client/booking/bid_detail_screen.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/job_detail.dart';

final _liveJobProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, id) {
  return ref.read(jobServiceProvider).watchJobMap(id);
});

final _liveJobBidsProvider = StreamProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, id) {
  return ref.read(jobServiceProvider).watchPendingBidsForJob(id, limit: 20);
});

final _clientLatestJobsProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.read(jobServiceProvider).clientJobs(user.uid);
});

class JobDetailsScreen extends ConsumerWidget {
  final String? jobId;

  const JobDetailsScreen({super.key, this.jobId});

  String _formatRelativeTime(dynamic ts, bool isUrdu) {
    if (ts is! Timestamp) return isUrdu ? 'ابھی' : 'Just now';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return isUrdu ? 'ابھی' : 'Just now';
    if (diff.inMinutes < 60) {
      return isUrdu ? '${diff.inMinutes} منٹ پہلے' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return isUrdu ? '${diff.inHours} گھنٹے پہلے' : '${diff.inHours}h ago';
    }
    return isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final argJobId = jobId ?? (routeArgs is String ? routeArgs : null);
    final clientJobsAsync = ref.watch(_clientLatestJobsProvider);
    final clientJobs = clientJobsAsync.value ?? const [];
    final effectiveJobId = (argJobId != null && argJobId.trim().isNotEmpty)
        ? argJobId.trim()
        : (clientJobs.isNotEmpty
            ? (clientJobs.first['id'] as String? ?? '')
            : '');

    final liveJobAsync = effectiveJobId.isNotEmpty
        ? ref.watch(_liveJobProvider(effectiveJobId))
        : const AsyncValue<Map<String, dynamic>?>.data(null);
    final liveJob = liveJobAsync.value;
    final rawStatus = ((liveJob?['status'] as String?) ?? 'open').toLowerCase();
    final isOpen = rawStatus == 'open' || rawStatus == 'pending';
    final displayStatus = isOpen
        ? 'Pending'
        : '${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}';

    final liveBids = (effectiveJobId.isNotEmpty && isOpen)
        ? (ref.watch(_liveJobBidsProvider(effectiveJobId)).value ?? const [])
        : const <Map<String, dynamic>>[];

    final bidsCount = liveJob != null
        ? ((liveJob['bidsCount'] as num?)?.toInt() ?? liveBids.length)
        : 0;

    final mappedBidEntries = liveBids.map((b) {
      final snap = b['workerSnapshot'] is Map
          ? b['workerSnapshot'] as Map
          : <String, dynamic>{};
      final rawName =
          (snap['fullName'] ?? snap['name'] ?? b['workerName'] ?? '')
              .toString()
              .trim();
      final name = rawName.isNotEmpty ? rawName : 'Worker';
      final parts = name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
      final init = parts.isEmpty
          ? 'W'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());
      final rating =
          ((snap['rating'] as num?)?.toDouble() ?? 4.8).toStringAsFixed(1);
      final jobsDone = (((snap['jobsDone'] ??
                      snap['totalJobs'] ??
                      snap['jobsCompleted']) as num?)
                  ?.toInt() ??
              0)
          .toString();
      final price = ((b['price'] as num?)?.toInt() ?? 0).toString();
      final eta = (b['etaLabel'] as String?) ?? 'Today';
      final photoUrl = (snap['photoUrl'] ?? snap['profilePicUrl']) as String?;
      final workerId =
          (b['workerId'] ?? snap['uid'] ?? b['id'] ?? '').toString();
      final message = (b['message'] as String?) ?? '';
      final portfolio = (b['portfolio'] as List?)
              ?.map((e) => e.toString().trim())
              .where((u) => u.isNotEmpty)
              .toList() ??
          const <String>[];

      final jobBid = JobBidModel(
        name: name,
        rating: rating,
        jobs: jobsDone,
        price: price,
        time: eta,
        photoUrl: photoUrl,
      );
      final allBid = AllBidModel(
        name: name,
        initial: init,
        rating: rating,
        jobs: jobsDone,
        amount: price,
        time: eta,
        description: message,
        photoUrl: photoUrl,
        portfolio: portfolio,
        status: (b['status'] ?? 'pending').toString(),
      );
      return (jobBid: jobBid, allBid: allBid, workerId: workerId);
    }).toList();

    final previewBids = mappedBidEntries.map((e) => e.jobBid).toList();
    final hasBooking = liveJob != null &&
        (liveJob['bookingId'] as String?)?.isNotEmpty == true;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navy),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          isUrdu ? 'کام کی تفصیلات' : 'Job Details',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: (clientJobsAsync.isLoading && effectiveJobId.isEmpty) ||
                    (effectiveJobId.isNotEmpty && liveJobAsync.isLoading)
                ? const Center(child: CircularProgressIndicator())
                : liveJob == null
                    ? Center(
                        child: Text(
                          isUrdu
                              ? 'ابھی کوئی جاب پوسٹ نہیں کی گئی'
                              : 'No job posted yet',
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.horizontalPadding(context),
                          vertical: 15,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JobInfoCard(
                              job: JobDetailsModel(
                                status: displayStatus,
                                postedTime: _formatRelativeTime(
                                    liveJob['createdAt'], isUrdu),
                                title: (liveJob['title'] as String?) ?? 'Job',
                                description:
                                    (liveJob['description'] as String?) ?? '',
                                budget: (liveJob['budget'] as String?) ??
                                    'Negotiable',
                                location: (liveJob['location'] ??
                                        liveJob['address'] ??
                                        'Lahore, Pakistan')
                                    .toString(),
                                bids: previewBids,
                                photos: (liveJob['photos'] as List?)
                                        ?.map((e) => e.toString().trim())
                                        .where((u) => u.isNotEmpty)
                                        .toList() ??
                                    const [],
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (effectiveJobId.isNotEmpty &&
                                isOpen &&
                                !hasBooking) ...[
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(isUrdu
                                            ? 'جاب بند کریں؟'
                                            : 'Close Job?'),
                                        content: Text(
                                          isUrdu
                                              ? 'کیا آپ یہ جاب بند کرنا چاہتے ہیں؟'
                                              : 'Are you sure you want to close this job?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: Text(
                                                isUrdu ? 'نہیں' : 'Cancel'),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red),
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: Text(
                                                isUrdu
                                                    ? 'بند کریں'
                                                    : 'Close Job',
                                                style: const TextStyle(
                                                    color: Colors.white)),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      await ref
                                          .read(jobServiceProvider)
                                          .closeJob(effectiveJobId);
                                    }
                                  },
                                  icon: const Icon(Icons.cancel_outlined,
                                      size: 18, color: Colors.red),
                                  label: Text(
                                    isUrdu ? 'جاب بند کریں' : 'Close Job',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                        color: Colors.red, width: 1.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                            JobBidsHeading(bidCount: bidsCount),
                            const SizedBox(height: 12),
                            if (mappedBidEntries.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  isUrdu
                                      ? 'ابھی کوئی زیر التواء بولی نہیں ہے'
                                      : 'No pending bids yet',
                                  style: const TextStyle(
                                      color: AppColors.textGrey),
                                ),
                              )
                            else
                              ...mappedBidEntries.map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: JobBidCard(
                                    bid: entry.jobBid,
                                    onTap: () {
                                      Navigator.of(context, rootNavigator: true)
                                          .push(
                                        MaterialPageRoute(
                                          builder: (_) => BidDetailScreen(
                                            jobId: effectiveJobId,
                                            jobTitle:
                                                (liveJob['title'] as String?) ??
                                                    'Job',
                                            jobCategory: (liveJob['categoryId'] ??
                                                    liveJob['category'] ??
                                                    'Service')
                                                .toString(),
                                            jobLocation: (liveJob['location'] ??
                                                    liveJob['address'] ??
                                                    'Your Address')
                                                .toString(),
                                            workerId: entry.workerId,
                                            bid: entry.allBid,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            const SizedBox(height: 12),
                            ViewAllBidsButton(
                              bidCount: bidsCount,
                              onTap: () {
                                Navigator.of(context, rootNavigator: true)
                                    .pushNamed(
                                  AppRoutes.clientAllBids,
                                  arguments: effectiveJobId,
                                );
                              },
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
