import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/dashbord_widget.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/worker_detail_widget.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/chat_screen.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_detail.dart';

class WorkerBidsScreen extends ConsumerWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const WorkerBidsScreen({super.key, this.showBackButton = true, this.onBack});

  void _showOptionsBottomSheet(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    strings.isUrdu ? 'بڈز تازہ کریں' : 'Refresh Bids',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    ref.read(myBidsProvider.notifier).refresh();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          strings.isUrdu
                              ? 'بڈز اپ ڈیٹ ہو گئی ہیں'
                              : 'Bids refreshed successfully',
                        ),
                        backgroundColor: AppColors.green,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.sort_rounded,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    strings.isUrdu
                        ? 'تاریخ کے مطابق ترتیب دیں'
                        : 'Sort by Latest',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bidsState = ref.watch(myBidsProvider);
    final notifier = ref.read(myBidsProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Dark Navy Top Bar
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: WorkerBidsHeader(
                  showBackButton: showBackButton,
                  onBack: onBack ?? () => Navigator.maybePop(context),
                  onMore: () =>
                      _showOptionsBottomSheet(context, ref, strings),
                ),
              ),
            ),

            // Filter Tabs: Pending (count), Accepted (count), Rejected (count)
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: WorkerBidFilterTabs(
                  selectedFilter: bidsState.filter.index,
                  onFilterChanged: (idx) {
                    notifier.setFilter(MyBidFilter.values[idx]);
                  },
                  pendingCount: bidsState.pendingCount,
                  acceptedCount: bidsState.acceptedCount,
                  rejectedCount: bidsState.rejectedCount,
                ),
              ),
            ),

            // Pull to Refresh Bid Card List
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: RefreshIndicator(
                    onRefresh: notifier.refresh,
                    color: AppColors.green,
                    child: bidsState.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.green,
                            ),
                          )
                        : bidsState.bids.isEmpty
                            ? ListView(
                                padding: EdgeInsets.all(horizontalPadding),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.4,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.assignment_outlined,
                                            size: 52,
                                            color: Color(0xFFCBD5E1),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            isUrdu
                                                ? 'اس کیٹیگری میں کوئی بڈ موجود نہیں'
                                                : 'No bids in this category',
                                            style: const TextStyle(
                                              color: Color(0xFF94A3B8),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: EdgeInsets.all(horizontalPadding),
                                itemCount: bidsState.bids.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final bid = bidsState.bids[index];

                                  return WorkerBidCard(
                                    bid: bid,
                                    onTap: () {
                                      if (bid.status == BidStatus.accepted) {
                                        // Accepted bids open Booking Detail
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const WorkerBookingDetailScreen(),
                                          ),
                                        );
                                      } else {
                                        // Pending, rejected, withdrawn bids open Job Detail in view mode
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                WorkerJobDetailsScreen(
                                              jobId: bid.jobId,
                                              initialBid: bid,
                                              isViewOnly: true,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    onChat: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              WorkerChatDetailScreen(
                                            clientName: bid.clientName,
                                            jobTitle: bid.jobTitle,
                                          ),
                                        ),
                                      );
                                    },
                                    onAccept: () {
                                      // Local confirmation
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isUrdu
                                                ? 'بڈ منظور ہو گئی ہے! اب یہ جابز میں شامل ہے۔'
                                                : 'Bid accepted! Now visible in active jobs.',
                                          ),
                                          backgroundColor: AppColors.green,
                                          duration:
                                              const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    onReject: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isUrdu
                                                ? 'بڈ مسترد کر دی گئی ہے۔'
                                                : 'Bid rejected.',
                                          ),
                                          backgroundColor:
                                              const Color(0xFFDC2626),
                                          duration:
                                              const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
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
