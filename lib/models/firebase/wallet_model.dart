import 'package:cloud_firestore/cloud_firestore.dart';

class PayoutItemModel {
  final String id;
  final int amount; // PKR integer
  final String method; // 'jazzcash' | 'easypaisa' | 'bank'
  final String accountMasked;
  final String status; // 'requested' | 'paid' | 'failed'
  final Timestamp? requestedAt;
  final Timestamp? paidAt;

  const PayoutItemModel({
    required this.id,
    required this.amount,
    required this.method,
    required this.accountMasked,
    this.status = 'requested',
    this.requestedAt,
    this.paidAt,
  });

  factory PayoutItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return PayoutItemModel(
      id: doc.id,
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      method: data['method'] as String? ?? 'jazzcash',
      accountMasked: data['accountMasked'] as String? ?? '',
      status: data['status'] as String? ?? 'requested',
      requestedAt: data['requestedAt'] as Timestamp?,
      paidAt: data['paidAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'amount': amount,
    'method': method,
    'accountMasked': accountMasked,
    'status': status,
    'requestedAt': requestedAt ?? FieldValue.serverTimestamp(),
    if (paidAt != null) 'paidAt': paidAt,
  };
}

class WalletModel {
  final String uid;
  final int available; // PKR integer
  final int pending;
  final int totalEarned;
  final int commissionDue;
  final Map<String, int> monthly; // { '202406': 45000, ... }
  final Timestamp? updatedAt;

  const WalletModel({
    required this.uid,
    this.available = 0,
    this.pending = 0,
    this.totalEarned = 0,
    this.commissionDue = 0,
    this.monthly = const {},
    this.updatedAt,
  });

  factory WalletModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawMonthly = data['monthly'] as Map<String, dynamic>? ?? {};
    final parsedMonthly = <String, int>{};
    rawMonthly.forEach((k, v) {
      if (v is num) parsedMonthly[k] = v.toInt();
    });

    return WalletModel(
      uid: doc.id,
      available: (data['available'] as num?)?.toInt() ?? 0,
      pending: (data['pending'] as num?)?.toInt() ?? 0,
      totalEarned: (data['totalEarned'] as num?)?.toInt() ?? 0,
      commissionDue: (data['commissionDue'] as num?)?.toInt() ?? 0,
      monthly: parsedMonthly,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'available': available,
    'pending': pending,
    'totalEarned': totalEarned,
    'commissionDue': commissionDue,
    'monthly': monthly,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Current month earning formatted for display
  int currentMonthEarning(String yyyyMM) => monthly[yyyyMM] ?? 0;
}
