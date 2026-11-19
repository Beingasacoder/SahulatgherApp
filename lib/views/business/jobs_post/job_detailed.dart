import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/job_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';

class JobDetailsScreen extends ConsumerWidget {
  const JobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobProvider);
    final applicants = ref.watch(applicantsProvider);
    final tab = ref.watch(jobTabProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final pad = Responsive.horizontalPadding(context);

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
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz),
            color: Colors.white,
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
              // Job summary
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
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
                          job.salary,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 18),
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isUrdu
                              ? 'پوسٹ کیا گیا: ${job.postedDate}'
                              : 'Posted: ${job.postedDate}',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 13),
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
                          job.location,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 13),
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
                              ? 'درکار: ${job.requiredWorkers} کاریگر'
                              : 'Required: ${job.requiredWorkers} Workers',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isUrdu
                              ? '${job.filledWorkers}/${job.requiredWorkers} پر ہو گئیں'
                              : '${job.filledWorkers}/${job.requiredWorkers} Filled',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 13),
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
                        value: job.fillProgress,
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
                    ? const ['امیدوار (8)', 'شارٹ لسٹ (3)', 'بھرتی شدہ (2)']
                    : const ['Applicants (8)', 'Shortlist (3)', 'Hired (2)'],
                selectedIndex: tab,
                onChanged: (i) => ref.read(jobTabProvider.notifier).select(i),
              ),

              Expanded(
                child: Container(
                  color: AppColors.background,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(pad, 12, pad, 12),
                    children: [
                      if (tab == 2) ...[
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.businessStaff,
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF86EFAC),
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
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF15803D),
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
                      ...applicants.map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ApplicantCard(applicant: a),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 12),
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isUrdu
                              ? 'تمام امیدواروں کو کامیابی سے شارٹ لسٹ کر دیا گیا ہے۔'
                              : 'All applicants successfully shortlisted.',
                        ),
                        backgroundColor: AppColors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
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
                  child: Text(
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
  final ApplicantModel applicant;

  const _ApplicantCard({required this.applicant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    void openInterviewChat() {
      Navigator.of(context).pushNamed(
        AppRoutes.businessChat,
        arguments: {
          'name': applicant.name,
          'role': applicant.specialty,
        },
      );
    }

    return Container(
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
              InkWell(
                onTap: openInterviewChat,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.navy,
                  child: Text(
                    applicant.initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.fontSize(context, 12),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applicant.name,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 15),
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '★ ${applicant.rating} · ${applicant.specialty}',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 13),
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                applicant.expectedSalary,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF15803D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isUrdu
                              ? '${applicant.name} کو شارٹ لسٹ کر دیا گیا ہے۔'
                              : '${applicant.name} shortlisted.',
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    side: const BorderSide(color: AppColors.green, width: 1.5),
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
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: openInterviewChat,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEA580C),
                    minimumSize: const Size.fromHeight(38),
                    side:
                        const BorderSide(color: Color(0xFFEA580C), width: 1.5),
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
            ],
          ),
        ],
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
