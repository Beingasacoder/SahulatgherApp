import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/model/business%20modal/business_account_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/business_widgets/Profile%20&%20Settings.dart';

class BusinessInvoicesScreen extends ConsumerWidget {
  const BusinessInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentMethod = ref.watch(businessPaymentMethodProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: null,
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
                        strings.isUrdu ? '1,85,000 روپے' : 'Rs 1,85,000',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        strings.amountPayable,
                        strings.isUrdu ? '42,500 روپے' : 'Rs 42,500',
                        amountColor: AppColors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: 5,
                  ),
                  children: [
                    BusinessSectionTitle(strings.invoiceDetails),
                    ...BusinessAccountData.invoices.map(
                      (invoice) => Container(
                        margin: const EdgeInsets.only(bottom: 7),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: const Color(0xFFE2E6EA)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${invoice.number} - ${strings.isUrdu ? (invoice.urduTitle ?? invoice.title) : invoice.title}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    strings.isUrdu ? invoice.amount.replaceAll('Rs', 'روپے') : invoice.amount,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            BusinessStatusChip(status: invoice.status),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.defaultPaymentMethod,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 7),
                    DropdownButtonFormField<String>(
                      value: paymentMethod,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E6EA),
                          ),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'JazzCash Mobile Wallet',
                          child: Text(strings.isUrdu ? 'جاز کیش موبائل والٹ' : 'JazzCash Mobile Wallet'),
                        ),
                        DropdownMenuItem(
                          value: 'EasyPaisa',
                          child: Text(strings.isUrdu ? 'ایزی پیسہ' : 'EasyPaisa'),
                        ),
                        DropdownMenuItem(
                          value: 'Bank Transfer',
                          child: Text(strings.isUrdu ? 'بینک ٹرانسفر' : 'Bank Transfer'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          ref
                                  .read(businessPaymentMethodProvider.notifier)
                                  .state =
                              value;
                        }
                      },
                    ),
                  ],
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
                          onPressed: () {},
                          child: Text(strings.isUrdu ? 'ابھی ادائیگی کریں' : 'Pay Now'),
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
                          onPressed: () {},
                          child: Text(strings.isUrdu ? 'اسٹیٹمنٹ ڈاؤنلوڈ کریں' : 'Download Statement'),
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
