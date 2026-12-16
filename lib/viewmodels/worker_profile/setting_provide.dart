import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/worker/worker_profile/worker_payout.dart';
import 'package:sahulatgher/models/worker/worker_profile/worker_profile.dart';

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

// payout provider
class WorkerPayoutModel {
  final int selectedMethod;
  final String accountNumber;

  const WorkerPayoutModel({
    this.selectedMethod = 0,
    this.accountNumber = '',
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
