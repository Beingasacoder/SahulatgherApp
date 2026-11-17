import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/profile/payment_history_provider.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/payment_history.dart';

class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(paymentHistoryTabProvider);
    final historyList = ref.watch(paymentHistoryListProvider);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Payment History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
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
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 12),
                  child: Row(
                    children: [
                      PaymentHistoryTab(
                        title: 'All',
                        isSelected: selectedTab == 0,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 0,
                      ),
                      const SizedBox(width: 8),
                      PaymentHistoryTab(
                        title: 'Paid',
                        isSelected: selectedTab == 1,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 1,
                      ),
                      const SizedBox(width: 8),
                      PaymentHistoryTab(
                        title: 'Pending',
                        isSelected: selectedTab == 2,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 2,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: historyList.isEmpty
                      ? const Center(
                          child: Text(
                            'No payment records found.',
                            style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 16),
                          itemCount: historyList.length,
                          itemBuilder: (context, index) {
                            final item = historyList[index];
                            return PaymentHistoryCard(
                              item: item,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.clientPaymentStatus,
                                );
                              },
                              onReceiptTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.clientReceipt,
                                );
                              },
                            );
                          },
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
