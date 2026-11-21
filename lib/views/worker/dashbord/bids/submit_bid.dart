import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_nav_provider.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/submit_bid.dart';

class WorkerSubmitBidScreen extends ConsumerStatefulWidget {
  final String? jobId;
  final String? jobTitle;
  final int? initialPrice;
  final String? initialEta;
  final String? initialMessage;
  final bool isEditing;

  const WorkerSubmitBidScreen({
    super.key,
    this.jobId,
    this.jobTitle,
    this.initialPrice,
    this.initialEta,
    this.initialMessage,
    this.isEditing = false,
  });

  @override
  ConsumerState<WorkerSubmitBidScreen> createState() =>
      _WorkerSubmitBidScreenState();
}

class _WorkerSubmitBidScreenState
    extends ConsumerState<WorkerSubmitBidScreen> {
  late final TextEditingController _priceController;
  late final TextEditingController _messageController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    final bid = ref.read(workerSubmitBidProvider);
    final initialPriceText = widget.initialPrice != null
        ? widget.initialPrice.toString()
        : bid.price;

    final initialMsgText = widget.initialMessage != null
        ? widget.initialMessage!
        : bid.message;

    _priceController = TextEditingController(text: initialPriceText);
    _messageController = TextEditingController(text: initialMsgText);

    if (widget.initialEta != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(workerSubmitBidProvider.notifier)
            .updateDuration(widget.initialEta!);
      });
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitBid(AppStrings strings) async {
    final rawPrice = _priceController.text.trim().replaceAll(',', '');
    final priceVal = int.tryParse(rawPrice);

    // 1. Validation: price must be a positive integer
    if (priceVal == null || priceVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'براہ کرم درست مثبت رقم درج کریں (مثلاً 2500)'
                : 'Please enter a valid positive price (e.g. 2500)',
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    // 2. Verification Gate: Only approved workers can submit bids
    final verifState = ref.read(workerVerificationStateProvider).value;
    if (verifState != null && !verifState.isApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'بولی لگانے کے لیے آپ کے اکاؤنٹ کی تصدیق لازمی ہے۔ تصدیقی اسٹیٹس: ${verifState.status}'
                : 'Account verification is required to submit bids. Current status: ${verifState.status}',
          ),
          backgroundColor: const Color(0xFFDC2626),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final bidState = ref.read(workerSubmitBidProvider);
    final user = ref.read(firebaseUserProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    final repo = ref.read(bidRepositoryProvider);

    final uid = user?.uid ?? 'mock_worker_uid';
    final targetJobId = widget.jobId ?? 'job_101';

    final workerSnapshot = {
      'name': worker?.name ?? 'Muhammad Asif',
      'profession': worker?.profession ?? 'Electrician',
      'rating': worker?.rating ?? 4.9,
      'totalJobs': worker?.totalJobs ?? 42,
      'profilePicUrl': worker?.profilePicUrl,
    };

    try {
      if (widget.isEditing) {
        await repo.editBid(
          uid: uid,
          jobId: targetJobId,
          price: priceVal,
          etaLabel: bidState.duration,
          message: _messageController.text.trim(),
        );
      } else {
        await repo.submitBid(
          uid: uid,
          jobId: targetJobId,
          price: priceVal,
          etaLabel: bidState.duration,
          message: _messageController.text.trim(),
          workerSnapshot: workerSnapshot,
        );
      }

      // Refresh bids list
      ref.read(myBidsProvider.notifier).refresh();

      if (!mounted) return;

      // Close Submit Bid screen
      Navigator.maybePop(context);

      // Switch to My Bids tab
      ref.read(workerNavProvider).select(1);

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? (strings.isUrdu
                    ? 'بولی کامیابی سے اپ ڈیٹ ہو گئی!'
                    : 'Bid updated successfully!')
                : (strings.isUrdu
                    ? 'بولی کامیابی سے جمع ہو گئی!'
                    : 'Bid submitted successfully!'),
          ),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    } on BidException catch (e) {
      if (!mounted) return;
      String errorMsg;
      switch (e.error) {
        case BidError.notVerified:
          errorMsg = strings.isUrdu
              ? 'آپ کا اکاؤنٹ ابھی منظور شدہ نہیں ہے۔ پہلے تصدیق مکمل کریں۔'
              : 'Your account is not approved yet. Complete verification first.';
          break;
        case BidError.jobClosed:
          errorMsg = strings.isUrdu
              ? 'یہ کام اب مزید بولیوں کے لیے بند ہو چکا ہے۔'
              : 'This job is no longer open for bids.';
          break;
        case BidError.alreadyBid:
          errorMsg = strings.isUrdu
              ? 'آپ پہلے ہی اس کام پر بولی لگا چکے ہیں۔'
              : 'You have already submitted a bid for this job.';
          break;
        case BidError.notPending:
          errorMsg = strings.isUrdu
              ? 'صرف زیر التواء بولیوں کو تبدیل کیا جا سکتا ہے۔'
              : 'Only pending bids can be modified.';
          break;
        case BidError.network:
          errorMsg = strings.isUrdu
              ? 'انٹرنیٹ نیٹ ورک میں مسئلہ ہے۔ براہ کرم دوبارہ کوشش کریں۔'
              : 'Network error. Please check your connection.';
          break;
        case BidError.invalidPrice:
          errorMsg = strings.isUrdu
              ? 'براہ کرم درست رقم درج کریں۔'
              : 'Please enter a valid positive price.';
          break;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: const Color(0xFFDC2626),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bid = ref.watch(workerSubmitBidProvider);
    final strings = ref.watch(appStringsProvider);
    final maxWidth = Responsive.contentMaxWidth(context);

    final durationOptions = WorkerSubmitBidNotifier.durationOptions;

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
                      isLoading: _isLoading,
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
