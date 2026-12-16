import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';

final _businessJobStreamProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>(
  (ref, jobId) => ref.read(businessServiceProvider).streamBusinessJob(jobId),
);

final _businessJobBidsProvider = StreamProvider.autoDispose
    .family<List<Map<String, dynamic>>, ({String jobId, int tab})>(
  (ref, arg) =>
      ref.read(businessServiceProvider).streamJobBidsForTab(arg.jobId, arg.tab),
);

class _JobDetailsUiState {
  final String effectiveJobId;
  final bool resolvingId;
  final List<int> tabCounts;
  final Set<String> busyWorkers;
  final bool isBulkBusy;

  const _JobDetailsUiState({
    this.effectiveJobId = '',
    this.resolvingId = true,
    this.tabCounts = const [0, 0, 0],
    this.busyWorkers = const {},
    this.isBulkBusy = false,
  });

  _JobDetailsUiState copyWith({
    String? effectiveJobId,
    bool? resolvingId,
    List<int>? tabCounts,
    Set<String>? busyWorkers,
    bool? isBulkBusy,
  }) {
    return _JobDetailsUiState(
      effectiveJobId: effectiveJobId ?? this.effectiveJobId,
      resolvingId: resolvingId ?? this.resolvingId,
      tabCounts: tabCounts ?? this.tabCounts,
      busyWorkers: busyWorkers ?? this.busyWorkers,
      isBulkBusy: isBulkBusy ?? this.isBulkBusy,
    );
  }
}

class _JobDetailsUiNotifier extends AutoDisposeNotifier<_JobDetailsUiState> {
  @override
  _JobDetailsUiState build() => const _JobDetailsUiState();

  void setJobId(String id) =>
      state = state.copyWith(effectiveJobId: id, resolvingId: false);
  void setTabCounts(List<int> counts) =>
      state = state.copyWith(tabCounts: counts);
  void addBusyWorker(String workerId) =>
      state = state.copyWith(busyWorkers: {...state.busyWorkers, workerId});
  void removeBusyWorker(String workerId) => state = state.copyWith(
      busyWorkers: state.busyWorkers.where((w) => w != workerId).toSet());
  void setBulkBusy(bool value) => state = state.copyWith(isBulkBusy: value);
}

final _jobDetailsUiProvider =
    NotifierProvider.autoDispose<_JobDetailsUiNotifier, _JobDetailsUiState>(
  _JobDetailsUiNotifier.new,
);

class JobDetailsScreen extends ConsumerStatefulWidget {
  final String? jobId;

  const JobDetailsScreen({super.key, this.jobId});

  @override
  ConsumerState<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends ConsumerState<JobDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initJobId());
  }

  Future<void> _initJobId() async {
    final arg = ModalRoute.of(context)?.settings.arguments;
    final fromRoute = arg is String ? arg.trim() : '';
    var target = (widget.jobId ?? '').trim();
    if (target.isEmpty) target = fromRoute;

    if (target.isEmpty) {
      final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
      if (uid.isNotEmpty) {
        target = await ref
                .read(businessServiceProvider)
                .getLatestBusinessJobId(uid) ??
            '';
      }
    }

    if (mounted) {
      ref.read(_jobDetailsUiProvider.notifier).setJobId(target);
      if (target.isNotEmpty) {
        _refreshCounts();
      }
    }
  }

  Future<void> _refreshCounts() async {
    final jobId = ref.read(_jobDetailsUiProvider).effectiveJobId;
    if (jobId.isEmpty) return;
    try {
      final counts =
          await ref.read(businessServiceProvider).getJobBidTabCounts(jobId);
      if (mounted)
        ref.read(_jobDetailsUiProvider.notifier).setTabCounts(counts);
    } catch (_) {}
  }

  String _formatSalary(int amount) {
    final s = amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (m) => ',',
        );
    return 'Rs $s/month';
  }

  String _formatDate(dynamic ts) {
    if (ts is Timestamp) {
      final dt = ts.toDate();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }
    return 'Recent';
  }

  Future<void> _moveStatus({
    required String workerId,
    required String workerName,
    required String jobTitle,
    required String newStatus,
  }) async {
    final jobId = ref.read(_jobDetailsUiProvider).effectiveJobId;
    if (ref.read(_jobDetailsUiProvider).busyWorkers.contains(workerId)) return;
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    if (uid.isEmpty) return;

    ref.read(_jobDetailsUiProvider.notifier).addBusyWorker(workerId);
    try {
      await ref.read(businessServiceProvider).moveBidStatus(
            businessUid: uid,
            businessName: biz?.companyName ?? 'SahulatGhar Business',
            jobId: jobId,
            jobTitle: jobTitle,
            workerId: workerId,
            newStatus: newStatus,
          );
      await _refreshCounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$workerName moved to $newStatus.'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_jobDetailsUiProvider.notifier).removeBusyWorker(workerId);
      }
    }
  }

  Future<void> _hireWorker({
    required Map<String, dynamic> jobData,
    required Map<String, dynamic> bidData,
  }) async {
    final workerId =
        (bidData['workerId'] ?? bidData['id'] ?? '').toString().trim();
    if (workerId.isEmpty ||
        ref.read(_jobDetailsUiProvider).busyWorkers.contains(workerId)) {
      return;
    }

    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    final settings = ref.read(platformSettingsProvider).value;
    if (uid.isEmpty) return;

    final snap = bidData['workerSnapshot'] is Map
        ? Map<String, dynamic>.from(bidData['workerSnapshot'] as Map)
        : <String, dynamic>{};
    final rawSnapName =
        (snap['fullName'] ?? snap['name'] ?? '').toString().trim();
    final workerName = rawSnapName.isNotEmpty ? rawSnapName : 'Worker';
    final workerPhoto = snap['photoUrl']?.toString();
    final monthlyAmount = (bidData['price'] as num?)?.toInt() ??
        (jobData['salaryMonthly'] as num?)?.toInt() ??
        0;
    final jobTitle = (jobData['title'] ?? 'Position').toString();
    final categoryId = (jobData['categoryId'] ?? '').toString();

    final jobId = ref.read(_jobDetailsUiProvider).effectiveJobId;
    ref.read(_jobDetailsUiProvider.notifier).addBusyWorker(workerId);
    try {
      await ref.read(businessServiceProvider).hireApplicant(
            businessUid: uid,
            businessName: biz?.companyName ?? 'SahulatGhar Business',
            jobId: jobId,
            workerId: workerId,
            workerName: workerName,
            workerPhoto: workerPhoto,
            roleTitle: jobTitle,
            categoryId: categoryId,
            monthlyAmount: monthlyAmount,
            contractTermMonths: settings?.business.contractTermMonths ?? 12,
          );
      await _refreshCounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$workerName hired successfully!'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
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
        ref.read(_jobDetailsUiProvider.notifier).removeBusyWorker(workerId);
      }
    }
  }

  Future<void> _shortlistAll(String jobTitle) async {
    final uiState = ref.read(_jobDetailsUiProvider);
    if (uiState.isBulkBusy || uiState.effectiveJobId.isEmpty) return;
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    if (uid.isEmpty) return;

    ref.read(_jobDetailsUiProvider.notifier).setBulkBusy(true);
    try {
      final count =
          await ref.read(businessServiceProvider).shortlistAllPendingBids(
                businessUid: uid,
                businessName: biz?.companyName ?? 'SahulatGhar Business',
                jobId: uiState.effectiveJobId,
                jobTitle: jobTitle,
              );
      await _refreshCounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(count > 0
                ? '$count applicants shortlisted.'
                : 'No pending applicants to shortlist.'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) ref.read(_jobDetailsUiProvider.notifier).setBulkBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(jobTabProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final pad = Responsive.horizontalPadding(context);
    final uiState = ref.watch(_jobDetailsUiProvider);
    final effectiveJobId = uiState.effectiveJobId;
    final tabCounts = uiState.tabCounts;

    final jobAsync = effectiveJobId.isNotEmpty
        ? ref.watch(_businessJobStreamProvider(effectiveJobId))
        : const AsyncValue<Map<String, dynamic>?>.data(null);
    final bidsAsync = effectiveJobId.isNotEmpty
        ? ref.watch(_businessJobBidsProvider((jobId: effectiveJobId, tab: tab)))
        : const AsyncValue<List<Map<String, dynamic>>>.data([]);

    final jobData = jobAsync.value;
    final jobStatus = (jobData?['status'] ?? 'open').toString().toLowerCase();
    final isClosed = jobStatus == 'cancelled' || jobStatus == 'closed';
    final bids = bidsAsync.value ?? const <Map<String, dynamic>>[];

    final title = (jobData?['title'] ?? 'Job Details').toString();
    final salaryMonthly = (jobData?['salaryMonthly'] as num?)?.toInt() ?? 0;
    final postedDate = _formatDate(jobData?['createdAt']);
    final area = (jobData?['area'] ?? '').toString();
    final city = (jobData?['city'] ?? 'Lahore').toString();
    final locationText = area.isNotEmpty ? '$area, $city' : city;
    final requiredWorkers = (jobData?['workersNeeded'] as num?)?.toInt() ?? 1;
    final filledWorkers = (jobData?['filledCount'] as num?)?.toInt() ?? 0;
    final fillProgress = requiredWorkers == 0
        ? 0.0
        : (filledWorkers / requiredWorkers).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          isUrdu ? 'ملازمت کی تفصیلات' : 'Job Details',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          if (effectiveJobId.isNotEmpty && jobData != null && !isClosed)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(isUrdu ? 'جاب بند کریں؟' : 'Close Job?'),
                    content: Text(
                      isUrdu
                          ? 'کیا آپ واقعی یہ جاب بند کرنا چاہتے ہیں؟ یہ فیڈ اور جاب تفصیلات سے ہٹ جائے گی۔'
                          : 'Are you sure you want to close this job? It will be removed from the worker feed and job details.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(isUrdu ? 'نہیں' : 'Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(
                          isUrdu ? 'بند کریں' : 'Close Job',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm != true) return;
                await ref
                    .read(businessServiceProvider)
                    .closeSingleBusinessJob(effectiveJobId);
                if (context.mounted) Navigator.maybePop(context);
              },
              child: Text(
                isUrdu ? 'بند کریں' : 'Close',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          IconButton(
            onPressed: _refreshCounts,
            icon: const Icon(Icons.refresh),
            color: Colors.white,
          ),
        ],
      ),
      body: uiState.resolvingId
          ? const Center(child: CircularProgressIndicator())
          : effectiveJobId.isEmpty || jobData == null || isClosed
              ? Center(
                  child: Text(
                    isClosed
                        ? (isUrdu
                            ? 'یہ جاب پوسٹ بند کر دی گئی ہے'
                            : 'This job post has been closed.')
                        : (isUrdu
                            ? 'کوئی جاب پوسٹ موجود نہیں ہے'
                            : 'No job post found.'),
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: Responsive.contentMaxWidth(context),
                    ),
                    child: Column(
                      children: [
                        // Job summary
                        Padding(
                          padding: EdgeInsets.fromLTRB(pad, 8, pad, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 20),
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    _formatSalary(salaryMonthly),
                                    style: TextStyle(
                                      fontSize:
                                          Responsive.fontSize(context, 18),
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.green,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    isUrdu
                                        ? 'پوسٹ کیا گیا: $postedDate'
                                        : 'Posted: $postedDate',
                                    style: TextStyle(
                                      fontSize:
                                          Responsive.fontSize(context, 13),
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: AppColors.navy,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    locationText,
                                    style: TextStyle(
                                      fontSize:
                                          Responsive.fontSize(context, 13),
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    isUrdu
                                        ? 'درکار: $requiredWorkers کاریگر'
                                        : 'Required: $requiredWorkers Workers',
                                    style: TextStyle(
                                      fontSize:
                                          Responsive.fontSize(context, 13),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    isUrdu
                                        ? '$filledWorkers/$requiredWorkers پر ہو گئیں'
                                        : '$filledWorkers/$requiredWorkers Filled',
                                    style: TextStyle(
                                      fontSize:
                                          Responsive.fontSize(context, 13),
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: fillProgress,
                                  minHeight: 6,
                                  color: AppColors.green,
                                  backgroundColor: AppColors.border,
                                ),
                              ),
                            ],
                          ),
                        ),

                        _TabBar(
                          tabs: isUrdu
                              ? [
                                  'امیدوار (${tabCounts[0]})',
                                  'شارٹ لسٹ (${tabCounts[1]})',
                                  'بھرتی شدہ (${tabCounts[2]})',
                                ]
                              : [
                                  'Applicants (${tabCounts[0]})',
                                  'Shortlist (${tabCounts[1]})',
                                  'Hired (${tabCounts[2]})',
                                ],
                          selectedIndex: tab,
                          onChanged: (i) {
                            ref.read(jobTabProvider.notifier).select(i);
                            _refreshCounts();
                          },
                        ),

                        Expanded(
                          child: Container(
                            color: AppColors.background,
                            child: bidsAsync.isLoading && bids.isEmpty
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : bids.isEmpty
                                    ? Center(
                                        child: Text(
                                          isUrdu
                                              ? 'اس ٹیب میں کوئی امیدوار نہیں ہے'
                                              : 'No applicants in this tab.',
                                          style: const TextStyle(
                                              color: AppColors.textGrey),
                                        ),
                                      )
                                    : ListView(
                                        padding: EdgeInsets.fromLTRB(
                                            pad, 12, pad, 12),
                                        children: [
                                          if (tab == 2) ...[
                                            InkWell(
                                              onTap: () {
                                                Navigator.pushNamed(
                                                  context,
                                                  AppRoutes.businessStaff,
                                                );
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Container(
                                                margin: const EdgeInsets.only(
                                                    bottom: 12),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 12,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFDCFCE7),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFF86EFAC),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.people_alt_rounded,
                                                      color: Color(0xFF15803D),
                                                      size: 20,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        isUrdu
                                                            ? 'بھرتی شدہ عملہ کی حاضری اور معاہدات "اسٹاف مینجمنٹ" میں دیکھیں'
                                                            : 'View hired staff attendance & contracts in Staff Management',
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color:
                                                              Color(0xFF15803D),
                                                        ),
                                                      ),
                                                    ),
                                                    const Icon(
                                                      Icons.arrow_forward_ios,
                                                      size: 13,
                                                      color: Color(0xFF15803D),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          ...bids.map((b) {
                                            final wId =
                                                (b['workerId'] ?? b['id'] ?? '')
                                                    .toString();
                                            final isBusy = uiState.busyWorkers
                                                .contains(wId);
                                            final snap = b['workerSnapshot']
                                                    is Map
                                                ? Map<String, dynamic>.from(
                                                    b['workerSnapshot'] as Map)
                                                : <String, dynamic>{};
                                            final rawWName =
                                                (snap['fullName'] ??
                                                        snap['name'] ??
                                                        '')
                                                    .toString()
                                                    .trim();
                                            final wName = rawWName.isNotEmpty
                                                ? rawWName
                                                : 'Worker';

                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 12),
                                              child: _ApplicantCard(
                                                bidData: b,
                                                jobTitle: title,
                                                tabIndex: tab,
                                                isBusy: isBusy,
                                                onShortlist: () => _moveStatus(
                                                  workerId: wId,
                                                  workerName: wName,
                                                  jobTitle: title,
                                                  newStatus: 'shortlisted',
                                                ),
                                                onInterview: () => _moveStatus(
                                                  workerId: wId,
                                                  workerName: wName,
                                                  jobTitle: title,
                                                  newStatus: 'interview',
                                                ),
                                                onReject: () => _moveStatus(
                                                  workerId: wId,
                                                  workerName: wName,
                                                  jobTitle: title,
                                                  newStatus: 'rejected',
                                                ),
                                                onHire: () => _hireWorker(
                                                  jobData: jobData,
                                                  bidData: b,
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                          ),
                        ),

                        if (tab == 0 && tabCounts[0] > 0)
                          Padding(
                            padding: EdgeInsets.fromLTRB(pad, 8, pad, 12),
                            child: ElevatedButton(
                              onPressed: uiState.isBulkBusy
                                  ? null
                                  : () => _shortlistAll(title),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                minimumSize: Size.fromHeight(
                                  Responsive.buttonHeight(context),
                                ),
                              ),
                              child: uiState.isBulkBusy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isUrdu
                                          ? 'تمام امیدواروں کو شارٹ لسٹ کریں'
                                          : 'Bulk Actions: Shortlist All',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _ApplicantCard extends ConsumerWidget {
  final Map<String, dynamic> bidData;
  final String jobTitle;
  final int tabIndex;
  final bool isBusy;
  final VoidCallback onShortlist;
  final VoidCallback onInterview;
  final VoidCallback onReject;
  final VoidCallback onHire;

  const _ApplicantCard({
    required this.bidData,
    required this.jobTitle,
    required this.tabIndex,
    required this.isBusy,
    required this.onShortlist,
    required this.onInterview,
    required this.onReject,
    required this.onHire,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final workerId = (bidData['workerId'] ?? bidData['id'] ?? '').toString();
    final snap = bidData['workerSnapshot'] is Map
        ? Map<String, dynamic>.from(bidData['workerSnapshot'] as Map)
        : <String, dynamic>{};
    final rawName = (snap['fullName'] ?? snap['name'] ?? '').toString().trim();
    final name = rawName.isNotEmpty ? rawName : 'Worker';
    final photoUrl = snap['photoUrl']?.toString();
    final rating =
        ((snap['rating'] as num?)?.toDouble() ?? 4.8).toStringAsFixed(1);
    final specialty =
        (snap['specialty'] ?? snap['category'] ?? jobTitle).toString();
    final price = (bidData['price'] as num?)?.toInt() ?? 0;
    final bidStatus = (bidData['status'] ?? 'pending').toString();

    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final initials = parts.isEmpty
        ? 'W'
        : (parts.length == 1
            ? parts.first[0].toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase());

    void openChat() {
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.businessChat,
        arguments: {
          'otherUserId': workerId,
          'name': name,
          'role': jobTitle,
          'photoUrl': photoUrl,
        },
      );
    }

    void openWorkerProfile() {
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.clientWorkerDetail,
        arguments: ElectricianModel(
          workerId: workerId,
          name: name,
          initial: initials,
          rating: rating,
          jobs: ((snap['jobsDone'] as num?)?.toInt() ?? 0).toString(),
          category: specialty,
          price: '$price',
          distance: '',
          status: 'Available',
          photoUrl: photoUrl,
        ),
      );
    }

    return InkWell(
      onTap: openWorkerProfile,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.navy,
                  backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                      ? NetworkImage(photoUrl)
                      : null,
                  child: (photoUrl == null || photoUrl.isEmpty)
                      ? Text(
                          initials,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: Responsive.fontSize(context, 12),
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '★ $rating · $specialty',
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 13),
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs $price/mo',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF15803D),
                      ),
                    ),
                    if (tabIndex > 0)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: openChat,
                        icon: const Icon(Icons.chat_bubble_outline,
                            size: 17, color: AppColors.navy),
                      ),
                  ],
                ),
              ],
            ),
            if (tabIndex != 2) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (tabIndex == 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isBusy ? null : onShortlist,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.green,
                          side: const BorderSide(
                              color: AppColors.green, width: 1.5),
                          minimumSize: const Size.fromHeight(38),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          isUrdu ? 'شارٹ لسٹ' : 'Shortlist',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isBusy ? null : onInterview,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEA580C),
                          minimumSize: const Size.fromHeight(38),
                          side: const BorderSide(
                              color: Color(0xFFEA580C), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          isUrdu ? 'انٹرویو' : 'Interview',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: isBusy ? null : onReject,
                      icon: const Icon(Icons.close, color: Colors.red),
                      tooltip: 'Reject',
                    ),
                  ] else if (tabIndex == 1) ...[
                    if (bidStatus == 'shortlisted') ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isBusy ? null : onInterview,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEA580C),
                            minimumSize: const Size.fromHeight(38),
                            side: const BorderSide(
                                color: Color(0xFFEA580C), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            isUrdu ? 'انٹرویو' : 'Interview',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isBusy ? null : onHire,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(38),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: isBusy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                isUrdu ? 'بھرتی کریں' : 'Hire',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: isBusy ? null : onReject,
                      icon: const Icon(Icons.close, color: Colors.red),
                      tooltip: 'Reject',
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Simple tab bar with a green underline for the selected tab.
class _TabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _TabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final selected = i == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? AppColors.green : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[i],
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 14),
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.green : AppColors.textGrey,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
