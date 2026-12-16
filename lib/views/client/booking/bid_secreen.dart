import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/bids_model.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/client/booking/bid_detail_screen.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/all_bids.dart';

final _compareJobBidsProvider = StreamProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, id) {
  return ref.read(jobServiceProvider).watchPendingBidsForJob(id, limit: 20);
});

final _compareJobDocProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, id) {
  return ref.read(jobServiceProvider).watchJobMap(id);
});

final _compareLatestClientJobsProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.read(jobServiceProvider).clientJobs(user.uid);
});

class _AllBidsSortNotifier extends AutoDisposeNotifier<String> {
  @override
  String build() => 'price';

  void setSort(String value) => state = value;
}

final _allBidsSortProvider =
    NotifierProvider.autoDispose<_AllBidsSortNotifier, String>(
  _AllBidsSortNotifier.new,
);

class AllBidsScreen extends ConsumerWidget {
  const AllBidsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortBy = ref.watch(_allBidsSortProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final argJobId = routeArgs is String ? routeArgs.trim() : '';
    final clientJobs =
        ref.watch(_compareLatestClientJobsProvider).value ?? const [];
    final jobId = argJobId.isNotEmpty
        ? argJobId
        : (clientJobs.isNotEmpty
            ? (clientJobs.first['id'] as String? ?? '')
            : '');
    final jobDoc = jobId.isNotEmpty
        ? ref.watch(_compareJobDocProvider(jobId)).value
        : null;
    final rawBidsAsync = jobId.isNotEmpty
        ? ref.watch(_compareJobBidsProvider(jobId))
        : const AsyncValue<List<Map<String, dynamic>>>.data([]);
    final rawBids = rawBidsAsync.value ?? const <Map<String, dynamic>>[];

    final sortedRaw = List<Map<String, dynamic>>.from(rawBids);
    if (sortBy == 'rating') {
      sortedRaw.sort((a, b) {
        final ra =
            ((a['workerSnapshot'] as Map?)?['rating'] as num?)?.toDouble() ??
                0.0;
        final rb =
            ((b['workerSnapshot'] as Map?)?['rating'] as num?)?.toDouble() ??
                0.0;
        return rb.compareTo(ra);
      });
    } else if (sortBy == 'eta') {
      sortedRaw.sort((a, b) => (a['etaLabel'] as String? ?? '')
          .compareTo(b['etaLabel'] as String? ?? ''));
    } else {
      sortedRaw.sort((a, b) => ((a['price'] as num?)?.toInt() ?? 0)
          .compareTo((b['price'] as num?)?.toInt() ?? 0));
    }

    final jobTitle = (jobDoc?['title'] as String?) ??
        (isUrdu ? 'گھر کی مکمل وائرنگ' : 'Complete house wiring');
    final jobCategory =
        (jobDoc?['category'] ?? jobDoc?['categoryId'] ?? 'Service').toString();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: Text(
          jobTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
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
                AllBidsHeading(
                  count: sortedRaw.length,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      _SortChip(
                        label: isUrdu ? 'قیمت' : 'Price',
                        selected: sortBy == 'price',
                        onTap: () => ref
                            .read(_allBidsSortProvider.notifier)
                            .setSort('price'),
                      ),
                      const SizedBox(width: 8),
                      _SortChip(
                        label: isUrdu ? 'ریٹنگ' : 'Rating',
                        selected: sortBy == 'rating',
                        onTap: () => ref
                            .read(_allBidsSortProvider.notifier)
                            .setSort('rating'),
                      ),
                      const SizedBox(width: 8),
                      _SortChip(
                        label: 'ETA',
                        selected: sortBy == 'eta',
                        onTap: () => ref
                            .read(_allBidsSortProvider.notifier)
                            .setSort('eta'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: rawBidsAsync.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : sortedRaw.isEmpty
                          ? Center(
                              child: Text(
                                isUrdu
                                    ? 'کوئی بولی موجود نہیں'
                                    : 'No pending bids',
                                style:
                                    const TextStyle(color: AppColors.textGrey),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    Responsive.horizontalPadding(context),
                              ),
                              itemCount: sortedRaw.length,
                              itemBuilder: (context, index) {
                                final raw = sortedRaw[index];
                                final snap = raw['workerSnapshot'] is Map
                                    ? raw['workerSnapshot'] as Map
                                    : <String, dynamic>{};
                                final workerId =
                                    (raw['workerId'] ?? raw['id'] ?? '')
                                        .toString();
                                final name = (snap['name'] ??
                                        raw['workerName'] ??
                                        'Worker')
                                    .toString();
                                final parts = name
                                    .trim()
                                    .split(RegExp(r'\s+'))
                                    .where((p) => p.isNotEmpty)
                                    .toList();
                                final init = parts.isEmpty
                                    ? 'W'
                                    : (parts.length >= 2
                                        ? '${parts[0][0]}${parts[1][0]}'
                                            .toUpperCase()
                                        : parts[0]
                                            .substring(0, 1)
                                            .toUpperCase());
                                final rating =
                                    ((snap['rating'] as num?)?.toDouble() ??
                                            4.8)
                                        .toStringAsFixed(1);
                                final jobsDone = ((snap['jobsDone'] ??
                                            snap['totalJobs'] ??
                                            snap['jobsCompleted']) as num?)
                                        ?.toInt() ??
                                    0;
                                final jobsDoneStr = jobsDone.toString();
                                final price =
                                    (raw['price'] as num?)?.toInt() ?? 0;
                                final eta =
                                    (raw['etaLabel'] as String?) ?? 'Today';
                                final message =
                                    (raw['message'] as String?) ?? '';

                                final cardBid = AllBidModel(
                                  name: name,
                                  initial: init,
                                  rating: rating,
                                  jobs: jobsDoneStr,
                                  amount: '$price',
                                  time: eta,
                                  description: message,
                                  photoUrl: (snap['photoUrl'] ??
                                      snap['profilePicUrl']) as String?,
                                  portfolio: (raw['portfolio'] as List?)
                                          ?.map((e) => e.toString().trim())
                                          .where((u) => u.isNotEmpty)
                                          .toList() ??
                                      const [],
                                );

                                return AllBidCard(
                                  bid: cardBid,
                                  onTap: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .push(
                                      MaterialPageRoute(
                                        builder: (_) => BidDetailScreen(
                                          jobId: jobId,
                                          jobTitle: jobTitle,
                                          jobCategory: jobCategory,
                                          jobLocation: (jobDoc?['location'] ??
                                                  'Your Address')
                                              .toString(),
                                          workerId: workerId,
                                          bid: cardBid,
                                        ),
                                      ),
                                    );
                                  },
                                  onAccept: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamed(
                                      AppRoutes.clientConfirmBooking,
                                      arguments: ConfirmBookingModel(
                                        source: 'job',
                                        jobId: jobId,
                                        bidId: workerId,
                                        workerId: workerId,
                                        workerName: name,
                                        workerInitials: init,
                                        workerPhotoUrl: cardBid.photoUrl,
                                        service: jobCategory,
                                        dateTime: eta,
                                        address: (jobDoc?['location'] ??
                                                'Your Address')
                                            .toString(),
                                        paymentMethod: isUrdu
                                            ? 'کام مکمل ہونے پر نقد (Cash)'
                                            : 'Cash on completion',
                                        serviceCharge: price,
                                        platformFee: 50,
                                      ),
                                    );
                                  },
                                  onReject: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text(isUrdu
                                            ? 'بولی مسترد کریں؟'
                                            : 'Reject Bid?'),
                                        content: Text(
                                          isUrdu
                                              ? 'کیا آپ $name کی بولی مسترد کرنا چاہتے ہیں؟'
                                              : 'Reject bid from $name?',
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
                                              isUrdu ? 'مسترد کریں' : 'Reject',
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm != true) return;
                                    final uid = ref
                                        .read(firebaseUserProvider)
                                        .value
                                        ?.uid;
                                    if (uid == null) return;
                                    await ref
                                        .read(jobServiceProvider)
                                        .rejectBid(
                                          jobId: jobId,
                                          workerId: workerId,
                                          clientId: uid,
                                        );
                                  },
                                  onMessage: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamed(
                                      AppRoutes.clientChat,
                                      arguments: {
                                        'otherUserId': workerId,
                                        'otherName': name,
                                        'jobTitle': raw['jobTitle']?.toString(),
                                      },
                                    );
                                  },
                                );
                              },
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

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.navy,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.navy,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
    );
  }
}
