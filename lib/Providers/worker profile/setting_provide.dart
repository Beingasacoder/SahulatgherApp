import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/Worker/Worker%20Profile%20modal/worker_payment.dart';
import 'package:sahulatgher/model/Worker/Worker%20Profile%20modal/worker_payout.dart';
import 'package:sahulatgher/model/Worker/Worker%20Profile%20modal/worker_profile.dart';

class WorkerSettingsNotifier extends Notifier<WorkerSettingsModel> {
  @override
  WorkerSettingsModel build() {
    return const WorkerSettingsModel();
  }

  void toggleAvailability() {
    state = state.copyWith(isAvailable: !state.isAvailable);
  }

  void setAvailability(bool value) {
    state = state.copyWith(isAvailable: value);
  }
}

final workerSettingsProvider =
    NotifierProvider<WorkerSettingsNotifier, WorkerSettingsModel>(
      WorkerSettingsNotifier.new,
    );

// provider for payment

final workerEarningsProvider = Provider<WorkerEarningsModel>((ref) {
  return const WorkerEarningsModel(
    workerName: 'Muhammad Asif',
    urduWorkerName: 'محمد آصف',
    profession: 'Professional Electrician',
    urduProfession: 'ماہر الیکٹریشن',
    monthlyEarning: 'Rs 45,000',
    totalEarning: 'Rs 2,80,000',
    monthlyGrowth: '+5.9% compared to last month',
    urduMonthlyGrowth: 'گزشتہ ماہ کے مقابلے میں 5.9%+ اضافہ',

    monthlyData: [
      WorkerEarningMonth(month: 'Jan', amount: 38000, label: '38k'),
      WorkerEarningMonth(month: 'Feb', amount: 41500, label: '41.5k'),
      WorkerEarningMonth(month: 'Mar', amount: 36000, label: '36k'),
      WorkerEarningMonth(month: 'Apr', amount: 47000, label: '47k'),
      WorkerEarningMonth(month: 'May', amount: 42500, label: '42.5k'),
      WorkerEarningMonth(month: 'Jun', amount: 45000, label: '45k'),
    ],

    payments: [
      WorkerPaymentModel(
        title: 'AC Repairing Job',
        urduTitle: 'اے سی مرمت کا کام',
        date: '15 Jun, 2024',
        amount: 'Rs 4,500',
        status: 'Successful',
        urduStatus: 'کامیاب',
      ),
      WorkerPaymentModel(
        title: 'Electrical Wiring',
        urduTitle: 'الیکٹریکل وائرنگ',
        date: '12 Jun, 2024',
        amount: 'Rs 3,200',
        status: 'Successful',
        urduStatus: 'کامیاب',
      ),
      WorkerPaymentModel(
        title: 'Fan Installation',
        urduTitle: 'پنکھا فٹنگ کا کام',
        date: '08 Jun, 2024',
        amount: 'Rs 1,800',
        status: 'Successful',
        urduStatus: 'کامیاب',
      ),
    ],
  );
});

// payout provider
class WorkerPayoutModel {
  final int selectedMethod;
  final String accountNumber;

  const WorkerPayoutModel({
    this.selectedMethod = 0,
    this.accountNumber = '+92 300 1234567',
  });

  WorkerPayoutModel copyWith({int? selectedMethod, String? accountNumber}) {
    return WorkerPayoutModel(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}

// Payout provider

class WorkerPayoutNotifier extends Notifier<WorkerPayoutModelA> {
  @override
  WorkerPayoutModelA build() {
    return const WorkerPayoutModelA();
  }

  void selectMethod(int index) {
    state = state.copyWith(selectedMethod: index);
  }

  void updateAccountNumber(String value) {
    state = state.copyWith(accountNumber: value);
  }

  void resetForm() {
    state = const WorkerPayoutModelA();
  }
}

final workerPayoutProvider =
    NotifierProvider<WorkerPayoutNotifier, WorkerPayoutModelA>(
      WorkerPayoutNotifier.new,
    );
