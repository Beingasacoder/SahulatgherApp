import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/staff_contract.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';

class StaffContractsScreen extends ConsumerWidget {
  const StaffContractsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(staffContractsTabProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final pad = Responsive.horizontalPadding(context);

    final attendanceList = ref.watch(attendanceProvider);
    final contractsList = ref.watch(contractsProvider);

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
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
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
                        onTap: () =>
                            ref.read(staffContractsTabProvider.notifier).select(0),
                      ),
                    ),
                    Expanded(
                      child: _TopTabItem(
                        title: strings.tabContracts,
                        isSelected: selectedTab == 1,
                        onTap: () =>
                            ref.read(staffContractsTabProvider.notifier).select(1),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Body Content
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(pad, 14, pad, 24),
                  children: [
                    if (selectedTab == 0) ...[
                      // Link to Staff Management List
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.businessStaff);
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
                            border: Border.all(color: const Color(0xFFE2E8F0)),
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
                                      ? 'تمام عملہ کا انتظام (15 کاریگر)'
                                      : 'Manage All Staff Directory (15 Workers)',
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

                      // Attendance View
                      // Date Row
                      Text(
                        isUrdu
                            ? 'آج — 15 نومبر 2024 (جمعہ)'
                            : 'Aaj — 15 Nov 2024 (Jumma)',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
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
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _SummaryChip(
                              color: const Color(0xFF16A34A),
                              label: isUrdu ? 'حاضر: 2' : 'Present: 2',
                            ),
                            _SummaryChip(
                              color: const Color(0xFFEA580C),
                              label: isUrdu ? 'لیٹ: 1' : 'Late: 1',
                            ),
                            _SummaryChip(
                              color: const Color(0xFFDC2626),
                              label: isUrdu ? 'غیر حاضر: 1' : 'Absent: 1',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Staff Attendance Cards
                      ...attendanceList.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _AttendanceCard(
                            item: item,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.businessChat,
                                arguments: {
                                  'name': item.name,
                                  'role': item.role,
                                },
                              );
                            },
                          ),
                        );
                      }),

                      const SizedBox(height: 16),

                      // Active Contracts Heading
                      Text(
                        '${strings.activeContractsTitle} (${contractsList.length})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Contracts Cards
                      ...contractsList.map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ContractCard(
                            contract: c,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.businessChat,
                                arguments: {
                                  'name': c.name,
                                  'role': c.role,
                                },
                              );
                            },
                          ),
                        );
                      }),
                    ] else ...[
                      // Contracts View
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${strings.activeContractsTitle} (${contractsList.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add, size: 16),
                            label: Text(
                              isUrdu ? 'نیا معاہدہ' : 'New Contract',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      ...contractsList.map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ContractCard(
                            contract: c,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.businessChat,
                                arguments: {
                                  'name': c.name,
                                  'role': c.role,
                                },
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ],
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
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.green : const Color(0xFF64748B),
            ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceModel item;
  final VoidCallback onTap;

  const _AttendanceCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String badgeText;

    switch (item.status) {
      case AttendanceStatus.present:
        badgeColor = const Color(0xFF15803D); // Green
        badgeText = 'Hazir';
        break;
      case AttendanceStatus.late:
        badgeColor = const Color(0xFFEA580C); // Orange
        badgeText = 'Late';
        break;
      case AttendanceStatus.absent:
        badgeColor = const Color(0xFFEA580C); // Orange/Red
        badgeText = 'Absent';
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF1E2D3B),
              child: Text(
                item.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Staff Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.role} · In: ${item.checkIn}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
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
  final ContractModel contract;
  final VoidCallback onTap;

  const _ContractCard({required this.contract, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  contract.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  contract.monthlyPay,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF15803D),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${contract.role} · Start: ${contract.startDate}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Renewal Date: ${contract.renewalDate}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFFEA580C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
