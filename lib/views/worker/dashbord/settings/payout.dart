import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker_profile/setting_provide.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/settings/payout.dart';

class _PayoutUiState {
  final bool isLoading;
  final bool isSaving;

  const _PayoutUiState({this.isLoading = false, this.isSaving = false});

  _PayoutUiState copyWith({bool? isLoading, bool? isSaving}) {
    return _PayoutUiState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class _PayoutUiNotifier extends AutoDisposeNotifier<_PayoutUiState> {
  @override
  _PayoutUiState build() => const _PayoutUiState();

  void setLoading(bool value) => state = state.copyWith(isLoading: value);
  void setSaving(bool value) => state = state.copyWith(isSaving: value);
}

final _payoutUiProvider =
    NotifierProvider.autoDispose<_PayoutUiNotifier, _PayoutUiState>(
  _PayoutUiNotifier.new,
);

class WorkerPayoutSetupScreen extends ConsumerStatefulWidget {
  const WorkerPayoutSetupScreen({super.key});

  @override
  ConsumerState<WorkerPayoutSetupScreen> createState() =>
      _WorkerPayoutSetupScreenState();
}

class _WorkerPayoutSetupScreenState
    extends ConsumerState<WorkerPayoutSetupScreen> {
  late final TextEditingController _numberController;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: ref.read(workerPayoutProvider).accountNumber,
    );
    _loadInitialPayoutData();
  }

  Future<void> _loadInitialPayoutData() async {
    ref.read(_payoutUiProvider.notifier).setLoading(true);
    final user = ref.read(firebaseUserProvider).value;
    if (user != null) {
      final data =
          await ref.read(workerServiceProvider).getPayoutDetails(user.uid);
      if (data != null && mounted) {
        final preferred = (data['preferred'] as String?)?.toLowerCase() ?? 'jazzcash';
        int methodIndex = 0;
        String number = '';

        if (preferred == 'easypaisa') {
          methodIndex = 1;
          number = (data['easypaisa'] as Map?)?['number'] as String? ?? '';
        } else if (preferred == 'bank') {
          methodIndex = 2;
          number = (data['bank'] as Map?)?['iban'] as String? ?? '';
        } else {
          methodIndex = 0;
          number = (data['jazzcash'] as Map?)?['number'] as String? ?? '';
        }

        ref.read(workerPayoutProvider.notifier).selectMethod(methodIndex);
        if (number.isNotEmpty) {
          _numberController.text = number;
          ref.read(workerPayoutProvider.notifier).updateAccountNumber(number);
        }
      }
    }
    if (mounted) {
      ref.read(_payoutUiProvider.notifier).setLoading(false);
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _savePayoutDetails(AppStrings strings) async {
    final payout = ref.read(workerPayoutProvider);
    final accountNum = _numberController.text.trim();

    if (accountNum.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.pleaseEnterAccountDetails),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    final methods = [
      'jazzcash',
      'easypaisa',
      'bank',
    ];

    ref.read(_payoutUiProvider.notifier).setSaving(true);
    try {
      await ref.read(workerServiceProvider).savePayoutDetails(
            uid: user.uid,
            method: methods[payout.selectedMethod],
            accountNumber: accountNum,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.payoutAccountSavedSuccess),
          backgroundColor: AppColors.green,
        ),
      );

      Navigator.maybePop(context);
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
        ref.read(_payoutUiProvider.notifier).setSaving(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final payout = ref.watch(workerPayoutProvider);
    final notifier = ref.read(workerPayoutProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerPayoutHeader(
              onBack: () => Navigator.maybePop(context),
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ref.watch(_payoutUiProvider).isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.green,
                          ),
                        )
                      : ListView(
                          padding: EdgeInsets.all(horizontalPadding),
                          children: [
                            Text(
                              strings.choosePayoutAccount,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              strings.earningsTransferNote,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 20),

                            WorkerPayoutMethodTile(
                              index: 0,
                              selectedMethod: payout.selectedMethod,
                              title: strings.isUrdu ? 'جاز کیش' : 'JazzCash',
                              icon: Icons.account_balance_wallet_rounded,
                              onTap: notifier.selectMethod,
                            ),
                            const SizedBox(height: 12),

                            WorkerPayoutMethodTile(
                              index: 1,
                              selectedMethod: payout.selectedMethod,
                              title: strings.isUrdu ? 'ایزی پیسہ' : 'Easypaisa',
                              icon: Icons.account_balance_wallet_rounded,
                              onTap: notifier.selectMethod,
                            ),
                            const SizedBox(height: 12),

                            WorkerPayoutMethodTile(
                              index: 2,
                              selectedMethod: payout.selectedMethod,
                              title: strings.isUrdu
                                  ? 'بینک ٹرانسفر (IBAN)'
                                  : 'Bank Transfer (IBAN)',
                              icon: Icons.account_balance_rounded,
                              onTap: notifier.selectMethod,
                            ),
                            const SizedBox(height: 22),

                            WorkerPayoutAccountField(
                              controller: _numberController,
                              onChanged: notifier.updateAccountNumber,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: 16,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ref.watch(_payoutUiProvider).isSaving
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(
                              color: AppColors.green,
                            ),
                          ),
                        )
                      : WorkerSavePayoutButton(
                          onPressed: () => _savePayoutDetails(strings),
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
