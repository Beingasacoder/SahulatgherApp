import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final numberServiceProvider = Provider<NumberService>((ref) => NumberService());

class NumberService {
  final FirebaseFirestore _db;
  NumberService([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  static int _defaultStart(String counterName) {
    if (counterName == 'bookings') return 48000;
    if (counterName == 'payments') return 5000;
    if (counterName == 'disputes') return 400;
    if (counterName == 'hiring') return 8800;
    return 1;
  }

  /// Generates the next sequential formatted number inside an existing [tx].
  Future<String> nextInTransaction(
    Transaction tx,
    String counterName,
    String prefix, {
    int padWidth = 0,
  }) async {
    final ref = _db.collection('counters').doc(counterName);
    final snap = await tx.get(ref);
    final current = snap.exists
        ? ((snap.data()?['next'] as num?)?.toInt() ?? _defaultStart(counterName))
        : _defaultStart(counterName);
    final nextVal = current + 1;
    tx.set(ref, {'next': nextVal}, SetOptions(merge: true));
    final numStr = padWidth > 0
        ? nextVal.toString().padLeft(padWidth, '0')
        : nextVal.toString();
    return '$prefix-$numStr';
  }

  /// Runs a standalone transaction to generate the next sequential number.
  Future<String> next(
    String counterName,
    String prefix, {
    int padWidth = 0,
  }) {
    return _db.runTransaction(
      (tx) => nextInTransaction(tx, counterName, prefix, padWidth: padWidth),
    );
  }
}
