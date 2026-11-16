class WorkerEarningMonth {
  final String month;
  final double amount;
  final String label;

  const WorkerEarningMonth({
    required this.month,
    required this.amount,
    required this.label,
  });
}

class WorkerPaymentModel {
  final String title;
  final String? urduTitle;
  final String date;
  final String amount;
  final String status;
  final String? urduStatus;

  const WorkerPaymentModel({
    required this.title,
    this.urduTitle,
    required this.date,
    required this.amount,
    required this.status,
    this.urduStatus,
  });
}

class WorkerEarningsModel {
  final String workerName;
  final String? urduWorkerName;
  final String profession;
  final String? urduProfession;
  final String monthlyEarning;
  final String totalEarning;
  final String monthlyGrowth;
  final String? urduMonthlyGrowth;
  final List<WorkerEarningMonth> monthlyData;
  final List<WorkerPaymentModel> payments;

  const WorkerEarningsModel({
    required this.workerName,
    this.urduWorkerName,
    required this.profession,
    this.urduProfession,
    required this.monthlyEarning,
    required this.totalEarning,
    required this.monthlyGrowth,
    this.urduMonthlyGrowth,
    required this.monthlyData,
    required this.payments,
  });
}
