import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';

import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_details.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/submit_bid.dart';

class WorkerJobDetailsScreen extends ConsumerWidget {
  const WorkerJobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(workerJobDetailsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    void openSubmitBid() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WorkerSubmitBidScreen()),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                children: [
                  // Header
                  WorkerJobDetailsHeader(
                    onBack: () => Navigator.maybePop(context),
                  ),

                  // Job Details
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [WorkerJobDetailsContent(job: job)],
                    ),
                  ),

                  // Bottom Buttons
                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: 16,
                      top: 8,
                    ),
                    child: WorkerJobActionButtons(onSubmitBid: openSubmitBid),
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
