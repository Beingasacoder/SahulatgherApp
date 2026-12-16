import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/booking/assigning_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerProfileCard extends ConsumerWidget {
  final WorkerAssignedModel worker;

  const WorkerProfileCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: (worker.image.startsWith('http://') ||
                        worker.image.startsWith('https://'))
                    ? Image.network(
                        worker.image,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildAvatarFallback(worker.name),
                      )
                    : _buildAvatarFallback(worker.name),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 5,
                      children: [
                        Text(
                          worker.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isUrdu ? 'تصدیق شدہ' : 'VERIFIED',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      worker.role,
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.orange,
                        ),
                        Text(
                          worker.rating,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.navy,
                          ),
                        ),
                        Text(
                          '(${worker.completedTasks})',
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: AppColors.border, height: 1),
          ),
          _InfoRow(
            label: isUrdu ? 'شروع ہونے کی تاریخ' : 'Start Date',
            value: worker.startDate,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: isUrdu ? 'ماہانہ تنخواہ' : 'Monthly Salary',
            value: worker.salary,
            valueColor: AppColors.green,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: isUrdu ? 'کام کے اوقات' : 'Working Hours',
            value: worker.workingHours,
          ),
          if (worker.workDays.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoRow(
              label: isUrdu ? 'کام کے دن' : 'Work Days',
              value: worker.workDays,
            ),
          ],
          if (worker.trialEndDate.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoRow(
              label: isUrdu ? 'ٹرائل ختم ہونے کی تاریخ' : 'Trial End Date',
              value: worker.trialEndDate,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(String name) {
    final clean = name.trim();
    final initial = clean.isNotEmpty ? clean[0].toUpperCase() : 'W';
    return Container(
      width: 60,
      height: 60,
      color: const Color(0xFFF1F8F4),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.green,
        ),
      ),
    );
  }
}

class CoordinatorCard extends ConsumerWidget {
  final WorkerAssignedModel worker;
  final VoidCallback onChat;

  const CoordinatorCard({
    super.key,
    required this.worker,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.navy,
            child: Text(
              worker.coordinatorInitials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUrdu
                      ? 'کوآرڈینیٹر کی طرف سے تفویض کردہ'
                      : 'Assigned by Coordinator',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  worker.coordinatorName,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            color: AppColors.navy,
            onTap: onChat,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.navy,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
    boxShadow: const [
      BoxShadow(
        color: Color(0x08000000),
        blurRadius: 10,
        offset: Offset(0, 2),
      ),
    ],
  );
}
