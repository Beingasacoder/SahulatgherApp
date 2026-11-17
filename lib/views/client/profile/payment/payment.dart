import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/profile/payment_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/payment.dart';

class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({super.key});

  String formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(paymentProvider);
    final strings = ref.watch(appStringsProvider);
    final hPad = Responsive.wp(context, 4.5);
    final total = paymentDetails.total;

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
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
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

                        const SizedBox(height: 24),

                        Text(
                          'Select Payment Method',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),

                        const SizedBox(height: 14),

                        for (int i = 0; i < paymentMethods.length; i++) ...[
                          PaymentMethodTile(
                            method: paymentMethods[i],
                            selected: i == selectedIndex,
                            onTap: () {
                              ref
                                  .read(paymentProvider.notifier)
                                  .selectMethod(i);
                            },
                          ),
                          const SizedBox(height: 10),
                        ],

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            const Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Promo Code (Optional)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              onPressed: () {},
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

                        const SizedBox(height: 22),

                        PaymentFeeRow(
                          label: 'Service Fee',
                          amount:
                              'Rs ${formatAmount(paymentDetails.serviceFee)}',
                        ),

                        const SizedBox(height: 14),

                        PaymentFeeRow(
                          label: 'Platform Charges',
                          amount:
                              'Rs ${formatAmount(paymentDetails.platformCharges)}',
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          AppColors.navy,
                        ),
                        foregroundColor: MaterialStateProperty.all(
                          Colors.white,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.clientPaymentHistory,
                        );
                      },
                      child: Text('Pay Rs ${formatAmount(total)}'),
                    ),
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
