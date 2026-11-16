class BusinessDashboardModel {
  final String companyName;
  final String businessName;
  final int activeStaff;
  final int openPosts;
  final String monthlySpend;
  final List<StaffChartItem> staffData;
  final int attendancePresent;
  final int attendanceTotal;
  final int attendanceAbsent;
  final List<BusinessSpendItem> spending;

  const BusinessDashboardModel({
    this.companyName = 'SahulatGhar Business',
    this.businessName = 'ABC Construction',
    this.activeStaff = 12,
    this.openPosts = 3,
    this.monthlySpend = 'Rs 45,000',
    this.staffData = const [
      StaffChartItem(month: 'Jan', value: 5),
      StaffChartItem(month: 'Feb', value: 7),
      StaffChartItem(month: 'Mar', value: 8),
      StaffChartItem(month: 'Apr', value: 9),
      StaffChartItem(month: 'May', value: 10),
      StaffChartItem(month: 'Jun', value: 12),
    ],
    this.attendancePresent = 87,
    this.attendanceTotal = 100,
    this.attendanceAbsent = 13,
    this.spending = const [
      BusinessSpendItem(category: 'Cleaning', amount: '18k', value: 18000),
      BusinessSpendItem(category: 'Plumber', amount: '12k', value: 12000),
      BusinessSpendItem(category: 'Driver', amount: '8k', value: 8000),
      BusinessSpendItem(category: 'Cook', amount: '4.5k', value: 4500),
      BusinessSpendItem(category: 'Guard', amount: '2.5k', value: 2500),
    ],
  });
}

class StaffChartItem {
  final String month;
  final int value;

  const StaffChartItem({required this.month, required this.value});
}

class BusinessSpendItem {
  final String category;
  final String amount;
  final double value;

  const BusinessSpendItem({
    required this.category,
    required this.amount,
    required this.value,
  });
}
