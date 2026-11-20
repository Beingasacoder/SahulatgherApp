import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/staff_modal.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';

class StaffManagementScreen extends ConsumerWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffList = ref.watch(filteredStaffProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final pad = Responsive.horizontalPadding(context);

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
                Navigator.pushNamed(context, AppRoutes.businessStaffContracts);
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
              const _FilterChips(),

              const SizedBox(height: 12),

              // Staff List
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(pad, 4, pad, 12),
                  itemCount: staffList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = staffList[i];
                    return _StaffCard(
                      staff: item,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.businessChat,
                          arguments: {
                            'name': isUrdu
                                ? (item.urduName ?? item.name)
                                : item.name,
                            'role': isUrdu
                                ? (item.urduRole ?? item.role)
                                : item.role,
                          },
                        );
                      },
                    );
                  },
                ),
              ),

              // Bottom "Add Staff" Button
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 18),
                child: Center(
                  child: SizedBox(
                    width: 140,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => _showAddStaffSheet(context, ref),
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

  void _showAddStaffSheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    StaffStatus selectedStatus = StaffStatus.active;
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.addStaff,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'نام' : 'Staff Name',
                      hintText: isUrdu ? 'جیسے محمد علی' : 'e.g. Muhammad Ali',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roleCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'شعبہ / کام' : 'Role / Profession',
                      hintText: isUrdu ? 'جیسے الیکٹریشن' : 'e.g. Electrician',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        isUrdu ? 'اسٹیٹس: ' : 'Status: ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<StaffStatus>(
                        value: selectedStatus,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem(
                            value: StaffStatus.active,
                            child: Text(
                              strings.active,
                              style: const TextStyle(color: Color(0xFF1E7A45)),
                            ),
                          ),
                          DropdownMenuItem(
                            value: StaffStatus.leave,
                            child: Text(
                              strings.leaveFilter,
                              style: const TextStyle(color: Color(0xFFEA580C)),
                            ),
                          ),
                          DropdownMenuItem(
                            value: StaffStatus.terminated,
                            child: Text(
                              strings.termFilter,
                              style: const TextStyle(color: Color(0xFF64748B)),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => selectedStatus = val);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final role = roleCtrl.text.trim();
                        if (name.isEmpty || role.isEmpty) return;

                        final newStaff = StaffModel(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: name,
                          role: role,
                          status: selectedStatus,
                        );

                        ref.read(staffListProvider.notifier).addStaff(newStaff);
                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isUrdu
                                  ? '$name کو عملہ میں شامل کر دیا گیا۔'
                                  : '$name successfully added to staff.',
                            ),
                            backgroundColor: const Color(0xFF1E7A45),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E7A45),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        strings.addStaff,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(staffFilterProvider);
    final counts = ref.watch(staffCountsProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);

    final items = <StaffFilter, String>{
      StaffFilter.all: '${strings.allFilter} (${counts[StaffFilter.all] ?? 15})',
      StaffFilter.active:
          '${strings.active} (${counts[StaffFilter.active] ?? 12})',
      StaffFilter.leave:
          '${strings.leaveFilter} (${counts[StaffFilter.leave] ?? 2})',
      StaffFilter.terminated:
          '${strings.termFilter} (${counts[StaffFilter.terminated] ?? 1})',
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
            bg = const Color(0xFF16365C); // Dark navy for selected
            border = const Color(0xFF16365C);
            text = Colors.white;
          } else if (isActiveChip) {
            bg = const Color(0xFFEAF7EE); // Light green background
            border = const Color(0xFF1E7A45); // Green border
            text = const Color(0xFF1E7A45); // Green text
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
  final StaffModel staff;
  final VoidCallback onTap;

  const _StaffCard({required this.staff, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    Color badgeBg;
    String badgeText;

    switch (staff.status) {
      case StaffStatus.active:
        badgeBg = const Color(0xFF1E7A45);
        badgeText = strings.active;
        break;
      case StaffStatus.leave:
        badgeBg = const Color(0xFFEA580C);
        badgeText = strings.leaveFilter;
        break;
      case StaffStatus.terminated:
        badgeBg = const Color(0xFF64748B);
        badgeText = strings.termFilter;
        break;
    }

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
              child: Text(
                staff.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? (staff.urduName ?? staff.name) : staff.name,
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
                    isUrdu ? (staff.urduRole ?? staff.role) : staff.role,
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
