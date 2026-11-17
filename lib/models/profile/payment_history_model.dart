class PaymentHistoryItem {
  final String id;
  final String providerName;
  final String serviceName;
  final String date;
  final String amount;
  final String status;

  const PaymentHistoryItem({
    required this.id,
    required this.providerName,
    required this.serviceName,
    required this.date,
    required this.amount,
    required this.status,
  });

  bool get isPaid => status == 'Paid';
  bool get isPending => status == 'Pending';
}

const List<PaymentHistoryItem> samplePaymentHistory = [
  PaymentHistoryItem(
    id: 'pay_01',
    providerName: 'Kamran Khan',
    serviceName: 'Plumber',
    date: '15 Oct 2023',
    amount: 'Rs. 1,800',
    status: 'Paid',
  ),
  PaymentHistoryItem(
    id: 'pay_02',
    providerName: 'Zahid Ahmed',
    serviceName: 'AC Repair',
    date: '12 Oct 2023',
    amount: 'Rs. 3,500',
    status: 'Pending',
  ),
  PaymentHistoryItem(
    id: 'pay_03',
    providerName: 'Asif Ali',
    serviceName: 'Electrician',
    date: '08 Oct 2023',
    amount: 'Rs. 1,500',
    status: 'Paid',
  ),
  PaymentHistoryItem(
    id: 'pay_04',
    providerName: 'Naseem Bibi',
    serviceName: 'Maid Service',
    date: '01 Oct 2023',
    amount: 'Rs. 8,500',
    status: 'Paid',
  ),
];
