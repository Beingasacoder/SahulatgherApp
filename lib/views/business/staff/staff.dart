import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';

final _attendanceRecordsStreamProvider = StreamProvider.autoDispose.family<
    Map<String, BusinessAttendanceRecord>, ({String uid, String dateStr})>(
  (ref, arg) => ref
      .read(businessServiceProvider)
      .streamAttendanceRecords(arg.uid, arg.dateStr),
);

class _StaffContractsUiState {
  final DateTime selectedDate;
  final List<BusinessStaffModel> activeStaff;
  final List<BusinessContractModel> contracts;
  final bool loading;
  final bool markingBusy;
  final Set<String> renewingIds;

  const _StaffContractsUiState({
    required this.selectedDate,
    this.activeStaff = const [],
    this.contracts = const [],
    this.loading = true,
    this.markingBusy = false,
    this.renewingIds = const {},
  });

  _StaffContractsUiState copyWith({
    DateTime? selectedDate,
    List<BusinessStaffModel>? activeStaff,
    List<BusinessContractModel>? contracts,
    bool? loading,
    bool? markingBusy,
    Set<String>? renewingIds,
  }) {
    return _StaffContractsUiState(
      selectedDate: selectedDate ?? this.selectedDate,
      activeStaff: activeStaff ?? this.activeStaff,
      contracts: contracts ?? this.contracts,
      loading: loading ?? this.loading,
      markingBusy: markingBusy ?? this.markingBusy,
      renewingIds: renewingIds ?? this.renewingIds,
    );
  }
}

class _StaffContractsUiNotifier
    extends AutoDisposeNotifier<_StaffContractsUiState> {
  @override
  _StaffContractsUiState build() =>
      _StaffContractsUiState(selectedDate: DateTime.now());

  void setLoading(bool value) => state = state.copyWith(loading: value);
  void setData({
    required List<BusinessStaffModel> activeStaff,
    required List<BusinessContractModel> contracts,
  }) =>
      state = state.copyWith(
        activeStaff: activeStaff,
        contracts: contracts,
        loading: false,
      );
  void setSelectedDate(DateTime date) =>
      state = state.copyWith(selectedDate: date);
  void setMarkingBusy(bool value) => state = state.copyWith(markingBusy: value);
  void addRenewing(String id) =>
      state = state.copyWith(renewingIds: {...state.renewingIds, id});
  void removeRenewing(String id) => state = state.copyWith(
      renewingIds: state.renewingIds.where((e) => e != id).toSet());
}

final _staffContractsUiProvider = NotifierProvider.autoDispose<
    _StaffContractsUiNotifier, _StaffContractsUiState>(
  _StaffContractsUiNotifier.new,
);

class StaffContractsScreen extends ConsumerStatefulWidget {
  final int initialTab;

  const StaffContractsScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<StaffContractsScreen> createState() =>
      _StaffContractsScreenState();
}

class _StaffContractsScreenState extends ConsumerState<StaffContractsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialTab != 0) {
        ref.read(staffContractsTabProvider.notifier).select(widget.initialTab);
      }
      _loadData();
    });
  }

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatDateHeader(DateTime dt) {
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
    const weekdaysEn = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const weekdaysUr = [
      'پیر',
      'منگل',
      'بدھ',
      'جمعرات',
      'جمعہ',
      'ہفتہ',
      'اتوار',
    ];
    final isUrdu = ref.read(appStringsProvider).isUrdu;
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final prefix = isToday ? (isUrdu ? 'آج — ' : 'Today — ') : '';
    final wd = (isUrdu ? weekdaysUr : weekdaysEn)[(dt.weekday - 1).clamp(0, 6)];
    return '$prefix${dt.day} ${months[dt.month - 1]} ${dt.year} ($wd)';
  }

  String _formatShortDate(Timestamp? ts) {
    if (ts == null) return '-';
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

  Future<void> _loadData() async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) {
      if (mounted) {
        ref.read(_staffContractsUiProvider.notifier).setLoading(false);
      }
      return;
    }
    ref.read(_staffContractsUiProvider.notifier).setLoading(true);
    try {
      final svc = ref.read(businessServiceProvider);
      final results = await Future.wait([
        svc.getActiveStaffOnce(uid),
        svc.getActiveContracts(uid),
      ]);
      if (mounted) {
        ref.read(_staffContractsUiProvider.notifier).setData(
              activeStaff: results[0] as List<BusinessStaffModel>,
              contracts: results[1] as List<BusinessContractModel>,
            );
      }
    } catch (_) {
      if (mounted) {
        ref.read(_staffContractsUiProvider.notifier).setLoading(false);
      }
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(_staffContractsUiProvider).selectedDate,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now,
    );
    if (picked != null && mounted) {
      ref.read(_staffContractsUiProvider.notifier).setSelectedDate(picked);
    }
  }

  void _openMarkAttendanceSheet(
    BusinessStaffModel staff,
    BusinessAttendanceRecord? existing,
  ) {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty || ref.read(_staffContractsUiProvider).markingBusy) return;

    final contract = ref
        .read(_staffContractsUiProvider)
        .contracts
        .where((c) => c.staffId == staff.workerId)
        .firstOrNull;
    final shiftStart = contract?.shift['start'] ?? '09:00';
    final grace =
        ref.read(platformSettingsProvider).value?.business.lateGraceMinutes ??
            15;

    final nowTime = TimeOfDay.now();
    TimeOfDay pickedTime = nowTime;

    String computeDefaultStatus(TimeOfDay t) {
      final parts = shiftStart.split(':');
      final sh = int.tryParse(parts.first) ?? 9;
      final sm = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      final shiftMins = sh * 60 + sm + grace;
      final curMins = t.hour * 60 + t.minute;
      return curMins > shiftMins ? 'late' : 'present';
    }

    String chosenStatus = existing?.status ?? computeDefaultStatus(pickedTime);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${staff.name} — ${staff.roleTitle}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['present', 'late', 'absent', 'leave'].map((s) {
                        final selected = chosenStatus == s;
                        return ChoiceChip(
                          label: Text(s.toUpperCase()),
                          selected: selected,
                          onSelected: (_) =>
                              setSheetState(() => chosenStatus = s),
                        );
                      }).toList(),
                    ),
                    if (chosenStatus == 'present' || chosenStatus == 'late') ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'Check-in: ${pickedTime.format(ctx)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () async {
                              final t = await showTimePicker(
                                context: ctx,
                                initialTime: pickedTime,
                              );
                              if (t != null) {
                                setSheetState(() {
                                  pickedTime = t;
                                  chosenStatus = computeDefaultStatus(t);
                                });
                              }
                            },
                            child: const Text('Change Time'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          Navigator.pop(ctx);
                          ref
                              .read(_staffContractsUiProvider.notifier)
                              .setMarkingBusy(true);
                          try {
                            final checkInStr = (chosenStatus == 'present' ||
                                    chosenStatus == 'late')
                                ? pickedTime.format(context)
                                : null;
                            await ref
                                .read(businessServiceProvider)
                                .markAttendance(
                                  businessUid: uid,
                                  staffId: staff.workerId,
                                  dateStr: _dateKey(ref
                                      .read(_staffContractsUiProvider)
                                      .selectedDate),
                                  newStatus: chosenStatus,
                                  checkIn: checkInStr,
                                );
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e
                                      .toString()
                                      .replaceFirst('Exception: ', '')),
                                  backgroundColor: Colors.red.shade700,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              ref
                                  .read(_staffContractsUiProvider.notifier)
                                  .setMarkingBusy(false);
                            }
                          }
                        },
                        child: const Text('Save Attendance'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _renewContract(BusinessContractModel c) async {
    if (ref.read(_staffContractsUiProvider).renewingIds.contains(c.id)) return;
    final term =
        ref.read(platformSettingsProvider).value?.business.contractTermMonths ??
            12;
    final current = c.renewalDate?.toDate() ?? DateTime.now();

    ref.read(_staffContractsUiProvider.notifier).addRenewing(c.id);
    try {
      await ref.read(businessServiceProvider).renewContract(
            contractId: c.id,
            currentRenewal: current,
            contractTermMonths: term,
          );
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contract renewed!'),
            backgroundColor: AppColors.green,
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
        ref.read(_staffContractsUiProvider.notifier).removeRenewing(c.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedTab = ref.watch(staffContractsTabProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final pad = Responsive.horizontalPadding(context);
    final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final uiState = ref.watch(_staffContractsUiProvider);
    final selectedDate = uiState.selectedDate;
    final activeStaff = uiState.activeStaff;
    final contracts = uiState.contracts;
    final dateStr = _dateKey(selectedDate);

    final recordsMap = uid.isNotEmpty
        ? (ref
                .watch(
                    _attendanceRecordsStreamProvider((uid: uid, dateStr: dateStr)))
                .value ??
            const <String, BusinessAttendanceRecord>{})
        : const <String, BusinessAttendanceRecord>{};

    final staffNameById = {for (final s in activeStaff) s.workerId: s.name};

    final presentCount =
        recordsMap.values.where((r) => r.status == 'present').length;
    final lateCount = recordsMap.values.where((r) => r.status == 'late').length;
    final absentCount =
        recordsMap.values.where((r) => r.status == 'absent').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 22),
              )
            : null,
        title: Text(
          strings.staffAndContracts,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: strings.staffManagement,
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.businessStaff);
            },
            icon: const Icon(Icons.people_alt_outlined, color: Colors.white),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Column(
            children: [
              // Top Tab Bar (Attendance / Contracts)
              Container(
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: _TopTabItem(
                        title: strings.tabAttendance,
                        isSelected: selectedTab == 0,
                        onTap: () => ref
                            .read(staffContractsTabProvider.notifier)
                            .select(0),
                      ),
                    ),
                    Expanded(
                      child: _TopTabItem(
                        title: strings.tabContracts,
                        isSelected: selectedTab == 1,
                        onTap: () => ref
                            .read(staffContractsTabProvider.notifier)
                            .select(1),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Body Content
              Expanded(
                child: uiState.loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(pad, 14, pad, 24),
                          children: [
                            if (selectedTab == 0) ...[
                              InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.businessStaff);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.people_outline,
                                        color: Color(0xFF1E7A45),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          isUrdu
                                              ? 'تمام عملہ کا انتظام (${activeStaff.length} کاریگر)'
                                              : 'Manage All Staff Directory (${activeStaff.length} Active)',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Tappable Date Header (last 7 days)
                              InkWell(
                                onTap: _pickDate,
                                child: Row(
                                  children: [
                                    Text(
                                      _formatDateHeader(selectedDate),
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.calendar_today,
                                        size: 15, color: AppColors.navy),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Attendance Summary Pill Card
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _SummaryChip(
                                      color: const Color(0xFF16A34A),
                                      label: isUrdu
                                          ? 'حاضر: $presentCount'
                                          : 'Present: $presentCount',
                                    ),
                                    _SummaryChip(
                                      color: const Color(0xFFEA580C),
                                      label: isUrdu
                                          ? 'لیٹ: $lateCount'
                                          : 'Late: $lateCount',
                                    ),
                                    _SummaryChip(
                                      color: const Color(0xFFDC2626),
                                      label: isUrdu
                                          ? 'غیر حاضر: $absentCount'
                                          : 'Absent: $absentCount',
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),

                              if (activeStaff.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      isUrdu
                                          ? 'کوئی فعال عملہ موجود نہیں'
                                          : 'No active staff to mark attendance.',
                                      style: const TextStyle(
                                          color: AppColors.textGrey),
                                    ),
                                  ),
                                )
                              else
                                ...activeStaff.map((staff) {
                                  final rec = recordsMap[staff.workerId];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _AttendanceCard(
                                      staff: staff,
                                      record: rec,
                                      onTap: () =>
                                          _openMarkAttendanceSheet(staff, rec),
                                    ),
                                  );
                                }),
                            ] else ...[
                              Text(
                                '${strings.activeContractsTitle} (${contracts.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (contracts.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      isUrdu
                                          ? 'کوئی فعال معاہدہ موجود نہیں'
                                          : 'No active contracts found.',
                                      style: const TextStyle(
                                          color: AppColors.textGrey),
                                    ),
                                  ),
                                )
                              else
                                ...contracts.map((c) {
                                  final workerName =
                                      staffNameById[c.staffId] ?? 'Staff';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _ContractCard(
                                      contract: c,
                                      workerName: workerName,
                                      startStr: _formatShortDate(c.startDate),
                                      renewalStr:
                                          _formatShortDate(c.renewalDate),
                                      isRenewing: uiState.renewingIds.contains(c.id),
                                      onRenew: () => _renewContract(c),
                                    ),
                                  );
                                }),
                            ],
                          ],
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

class _TopTabItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TopTabItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.green : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? AppColors.green : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final Color color;
  final String label;

  const _SummaryChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

class _AttendanceCard extends ConsumerWidget {
  final BusinessStaffModel staff;
  final BusinessAttendanceRecord? record;
  final VoidCallback onTap;

  const _AttendanceCard({
    required this.staff,
    this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = record?.status ?? 'unmarked';
    final checkIn = record?.checkIn ?? '-';

    Color bg;
    Color text;
    String badge;
    switch (status) {
      case 'present':
        bg = const Color(0xFFEAF7EE);
        text = const Color(0xFF1E7A45);
        badge = 'Present';
        break;
      case 'late':
        bg = const Color(0xFFFFF7ED);
        text = const Color(0xFFEA580C);
        badge = 'Late';
        break;
      case 'absent':
        bg = const Color(0xFFFEF2F2);
        text = const Color(0xFFDC2626);
        badge = 'Absent';
        break;
      case 'leave':
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF475569);
        badge = 'Leave';
        break;
      default:
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF64748B);
        badge = 'Mark';
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${staff.roleTitle} - In: $checkIn',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: text,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractCard extends StatelessWidget {
  final BusinessContractModel contract;
  final String workerName;
  final String startStr;
  final String renewalStr;
  final bool isRenewing;
  final VoidCallback onRenew;

  const _ContractCard({
    required this.contract,
    required this.workerName,
    required this.startStr,
    required this.renewalStr,
    required this.isRenewing,
    required this.onRenew,
  });

  @override
  Widget build(BuildContext context) {
    final formattedPay = contract.monthlyAmount
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  workerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Text(
                'Rs $formattedPay/mo',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            contract.roleTitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Start: $startStr  ·  Renewal: $renewalStr',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: isRenewing ? null : onRenew,
                child: isRenewing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Renew',
                        style: TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
