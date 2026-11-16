class ReceiptItemModel {
  final String name;
  final int amount;

  const ReceiptItemModel({
    required this.name,
    required this.amount,
  });
}

class ReceiptModel {
  final String bookingId;
  final String date;
  final String workerName;
  final String workerInitials;
  final String profession;
  final String paymentMethod;
  final List<ReceiptItemModel> items;
  final double platformFeePercentage;

  const ReceiptModel({
    required this.bookingId,
    required this.date,
    required this.workerName,
    required this.workerInitials,
    required this.profession,
    required this.paymentMethod,
    required this.items,
    this.platformFeePercentage = 0.10,
  });

  int get subtotal =>
      items.fold(0, (sum, item) => sum + item.amount);

  int get platformFee => (subtotal * platformFeePercentage).round();

  int get total => subtotal + platformFee;
}

const receiptData = ReceiptModel(
  bookingId: '#SG-2024-1847',
  date: '15 Aug 2024',
  workerName: 'Ahmed Khan',
  workerInitials: 'AK',
  profession: 'Electrician · Electrician',
  paymentMethod: 'JazzCash',
  items: [
    ReceiptItemModel(name: 'Wiring repair', amount: 1200),
    ReceiptItemModel(name: 'Switch replacement x3', amount: 900),
    ReceiptItemModel(name: 'Material cost', amount: 450),
  ],
);