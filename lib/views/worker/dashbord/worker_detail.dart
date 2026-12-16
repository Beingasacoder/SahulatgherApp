import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_details.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/submit_bid.dart';
import 'package:sahulatgher/views/worker/verification/worker_verification.dart';

final _myBidForJobStreamProvider = StreamProvider.autoDispose
    .family<Bid?, ({String jobId, String uid})>((ref, arg) {
  return ref.read(bidRepositoryProvider).streamMyBidForJob(arg.jobId, arg.uid);
});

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
  void _openSubmitBid() {
    final verifState = ref.read(workerVerificationStateProvider).value;
    final currentWorker = ref.read(currentWorkerProfileProvider).value;
    if (currentWorker?.employedBy != null &&
        currentWorker!.employedBy!.trim().isNotEmpty) {
      return;
    }
    final isUnskilled = currentWorker?.type == 'unskilled' ||
        isHouseholdCategory(currentWorker?.primaryCategoryId ?? '');
    final isApproved = (verifState?.isApproved == true) ||
        (currentWorker?.isVerified == true) ||
        (currentWorker?.verificationStatus.toLowerCase() == 'approved') ||
        (currentWorker?.verificationStatus.toLowerCase() == 'verified');

    if (!isApproved && !isUnskilled) {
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

    final targetJobId = widget.jobId?.trim();
    if (targetJobId == null || targetJobId.isEmpty) return;
    final job = ref.read(singleJobDetailsStreamProvider(targetJobId)).value;
    if (job == null) return;
    final isUrdu = ref.read(appStringsProvider).isUrdu;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerSubmitBidScreen(
          jobId: targetJobId,
          jobTitle: job.title,
          estimatedBudget: job.localizedBudget(isUrdu),
        ),
      ),
    );
  }

  void _openEditBid(Bid bid) {
    final isUrdu = ref.read(appStringsProvider).isUrdu;
    final targetJobId = widget.jobId?.trim() ?? bid.jobId;
    final job = ref.read(singleJobDetailsStreamProvider(targetJobId)).value;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerSubmitBidScreen(
          jobId: bid.jobId,
          jobTitle:
              bid.jobTitle.isNotEmpty ? bid.jobTitle : (job?.title ?? ''),
          estimatedBudget: job?.localizedBudget(isUrdu) ?? '',
          initialPrice: bid.price,
          initialEta: bid.etaLabel,
          initialMessage: bid.message,
          initialPortfolio: bid.portfolio,
          isEditing: true,
        ),
      ),
    );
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
      final uid = user?.uid ?? '';
      if (uid.isEmpty) return;
      final repo = ref.read(bidRepositoryProvider);

      try {
        await repo.withdrawBid(uid: uid, jobId: bid.jobId);
        ref.read(myBidsProvider.notifier).refresh();

        if (mounted) {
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
    final targetJobId =
        (widget.jobId != null && widget.jobId!.trim().isNotEmpty)
            ? widget.jobId!.trim()
            : null;
    final liveJobAsync = targetJobId != null
        ? ref.watch(singleJobDetailsStreamProvider(targetJobId))
        : null;
    final job = liveJobAsync?.value;
    final uid = ref.watch(firebaseUserProvider).value?.uid ??
        ref.read(authServiceProvider).currentUser?.uid ??
        '';
    final liveMyBidAsync = (targetJobId != null && uid.isNotEmpty)
        ? ref.watch(_myBidForJobStreamProvider((jobId: targetJobId, uid: uid)))
        : null;
    final cachedMyBid = targetJobId != null
        ? ref
            .watch(myBidsProvider)
            .bids
            .where((b) =>
                b.jobId == targetJobId && b.status != BidStatus.withdrawn)
            .firstOrNull
        : null;
    final liveMyBid = (liveMyBidAsync?.hasValue == true)
        ? liveMyBidAsync!.value
        : (cachedMyBid ??
            ((widget.initialBid != null &&
                    widget.initialBid!.status != BidStatus.withdrawn)
                ? widget.initialBid
                : null));
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    if (targetJobId == null ||
        (liveJobAsync != null && !liveJobAsync.isLoading && job == null)) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              WorkerJobDetailsHeader(onBack: () => Navigator.maybePop(context)),
              Expanded(
                child: Center(
                  child: Text(
                    isUrdu ? 'جاب دستیاب نہیں ہے' : 'Job not found',
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (liveJobAsync != null && liveJobAsync.isLoading && job == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.green),
        ),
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

                  // Job Details Content
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [
                        if (job != null) WorkerJobDetailsContent(job: job),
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
                    child: liveMyBid != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildBidSummaryCard(
                                strings,
                                isUrdu,
                                liveMyBid,
                              ),
                              if (liveMyBid.status == BidStatus.pending) ...[
                                const SizedBox(height: 12),
                                WorkerJobActionButtons(
                                  onSubmitBid: _openSubmitBid,
                                  hasSubmittedBid: true,
                                  onCancelBid: () =>
                                      _confirmWithdraw(strings, liveMyBid),
                                  onUpdateBid: () => _openEditBid(liveMyBid),
                                ),
                              ],
                            ],
                          )
                        : (ref
                                        .watch(currentWorkerProfileProvider)
                                        .value
                                        ?.employedBy !=
                                    null &&
                                ref
                                    .watch(currentWorkerProfileProvider)
                                    .value!
                                    .employedBy!
                                    .trim()
                                    .isNotEmpty)
                            ? Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.orange
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  isUrdu
                                      ? 'آپ ابھی کام پر ہیں، اس لیے نئی بولی نہیں لگا سکتے۔'
                                      : 'Aap abhi kaam par hain — Submit Bid disabled while employed.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : WorkerJobActionButtons(
                                onSubmitBid: _openSubmitBid),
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
      case BidStatus.shortlisted:
        badgeColor = const Color(0xFF2563EB);
        badgeText = isUrdu ? 'شارٹ لسٹ' : 'Shortlisted';
        break;
      case BidStatus.interview:
        badgeColor = const Color(0xFF7C3AED);
        badgeText = isUrdu ? 'انٹرویو' : 'Interview';
        break;
      case BidStatus.hired:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'تعینات' : 'Hired';
        break;
      case BidStatus.accepted:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'منظور شدہ' : 'Accepted';
        break;
      case BidStatus.completed:
        badgeColor = const Color(0xFF0284C7);
        badgeText = isUrdu ? 'مکمل شدہ' : 'Completed';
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
          if (bid.portfolio.isNotEmpty) ...[
            const SizedBox(height: 10),
            NetworkPhotoGallery(urls: bid.portfolio, itemSize: 64),
          ],
        ],
      ),
    );
  }
}
