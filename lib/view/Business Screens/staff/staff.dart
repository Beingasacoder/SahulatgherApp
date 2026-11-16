import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/business%20modal/staff_modal.dart';
import 'package:sahulatgher/theme/app_color.dart';

class StaffManagementScreen extends ConsumerWidget {
  const StaffManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffListProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(strings.staffManagement),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const _FilterChips(),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  itemCount: staff.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _StaffCard(staff: staff[i]),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 12, pad, 16),
                child: SizedBox(
                  width: Responsive.wp(context, 40).clamp(140.0, 220.0),
                  height: Responsive.buttonHeight(context),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),

                    onPressed: () {},
                    child: Text(
                      strings.addStaff,
                      style: const TextStyle(color: Colors.white),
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
  const _FilterChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(staffFilterProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);

    final items = <StaffFilter, String>{
      StaffFilter.all: '${strings.allStaff} (15)',
      StaffFilter.active: '${strings.active} (12)',
      StaffFilter.leave: '${strings.offDuty} (2)',
      StaffFilter.terminated: strings.isUrdu ? 'فارغ (1)' : 'Term (1)',
    };

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad),
        children: items.entries.map((e) {
          final isSelected = e.key == selected;
          final isActiveChip = e.key == StaffFilter.active;

          Color bg = Colors.white;
          Color border = AppColors.border;
          Color text = AppColors.navy;

          if (isSelected && e.key == StaffFilter.all) {
            bg = AppColors.navy;
            border = AppColors.navy;
            text = Colors.white;
          } else if (isActiveChip) {
            bg = AppColors.greenLight;
            border = AppColors.green;
            text = AppColors.green;
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => ref.read(staffFilterProvider.notifier).select(e.key),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border),
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 13),
                    fontWeight: FontWeight.w600,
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

  const _StaffCard({required this.staff});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context).textTheme;
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.navy,
            child: Text(
              staff.initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.fontSize(context, 12),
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
                  strings.isUrdu ? (staff.urduName ?? staff.name) : staff.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleMedium?.copyWith(
                    fontSize: Responsive.fontSize(context, 16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.isUrdu ? (staff.urduRole ?? staff.role) : staff.role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodyMedium?.copyWith(
                    fontSize: Responsive.fontSize(context, 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              strings.active,
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.fontSize(context, 13),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
