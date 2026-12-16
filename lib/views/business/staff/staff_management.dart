import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/staff_modal.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';

final _staffStreamProvider = StreamProvider.autoDispose
    .family<List<BusinessStaffModel>, ({String uid, String filter, int limit})>(
  (ref, arg) => ref
      .read(businessServiceProvider)
      .streamStaff(arg.uid, statusFilter: arg.filter, limit: arg.limit),
);

class _StaffMgmtUiState {
  final int limit;
  final bool actionBusy;

  const _StaffMgmtUiState({this.limit = 20, this.actionBusy = false});

  _StaffMgmtUiState copyWith({int? limit, bool? actionBusy}) {
    return _StaffMgmtUiState(
      limit: limit ?? this.limit,
      actionBusy: actionBusy ?? this.actionBusy,
    );
  }
}

class _StaffMgmtUiNotifier extends AutoDisposeNotifier<_StaffMgmtUiState> {
  @override
  _StaffMgmtUiState build() => const _StaffMgmtUiState();

  void loadMore() => state = state.copyWith(limit: state.limit + 20);
  void setActionBusy(bool value) => state = state.copyWith(actionBusy: value);
}

final _staffMgmtUiProvider =
    NotifierProvider.autoDispose<_StaffMgmtUiNotifier, _StaffMgmtUiState>(
  _StaffMgmtUiNotifier.new,
);

class StaffManagementScreen extends ConsumerStatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  ConsumerState<StaffManagementScreen> createState() =>
      _StaffManagementScreenState();
}

class _StaffManagementScreenState extends ConsumerState<StaffManagementScreen> {
  String _filterKey(StaffFilter f) {
    switch (f) {
      case StaffFilter.all:
        return 'all';
      case StaffFilter.active:
        return 'active';
      case StaffFilter.leave:
        return 'leave';
      case StaffFilter.terminated:
        return 'terminated';
    }
  }

  void _openActionSheet(BusinessStaffModel staff) {
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline,
                    color: AppColors.navy),
                title: Text(isUrdu ? 'چیٹ کھولیں' : 'Open Chat'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context, rootNavigator: true).pushNamed(
                    AppRoutes.businessChat,
                    arguments: {
                      'otherUserId': staff.workerId,
                      'name': staff.name,
                      'role': staff.roleTitle,
                      'photoUrl': staff.photoUrl,
                    },
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.event_available_outlined,
                    color: AppColors.navy),
                title: Text(isUrdu ? 'حاضری اور معاہدے' : 'Staff Attendance'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context, rootNavigator: true).pushNamed(
                    AppRoutes.businessStaffContracts,
                  );
                },
              ),
              if (staff.status == 'active' || staff.status == 'leave')
                ListTile(
                  leading: Icon(
                    staff.status == 'active'
                        ? Icons.beach_access_outlined
                        : Icons.work_outline,
                    color: const Color(0xFFEA580C),
                  ),
                  title: Text(
                    staff.status == 'active'
                        ? (isUrdu ? 'چھٹی پر بھیجیں' : 'Mark on Leave')
                        : (isUrdu ? 'چھٹی سے واپس لائیں' : 'Return from Leave'),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _toggleLeave(staff, markOnLeave: staff.status == 'active');
                  },
                ),
              if (staff.status == 'active' || staff.status == 'leave')
                ListTile(
                  leading: const Icon(Icons.person_remove_outlined,
                      color: Colors.red),
                  title: Text(
                    isUrdu ? 'ملازمت ختم کریں' : 'Terminate',
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showTerminateDialog(staff);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleLeave(
    BusinessStaffModel staff, {
    required bool markOnLeave,
  }) async {
    if (ref.read(_staffMgmtUiProvider).actionBusy) return;
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) return;

    ref.read(_staffMgmtUiProvider.notifier).setActionBusy(true);
    try {
      await ref.read(businessServiceProvider).toggleStaffLeave(
            businessUid: uid,
            workerId: staff.workerId,
            markOnLeave: markOnLeave,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              markOnLeave
                  ? '${staff.name} marked on leave.'
                  : '${staff.name} returned to active duty.',
            ),
            backgroundColor: AppColors.green,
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
        ref.read(_staffMgmtUiProvider.notifier).setActionBusy(false);
      }
    }
  }

  void _showTerminateDialog(BusinessStaffModel staff) {
    final reasonCtrl = TextEditingController();
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUrdu
            ? '${staff.name} کی ملازمت ختم کریں؟'
            : 'Terminate ${staff.name}?'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: isUrdu
                ? 'ختم کرنے کی وجہ لکھیں (لازمی)'
                : 'Enter reason for termination (required)',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) return;
              Navigator.pop(ctx);
              await _terminate(staff, reason);
            },
            child: Text(
              isUrdu ? 'ختم کریں' : 'Terminate',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _terminate(BusinessStaffModel staff, String reason) async {
    if (ref.read(_staffMgmtUiProvider).actionBusy) return;
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    if (uid.isEmpty) return;

    ref.read(_staffMgmtUiProvider.notifier).setActionBusy(true);
    try {
      await ref.read(businessServiceProvider).terminateStaff(
            businessUid: uid,
            businessName: biz?.companyName ?? 'SahulatGhar Business',
            workerId: staff.workerId,
            reason: reason,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${staff.name} terminated.'),
            backgroundColor: AppColors.green,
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
        ref.read(_staffMgmtUiProvider.notifier).setActionBusy(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);
    final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final selectedFilter = ref.watch(staffFilterProvider);
    final filterKey = _filterKey(selectedFilter);
    final biz = ref.watch(currentBusinessModelProvider).value;
    final counters = biz?.counters ?? const BusinessCounters();

    final uiState = ref.watch(_staffMgmtUiProvider);
    final limit = uiState.limit;
    final staffAsync = uid.isNotEmpty
        ? ref.watch(
            _staffStreamProvider((uid: uid, filter: filterKey, limit: limit)))
        : const AsyncValue<List<BusinessStaffModel>>.data([]);
    final staffList = staffAsync.value ?? const <BusinessStaffModel>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0.5,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFF1E293B),
                  size: 22,
                ),
              )
            : null,
        title: Text(
          strings.staffManagement,
          style: const TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_horiz,
              color: Color(0xFF1E293B),
              size: 24,
            ),
            onSelected: (value) {
              if (value == 'contracts') {
                Navigator.of(context, rootNavigator: true)
                    .pushNamed(AppRoutes.businessStaffContracts);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'contracts',
                child: Row(
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      size: 18,
                      color: AppColors.navy,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      strings.staffAndContracts,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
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
              const SizedBox(height: 12),

              // Filter Chips (All, Active, Leave, Term)
              _FilterChips(counters: counters),

              const SizedBox(height: 12),

              // Staff List
              Expanded(
                child: staffAsync.isLoading && staffList.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : staffAsync.hasError && staffList.isEmpty
                        ? Center(
                            child: Text(
                              'Error loading staff',
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          )
                        : staffList.isEmpty
                            ? Center(
                                child: Text(
                                  strings.isUrdu
                                      ? 'ابھی کوئی اسٹاف موجود نہیں ہے'
                                      : 'No staff found in this category.',
                                  style: const TextStyle(
                                      color: AppColors.textGrey),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.fromLTRB(pad, 4, pad, 12),
                                itemCount: staffList.length +
                                    (staffList.length >= limit ? 1 : 0),
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, i) {
                                  if (i == staffList.length) {
                                    return Center(
                                      child: TextButton(
                                        onPressed: () => ref
                                            .read(_staffMgmtUiProvider.notifier)
                                            .loadMore(),
                                        child: Text(strings.isUrdu
                                            ? 'مزید لوڈ کریں'
                                            : 'Load more'),
                                      ),
                                    );
                                  }
                                  final item = staffList[i];
                                  return _StaffCard(
                                    staff: item,
                                    onTap: () => _openActionSheet(item),
                                  );
                                },
                              ),
              ),

              // Bottom "Add Staff" Button -> opens Bulk Job Post to hire
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 18),
                child: Center(
                  child: SizedBox(
                    width: 140,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true)
                            .pushNamed(AppRoutes.businessJobPost);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E7A45),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        strings.addStaff,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _FilterChips extends ConsumerWidget {
  final BusinessCounters counters;

  const _FilterChips({required this.counters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(staffFilterProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);

    final items = <StaffFilter, String>{
      StaffFilter.all: '${strings.allFilter} (${counters.total})',
      StaffFilter.active: '${strings.active} (${counters.active})',
      StaffFilter.leave: '${strings.leaveFilter} (${counters.leave})',
      StaffFilter.terminated: '${strings.termFilter} (${counters.terminated})',
    };

    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad),
        children: items.entries.map((e) {
          final isSelected = e.key == selected;
          final isActiveChip = e.key == StaffFilter.active;

          Color bg = Colors.white;
          Color border = const Color(0xFFE2E8F0);
          Color text = const Color(0xFF334155);

          if (isSelected) {
            bg = const Color(0xFF16365C);
            border = const Color(0xFF16365C);
            text = Colors.white;
          } else if (isActiveChip) {
            bg = const Color(0xFFEAF7EE);
            border = const Color(0xFF1E7A45);
            text = const Color(0xFF1E7A45);
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => ref.read(staffFilterProvider.notifier).select(e.key),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: border,
                    width: (isActiveChip && !isSelected) ? 1.4 : 1.0,
                  ),
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 13),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: text,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StaffCard extends ConsumerWidget {
  final BusinessStaffModel staff;
  final VoidCallback onTap;

  const _StaffCard({required this.staff, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    Color badgeBg;
    String badgeText;

    switch (staff.status) {
      case 'leave':
        badgeBg = const Color(0xFFEA580C);
        badgeText = strings.leaveFilter;
        break;
      case 'terminated':
        badgeBg = const Color(0xFF64748B);
        badgeText = strings.termFilter;
        break;
      default:
        badgeBg = const Color(0xFF1E7A45);
        badgeText = strings.active;
        break;
    }

    final parts = staff.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? 'S'
        : (parts.length == 1
            ? parts.first[0].toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: const Color(0xFF1E3A5F),
              backgroundImage:
                  (staff.photoUrl != null && staff.photoUrl!.isNotEmpty)
                      ? NetworkImage(staff.photoUrl!)
                      : null,
              child: (staff.photoUrl == null || staff.photoUrl!.isEmpty)
                  ? Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    staff.roleTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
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
