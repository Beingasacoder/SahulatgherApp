import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/dashbord.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_nav_provider.dart';
import 'package:sahulatgher/views/widgets/business_widgets/dashbord.dart';

final _monthlyStatsStreamProvider = StreamProvider.autoDispose
    .family<BusinessStatsModel, ({String uid, String monthId})>(
  (ref, arg) => ref
      .read(businessServiceProvider)
      .streamMonthlyStats(arg.uid, arg.monthId),
);

final _topActiveStaffStreamProvider =
    StreamProvider.autoDispose.family<List<BusinessStaffModel>, String>(
  (ref, uid) =>
      ref.read(businessServiceProvider).streamTopActiveStaff(uid, limit: 3),
);

final _todayAttendanceStreamProvider = StreamProvider.autoDispose.family<
    Map<String, BusinessAttendanceRecord>, ({String uid, String dateStr})>(
  (ref, arg) => ref
      .read(businessServiceProvider)
      .streamAttendanceRecords(arg.uid, arg.dateStr),
);

class _BusinessDashSnapState {
  final List<StaffChartItem> chartData;
  final String? latestJobId;

  const _BusinessDashSnapState({
    this.chartData = const [],
    this.latestJobId,
  });
}

class _BusinessDashSnapNotifier
    extends AutoDisposeNotifier<_BusinessDashSnapState> {
  @override
  _BusinessDashSnapState build() => const _BusinessDashSnapState();

  void setData({
    required List<StaffChartItem> chartData,
    required String? latestJobId,
  }) {
    state = _BusinessDashSnapState(
      chartData: chartData,
      latestJobId: latestJobId,
    );
  }
}

final _businessDashSnapProvider = NotifierProvider.autoDispose<
    _BusinessDashSnapNotifier, _BusinessDashSnapState>(
  _BusinessDashSnapNotifier.new,
);

class BusinessDashboardScreen extends ConsumerStatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  ConsumerState<BusinessDashboardScreen> createState() =>
      _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState
    extends ConsumerState<BusinessDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSnapshots());
  }

  Future<void> _loadSnapshots() async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) return;

    final biz = ref.read(currentBusinessModelProvider).value;
    final svc = ref.read(businessServiceProvider);

    try {
      final results = await Future.wait([
        svc.getLast6MonthsHeadcount(uid,
            currentActiveFallback: biz?.counters.active ?? 0),
        svc.getLatestBusinessJobId(uid),
      ]);
      final rawChart = results[0] as List<({String monthLabel, int headcount})>;
      final latestId = results[1] as String?;

      if (mounted) {
        ref.read(_businessDashSnapProvider.notifier).setData(
              chartData: rawChart
                  .map((e) =>
                      StaffChartItem(month: e.monthLabel, value: e.headcount))
                  .toList(),
              latestJobId: latestId,
            );
      }
    } catch (_) {}
  }

  String _formatPkr(int amount) {
    final s = amount
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return 'Rs $s';
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final snapState = ref.watch(_businessDashSnapProvider);
    final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final businessModel = ref.watch(currentBusinessModelProvider).value;
    final verStatus = businessModel?.verification.status ?? 'draft';
    final showVerifyBanner = businessModel != null &&
        (verStatus == 'draft' || verStatus == 'rejected');

    final now = DateTime.now();
    final monthId = '${now.year}${now.month.toString().padLeft(2, '0')}';
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final stats = uid.isNotEmpty
        ? (ref
                .watch(
                    _monthlyStatsStreamProvider((uid: uid, monthId: monthId)))
                .value ??
            BusinessStatsModel(monthId: monthId))
        : BusinessStatsModel(monthId: monthId);

    final topStaff = uid.isNotEmpty
        ? (ref.watch(_topActiveStaffStreamProvider(uid)).value ??
            const <BusinessStaffModel>[])
        : const <BusinessStaffModel>[];

    final todayAttendance = uid.isNotEmpty
        ? (ref
                .watch(_todayAttendanceStreamProvider(
                    (uid: uid, dateStr: todayStr)))
                .value ??
            const <String, BusinessAttendanceRecord>{})
        : const <String, BusinessAttendanceRecord>{};

    final categories = ref.watch(mainCategoriesProvider).value ??
        const <CategoryFirebaseModel>[];
    final catMap = {
      for (final c in categories) c.id: c.localizedName(strings.isUrdu)
    };

    final spendItems = stats.spendByCategory.entries.map((e) {
      final label = catMap[e.key] ?? e.key;
      final val = e.value;
      final amtText = val >= 1000
          ? '${(val / 1000).toStringAsFixed(val % 1000 == 0 ? 0 : 1)}k'
          : '$val';
      return BusinessSpendItem(
        category: label,
        amount: amtText,
        value: val.toDouble(),
      );
    }).toList();

    final companyName = (businessModel?.companyName.trim().isNotEmpty == true)
        ? businessModel!.companyName.trim()
        : 'Company';
    final activeStaff = businessModel?.counters.active ?? 0;
    final openPosts = businessModel?.openPosts ?? 0;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            BusinessDashboardHeader(
              companyName: companyName,
              businessName: businessModel?.contactPerson ?? '',
              activeStaff: activeStaff,
              openPosts: openPosts,
              monthlySpend: _formatPkr(stats.spend),
              isVerifiedApproved: businessModel?.isApproved == true,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: RefreshIndicator(
                    onRefresh: _loadSnapshots,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        14,
                        horizontalPadding,
                        20,
                      ),
                      children: [
                        if (showVerifyBanner) ...[
                          InkWell(
                            onTap: () {
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(AppRoutes.businessVerification);
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: verStatus == 'rejected'
                                    ? const Color(0xFFFEE2E2)
                                    : const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: verStatus == 'rejected'
                                      ? const Color(0xFFFCA5A5)
                                      : const Color(0xFFFDBA74),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    verStatus == 'rejected'
                                        ? Icons.error_outline
                                        : Icons.verified_user_outlined,
                                    color: verStatus == 'rejected'
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFFC2410C),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      verStatus == 'rejected'
                                          ? (strings.isUrdu
                                              ? 'تصدیق مسترد ہوئی — دستاویزات دوبارہ اپلوڈ کریں'
                                              : 'Verification rejected — Tap to re-upload documents')
                                          : (strings.isUrdu
                                              ? 'تصدیق مکمل کریں — جاب پوسٹ کرنے کے لیے دستاویزات اپلوڈ کریں'
                                              : 'Finish Verification — Upload documents to post jobs'),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: verStatus == 'rejected'
                                            ? const Color(0xFF991B1B)
                                            : const Color(0xFF9A3412),
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        BusinessStaffChartCard(
                          data: ref
                                  .watch(_businessDashSnapProvider)
                                  .chartData
                                  .isNotEmpty
                              ? ref.watch(_businessDashSnapProvider).chartData
                              : [
                                  StaffChartItem(
                                      month: 'Now', value: activeStaff)
                                ],
                          attendancePresent: stats.attendancePresent,
                          attendanceMarked: stats.attendanceMarked,
                          spendItems: spendItems,
                          totalSpendAmount: stats.spend,
                        ),
                        const SizedBox(height: 12),
                        BusinessQuickActions(
                          onAddStaff: () {
                            ref.read(businessShellNavProvider).select(1);
                          },
                          onCreatePost: () {
                            ref.read(businessShellNavProvider).select(2);
                          },
                        ),
                        const SizedBox(height: 14),

                        // Active Staff List (n) with Duty Pe / Off-Duty derived from today's attendance
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Active Staff List ($activeStaff)',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      ref
                                          .read(businessShellNavProvider)
                                          .select(1);
                                    },
                                    child: Text(
                                      strings.isUrdu ? 'سب دیکھیں' : 'See All',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (topStaff.isEmpty)
                                const Text(
                                  'No active staff yet',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textGrey,
                                  ),
                                )
                              else
                                ...topStaff.map((s) {
                                  final rec = todayAttendance[s.workerId];
                                  final onDuty = rec?.isOnDuty == true;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.name,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.navy,
                                                ),
                                              ),
                                              Text(
                                                s.roleTitle,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textGrey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: onDuty
                                                ? const Color(0xFFDCFCE7)
                                                : const Color(0xFFF1F5F9),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            onDuty
                                                ? (strings.isUrdu
                                                    ? 'ڈیوٹی پر'
                                                    : 'On Duty')
                                                : (strings.isUrdu
                                                    ? 'آف ڈیوٹی'
                                                    : 'Off-Duty'),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: onDuty
                                                  ? AppColors.green
                                                  : AppColors.textGrey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Quick link to Staff & Contracts
                        InkWell(
                          onTap: () {
                            Navigator.of(context, rootNavigator: true)
                                .pushNamed(AppRoutes.businessStaffContracts);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  size: 18,
                                  color: Color(0xFF15803D),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    strings.staffAndContracts,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ),
                                if (snapState.latestJobId != null)
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context, rootNavigator: true)
                                          .pushNamed(
                                        AppRoutes.businessJobDetails,
                                        arguments: snapState.latestJobId,
                                      );
                                    },
                                    child: const Text('Applicants'),
                                  ),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 13,
                                  color: Color(0xFF64748B),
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
            ),
          ],
        ),
      ),
    );
  }
}
