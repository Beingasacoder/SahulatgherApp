import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/bid%20widgets/submit_bid.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_dashbord.dart';

class WorkerSubmitBidScreen extends ConsumerStatefulWidget {
  const WorkerSubmitBidScreen({super.key});

  @override
  ConsumerState<WorkerSubmitBidScreen> createState() =>
      _WorkerSubmitBidScreenState();
}

class _WorkerSubmitBidScreenState
    extends ConsumerState<WorkerSubmitBidScreen> {
  late final TextEditingController _priceController;
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();

    final bid = ref.read(workerSubmitBidProvider);

    _priceController = TextEditingController(text: bid.price);
    _messageController = TextEditingController(text: bid.message);
  }

  @override
  void dispose() {
    _priceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submitBid(AppStrings strings) {
    final bid = ref.read(workerSubmitBidProvider);

    if (bid.price.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.pleaseEnterBidAmount),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.bidSubmittedSuccess),
        backgroundColor: AppColors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkerDashboardScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bid = ref.watch(workerSubmitBidProvider);
    final strings = ref.watch(appStringsProvider);
    final maxWidth = Responsive.contentMaxWidth(context);

    final durationOptions =
        WorkerSubmitBidNotifier.durationOptions;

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
                  WorkerSubmitBidHeader(
                    onBack: () => Navigator.maybePop(context),
                  ),

                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(
                        Responsive.horizontalPadding(context),
                      ),
                      children: [
                        const WorkerBidJobTag(),

                        const SizedBox(height: 20),

                        WorkerBidSectionTitle(
                          title: strings.yourPrice,
                        ),

                        const SizedBox(height: 8),

                        WorkerBidPriceField(
                          controller: _priceController,
                          onChanged: (value) {
                            ref
                                .read(workerSubmitBidProvider.notifier)
                                .updatePrice(value);
                          },
                        ),

                        const SizedBox(height: 20),

                        WorkerBidSectionTitle(
                          title: strings.howLongWillJobTake,
                        ),

                        const SizedBox(height: 8),

                        WorkerBidDurationDropdown(
                          selectedDuration: bid.duration,
                          options: durationOptions,
                          onChanged: (value) {
                            ref
                                .read(workerSubmitBidProvider.notifier)
                                .updateDuration(value);
                          },
                        ),

                        const SizedBox(height: 20),

                        WorkerBidSectionTitle(
                          title: strings.messageToClient,
                        ),

                        const SizedBox(height: 8),

                        WorkerBidMessageField(
                          controller: _messageController,
                          onChanged: (value) {
                            ref
                                .read(workerSubmitBidProvider.notifier)
                                .updateMessage(value);
                          },
                        ),

                        const SizedBox(height: 20),

                        WorkerBidSectionTitle(
                          title: strings.portfolioImagesOptional,
                        ),

                        const SizedBox(height: 10),

                        const WorkerBidPortfolio(),

                        const SizedBox(height: 20),

                        const WorkerVerifiedProfileBanner(),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(
                      left: Responsive.horizontalPadding(context),
                      right: Responsive.horizontalPadding(context),
                      bottom: 16,
                      top: 8,
                    ),
                    child: WorkerSubmitBidButton(
                      onPressed: () => _submitBid(strings),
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
