import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_job_compleat.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/worker_job_compleat.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile/worker_rating_client.dart';

class _KaamMukammalUiState {
  final String? beforePhoto;
  final String? afterPhoto;
  final bool isSubmitting;
  final String billText;

  const _KaamMukammalUiState({
    this.beforePhoto,
    this.afterPhoto,
    this.isSubmitting = false,
    this.billText = '',
  });

  _KaamMukammalUiState copyWith({
    String? beforePhoto,
    bool clearBefore = false,
    String? afterPhoto,
    bool clearAfter = false,
    bool? isSubmitting,
    String? billText,
  }) {
    return _KaamMukammalUiState(
      beforePhoto: clearBefore ? null : (beforePhoto ?? this.beforePhoto),
      afterPhoto: clearAfter ? null : (afterPhoto ?? this.afterPhoto),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      billText: billText ?? this.billText,
    );
  }
}

class _KaamMukammalUiNotifier
    extends AutoDisposeNotifier<_KaamMukammalUiState> {
  @override
  _KaamMukammalUiState build() => const _KaamMukammalUiState();

  void setBeforePhoto(String? path) =>
      state = state.copyWith(beforePhoto: path, clearBefore: path == null);
  void setAfterPhoto(String? path) =>
      state = state.copyWith(afterPhoto: path, clearAfter: path == null);
  void setSubmitting(bool value) => state = state.copyWith(isSubmitting: value);
  void setBillText(String value) => state = state.copyWith(billText: value);
}

final _kaamMukammalUiProvider =
    NotifierProvider.autoDispose<_KaamMukammalUiNotifier, _KaamMukammalUiState>(
  _KaamMukammalUiNotifier.new,
);

class WorkerKaamMukammalScreen extends ConsumerStatefulWidget {
  final String? bookingId;
  final String? clientId;
  final int? agreedPrice;

  const WorkerKaamMukammalScreen({
    super.key,
    this.bookingId,
    this.clientId,
    this.agreedPrice,
  });

  @override
  ConsumerState<WorkerKaamMukammalScreen> createState() =>
      _WorkerKaamMukammalScreenState();
}

class _WorkerKaamMukammalScreenState
    extends ConsumerState<WorkerKaamMukammalScreen> {
  final TextEditingController _explainWorkController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _finalBillController = TextEditingController();
  bool _didPrefillBill = false;

  @override
  void initState() {
    super.initState();
    if (widget.agreedPrice != null && widget.agreedPrice! > 0) {
      final fee = (widget.agreedPrice! * 0.05).round();
      final net = (widget.agreedPrice! - fee).clamp(0, 999999999);
      _finalBillController.text = '$net';
      _didPrefillBill = true;
    }
  }

  @override
  void dispose() {
    _explainWorkController.dispose();
    _durationController.dispose();
    _finalBillController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(bool isBefore, AppStrings strings) async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null) {
      if (isBefore) {
        ref.read(_kaamMukammalUiProvider.notifier).setBeforePhoto(file.path);
      } else {
        ref.read(_kaamMukammalUiProvider.notifier).setAfterPhoto(file.path);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBefore
                  ? (strings.isUrdu
                      ? 'کام سے پہلے کی تصویر کامیابی سے منسلک ہو گئی!'
                      : 'Before Photo attached successfully!')
                  : (strings.isUrdu
                      ? 'کام کے بعد کی تصویر کامیابی سے منسلک ہو گئی!'
                      : 'After Photo attached successfully!'),
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    }
  }

  Future<void> _completeJob(AppStrings strings) async {
    final uiState = ref.read(_kaamMukammalUiProvider);
    if (uiState.afterPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'براہ کرم مکمل کام کے ثبوت کے طور پر بعد کی تصویر اپلوڈ کریں۔'
                : 'Please upload an After Photo as proof of completed work.',
          ),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    ref.read(_kaamMukammalUiProvider.notifier).setSubmitting(true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      final afterPath = ref.read(_kaamMukammalUiProvider).afterPhoto!;
      final beforePath = ref.read(_kaamMukammalUiProvider).beforePhoto;
      if (user == null) return;

      final storage = ref.read(storageServiceProvider);

      // Upload after photo to Cloudinary
      final afterUpload = await storage.uploadToCloudinaryWithResult(
        File(afterPath),
        folder: 'bookings/completion',
      );

      // Upload before photo if selected
      String? beforeUrl;
      if (beforePath != null) {
        final beforeUpload = await storage.uploadToCloudinaryWithResult(
          File(beforePath),
          folder: 'bookings/completion',
        );
        beforeUrl = beforeUpload.url;
      }

      final liveBooking = widget.bookingId != null
          ? ref.read(singleBookingStreamProvider(widget.bookingId!)).value
          : null;
      final effectiveClientId = widget.clientId ?? liveBooking?.clientId;

      final finalBillVal = int.tryParse(
        _finalBillController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      );

      if (widget.bookingId != null) {
        await ref.read(bookingServiceProvider).completeBookingByWorker(
              bookingId: widget.bookingId!,
              byUid: user.uid,
              afterPhotoUrl: afterUpload.url,
              beforePhotoUrl: beforeUrl,
              notes: _explainWorkController.text.trim(),
              duration: _durationController.text.trim(),
              finalBill: finalBillVal,
              cashCollected: false,
              clientId: effectiveClientId,
            );
      }

      var alreadyReviewed = false;
      if (widget.bookingId != null && widget.bookingId!.isNotEmpty) {
        try {
          final revDoc = await FirebaseFirestore.instance
              .collection('reviews')
              .doc('${widget.bookingId!}_worker_to_client')
              .get();
          alreadyReviewed = revDoc.exists;
        } catch (_) {}
      }

      if (!mounted) return;

      if (alreadyReviewed) {
        Navigator.maybePop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WorkerRateClientScreen(
              bookingId: widget.bookingId,
              clientId: effectiveClientId,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_kaamMukammalUiProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);

    final liveBooking =
        (widget.bookingId != null && widget.bookingId!.isNotEmpty)
            ? ref.watch(singleBookingStreamProvider(widget.bookingId!)).value
            : null;

    final initialPrice = (widget.agreedPrice != null && widget.agreedPrice! > 0)
        ? widget.agreedPrice!.toDouble()
        : (liveBooking != null &&
                (liveBooking.serviceCharge != null &&
                    liveBooking.serviceCharge! > 0)
            ? liveBooking.serviceCharge!.toDouble()
            : (liveBooking != null &&
                    (liveBooking.totalPrice != null &&
                        liveBooking.totalPrice! > 0)
                ? liveBooking.totalPrice!.toDouble()
                : (liveBooking != null && liveBooking.amount > 0
                    ? liveBooking.amount
                    : 0.0)));

    final agreedFee = (initialPrice * 0.05).round();
    final agreedNet = (initialPrice - agreedFee).round().clamp(0, 999999999);

    if (!_didPrefillBill &&
        _finalBillController.text.trim().isEmpty &&
        initialPrice > 0) {
      _didPrefillBill = true;
      final prefill = '$agreedNet';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_finalBillController.text.trim().isEmpty) {
          _finalBillController.text = prefill;
          ref.read(_kaamMukammalUiProvider.notifier).setBillText(prefill);
        }
      });
    }

    final uiBillText = ref.watch(_kaamMukammalUiProvider).billText;
    final effectiveBillText =
        _didPrefillBill ? _finalBillController.text : uiBillText;
    final enteredVal = int.tryParse(
      effectiveBillText.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final int netAmount;
    final int feeAmount;
    final double billAmount;
    if (_didPrefillBill) {
      netAmount = (enteredVal ?? 0).clamp(0, 999999999);
      if (initialPrice > 0 && netAmount == agreedNet) {
        billAmount = initialPrice;
        feeAmount = agreedFee;
      } else {
        billAmount = netAmount > 0 ? (netAmount / 0.95).roundToDouble() : 0.0;
        feeAmount = (billAmount.round() - netAmount).clamp(0, 999999999);
      }
    } else if (enteredVal != null && enteredVal > 0) {
      netAmount = enteredVal;
      billAmount = (netAmount / 0.95).roundToDouble();
      feeAmount = (billAmount.round() - netAmount).clamp(0, 999999999);
    } else {
      billAmount = initialPrice;
      feeAmount = agreedFee;
      netAmount = agreedNet;
    }

    String formatNum(num n) {
      return n.toInt().toString().replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (match) => ',',
          );
    }

    final payment = WorkerJobCompletedModel(
      agreedPrice: 'Rs ${formatNum(billAmount)}',
      platformFee: '- Rs ${formatNum(feeAmount)}',
      netEarning: 'Rs ${formatNum(netAmount)}',
      platformFeeLabel: 'Platform Fee (5%)',
      urduPlatformFeeLabel: 'پلیٹ فارم فیس (5%)',
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerJobCompletedHeader(onBack: () => Navigator.maybePop(context)),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.all(horizontalPadding),
                    children: [
                      Text(
                        strings.isUrdu
                            ? 'کام مکمل کرنے کے بعد تصاویر اور تفصیلات جمع کروائیں تاکہ ادائیگی جاری کی جا سکے۔'
                            : 'After completing the job, submit photos and details so the payment can be released.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      WorkerCompletedSectionTitle(
                        title: strings.isUrdu
                            ? 'کام کے تصویری ثبوت'
                            : 'Proof of Work Photos',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: WorkerProofPhotoBox(
                              title: strings.isUrdu
                                  ? 'پہلے کی تصویر'
                                  : 'Before Photo',
                              subtitle:
                                  strings.isUrdu ? '(اختیاری)' : '(Optional)',
                              imagePath: ref
                                  .watch(_kaamMukammalUiProvider)
                                  .beforePhoto,
                              onTap: () => _pickPhoto(true, strings),
                              onRemove: ref
                                          .watch(_kaamMukammalUiProvider)
                                          .beforePhoto !=
                                      null
                                  ? () {
                                      ref
                                          .read(
                                              _kaamMukammalUiProvider.notifier)
                                          .setBeforePhoto(null);
                                    }
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: WorkerProofPhotoBox(
                              title: strings.isUrdu
                                  ? 'بعد کی تصویر'
                                  : 'After Photo',
                              subtitle:
                                  strings.isUrdu ? '(لازمی)' : '(Required)',
                              imagePath:
                                  ref.watch(_kaamMukammalUiProvider).afterPhoto,
                              onTap: () => _pickPhoto(false, strings),
                              onRemove: ref
                                          .watch(_kaamMukammalUiProvider)
                                          .afterPhoto !=
                                      null
                                  ? () {
                                      ref
                                          .read(
                                              _kaamMukammalUiProvider.notifier)
                                          .setAfterPhoto(null);
                                    }
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      WorkerCompletedSectionTitle(
                        title: strings.isUrdu
                            ? 'ادائیگی کی تفصیل'
                            : 'Payment Breakdown',
                      ),
                      const SizedBox(height: 10),
                      WorkerPaymentSummary(payment: payment),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                WorkerCompletedSectionTitle(
                                  title: strings.isUrdu
                                      ? 'کام کا دورانیہ'
                                      : 'Duration',
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _durationController,
                                  decoration: InputDecoration(
                                    hintText: strings.isUrdu
                                        ? 'مثلاً 2 گھنٹے'
                                        : 'e.g. 2 hours',
                                    filled: true,
                                    fillColor: const Color(0xFFF8FAFC),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: AppColors.green,
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                WorkerCompletedSectionTitle(
                                  title: strings.isUrdu
                                      ? 'حتمی بل (روپے)'
                                      : 'Final Bill (Rs)',
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _finalBillController,
                                  readOnly: true,
                                  enableInteractiveSelection: false,
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: strings.isUrdu
                                        ? 'مثلاً 1500'
                                        : 'e.g. 1500',
                                    filled: true,
                                    fillColor: const Color(0xFFF1F5F9),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: AppColors.green,
                                        width: 1.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFBBF7D0),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              strings.isUrdu
                                  ? 'آپ کی خالص آمدنی (5% فیس کے بعد):'
                                  : 'Your Net Earning (after 5% fee):',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                            Text(
                              strings.isUrdu
                                  ? '${formatNum(netAmount)} روپے'
                                  : 'Rs ${formatNum(netAmount)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      WorkerCompletedSectionTitle(
                        title: strings.isUrdu ? 'کام کی تفصیل' : 'Explain Work',
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _explainWorkController,
                        minLines: 3,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: strings.isUrdu
                              ? 'کیے گئے کام کی تفصیل لکھیں...'
                              : 'Explain the work you completed...',
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppColors.green,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const WorkerCompletionNotice(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(horizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerCompleteJobButton(
                    onPressed: () => _completeJob(strings),
                    isLoading: ref.watch(_kaamMukammalUiProvider).isSubmitting,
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
