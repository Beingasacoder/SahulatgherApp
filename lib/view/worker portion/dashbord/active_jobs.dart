import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/active_jobs.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/bids%20screen/worker_detail_widget.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/chat%20screen/chat_screen.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Job_compleat.dart';

class WorkerActiveJobsScreen extends ConsumerWidget {
  const WorkerActiveJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(workerActiveJobsProvider);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            WorkerActiveJobsHeader(onBack: () => Navigator.maybePop(context)),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: jobs.isEmpty
                      ? Center(
                          child: Text(
                            strings.isUrdu
                                ? 'کوئی فعال کام دستیاب نہیں'
                                : 'No active jobs available',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.all(horizontalPadding),
                          itemCount: jobs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final job = jobs[index];

                            return WorkerActiveJobCard(
                              job: job,

                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const WorkerBookingDetailScreen(),
                                  ),
                                );
                              },

                              onChat: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        WorkerChatDetailScreen(
                                      clientName: job.clientName,
                                      jobTitle: strings.isUrdu
                                          ? (job.urduServiceTitle ??
                                              job.serviceTitle)
                                          : job.serviceTitle,
                                    ),
                                  ),
                                );
                              },

                              onAction: () {
                                if (job.isInProgress) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const WorkerKaamMukammalScreen(),
                                    ),
                                  );
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const WorkerBookingDetailScreen(),
                                    ),
                                  );
                                }
                              },
                            );
                          },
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
