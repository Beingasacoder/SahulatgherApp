import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/profile/payment_history_model.dart';

final paymentHistoryTabProvider = StateProvider<int>((ref) => 0);

final paymentHistoryListProvider = Provider<List<PaymentHistoryItem>>((ref) {
  final selectedTab = ref.watch(paymentHistoryTabProvider);
  if (selectedTab == 1) {
    return samplePaymentHistory.where((item) => item.isPaid).toList();
  } else if (selectedTab == 2) {
    return samplePaymentHistory.where((item) => item.isPending).toList();
  }
  return samplePaymentHistory;
});
