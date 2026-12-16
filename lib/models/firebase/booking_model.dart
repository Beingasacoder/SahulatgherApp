import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  requested,
  accepted,
  onTheWay,
  arrived,
  completedByWorker,
  approved,
  paid,
  rejected,
  noShow,
  disputed,
}

class BookingModel {
  final String id;
  final String? number;
  final String clientId;
  final String? workerId;
  final String service;
  final String serviceTitle;
  final String address;
  final String? clientPhone;
  final String? workerPhone;
  final String date;
  final String time;
  final BookingStatus status;
  final String rawStatus;
  final double amount;
  final int? totalPrice;
  final int? serviceCharge;
  final String paymentStatus; // 'pending', 'paid'
  final String? paymentMethod;
  final String? clientName;
  final String? workerName;
  final String? notes;
  final String? jobId;
  final String? categoryId;
  final Map<String, dynamic>? completion;
  final bool cashCollected;
  final Timestamp? scheduledAt;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const BookingModel({
    required this.id,
    this.number,
    required this.clientId,
    this.workerId,
    required this.service,
    this.serviceTitle = '',
    required this.address,
    this.clientPhone,
    this.workerPhone,
    required this.date,
    required this.time,
    this.status = BookingStatus.pending,
    this.rawStatus = 'pending',
    this.amount = 0,
    this.totalPrice,
    this.serviceCharge,
    this.paymentStatus = 'pending',
    this.paymentMethod,
    this.clientName,
    this.workerName,
    this.notes,
    this.jobId,
    this.categoryId,
    this.completion,
    this.cashCollected = false,
    this.scheduledAt,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final statusStr = (data['status'] as String?) ?? 'pending';

    // Parse address: string or {line, area, city}
    String addressStr = '';
    if (data['address'] is String) {
      addressStr = data['address'] as String;
    } else if (data['address'] is Map) {
      final m = data['address'] as Map;
      final parts = [m['line'], m['area'], m['city']]
          .where((p) => p != null && p.toString().trim().isNotEmpty)
          .map((p) => p.toString().trim())
          .toList();
      addressStr = parts.join(', ');
    }

    final priceMap = data['price'] is Map ? data['price'] as Map : null;
    final int? serviceInt = (priceMap?['service'] as num?)?.toInt();
    final int? totalInt =
        (priceMap?['total'] as num?)?.toInt() ?? (data['amount'] as num?)?.toInt();

    final sTitle = data['serviceTitle'] as String? ?? data['service'] as String? ?? '';

    return BookingModel(
      id: doc.id,
      number: data['number'] as String?,
      clientId: data['clientId'] as String? ?? '',
      workerId: data['workerId'] as String?,
      service: sTitle.isNotEmpty ? sTitle : (data['service'] as String? ?? ''),
      serviceTitle: sTitle,
      address: addressStr,
      clientPhone: data['clientPhone'] as String?,
      workerPhone: (data['workerPhone'] as String?) ?? (data['workerMobile'] as String?),
      date: data['date'] as String? ?? '',
      time: data['time'] as String? ?? '',
      rawStatus: statusStr,
      status: BookingStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
        orElse: () => BookingStatus.pending,
      ),
      amount: (data['amount'] as num?)?.toDouble() ?? (totalInt?.toDouble() ?? 0.0),
      totalPrice: totalInt,
      serviceCharge: serviceInt,
      paymentStatus: data['paymentStatus'] as String? ?? 'pending',
      paymentMethod: data['paymentMethod'] as String?,
      clientName: data['clientName'] as String?,
      workerName: data['workerName'] as String?,
      notes: data['notes'] as String?,
      jobId: data['jobId'] as String?,
      categoryId: data['categoryId'] as String?,
      completion: data['completion'] as Map<String, dynamic>?,
      cashCollected: data['cashCollected'] as bool? ?? false,
      scheduledAt: data['scheduledAt'] as Timestamp?,
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'clientId': clientId,
    if (workerId != null) 'workerId': workerId,
    'service': serviceTitle.isNotEmpty ? serviceTitle : service,
    'serviceTitle': serviceTitle.isNotEmpty ? serviceTitle : service,
    'address': address,
    if (clientPhone != null) 'clientPhone': clientPhone,
    if (workerPhone != null) 'workerPhone': workerPhone,
    'date': date,
    'time': time,
    'status': rawStatus,
    'amount': amount,
    if (totalPrice != null) 'price': {'total': totalPrice, 'service': totalPrice},
    'paymentStatus': paymentStatus,
    if (paymentMethod != null) 'paymentMethod': paymentMethod,
    if (clientName != null) 'clientName': clientName,
    if (workerName != null) 'workerName': workerName,
    if (notes != null) 'notes': notes,
    if (jobId != null) 'jobId': jobId,
    if (categoryId != null) 'categoryId': categoryId,
    if (completion != null) 'completion': completion,
    'cashCollected': cashCollected,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  bool get isRequested => rawStatus == 'requested';
  bool get isAccepted => rawStatus == 'accepted' || rawStatus == 'confirmed';
  bool get isOnTheWay => rawStatus == 'onTheWay';
  bool get isArrived => rawStatus == 'arrived';
  bool get isInProgress => rawStatus == 'inProgress';
  bool get isCompletedByWorker => rawStatus == 'completedByWorker';
  bool get isApproved => rawStatus == 'approved';
  bool get isPaid => rawStatus == 'paid';
  bool get isCompleted =>
      isCompletedByWorker || isApproved || isPaid || rawStatus == 'completed';

  BookingModel copyWith({
    String? workerId,
    BookingStatus? status,
    String? rawStatus,
    String? workerPhone,
    String? workerName,
    double? amount,
    String? paymentStatus,
    String? paymentMethod,
    Map<String, dynamic>? completion,
    bool? cashCollected,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return BookingModel(
      id: id,
      clientId: clientId,
      workerId: workerId ?? this.workerId,
      service: service,
      serviceTitle: serviceTitle,
      address: address,
      clientPhone: clientPhone,
      workerPhone: workerPhone ?? this.workerPhone,
      date: date,
      time: time,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      amount: amount ?? this.amount,
      totalPrice: totalPrice,
      serviceCharge: serviceCharge,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      clientName: clientName,
      workerName: workerName ?? this.workerName,
      notes: notes,
      jobId: jobId,
      categoryId: categoryId,
      completion: completion ?? this.completion,
      cashCollected: cashCollected ?? this.cashCollected,
      scheduledAt: scheduledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
