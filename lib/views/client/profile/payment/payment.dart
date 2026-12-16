import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/number_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/promo_code_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';
import 'package:sahulatgher/models/profile/payment_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/payment.dart';

class _PaymentUiState {
  final File? proofFile;
  final int promoDiscount;
  final String? appliedPromo;
  final bool isApplyingPromo;
  final bool isSubmitting;

  const _PaymentUiState({
    this.proofFile,
    this.promoDiscount = 0,
    this.appliedPromo,
    this.isApplyingPromo = false,
    this.isSubmitting = false,
  });

  _PaymentUiState copyWith({
    File? proofFile,
    int? promoDiscount,
    String? appliedPromo,
    bool? isApplyingPromo,
    bool? isSubmitting,
  }) {
    return _PaymentUiState(
      proofFile: proofFile ?? this.proofFile,
      promoDiscount: promoDiscount ?? this.promoDiscount,
      appliedPromo: appliedPromo ?? this.appliedPromo,
      isApplyingPromo: isApplyingPromo ?? this.isApplyingPromo,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class _PaymentUiNotifier extends AutoDisposeNotifier<_PaymentUiState> {
  @override
  _PaymentUiState build() => const _PaymentUiState();

  void setProofFile(File? file) => state = state.copyWith(proofFile: file);
  void setApplyingPromo(bool value) =>
      state = state.copyWith(isApplyingPromo: value);
  void setPromo({required String? code, required int discount}) =>
      state = state.copyWith(appliedPromo: code, promoDiscount: discount);
  void setSubmitting(bool value) => state = state.copyWith(isSubmitting: value);
}

final _paymentUiProvider =
    NotifierProvider.autoDispose<_PaymentUiNotifier, _PaymentUiState>(
  _PaymentUiNotifier.new,
);

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final TextEditingController _promoController = TextEditingController();
  final TextEditingController _txnController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    _txnController.dispose();
    super.dispose();
  }

  String formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  Future<void> _applyPromo(int serviceCharge) async {
    final code = _promoController.text.trim();
    if (code.isEmpty || ref.read(_paymentUiProvider).isApplyingPromo) return;
    ref.read(_paymentUiProvider.notifier).setApplyingPromo(true);
    try {
      final res = await ref
          .read(promoCodeServiceProvider)
          .validatePromo(code, serviceCharge);
      if (!mounted) return;
      ref.read(_paymentUiProvider.notifier).setPromo(
            code: res.code,
            discount: res.discount,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        ref.read(_paymentUiProvider.notifier).setApplyingPromo(false);
      }
    }
  }

  Future<void> _pickProof() async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null && mounted) {
      ref.read(_paymentUiProvider.notifier).setProofFile(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(paymentProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.wp(context, 4.5);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final bookingId = routeArgs is String ? routeArgs.trim() : '';
    final contractInvoiceId = routeArgs is Map
        ? (routeArgs['contractInvoiceId'] as String?)?.trim() ?? ''
        : '';
    final contractInvoiceData = routeArgs is Map &&
            routeArgs['contractInvoiceData'] is Map<String, dynamic>
        ? routeArgs['contractInvoiceData'] as Map<String, dynamic>
        : null;
    final isContractInvoice = contractInvoiceId.isNotEmpty;

    final liveBooking = bookingId.isNotEmpty
        ? ref.watch(singleBookingStreamProvider(bookingId)).value
        : null;
    final settings =
        ref.watch(platformSettingsProvider).value ?? const PlatformSettingsModel();

    final enabledMethods = paymentMethods.where((m) {
      final n = m.title.toLowerCase();
      if (n.contains('jazz')) return settings.jazzcashEnabled;
      if (n.contains('easy')) return settings.easypaisaEnabled;
      return false;
    }).toList();
    final methods = enabledMethods.isNotEmpty ? enabledMethods : paymentMethods;
    final safeIdx = selectedIndex < methods.length ? selectedIndex : 0;
    final selectedMethodName = methods[safeIdx].title;
    final gatewayKey = selectedMethodName.toLowerCase().contains('easy')
        ? 'easypaisa'
        : 'jazzcash';

    final serviceFee = isContractInvoice
        ? ((contractInvoiceData?['amount'] as num?)?.toInt() ?? 0)
        : (liveBooking != null
            ? (liveBooking.amount.toInt() > 50
                ? liveBooking.amount.toInt() - 50
                : liveBooking.amount.toInt())
            : paymentDetails.serviceFee);
    final platformCharges = isContractInvoice
        ? 0
        : (liveBooking != null
            ? settings.platformFee
            : paymentDetails.platformCharges);
    final uiState = ref.watch(_paymentUiProvider);
    final total = ((serviceFee - uiState.promoDiscount) > 0
            ? (serviceFee - uiState.promoDiscount)
            : 0) +
        platformCharges;

    final accountNumber = gatewayKey == 'easypaisa'
        ? settings.easypaisaNumber
        : settings.jazzcashNumber;
    final accountTitle = gatewayKey == 'easypaisa'
        ? settings.easypaisaTitle
        : settings.jazzcashTitle;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(strings.paymentMethods),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Payment History',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.clientPaymentHistory);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ServiceSummaryCard(),
                        const SizedBox(height: 20),
                        Text(
                          isUrdu ? 'ادائیگی کا طریقہ منتخب کریں' : 'Select Payment Method',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < methods.length; i++) ...[
                          PaymentMethodTile(
                            method: methods[i],
                            selected: i == safeIdx,
                            onTap: () {
                              ref.read(paymentProvider.notifier).selectMethod(i);
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (accountNumber.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '$selectedMethodName: $accountNumber${accountTitle.isNotEmpty ? " ($accountTitle)" : ""}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (liveBooking == null || liveBooking.paymentStatus == 'unpaid') ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoController,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'Promo Code (Optional)',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: uiState.isApplyingPromo
                                    ? null
                                    : () => _applyPromo(serviceFee),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.navy,
                                  minimumSize: const Size(0, 54),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.wp(context, 7),
                                  ),
                                ),
                                child: const Text(
                                  'Apply',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextField(
                          controller: _txnController,
                          decoration: InputDecoration(
                            hintText: isUrdu
                                ? 'ٹرانزیکشن آئی ڈی (Transaction ID)'
                                : 'Transaction Reference ID',
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickProof,
                          icon: Icon(
                            uiState.proofFile != null
                                ? Icons.check_circle
                                : Icons.upload_file,
                            color: AppColors.green,
                          ),
                          label: Text(
                            uiState.proofFile != null
                                ? (isUrdu ? 'اسکرین شاٹ منسلک ہو گیا' : 'Proof Screenshot Attached')
                                : (isUrdu ? 'اسکرین شاٹ اپلوڈ کریں' : 'Upload Payment Screenshot'),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PaymentFeeRow(
                          label: 'Service Fee',
                          amount: 'Rs ${formatAmount(serviceFee)}',
                        ),
                        if (uiState.promoDiscount > 0) ...[
                          const SizedBox(height: 10),
                          PaymentFeeRow(
                            label: 'Promo Discount',
                            amount: '-Rs ${formatAmount(uiState.promoDiscount)}',
                          ),
                        ],
                        const SizedBox(height: 14),
                        PaymentFeeRow(
                          label: 'Platform Charges',
                          amount: 'Rs ${formatAmount(platformCharges)}',
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 14),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Text(
                            'Rs ${formatAmount(total)}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: AppColors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: uiState.isSubmitting
                            ? null
                            : () async {
                                if (bookingId.isEmpty && !isContractInvoice) {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.clientPaymentStatus,
                                  );
                                  return;
                                }
                                final txnRef = _txnController.text.trim();
                                if (txnRef.isEmpty || uiState.proofFile == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isUrdu
                                            ? 'ٹرانزیکشن آئی ڈی اور اسکرین شاٹ لازمی ہیں'
                                            : 'Please enter Transaction ID and attach screenshot',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                final user = ref.read(firebaseUserProvider).value;
                                final profile =
                                    ref.read(currentUserProfileProvider).value;
                                if (user == null) return;

                                ref
                                    .read(_paymentUiProvider.notifier)
                                    .setSubmitting(true);
                                try {
                                  final up = await ref
                                      .read(cloudinaryServiceProvider)
                                      .uploadImage(
                                        uiState.proofFile!,
                                        folder: 'payments/proofs',
                                      );
                                  if (isContractInvoice) {
                                    final db = FirebaseFirestore.instance;
                                    final payRef = db.collection('payments').doc();
                                    final invRef = db
                                        .collection('users')
                                        .doc(user.uid)
                                        .collection('contractInvoices')
                                        .doc(contractInvoiceId);
                                    final payNumber = await ref
                                        .read(numberServiceProvider)
                                        .next('payments', 'PAY', padWidth: 4);
                                    final batch = db.batch();
                                    batch.set(payRef, {
                                      'type': 'payment',
                                      'payerId': user.uid,
                                      'invoiceRef': {
                                        'ownerCollection': 'users',
                                        'ownerId': user.uid,
                                        'invoiceId': contractInvoiceId,
                                      },
                                      'gateway': gatewayKey,
                                      'txnRef': txnRef,
                                      'proofUrl': up.url,
                                      'amount': total,
                                      'status': 'pendingVerification',
                                      'number': payNumber,
                                      'createdAt': FieldValue.serverTimestamp(),
                                    });
                                    batch.update(invRef, {
                                      'status': 'verifying',
                                      'paymentId': payRef.id,
                                      'updatedAt': FieldValue.serverTimestamp(),
                                    });
                                    await batch.commit();
                                    if (!context.mounted) return;
                                    Navigator.pushReplacementNamed(
                                      context,
                                      AppRoutes.clientPaymentStatus,
                                    );
                                    return;
                                  }
                                  await ref
                                      .read(bookingServiceProvider)
                                      .submitDigitalPayment(
                                        bookingId: bookingId,
                                        clientId: user.uid,
                                        clientName: profile?.name ?? 'Client',
                                        gateway: gatewayKey,
                                        txnRef: txnRef,
                                        proofUrl: up.url,
                                        promoCode: uiState.appliedPromo,
                                      );
                                  if (!context.mounted) return;
                                  Navigator.pushReplacementNamed(
                                    context,
                                    AppRoutes.clientPaymentStatus,
                                    arguments: bookingId,
                                  );
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst('Exception: ', ''),
                                        ),
                                        backgroundColor: Colors.red.shade700,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    ref
                                        .read(_paymentUiProvider.notifier)
                                        .setSubmitting(false);
                                  }
                                }
                              },
                        child: Text(
                          uiState.isSubmitting
                              ? (isUrdu ? 'بھیجا جا رہا ہے...' : 'Submitting...')
                              : (isUrdu
                                  ? 'ادائیگی کریں (Rs ${formatAmount(total)})'
                                  : 'Pay Now (Rs ${formatAmount(total)})'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
