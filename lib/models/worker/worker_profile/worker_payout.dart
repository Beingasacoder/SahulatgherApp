class WorkerPayoutModelA {
  final int selectedMethod;
  final String accountNumber;

  const WorkerPayoutModelA({
    this.selectedMethod = 0,
    this.accountNumber = '+92 300 1234567',
  });

  WorkerPayoutModelA copyWith({
    int? selectedMethod,
    String? accountNumber,
  }) {
    return WorkerPayoutModelA(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}