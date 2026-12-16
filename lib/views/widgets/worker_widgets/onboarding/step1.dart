import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/step1.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/category_icon_view.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/worker_help_support.dart';

class WorkerStepHeader extends ConsumerWidget {
  final int step;
  final String stepTitle;
  final VoidCallback onBack;
  final VoidCallback? onHelp;

  const WorkerStepHeader({
    super.key,
    required this.step,
    required this.stepTitle,
    required this.onBack,
    this.onHelp,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      color: AppColors.splashBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.horizontalPadding(context),
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: onBack,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.chevron_left_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            Text(
                              strings.back,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.fontSize(context, 13),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'SahulatGhar',
                        style: TextStyle(
                          color: AppColors.orange,
                          fontSize: Responsive.fontSize(context, 16),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onHelp ??
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const WorkerHelpSupportScreen(),
                                ),
                              );
                            },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.help_outline_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                strings.help,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: Responsive.fontSize(context, 13),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          strings.isUrdu ? 'مرحلہ $step از 4: $stepTitle' : 'Step $step of 4: $stepTitle',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: Responsive.fontSize(context, 13.5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${step * 25}%',
                        style: TextStyle(
                          color: AppColors.orange,
                          fontSize: Responsive.fontSize(context, 12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: step / 4,
                      backgroundColor: const Color(0xFF2B4A68),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.orange,
                      ),
                      minHeight: 4,
                    ),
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

class WorkerStepDots extends StatelessWidget {
  final int activeStep;

  const WorkerStepDots({
    super.key,
    required this.activeStep,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        final isActive = index < activeStep;

        return Container(
          margin: const EdgeInsets.only(left: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? AppColors.green
                : const Color(0xFFD1D5DB),
          ),
        );
      }),
    );
  }
}

class WorkerCategoryGrid extends StatelessWidget {
  final List<WorkerCategoryModel> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const WorkerCategoryGrid({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.width(context) < 340 ? 2 : 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final item = categories[index];
        final isSelected = selectedCategory == item.label;

        return InkWell(
          onTap: () => onSelected(item.label),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFF0FDF4)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.green
                    : const Color(0xFFE5E7EB),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CategoryIconView(
                    iconValue: item.iconString,
                    categoryName: item.label,
                    isUnskilled: !item.isSkilled,
                    color: isSelected ? AppColors.green : AppColors.navy,
                    size: Responsive.fontSize(context, 24),
                    fillContainer: true,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 12),
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: isSelected
                        ? AppColors.green
                        : AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}