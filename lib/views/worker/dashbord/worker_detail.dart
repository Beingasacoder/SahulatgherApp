import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_details.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/submit_bid.dart';
import 'package:sahulatgher/views/worker/verification/worker_verification.dart';

class WorkerJobDetailsScreen extends ConsumerStatefulWidget {
  final String? jobId;
  final Bid? initialBid;
  final bool isViewOnly;
  final bool isFromDashboard;

  const WorkerJobDetailsScreen({
    super.key,
    this.jobId,
    this.initialBid,
    this.isViewOnly = false,
    this.isFromDashboard = false,
  });

  @override
  ConsumerState<WorkerJobDetailsScreen> createState() =>
      _WorkerJobDetailsScreenState();
}

class _WorkerJobDetailsScreenState
    extends ConsumerState<WorkerJobDetailsScreen> {
  Bid? _existingBid;
  bool _isLoadingBid = true;

  @override
  void initState() {
    super.initState();
    _existingBid = widget.initialBid;
    _checkExistingBid();
  }

  Future<void> _checkExistingBid() async {
    // If opened from dashboard where a bid has not been placed yet
    if (widget.isFromDashboard) {
      if (mounted) {
        setState(() {
          _existingBid = null;
          _isLoadingBid = false;
        });
      }
      return;
    }

    if (_existingBid != null) {
      if (mounted) {
        setState(() {
          _isLoadingBid = false;
        });
      }
      return;
    }

    final targetJobId = widget.jobId;
    if (targetJobId == null) {
      if (mounted) {
        setState(() {
          _existingBid = null;
          _isLoadingBid = false;
        });
      }
      return;
    }

    final user = ref.read(firebaseUserProvider).value;
    final uid = user?.uid ?? 'mock_worker_uid';

    // First check local MyBids provider
    final localBids = ref.read(myBidsProvider).bids;
    final match = localBids.where((b) => b.jobId == targetJobId).toList();
    if (match.isNotEmpty) {
      if (mounted) {
        setState(() {
          _existingBid = match.first;
          _isLoadingBid = false;
        });
      }
      return;
    }

    // Next check repository
    final repo = ref.read(bidRepositoryProvider);
    final bid = await repo.getMyBidForJob(targetJobId, uid);
    if (mounted) {
      setState(() {
        _existingBid = bid;
        _isLoadingBid = false;
      });
    }
  }

  void _openSubmitBid() {
    final verifState = ref.read(workerVerificationStateProvider).value;
    if (verifState != null && !verifState.isApproved) {
      final strings = ref.read(appStringsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'بولیاں لگانے کے لیے آپ کے اکاؤنٹ کی تصدیق لازمی ہے۔'
                : 'Account verification is required to place bids.',
          ),
          backgroundColor: const Color(0xFFDC2626),
          action: SnackBarAction(
            label: strings.isUrdu ? 'تصدیق کریں' : 'Verify',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WorkerVerificationStatusScreen(),
                ),
              );
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerSubmitBidScreen(
          jobId: widget.jobId ?? 'job_101',
        ),
      ),
    ).then((_) {
      if (!widget.isFromDashboard) {
        _checkExistingBid();
      }
    });
  }

  void _openEditBid(Bid bid) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerSubmitBidScreen(
          jobId: bid.jobId,
          jobTitle: bid.jobTitle,
          initialPrice: bid.price,
          initialEta: bid.etaLabel,
          initialMessage: bid.message,
          isEditing: true,
        ),
      ),
    ).then((_) => _checkExistingBid());
  }

  Future<void> _confirmWithdraw(AppStrings strings, Bid bid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          strings.isUrdu ? 'بولی واپس لیں؟' : 'Withdraw Bid?',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          strings.isUrdu
              ? 'کیا آپ واقعی اس کام سے اپنی بولی واپس لینا چاہتے ہیں؟'
              : 'Are you sure you want to withdraw your bid from this job?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              strings.isUrdu ? 'نہیں' : 'Cancel',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.isUrdu ? 'ہاں، واپس لیں' : 'Yes, Withdraw'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final user = ref.read(firebaseUserProvider).value;
      final uid = user?.uid ?? 'mock_worker_uid';
      final repo = ref.read(bidRepositoryProvider);

      try {
        await repo.withdrawBid(uid: uid, jobId: bid.jobId);
        ref.read(myBidsProvider.notifier).refresh();

        if (mounted) {
          setState(() {
            _existingBid = bid.copyWith(status: BidStatus.withdrawn);
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                strings.isUrdu
                    ? 'بولی کامیابی سے واپس لے لی گئی ہے۔'
                    : 'Bid withdrawn successfully.',
              ),
              backgroundColor: AppColors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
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

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(workerJobDetailsProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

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

                  // Job Details Content
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [
                        WorkerJobDetailsContent(job: job),
                      ],
                    ),
                  ),

                  // Bottom Action Area: Bid Summary if already bid, else Action Buttons
                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: 16,
                      top: 8,
                    ),
                    child: _isLoadingBid
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.green,
                                ),
                              ),
                            ),
                          )
                        : (_existingBid != null
                            ? _buildBidSummaryCard(
                                strings, isUrdu, _existingBid!)
                            : WorkerJobActionButtons(
                                onSubmitBid: _openSubmitBid)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBidSummaryCard(AppStrings strings, bool isUrdu, Bid bid) {
    final Color badgeColor;
    final String badgeText;

    switch (bid.status) {
      case BidStatus.pending:
        badgeColor = const Color(0xFFF59E0B);
        badgeText = isUrdu ? 'زیر التواء' : 'Pending';
        break;
      case BidStatus.accepted:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'منظور شدہ' : 'Accepted';
        break;
      case BidStatus.rejected:
        badgeColor = const Color(0xFFDC2626);
        badgeText = isUrdu ? 'مسترد' : 'Rejected';
        break;
      case BidStatus.withdrawn:
        badgeColor = const Color(0xFF64748B);
        badgeText = isUrdu ? 'واپس لی گئی' : 'Withdrawn';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'آپ کی جمع کروائی گئی بولی' : 'Your Submitted Bid',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Rs ${bid.price}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF15803D),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '· ${bid.etaLabel}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          if (bid.message.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              bid.message,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF475569),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (bid.status == BidStatus.pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _openEditBid(bid),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isUrdu ? 'بولی تبدیل کریں' : 'Edit Bid',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _confirmWithdraw(strings, bid),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isUrdu ? 'بولی واپس لیں' : 'Withdraw',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
