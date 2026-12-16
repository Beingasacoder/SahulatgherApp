import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/business_widgets/profile_and_settings.dart';

class _BusinessInvoicesUiState {
  final List<BusinessInvoiceModel> invoices;
  final int payableSum;
  final int monthlySpend;
  final bool loading;

  const _BusinessInvoicesUiState({
    this.invoices = const [],
    this.payableSum = 0,
    this.monthlySpend = 0,
    this.loading = true,
  });

  _BusinessInvoicesUiState copyWith({
    List<BusinessInvoiceModel>? invoices,
    int? payableSum,
    int? monthlySpend,
    bool? loading,
  }) {
    return _BusinessInvoicesUiState(
      invoices: invoices ?? this.invoices,
      payableSum: payableSum ?? this.payableSum,
      monthlySpend: monthlySpend ?? this.monthlySpend,
      loading: loading ?? this.loading,
    );
  }
}

class _BusinessInvoicesUiNotifier
    extends AutoDisposeNotifier<_BusinessInvoicesUiState> {
  @override
  _BusinessInvoicesUiState build() => const _BusinessInvoicesUiState();

  void setLoading(bool value) => state = state.copyWith(loading: value);
  void setData({
    required List<BusinessInvoiceModel> invoices,
    required int payableSum,
    required int monthlySpend,
  }) {
    state = _BusinessInvoicesUiState(
      invoices: invoices,
      payableSum: payableSum,
      monthlySpend: monthlySpend,
      loading: false,
    );
  }
}

final _businessInvoicesUiProvider = NotifierProvider.autoDispose<
    _BusinessInvoicesUiNotifier, _BusinessInvoicesUiState>(
  _BusinessInvoicesUiNotifier.new,
);

class BusinessInvoicesScreen extends ConsumerStatefulWidget {
  const BusinessInvoicesScreen({super.key});

  @override
  ConsumerState<BusinessInvoicesScreen> createState() =>
      _BusinessInvoicesScreenState();
}

class _BusinessInvoicesScreenState
    extends ConsumerState<BusinessInvoicesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAndLoad());
  }

  Future<void> _initAndLoad() async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) {
      if (mounted) {
        ref.read(_businessInvoicesUiProvider.notifier).setLoading(false);
      }
      return;
    }
    ref.read(_businessInvoicesUiProvider.notifier).setLoading(true);
    try {
      final svc = ref.read(businessServiceProvider);
      final settings = ref.read(platformSettingsProvider).value;
      await svc.generateMonthlyInvoicesOncePerDay(
        businessUid: uid,
        invoiceDueDays: settings?.business.invoiceDueDays ?? 7,
      );
      await _refreshOnly();
    } catch (_) {
      if (mounted) {
        ref.read(_businessInvoicesUiProvider.notifier).setLoading(false);
      }
    }
  }

  Future<void> _refreshOnly() async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) return;
    final svc = ref.read(businessServiceProvider);
    final now = DateTime.now();
    final monthId = '${now.year}${now.month.toString().padLeft(2, '0')}';

    try {
      final results = await Future.wait([
        svc.getInvoices(uid),
        svc.getPayableInvoicesSum(uid),
        svc.streamMonthlyStats(uid, monthId).first,
      ]);
      if (mounted) {
        ref.read(_businessInvoicesUiProvider.notifier).setData(
              invoices: results[0] as List<BusinessInvoiceModel>,
              payableSum: results[1] as int,
              monthlySpend: (results[2] as BusinessStatsModel).spend,
            );
      }
    } catch (_) {
      if (mounted) {
        ref.read(_businessInvoicesUiProvider.notifier).setLoading(false);
      }
    }
  }

  String _formatPkr(int amount) {
    final s = amount
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return 'Rs $s';
  }

  void _openPaymentSheet(BusinessInvoiceModel invoice) {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final settings = ref.read(platformSettingsProvider).value;
    if (uid.isEmpty) return;

    final jcEnabled = settings?.jazzcashEnabled ?? true;
    final epEnabled = settings?.easypaisaEnabled ?? true;
    final gateways = <String>[
      if (jcEnabled) 'JazzCash',
      if (epEnabled) 'EasyPaisa',
    ];
    if (gateways.isEmpty) gateways.add('JazzCash');

    String selectedGateway = gateways.first;
    final txnCtrl = TextEditingController();
    File? proofFile;
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final accNumber = selectedGateway == 'JazzCash'
                ? (settings?.jazzcashNumber ?? '0300-0000000')
                : (settings?.easypaisaNumber ?? '0345-0000000');
            final accTitle = selectedGateway == 'JazzCash'
                ? (settings?.jazzcashTitle ?? 'SahulatGhar')
                : (settings?.easypaisaTitle ?? 'SahulatGhar');

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pay ${invoice.number} (${_formatPkr(invoice.amount)})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: gateways
                          .map(
                            (g) => ChoiceChip(
                              label: Text(g),
                              selected: selectedGateway == g,
                              onSelected: (_) =>
                                  setSheetState(() => selectedGateway = g),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        '$selectedGateway Account: $accNumber ($accTitle)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: txnCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Transaction ID (TID)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final f =
                            await ImagePickerHelper.pickImageWithDialog(ctx);
                        if (f != null) {
                          setSheetState(() => proofFile = f);
                        }
                      },
                      icon: const Icon(Icons.upload_file),
                      label: Text(proofFile == null
                          ? 'Upload Payment Screenshot'
                          : 'Screenshot Attached'),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: submitting
                            ? null
                            : () async {
                                if (txnCtrl.text.trim().isEmpty ||
                                    proofFile == null) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Enter Transaction ID and upload screenshot.'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }
                                setSheetState(() => submitting = true);
                                try {
                                  await ref
                                      .read(businessServiceProvider)
                                      .submitInvoicePaymentProof(
                                        businessUid: uid,
                                        invoice: invoice,
                                        gateway: selectedGateway,
                                        txnRef: txnCtrl.text.trim(),
                                        proofFile: proofFile!,
                                        cloudinary:
                                            ref.read(cloudinaryServiceProvider),
                                      );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  await _refreshOnly();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Payment proof submitted for verification!'),
                                        backgroundColor: AppColors.green,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setSheetState(() => submitting = false);
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Submit Payment Proof'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _downloadCsvStatement() {
    final invoices = ref.read(_businessInvoicesUiProvider).invoices;
    if (invoices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No invoices to export.')),
      );
      return;
    }
    final buf = StringBuffer('Number,Title,Worker,Month,Amount(PKR),Status\n');
    for (final inv in invoices) {
      final st = inv.isOverdue ? 'overdue' : inv.status;
      buf.writeln(
          '"${inv.number}","${inv.title}","${inv.workerName}","${inv.month}",${inv.amount},"$st"');
    }
    final csvStr = buf.toString();
    Clipboard.setData(ClipboardData(text: csvStr));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('CSV Statement (Copied)'),
        content: SingleChildScrollView(
          child: SelectableText(
            csvStr,
            style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final uiState = ref.watch(_businessInvoicesUiProvider);
    final invoices = uiState.invoices;
    final firstPayable = invoices
        .where((i) => i.status == 'due' || i.status == 'failed')
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BusinessAccountContainer(
          child: Column(
            children: [
              BusinessAccountHeader(title: strings.paymentsAndInvoices),
              Container(
                color: AppColors.navy,
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        strings.totalExpensesMonth,
                        _formatPkr(uiState.monthlySpend),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        strings.amountPayable,
                        _formatPkr(uiState.payableSum),
                        amountColor: AppColors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: uiState.loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _refreshOnly,
                        child: ListView(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.horizontalPadding(context),
                            vertical: 8,
                          ),
                          children: [
                            BusinessSectionTitle(strings.invoiceDetails),
                            if (invoices.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'No invoices generated yet.',
                                    style: TextStyle(color: AppColors.textGrey),
                                  ),
                                ),
                              )
                            else
                              ...invoices.map((invoice) {
                                final displayStatus = invoice.isOverdue
                                    ? 'Overdue'
                                    : invoice.status;
                                final canPay = invoice.status == 'due' ||
                                    invoice.status == 'failed';
                                return InkWell(
                                  onTap: canPay
                                      ? () => _openPaymentSheet(invoice)
                                      : null,
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 7),
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                          color: const Color(0xFFE2E6EA)),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${invoice.number} - ${invoice.title}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.navy,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                _formatPkr(invoice.amount),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blueGrey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        BusinessStatusChip(
                                            status: displayStatus),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 43,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: firstPayable == null
                              ? null
                              : () => _openPaymentSheet(firstPayable),
                          child: Text(
                              strings.isUrdu ? 'ابھی ادائیگی کریں' : 'Pay Now'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 43,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.orange,
                            side: const BorderSide(color: AppColors.orange),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: _downloadCsvStatement,
                          child: Text(strings.isUrdu
                              ? 'اسٹیٹمنٹ ڈاؤنلوڈ کریں'
                              : 'Download Statement'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String amount, {
    Color amountColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF304F6A),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Color(0xFFDCE5EC), fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              color: amountColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
