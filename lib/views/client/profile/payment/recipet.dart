import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/models/profile/recipet_mode.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/recipet_widget.dart';

final _invoiceDocProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, bookingId) async {
  if (bookingId.trim().isEmpty) return null;
  final doc = await FirebaseFirestore.instance
      .collection('invoices')
      .doc(bookingId.trim())
      .get();
  return doc.exists ? doc.data() : null;
});

final _contractInvoiceDocProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, invoiceId) async {
  final uid = ref.watch(firebaseUserProvider).value?.uid;
  if (uid == null || uid.isEmpty || invoiceId.trim().isEmpty) return null;
  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('contractInvoices')
      .doc(invoiceId.trim())
      .get();
  return doc.exists ? doc.data() : null;
});

class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final defaultReceipt = ref.watch(receiptProvider);
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    ReceiptModel receipt = defaultReceipt;

    final argContractInvoiceId = routeArgs is Map
        ? (routeArgs['contractInvoiceId'] as String?)?.trim() ?? ''
        : '';
    final contractInvData = argContractInvoiceId.isNotEmpty
        ? ref.watch(_contractInvoiceDocProvider(argContractInvoiceId)).value
        : null;

    final argBookingId = routeArgs is String
        ? routeArgs.trim()
        : (routeArgs is Map<String, dynamic>
            ? (routeArgs['bookingId'] as String?)?.trim() ?? ''
            : '');
    final invoiceData = argBookingId.isNotEmpty
        ? ref.watch(_invoiceDocProvider(argBookingId)).value
        : null;

    final clientBookings =
        ref.watch(clientBookingsProvider).value ?? const [];
    final effectiveBookingId = argBookingId.isNotEmpty
        ? argBookingId
        : (clientBookings.isNotEmpty ? clientBookings.first.id : '');
    final liveBooking = effectiveBookingId.isNotEmpty
        ? ref.watch(singleBookingStreamProvider(effectiveBookingId)).value
        : null;

    if (contractInvData != null) {
      final wName =
          (contractInvData['workerName'] as String?)?.trim().isNotEmpty == true
              ? (contractInvData['workerName'] as String).trim()
              : 'Monthly Staff';
      final parts =
          wName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      final initials = parts.isEmpty
          ? 'MS'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());
      final invAmount = (contractInvData['amount'] as num?)?.toInt() ?? 0;
      final invTitle =
          (contractInvData['title'] ?? 'Monthly Invoice').toString();

      receipt = ReceiptModel(
        bookingId: (contractInvData['number'] ?? argContractInvoiceId).toString(),
        date: (contractInvData['status'] ?? 'Paid').toString().toUpperCase(),
        workerName: wName,
        workerInitials: initials,
        profession: invTitle,
        paymentMethod: 'Digital Payment',
        platformFeePercentage: 0,
        items: [
          ReceiptItemModel(
            name: invTitle,
            amount: invAmount,
          ),
        ],
      );
    } else if (invoiceData != null) {
      final wName = (invoiceData['workerName'] as String?) ?? 'Sahulat Worker';
      final parts =
          wName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      final initials = parts.isEmpty
          ? 'SW'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());
      final rawItems = (invoiceData['items'] as List?) ?? const [];
      final items = rawItems.map((e) {
        final m = e is Map ? e : <String, dynamic>{};
        return ReceiptItemModel(
          name: (m['label'] ?? 'Service').toString(),
          amount: (m['amount'] as num?)?.toInt() ?? 0,
        );
      }).toList();

      receipt = ReceiptModel(
        bookingId:
            (invoiceData['bookingNumber'] ?? invoiceData['number'] ?? argBookingId)
                .toString(),
        date: 'Paid',
        workerName: wName,
        workerInitials: initials,
        profession: items.isNotEmpty ? items.first.name : 'Service',
        paymentMethod: (invoiceData['paymentMethod'] ?? 'Cash').toString(),
        platformFeePercentage: 0,
        items: items,
      );
    } else if (liveBooking != null) {
      final wName = liveBooking.workerName?.trim().isNotEmpty == true
          ? liveBooking.workerName!.trim()
          : 'Sahulat Worker';
      final parts =
          wName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      final initials = parts.isEmpty
          ? 'SW'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());
      final totalAmt =
          (liveBooking.totalPrice != null && liveBooking.totalPrice! > 0)
              ? liveBooking.totalPrice!
              : liveBooking.amount.toInt();
      final serviceName = liveBooking.service.trim().isNotEmpty
          ? liveBooking.service
          : (liveBooking.serviceTitle.trim().isNotEmpty
              ? liveBooking.serviceTitle
              : 'Service');

      receipt = ReceiptModel(
        bookingId: (liveBooking.number != null &&
                liveBooking.number!.isNotEmpty)
            ? liveBooking.number!
            : '#SG-${liveBooking.id.substring(0, (liveBooking.id.length > 8 ? 8 : liveBooking.id.length)).toUpperCase()}',
        date: liveBooking.date.isNotEmpty ? liveBooking.date : 'Completed',
        workerName: wName,
        workerInitials: initials,
        profession: serviceName,
        paymentMethod: liveBooking.paymentMethod ?? 'Cash',
        platformFeePercentage: 0,
        items: [
          ReceiptItemModel(
            name: serviceName,
            amount: totalAmt,
          ),
        ],
      );
    }

    final strings = ref.watch(appStringsProvider);
    final hPad = Responsive.wp(context, 4);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.viewReceipt,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18),
        ),
        actions: [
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
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 12),
                    child: Column(
                      children: [
                        ReceiptBookingCard(receipt: receipt),
                        const SizedBox(height: 12),
                        ReceiptWorkerCard(receipt: receipt),
                        const SizedBox(height: 12),
                        ReceiptDetailsCard(receipt: receipt),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: ReceiptActionButton(
                          title: 'PDF Download',
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'PDF download feature is not available yet.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ReceiptActionButton(
                          title: 'Share',
                          isShare: true,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Share feature is not available yet.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 14),
                  child: Text(
                    'SahulatGhar — Safe and Reliable',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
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
