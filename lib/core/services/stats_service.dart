import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final statsServiceProvider = Provider<StatsService>((ref) => StatsService());

class StatsService {
  final FirebaseFirestore _db;
  StatsService([FirebaseFirestore? db]) : _db = db ?? FirebaseFirestore.instance;

  String todayDocId([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return 'day_$y$m$d';
  }

  DocumentReference _todayRef([DateTime? now]) =>
      _db.collection('stats').doc(todayDocId(now));

  Map<String, dynamic> buildIncrementMap({
    int bookingsDirect = 0,
    int bookingsBidding = 0,
    int bookingsCompleted = 0,
    int bookingsCancelled = 0,
    int hiringNew = 0,
    String? hiringHourKey,
    int commissionRevenue = 0,
    int grossValue = 0,
    int escrowReleased = 0,
    int disputesOpened = 0,
    String? categoryId,
  }) {
    final data = <String, dynamic>{};
    if (bookingsDirect != 0) {
      data['bookingsDirect'] = FieldValue.increment(bookingsDirect);
    }
    if (bookingsBidding != 0) {
      data['bookingsBidding'] = FieldValue.increment(bookingsBidding);
    }
    if (bookingsCompleted != 0) {
      data['bookingsCompleted'] = FieldValue.increment(bookingsCompleted);
    }
    if (bookingsCancelled != 0) {
      data['bookingsCancelled'] = FieldValue.increment(bookingsCancelled);
    }
    if (hiringNew != 0) {
      data['hiringNew'] = FieldValue.increment(hiringNew);
    }
    if (hiringHourKey != null && hiringHourKey.isNotEmpty) {
      data['hiringByHour.$hiringHourKey'] = FieldValue.increment(1);
    }
    if (commissionRevenue != 0) {
      data['commissionRevenue'] = FieldValue.increment(commissionRevenue);
    }
    if (grossValue != 0) {
      data['grossValue'] = FieldValue.increment(grossValue);
    }
    if (escrowReleased != 0) {
      data['escrowReleased'] = FieldValue.increment(escrowReleased);
    }
    if (disputesOpened != 0) {
      data['disputesOpened'] = FieldValue.increment(disputesOpened);
    }
    if (categoryId != null && categoryId.trim().isNotEmpty) {
      data['categoryCounts.${categoryId.trim()}'] = FieldValue.increment(1);
    }
    return data;
  }

  void addToBatch(WriteBatch batch, Map<String, dynamic> increments, {DateTime? now}) {
    if (increments.isEmpty) return;
    batch.set(_todayRef(now), increments, SetOptions(merge: true));
  }

  void addToTransaction(Transaction tx, Map<String, dynamic> increments, {DateTime? now}) {
    if (increments.isEmpty) return;
    tx.set(_todayRef(now), increments, SetOptions(merge: true));
  }
}
