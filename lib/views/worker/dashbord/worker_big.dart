import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/dashbord_widget.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/submit_bid.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/worker_detail_widget.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/chat_screen.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_detail.dart';

class WorkerBidsScreen extends ConsumerStatefulWidget {
  final bool showBackButton;
  final VoidCallback? onBack;

  const WorkerBidsScreen({super.key, this.showBackButton = true, this.onBack});

  @override
  ConsumerState<WorkerBidsScreen> createState() => _WorkerBidsScreenState();
}

class _WorkerBidsScreenState extends ConsumerState<WorkerBidsScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myBidsProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(myBidsProvider.notifier).loadMore();
    }
  }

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

  Future<void> _confirmWithdraw(
    BuildContext context,
    WidgetRef ref,
    Bid bid,
    AppStrings strings,
  ) async {
    final isUrdu = strings.isUrdu;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUrdu ? 'بڈ واپس لیں؟' : 'Withdraw Bid?'),
        content: Text(
          isUrdu
              ? 'کیا آپ واقعی اس کام سے اپنی بڈ واپس لینا چاہتے ہیں؟'
              : 'Are you sure you want to withdraw your bid on this job?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isUrdu ? 'ہاں، واپس لیں' : 'Withdraw',
              style: const TextStyle(
                  color: Color(0xFFDC2626), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) return;
      try {
        await ref.read(bidRepositoryProvider).withdrawBid(
              uid: user.uid,
              jobId: bid.jobId,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isUrdu
                    ? 'بڈ کامیابی سے واپس لے لی گئی'
                    : 'Bid withdrawn successfully',
              ),
              backgroundColor: AppColors.navy,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
        }
      }
    }
  }

  void _onEditBid(BuildContext context, Bid bid) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerSubmitBidScreen(
          jobId: bid.jobId,
          jobTitle: bid.jobTitle,
          initialPrice: bid.price,
          initialEta: bid.etaLabel,
          initialMessage: bid.message,
          initialPortfolio: bid.portfolio,
          isEditing: true,
        ),
      ),
    );
  }

  Future<void> _onChatWithClient(BuildContext context, Bid bid) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    String targetClientId = bid.clientId ?? '';
    String clientName = bid.clientName;

    // 1. If targetClientId is missing, check jobs/{bid.jobId}
    if (targetClientId.isEmpty && bid.jobId.isNotEmpty) {
      try {
        final jobDoc = await FirebaseFirestore.instance
            .collection('jobs')
            .doc(bid.jobId)
            .get();
        if (jobDoc.exists) {
          final data = jobDoc.data();
          targetClientId =
              (data?['clientId'] ?? data?['userId'] ?? data?['postedBy'])
                      ?.toString()
                      .trim() ??
                  '';
          if (clientName == 'Client' || clientName.isEmpty) {
            clientName =
                (data?['clientName'] ?? data?['customerName'] ?? 'Client')
                    .toString();
          }
        }
      } catch (_) {}
    }

    // 2. Fallback: check bookings/{bid.bookingId} or bookings for this job+worker
    if (targetClientId.isEmpty &&
        bid.bookingId != null &&
        bid.bookingId!.trim().isNotEmpty) {
      try {
        final bDoc = await FirebaseFirestore.instance
            .collection('bookings')
            .doc(bid.bookingId!.trim())
            .get();
        if (bDoc.exists) {
          final data = bDoc.data();
          targetClientId =
              (data?['clientId'] ?? data?['customerId'] ?? '')
                  .toString()
                  .trim();
          if (clientName == 'Client' || clientName.isEmpty) {
            clientName =
                (data?['clientName'] ?? data?['customerName'] ?? 'Client')
                    .toString();
          }
        }
      } catch (_) {}
    }

    if (targetClientId.isEmpty && bid.jobId.isNotEmpty) {
      try {
        final bSnap = await FirebaseFirestore.instance
            .collection('bookings')
            .where('jobId', isEqualTo: bid.jobId)
            .where('workerId', isEqualTo: user.uid)
            .limit(1)
            .get();
        if (bSnap.docs.isNotEmpty) {
          final data = bSnap.docs.first.data();
          targetClientId =
              (data['clientId'] ?? data['customerId'] ?? '').toString().trim();
          if (clientName == 'Client' || clientName.isEmpty) {
            clientName =
                (data['clientName'] ?? data['customerName'] ?? 'Client')
                    .toString();
          }
        }
      } catch (_) {}
    }

    if (targetClientId.isEmpty) {
      if (context.mounted) {
        final isUrdu = ref.read(appStringsProvider).isUrdu;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isUrdu
                  ? 'کلائنٹ کی تفصیلات دستیاب نہیں ہیں۔'
                  : 'Client details not available for chat.',
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
      return;
    }

    // Resolve client's real name from users collection if generic
    if (clientName == 'Client' || clientName.isEmpty) {
      try {
        final uDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(targetClientId)
            .get();
        if (uDoc.exists) {
          final real = (uDoc.data()?['name'] ?? uDoc.data()?['fullName'])
              ?.toString()
              .trim();
          if (real != null && real.isNotEmpty) {
            clientName = real;
          }
        }
      } catch (_) {}
    }

    final worker = ref.read(currentWorkerProfileProvider).value;
    final chatSvc = ref.read(chatServiceProvider);
    String cId = chatSvc.chatId(user.uid, targetClientId);
    try {
      cId = await chatSvc.getOrCreateChatRoom(
        user.uid,
        targetClientId,
        bookingId: bid.bookingId,
        otherName: clientName,
        myName: worker?.name,
        jobTitle: bid.jobTitle,
        myRole: 'worker',
        otherRole: 'client',
      );
    } catch (_) {}

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerChatDetailScreen(
          chatId: cId,
          otherUserId: targetClientId,
          bookingId: bid.bookingId,
          clientName: clientName,
          jobTitle: bid.jobTitle,
        ),
      ),
    );
  }

  String _emptyMessageForTab(MyBidFilter filter, bool isUrdu) {
    switch (filter) {
      case MyBidFilter.pending:
        return isUrdu
            ? 'کوئی زیر التواء بڈ موجود نہیں ہے'
            : 'No pending bids right now';
      case MyBidFilter.accepted:
        return isUrdu
            ? 'ابھی تک کوئی بڈ منظور نہیں ہوئی'
            : 'No accepted bids yet';
      case MyBidFilter.completed:
        return isUrdu
            ? 'ابھی تک کوئی کام مکمل نہیں ہوا'
            : 'No completed jobs yet';
      case MyBidFilter.rejected:
        return isUrdu ? 'کوئی مسترد شدہ بڈ نہیں ہے' : 'No rejected bids';
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  showBackButton: widget.showBackButton,
                  onBack: widget.onBack ?? () => Navigator.maybePop(context),
                  onMore: () => _showOptionsBottomSheet(context, ref, strings),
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
                  completedCount: bidsState.completedCount,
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
                                    height: MediaQuery.of(context).size.height *
                                        0.4,
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            bidsState.error != null
                                                ? Icons.error_outline_rounded
                                                : Icons.assignment_outlined,
                                            size: 52,
                                            color: bidsState.error != null
                                                ? const Color(0xFFEF4444)
                                                : const Color(0xFFCBD5E1),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            bidsState.error != null
                                                ? (isUrdu
                                                    ? 'ڈیٹا لوڈ کرنے میں مسئلہ پیش آیا'
                                                    : 'Could not load bids')
                                                : _emptyMessageForTab(
                                                    bidsState.filter, isUrdu),
                                            style: TextStyle(
                                              color: bidsState.error != null
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFF94A3B8),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          if (bidsState.error != null) ...[
                                            const SizedBox(height: 16),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.green,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                              onPressed: notifier.refresh,
                                              icon: const Icon(Icons.refresh,
                                                  size: 18),
                                              label: Text(isUrdu
                                                  ? 'دوبارہ کوشش کریں'
                                                  : 'Retry'),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                controller: _scrollController,
                                padding: EdgeInsets.all(horizontalPadding),
                                itemCount: bidsState.bids.length +
                                    (bidsState.isLoadingMore ? 1 : 0),
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  if (index >= bidsState.bids.length) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 16),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.green,
                                        ),
                                      ),
                                    );
                                  }

                                  final bid = bidsState.bids[index];

                                  return WorkerBidCard(
                                    bid: bid,
                                    onTap: () {
                                      if (bid.status == BidStatus.accepted ||
                                          bid.status == BidStatus.completed) {
                                        // Accepted bids open Booking Detail
                                        final bId = (bid.bookingId != null &&
                                                bid.bookingId!
                                                    .trim()
                                                    .isNotEmpty)
                                            ? bid.bookingId!.trim()
                                            : null;
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                WorkerBookingDetailScreen(
                                              bookingId: bId,
                                            ),
                                          ),
                                        );
                                      } else {
                                        // Pending, rejected, withdrawn bids open Job Detail in view mode
                                        final jId = bid.jobId.trim().isNotEmpty
                                            ? bid.jobId.trim()
                                            : (bid.id.trim().isNotEmpty
                                                ? bid.id.trim()
                                                : 'job_101');
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                WorkerJobDetailsScreen(
                                              jobId: jId,
                                              initialBid: bid,
                                              isViewOnly: true,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    onChat: () =>
                                        _onChatWithClient(context, bid),
                                    onEdit: bid.status == BidStatus.pending
                                        ? () => _onEditBid(context, bid)
                                        : null,
                                    onWithdraw: bid.status == BidStatus.pending
                                        ? () => _confirmWithdraw(
                                            context, ref, bid, strings)
                                        : null,
                                    onViewBooking:
                                        bid.status == BidStatus.accepted
                                            ? () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        WorkerBookingDetailScreen(
                                                      bookingId: bid.bookingId,
                                                    ),
                                                  ),
                                                );
                                              }
                                            : null,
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
