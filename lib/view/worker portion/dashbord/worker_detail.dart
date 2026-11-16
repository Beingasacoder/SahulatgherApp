import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Dashbord_provider.dart';

import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/worker_details.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/bids%20screen/submit_bid.dart';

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
