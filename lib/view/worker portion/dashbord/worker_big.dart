import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/dashbord_widget.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/bids%20screen/worker_detail_widget.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/chat%20screen/chat_screen.dart';

class WorkerBidsScreen extends ConsumerWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const WorkerBidsScreen({super.key, this.showBackButton = true, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bidsState = ref.watch(workerBidsProvider);
    final notifier = ref.read(workerBidsProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: WorkerBidsHeader(
                  showBackButton: showBackButton,
                  onBack: onBack ?? () => Navigator.maybePop(context),
                  totalBids: bidsState.totalBids,
                  acceptedBids: bidsState.acceptedBids,
                  pendingBids: bidsState.pendingBids,
                ),
              ),
            ),

            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: WorkerBidFilterTabs(
                  selectedFilter: bidsState.selectedFilter,
                  onFilterChanged: notifier.changeFilter,
                ),
              ),
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: bidsState.filteredBids.isEmpty
                      ? Center(
                          child: Text(
                            strings.noBidsFound,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.all(horizontalPadding),
                          itemCount: bidsState.filteredBids.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final bid = bidsState.filteredBids[index];

                            return WorkerBidCard(
                              bid: bid,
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
                                    builder: (_) => WorkerChatDetailScreen(
                                      clientName: bid.clientName,
                                      jobTitle: 'Wiring Issue — Same Day',
                                    ),
                                  ),
                                );
                              },
                              onAccept: () {
                                notifier.acceptBid(bid.id);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Bid accepted successfully!'),
                                  ),
                                );
                              },
                              onReject: () {
                                notifier.rejectBid(bid.id);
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
