import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/payment_service.dart';
import 'package:sahulatgher/models/firebase/payment_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) => PaymentService());

// Client payment history
final clientPaymentsProvider = StreamProvider<List<PaymentModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(paymentServiceProvider).clientPayments(user.uid);
});

// Worker earnings
final workerPaymentsProvider = StreamProvider<List<PaymentModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(paymentServiceProvider).workerPayments(user.uid);
});

class PaymentState {
  final bool isLoading;
  final String? errorMessage;
  final bool isRecorded;

  const PaymentState({this.isLoading = false, this.errorMessage, this.isRecorded = false});
  PaymentState copyWith({bool? isLoading, String? errorMessage, bool? isRecorded}) =>
    PaymentState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, isRecorded: isRecorded ?? this.isRecorded);
}

class PaymentViewModel extends Notifier<PaymentState> {
  @override
  PaymentState build() => const PaymentState();

  Future<void> recordPayment({
    required String bookingId,
    required String workerId,
    required String workerName,
    required String serviceName,
    required double amount,
    String method = 'cash',
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) throw Exception('Not logged in');

      await ref.read(paymentServiceProvider).recordPayment(PaymentModel(
        id: '',
        bookingId: bookingId,
        clientId: user.uid,
        workerId: workerId,
        workerName: workerName,
        serviceName: serviceName,
        amount: amount,
        method: method,
      ));
      state = state.copyWith(isLoading: false, isRecorded: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final paymentViewModelProvider = NotifierProvider<PaymentViewModel, PaymentState>(PaymentViewModel.new);
