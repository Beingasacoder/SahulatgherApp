import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/business%20modal/business_jobs.dart';
import 'package:sahulatgher/theme/app_color.dart';

class BulkJobPostScreen extends ConsumerWidget {
  const BulkJobPostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positions = ref.watch(bulkJobProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(strings.newBulkJobPost),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              Text(
                strings.bulkJobSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Responsive.fontSize(context, 15),
                ),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < positions.length; i++) ...[
                _PositionCard(index: i + 1, position: positions[i]),
                const SizedBox(height: 16),
              ],
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(bulkJobProvider.notifier).addPosition(),
                icon: const Icon(Icons.add),
                label: Text(strings.addAnotherPosition),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(
                    Responsive.buttonHeight(context),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.businessJobDetails,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: Size.fromHeight(
                    Responsive.buttonHeight(context),
                  ),
                ),
                child: Text(
                  strings.postJobs,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PositionCard extends ConsumerWidget {
  final int index;
  final JobPositionModel position;

  const _PositionCard({required this.index, required this.position});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(bulkJobProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.isUrdu ? 'اسامی #$index کی تفصیلات' : 'Position #$index Details',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 18),
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              InkWell(
                onTap: () => notifier.removePosition(position.id),
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: strings.positionTitle,
            hint: 'Security Guards',
            initialValue: position.title,
          ),
          _LabeledField(
            label: strings.category,
            hint: 'Office & Corporate',
            initialValue: position.category,
          ),
          Row(
            children: [
              Expanded(
                child: Text(strings.workersNeeded, style: _labelStyle(context)),
              ),
              _CounterButton(
                icon: Icons.remove,
                onTap: () => notifier.decrement(position.id),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${position.workersNeeded}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 16),
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
              _CounterButton(
                icon: Icons.add,
                highlighted: true,
                onTap: () => notifier.increment(position.id),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: strings.location,
            hint: 'DHA Phase 8, Karachi',
            initialValue: position.location,
          ),
          _LabeledField(
            label: strings.monthlySalary,
            hint: 'Rs 20,000 - Rs 25,000/month',
            initialValue: position.salary,
          ),
        ],
      ),
    );
  }
}

TextStyle _labelStyle(BuildContext context) => TextStyle(
  fontSize: Responsive.fontSize(context, 14),
  fontWeight: FontWeight.w700,
  color: AppColors.navy,
);

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final String initialValue;

  const _LabeledField({
    required this.label,
    required this.hint,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle(context)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextFormField(
              key: ValueKey('$label-$initialValue'),
              initialValue: initialValue,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 14),
                color: AppColors.navy,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: Responsive.fontSize(context, 13.5),
                  color: const Color(0xFF9CA3AF),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.green,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  const _CounterButton({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.orange : AppColors.navy;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: highlighted ? AppColors.orangeLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted ? AppColors.orange : AppColors.border,
          ),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
