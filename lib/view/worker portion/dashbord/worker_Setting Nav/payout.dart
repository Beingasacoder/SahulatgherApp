import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker%20profile/setting_provide.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/worker%20Setting/payout.dart';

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
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  void _savePayoutDetails(AppStrings strings) {
    final payout = ref.read(workerPayoutProvider);

    if (payout.accountNumber.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.pleaseEnterAccountDetails),
        ),
      );
      return;
    }

    final methods = [
      'JazzCash',
      'Easypaisa',
      'Bank Transfer (IBAN)',
    ];

    debugPrint('Payout Method: ${methods[payout.selectedMethod]}');
    debugPrint('Account Number: ${payout.accountNumber}');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.payoutAccountSavedSuccess),
        backgroundColor: AppColors.green,
      ),
    );

    Navigator.maybePop(context);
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
                  child: ListView(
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
                  child: WorkerSavePayoutButton(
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
