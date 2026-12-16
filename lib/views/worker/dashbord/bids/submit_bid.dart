import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_nav_provider.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/submit_bid.dart';
import 'package:sahulatgher/views/worker/verification/worker_verification.dart';

class _SubmitBidUiState {
  final bool isLoading;
  final bool isEditingMode;
  final List<String> existingPortfolioUrls;
  final List<File> portfolioFiles;

  const _SubmitBidUiState({
    this.isLoading = false,
    this.isEditingMode = false,
    this.existingPortfolioUrls = const [],
    this.portfolioFiles = const [],
  });

  _SubmitBidUiState copyWith({
    bool? isLoading,
    bool? isEditingMode,
    List<String>? existingPortfolioUrls,
    List<File>? portfolioFiles,
  }) {
    return _SubmitBidUiState(
      isLoading: isLoading ?? this.isLoading,
      isEditingMode: isEditingMode ?? this.isEditingMode,
      existingPortfolioUrls:
          existingPortfolioUrls ?? this.existingPortfolioUrls,
      portfolioFiles: portfolioFiles ?? this.portfolioFiles,
    );
  }
}

class _SubmitBidUiNotifier extends AutoDisposeNotifier<_SubmitBidUiState> {
  @override
  _SubmitBidUiState build() => const _SubmitBidUiState();

  void setLoading(bool value) => state = state.copyWith(isLoading: value);
  void setEditingMode(bool value) =>
      state = state.copyWith(isEditingMode: value);
  void setExistingPortfolioUrls(List<String> urls) =>
      state = state.copyWith(existingPortfolioUrls: List<String>.from(urls));
  void removeExistingPortfolioAt(int index) {
    final next = [...state.existingPortfolioUrls]..removeAt(index);
    state = state.copyWith(existingPortfolioUrls: next);
  }

  void addPortfolioFile(File file) =>
      state = state.copyWith(portfolioFiles: [...state.portfolioFiles, file]);
  void removePortfolioAt(int index) {
    final next = [...state.portfolioFiles]..removeAt(index);
    state = state.copyWith(portfolioFiles: next);
  }
}

final _submitBidUiProvider =
    NotifierProvider.autoDispose<_SubmitBidUiNotifier, _SubmitBidUiState>(
  _SubmitBidUiNotifier.new,
);

class WorkerSubmitBidScreen extends ConsumerStatefulWidget {
  final String? jobId;
  final String? jobTitle;
  final String? estimatedBudget;
  final int? initialPrice;
  final String? initialEta;
  final String? initialMessage;
  final List<String> initialPortfolio;
  final bool isEditing;

  const WorkerSubmitBidScreen({
    super.key,
    this.jobId,
    this.jobTitle,
    this.estimatedBudget,
    this.initialPrice,
    this.initialEta,
    this.initialMessage,
    this.initialPortfolio = const [],
    this.isEditing = false,
  });

  @override
  ConsumerState<WorkerSubmitBidScreen> createState() =>
      _WorkerSubmitBidScreenState();
}

class _WorkerSubmitBidScreenState extends ConsumerState<WorkerSubmitBidScreen> {
  late final TextEditingController _priceController;
  late final TextEditingController _messageController;

  Future<void> _pickPortfolioImage() async {
    final uiState = ref.read(_submitBidUiProvider);
    if (uiState.existingPortfolioUrls.length + uiState.portfolioFiles.length >=
        5) {
      final strings = ref.read(appStringsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'آپ زیادہ سے زیادہ 5 تصاویر منسلک کر سکتے ہیں۔'
                : 'You can add up to 5 portfolio images.',
          ),
        ),
      );
      return;
    }

    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null && mounted) {
      ref.read(_submitBidUiProvider.notifier).addPortfolioFile(File(file.path));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.isEditing) {
        ref.read(_submitBidUiProvider.notifier).setEditingMode(true);
      }
      if (widget.initialPortfolio.isNotEmpty) {
        ref
            .read(_submitBidUiProvider.notifier)
            .setExistingPortfolioUrls(widget.initialPortfolio);
      }
    });

    final bid = ref.read(workerSubmitBidProvider);
    final initialPriceText = widget.initialPrice != null
        ? widget.initialPrice.toString()
        : bid.price;

    final initialMsgText =
        widget.initialMessage != null ? widget.initialMessage! : bid.message;

    _priceController = TextEditingController(text: initialPriceText);
    _messageController = TextEditingController(text: initialMsgText);

    if (widget.initialEta != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(workerSubmitBidProvider.notifier)
            .updateDuration(widget.initialEta!);
      });
    }

    // Auto-detect if worker already has a pending bid on this job
    if (!widget.isEditing && widget.jobId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final user = ref.read(firebaseUserProvider).value;
        if (user != null) {
          final repo = ref.read(bidRepositoryProvider);
          final existing = await repo.getMyBidForJob(widget.jobId!, user.uid);
          if (existing != null &&
              existing.status == BidStatus.pending &&
              mounted) {
            ref.read(_submitBidUiProvider.notifier).setEditingMode(true);
            ref
                .read(_submitBidUiProvider.notifier)
                .setExistingPortfolioUrls(existing.portfolio);
            _priceController.text = existing.price.toString();
            _messageController.text = existing.message;
            ref
                .read(workerSubmitBidProvider.notifier)
                .updateDuration(existing.etaLabel);
          }
        }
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
    final currentWorker = ref.read(currentWorkerProfileProvider).value;
    final isApproved = (verifState?.isApproved == true) ||
        (currentWorker?.isVerified == true) ||
        (currentWorker?.verificationStatus.toLowerCase() == 'approved') ||
        (currentWorker?.verificationStatus.toLowerCase() == 'verified');

    if (!isApproved) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.verified_user_outlined,
                  color: Color(0xFFD97706)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.isUrdu
                      ? 'اکاؤنٹ کی تصدیق درکار ہے'
                      : 'Verification Required',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ],
          ),
          content: Text(
            strings.isUrdu
                ? 'بولیاں لگانے کے لیے آپ کے اکاؤنٹ کی تصدیق ہونی ضروری ہے۔ براہ کرم اپنے تصدیقی دستاویزات مکمل کریں۔'
                : 'Account verification is required before placing bids. Please complete your document submission.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(strings.isUrdu ? 'بند کریں' : 'Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkerVerificationStatusScreen(),
                  ),
                );
              },
              child: Text(strings.isUrdu ? 'تصدیق مکمل کریں' : 'Verify Now'),
            ),
          ],
        ),
      );
      return;
    }

    ref.read(_submitBidUiProvider.notifier).setLoading(true);

    final bidState = ref.read(workerSubmitBidProvider);
    final user = ref.read(firebaseUserProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    final repo = ref.read(bidRepositoryProvider);

    final uid = user?.uid ?? '';
    if (uid.isEmpty) return;
    final targetJobId = widget.jobId ?? '';
    if (targetJobId.isEmpty) return;

    final completedJobsCount = worker?.jobsCompleted ?? 0;
    final userProfile = ref.read(currentUserProfileProvider).value;
    final wName = worker?.name.trim() ?? '';
    final uName = userProfile?.name?.trim() ?? '';
    final resolvedName =
        wName.isNotEmpty ? wName : (uName.isNotEmpty ? uName : 'Worker');
    final workerSnapshot = {
      'name': resolvedName,
      'fullName': resolvedName,
      'profession': worker?.profession ?? 'Professional',
      'rating': worker?.rating ?? 0.0,
      'totalJobs': completedJobsCount,
      'jobsDone': completedJobsCount,
      'jobsCompleted': completedJobsCount,
      'profilePicUrl': worker?.profilePicUrl,
      'photoUrl': worker?.photoUrl,
    };

    final storage = ref.read(storageServiceProvider);
    final List<String> uploadedPortfolioUrls = [];
    final portfolioFiles = ref.read(_submitBidUiProvider).portfolioFiles;
    if (portfolioFiles.isNotEmpty) {
      for (final f in portfolioFiles) {
        try {
          final res = await storage.uploadToCloudinaryWithResult(
            f,
            folder: 'bids/portfolio',
          );
          uploadedPortfolioUrls.add(res.url);
        } catch (_) {}
      }
    }

    try {
      if (ref.read(_submitBidUiProvider).isEditingMode) {
        final finalPortfolio = [
          ...ref.read(_submitBidUiProvider).existingPortfolioUrls,
          ...uploadedPortfolioUrls,
        ];
        await repo.editBid(
          uid: uid,
          jobId: targetJobId,
          price: priceVal,
          etaLabel: bidState.duration,
          message: _messageController.text.trim(),
          portfolio: finalPortfolio,
        );
      } else {
        await repo.submitBid(
          uid: uid,
          jobId: targetJobId,
          price: priceVal,
          etaLabel: bidState.duration,
          message: _messageController.text.trim(),
          portfolio: uploadedPortfolioUrls,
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
            ref.read(_submitBidUiProvider).isEditingMode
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
        case BidError.alreadyEmployed:
          errorMsg = strings.isUrdu
              ? 'آپ پہلے سے ایک فعال ماہانہ معاہدے پر کام کر رہے ہیں، اس لیے دوسری ماہانہ جاب کے لیے درخواست نہیں دے سکتے۔'
              : 'You are currently employed under an active contract and cannot apply to another monthly job.';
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
        ref.read(_submitBidUiProvider.notifier).setLoading(false);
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
                        WorkerBidJobTag(
                          title: widget.jobTitle,
                          estimatedBudget: widget.estimatedBudget,
                        ),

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

                        const SizedBox(height: 8),

                        Builder(
                          builder: (context) {
                            const feePercent = 5;
                            final raw = (bid.price.isNotEmpty
                                    ? bid.price
                                    : _priceController.text)
                                .trim()
                                .replaceAll(',', '');
                            final enteredPrice = int.tryParse(raw);
                            final hasValidPrice =
                                enteredPrice != null && enteredPrice > 0;
                            final feeAmount = hasValidPrice
                                ? ((enteredPrice * feePercent) / 100).round()
                                : 0;
                            final netReceive =
                                hasValidPrice ? enteredPrice - feeAmount : 0;

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F9FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFBAE6FD),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: Color(0xFF0284C7),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      hasValidPrice
                                          ? (strings.isUrdu
                                              ? 'نوٹ: پلیٹ فارم فیس ($feePercent%): Rs $feeAmount • آپ کو ملیں گے: Rs $netReceive'
                                              : 'Note: Platform fee ($feePercent%): Rs $feeAmount • You will receive: Rs $netReceive')
                                          : (strings.isUrdu
                                              ? 'نوٹ: کام مکمل ہونے پر $feePercent% پلیٹ فارم فیس لاگو ہوگی۔'
                                              : 'Note: A $feePercent% platform fee applies on completed jobs.'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0369A1),
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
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

                        // Dynamic portfolio gallery with images picker
                        WorkerBidPortfolio(
                          existingUrls: ref
                              .watch(_submitBidUiProvider)
                              .existingPortfolioUrls,
                          images:
                              ref.watch(_submitBidUiProvider).portfolioFiles,
                          onAddImage: _pickPortfolioImage,
                          onRemoveExisting: (index) {
                            ref
                                .read(_submitBidUiProvider.notifier)
                                .removeExistingPortfolioAt(index);
                          },
                          onRemoveImage: (index) {
                            ref
                                .read(_submitBidUiProvider.notifier)
                                .removePortfolioAt(index);
                          },
                        ),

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
                      isLoading: ref.watch(_submitBidUiProvider).isLoading,
                      label: ref.watch(_submitBidUiProvider).isEditingMode
                          ? (strings.isUrdu ? 'بولی اپ ڈیٹ کریں' : 'Update Bid')
                          : strings.submitBid,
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
