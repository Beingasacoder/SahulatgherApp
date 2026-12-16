import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/notification_service.dart';
import 'package:sahulatgher/core/services/number_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/promo_code_service.dart';
import 'package:sahulatgher/core/services/stats_service.dart';
import 'package:sahulatgher/models/firebase/address_model.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';

final bookingServiceProvider = Provider<BookingService>((ref) {
  return BookingService(NotificationService());
});

final singleBookingStreamProvider =
    StreamProvider.autoDispose.family<BookingModel?, String>((ref, bookingId) {
  return ref.watch(bookingServiceProvider).watchBooking(bookingId);
});

final bookingEventsStreamProvider = StreamProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, bookingId) {
  return ref.watch(bookingServiceProvider).watchBookingEvents(bookingId);
});

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final NotificationService _notificationService;

  BookingService([NotificationService? notificationService])
      : _notificationService = notificationService ?? NotificationService();

  CollectionReference get _col => _db.collection('bookings');

  Future<String> createBooking(BookingModel booking) async {
    final doc = await _col.add({
      ...booking.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Phase 4 atomic Direct Hire booking transaction:
  /// re-reads worker (+ promo), generates SG number, creates booking + first event + notification + stats.
  Future<({String bookingId, String bookingNumber})>
      createDirectBookingTransaction({
    required String clientId,
    required String clientName,
    required String clientPhone,
    required String? workerId,
    required String workerName,
    String? workerPhoto,
    double workerRating = 0.0,
    required String categoryId,
    required String serviceTitle,
    required DateTime scheduledAt,
    required String dateLabel,
    required String timeLabel,
    required AddressModel? addressObj,
    required String fallbackAddressText,
    required int serviceCharge,
    required int platformFee,
    required String paymentMethod, // cash | jazzcash | easypaisa
    String? promoCode,
  }) async {
    final numberService = NumberService(_db);
    final statsService = StatsService(_db);

    // Duplicate booking guard (same client + worker + scheduledAt)
    if (workerId != null && workerId.isNotEmpty) {
      final dupSnap = await _col
          .where('clientId', isEqualTo: clientId)
          .where('workerId', isEqualTo: workerId)
          .where('scheduledAt', isEqualTo: Timestamp.fromDate(scheduledAt))
          .limit(5)
          .get();
      final activeDup = dupSnap.docs.where((d) {
        final st =
            ((d.data() as Map<String, dynamic>?)?['status'] as String?) ?? '';
        return st != 'cancelled' && st != 'rejected';
      });
      if (activeDup.isNotEmpty) {
        throw Exception('Is waqt ke liye booking pehle se mojood hai');
      }
    }

    final bookingRef = _col.doc();
    final eventRef = bookingRef.collection('events').doc();
    late String bookingNumber;

    await _db.runTransaction((tx) async {
      String resolvedWorkerName = workerName;
      String? resolvedWorkerPhoto = workerPhoto;
      double resolvedWorkerRating = workerRating;

      if (workerId != null && workerId.isNotEmpty) {
        final wSnap = await tx.get(_db.collection('workers').doc(workerId));
        if (wSnap.exists) {
          final wData = wSnap.data() ?? {};
          final isVerified = wData['isVerified'] == true ||
              (wData['verification'] is Map &&
                  (wData['verification'] as Map)['status'] == 'approved');
          if (!isVerified) {
            throw Exception('Worker abhi verified ya available nahi hai');
          }
          resolvedWorkerName =
              (wData['fullName'] as String?)?.trim().isNotEmpty == true
                  ? (wData['fullName'] as String).trim()
                  : workerName;
          resolvedWorkerPhoto = wData['photoUrl'] as String? ?? workerPhoto;
          if (wData['rating'] is Map) {
            resolvedWorkerRating =
                ((wData['rating'] as Map)['avg'] as num?)?.toDouble() ??
                    workerRating;
          }
        }
      }

      int discount = 0;
      String? appliedPromo;
      if (promoCode != null && promoCode.trim().isNotEmpty) {
        final code = promoCode.trim().toUpperCase();
        final promoRef = _db.collection('promoCodes').doc(code);
        final pSnap = await tx.get(promoRef);
        if (pSnap.exists) {
          final pData = pSnap.data()!;
          final active = pData['active'] == true;
          final expiresAt = pData['expiresAt'] as Timestamp?;
          final minAmount = (pData['minAmount'] as num?)?.toInt() ?? 0;
          final maxUses = (pData['maxUses'] as num?)?.toInt() ?? 0;
          final usedCount = (pData['usedCount'] as num?)?.toInt() ?? 0;
          if (active &&
              (expiresAt == null ||
                  expiresAt.toDate().isAfter(DateTime.now())) &&
              serviceCharge >= minAmount &&
              (maxUses == 0 || usedCount < maxUses)) {
            discount = PromoCodeService.computeDiscount(pData, serviceCharge);
            appliedPromo = code;
            tx.update(promoRef, {'usedCount': usedCount + 1});
          }
        }
      }

      bookingNumber = await numberService.nextInTransaction(
        tx,
        'bookings',
        'SG',
      );

      final total = (serviceCharge - discount) + platformFee;
      final addressMap = addressObj != null
          ? {
              'type': addressObj.type,
              'line': addressObj.line,
              'area': addressObj.area,
              'city': addressObj.city,
              'lat': addressObj.lat,
              'lng': addressObj.lng,
            }
          : {
              'type': 'home',
              'line': fallbackAddressText,
              'area': '',
              'city': 'Lahore',
              'lat': 31.4697,
              'lng': 74.2728,
            };

      tx.set(bookingRef, {
        'number': bookingNumber,
        'source': 'direct',
        'clientId': clientId,
        'clientName': clientName,
        'clientPhone': clientPhone,
        if (workerId != null && workerId.isNotEmpty) 'workerId': workerId,
        'workerName': resolvedWorkerName,
        if (resolvedWorkerPhoto != null) 'workerPhoto': resolvedWorkerPhoto,
        'workerRating': resolvedWorkerRating,
        'categoryId': categoryId,
        'service': serviceTitle,
        'serviceTitle': serviceTitle,
        'scheduledAt': Timestamp.fromDate(scheduledAt),
        'date': dateLabel,
        'time': timeLabel,
        'address': addressMap,
        'price': {
          'service': serviceCharge,
          'discount': discount,
          'platformFee': platformFee,
          'total': total,
        },
        'amount': total,
        if (appliedPromo != null) 'promoCode': appliedPromo,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'unpaid',
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(eventRef, {
        'status': 'requested',
        'label': 'Request Sent',
        'at': FieldValue.serverTimestamp(),
        'byUid': clientId,
        'photos': <String>[],
      });

      if (workerId != null && workerId.isNotEmpty) {
        final notifRef = _db
            .collection('notifications')
            .doc(workerId)
            .collection('items')
            .doc();
        tx.set(notifRef, {
          'title': 'نئی براہ راست بکنگ ($bookingNumber)',
          'body': '$clientName نے $serviceTitle کے لیے درخواست بھیجی ہے۔',
          'type': 'bookingRequested',
          'refId': bookingRef.id,
          'read': false,
          'fromUid': clientId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      statsService.addToTransaction(
        tx,
        statsService.buildIncrementMap(
          bookingsDirect: 1,
          categoryId: categoryId,
        ),
      );
    });

    return (bookingId: bookingRef.id, bookingNumber: bookingNumber);
  }

  /// Phase 5 atomic Accept-Bid-to-Booking transaction:
  /// re-reads worker + job + bid (+ promo), creates accepted booking, awards job,
  /// rejects other pending bids with notifications, and writes stats.
  Future<({String bookingId, String bookingNumber})>
      acceptBidAndCreateBookingTransaction({
    required String clientId,
    required String clientName,
    required String clientPhone,
    required String jobId,
    required String bidId,
    required String workerId,
    required String workerName,
    required String categoryId,
    required String serviceTitle,
    required DateTime scheduledAt,
    required String dateLabel,
    required String timeLabel,
    required AddressModel? addressObj,
    required String fallbackAddressText,
    required int serviceCharge,
    required int platformFee,
    required String paymentMethod,
    String? promoCode,
  }) async {
    final numberService = NumberService(_db);
    final statsService = StatsService(_db);

    // Pre-fetch other pending bids on this job to reject them inside the transaction
    final allBidsSnap = await _db
        .collection('jobs')
        .doc(jobId)
        .collection('bids')
        .where('status', isEqualTo: 'pending')
        .limit(30)
        .get();
    final otherPendingWorkerIds = allBidsSnap.docs
        .map((d) => d.id)
        .where((id) => id != workerId)
        .toList();

    final bookingRef = _col.doc();
    final eventRef = bookingRef.collection('events').doc();
    late String bookingNumber;

    await _db.runTransaction((tx) async {
      final jobRef = _db.collection('jobs').doc(jobId);
      final bidRef = jobRef.collection('bids').doc(bidId);
      final workerRef = _db.collection('workers').doc(workerId);

      final jobSnap = await tx.get(jobRef);
      final bidSnap = await tx.get(bidRef);
      final workerSnap = await tx.get(workerRef);

      if (!jobSnap.exists) throw Exception('Job not found');
      final jobData = jobSnap.data() ?? {};
      final jobStatus =
          ((jobData['status'] as String?) ?? 'open').toLowerCase();
      if (jobStatus != 'open' && jobStatus != 'pending') {
        throw Exception('Yeh job pehle hi band ya award ho chuki hai');
      }

      if (!bidSnap.exists) throw Exception('Bid not found');
      final bidData = bidSnap.data() ?? {};
      if ((bidData['status'] as String?) != 'pending') {
        throw Exception('Yeh boli ab pending nahi hai');
      }

      String resolvedWorkerName = workerName;
      String? resolvedWorkerPhoto;
      double resolvedWorkerRating = 0.0;
      if (workerSnap.exists) {
        final wData = workerSnap.data() ?? {};
        final isVerified = wData['isVerified'] == true ||
            (wData['verification'] is Map &&
                (wData['verification'] as Map)['status'] == 'approved');
        if (!isVerified) {
          throw Exception('Worker abhi verified nahi hai');
        }
        resolvedWorkerName =
            (wData['fullName'] as String?)?.trim().isNotEmpty == true
                ? (wData['fullName'] as String).trim()
                : workerName;
        resolvedWorkerPhoto = wData['photoUrl'] as String?;
        if (wData['rating'] is Map) {
          resolvedWorkerRating =
              ((wData['rating'] as Map)['avg'] as num?)?.toDouble() ?? 0.0;
        }
      }

      int discount = 0;
      String? appliedPromo;
      if (promoCode != null && promoCode.trim().isNotEmpty) {
        final code = promoCode.trim().toUpperCase();
        final promoRef = _db.collection('promoCodes').doc(code);
        final pSnap = await tx.get(promoRef);
        if (pSnap.exists) {
          final pData = pSnap.data()!;
          final active = pData['active'] == true;
          final expiresAt = pData['expiresAt'] as Timestamp?;
          final minAmount = (pData['minAmount'] as num?)?.toInt() ?? 0;
          final maxUses = (pData['maxUses'] as num?)?.toInt() ?? 0;
          final usedCount = (pData['usedCount'] as num?)?.toInt() ?? 0;
          if (active &&
              (expiresAt == null ||
                  expiresAt.toDate().isAfter(DateTime.now())) &&
              serviceCharge >= minAmount &&
              (maxUses == 0 || usedCount < maxUses)) {
            discount = PromoCodeService.computeDiscount(pData, serviceCharge);
            appliedPromo = code;
            tx.update(promoRef, {'usedCount': usedCount + 1});
          }
        }
      }

      bookingNumber =
          await numberService.nextInTransaction(tx, 'bookings', 'SG');
      final total = (serviceCharge - discount) + platformFee;
      final addressMap = addressObj != null
          ? {
              'type': addressObj.type,
              'line': addressObj.line,
              'area': addressObj.area,
              'city': addressObj.city,
              'lat': addressObj.lat,
              'lng': addressObj.lng,
            }
          : {
              'type': 'home',
              'line': fallbackAddressText,
              'area': '',
              'city': 'Lahore',
              'lat': 31.4697,
              'lng': 74.2728,
            };

      tx.set(bookingRef, {
        'number': bookingNumber,
        'source': 'job',
        'jobId': jobId,
        'bidId': bidId,
        'clientId': clientId,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'workerId': workerId,
        'workerName': resolvedWorkerName,
        if (resolvedWorkerPhoto != null) 'workerPhoto': resolvedWorkerPhoto,
        'workerRating': resolvedWorkerRating,
        'categoryId': categoryId,
        'service': serviceTitle,
        'serviceTitle': serviceTitle,
        'scheduledAt': Timestamp.fromDate(scheduledAt),
        'date': dateLabel,
        'time': timeLabel,
        'address': addressMap,
        'price': {
          'service': serviceCharge,
          'discount': discount,
          'platformFee': platformFee,
          'total': total,
        },
        'amount': total,
        if (appliedPromo != null) 'promoCode': appliedPromo,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'unpaid',
        'status': 'accepted',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(eventRef, {
        'status': 'accepted',
        'label': 'Worker Assigned',
        'at': FieldValue.serverTimestamp(),
        'byUid': clientId,
        'photos': <String>[],
      });

      tx.update(bidRef, {
        'status': 'accepted',
        'bookingId': bookingRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(
        _db.collection('workers').doc(workerId).collection('bids').doc(jobId),
        {
          'status': 'accepted',
          'bookingId': bookingRef.id,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      tx.update(jobRef, {
        'status': 'awarded',
        'awardedBidId': bidId,
        'bookingId': bookingRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Notify accepted worker
      tx.set(
        _db.collection('notifications').doc(workerId).collection('items').doc(),
        {
          'title': 'آپ کی بولی منظور ہو گئی! ($bookingNumber)',
          'body': '$clientName نے $serviceTitle پر آپ کی بولی قبول کر لی ہے۔',
          'type': 'bidAccepted',
          'refId': bookingRef.id,
          'read': false,
          'fromUid': clientId,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );

      // Reject other pending bids and notify them
      for (final otherWId in otherPendingWorkerIds) {
        tx.update(jobRef.collection('bids').doc(otherWId), {
          'status': 'rejected',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(
          _db
              .collection('notifications')
              .doc(otherWId)
              .collection('items')
              .doc(),
          {
            'title': 'جاب کسی اور کو مل گئی',
            'body': '$serviceTitle کی جاب پر دوسری بولی منتخب کر لی گئی ہے۔',
            'type': 'bidRejected',
            'refId': jobId,
            'read': false,
            'fromUid': clientId,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
      }

      statsService.addToTransaction(
        tx,
        statsService.buildIncrementMap(
          bookingsBidding: 1,
          categoryId: categoryId,
        ),
      );
    });

    return (bookingId: bookingRef.id, bookingNumber: bookingNumber);
  }

  /// Client submits a reschedule request while status is requested or accepted.
  Future<void> submitRescheduleRequest({
    required String bookingId,
    required DateTime newScheduledAt,
    required String clientId,
    String? workerId,
  }) async {
    final batch = _db.batch();
    final bookingRef = _col.doc(bookingId);
    batch.update(bookingRef, {
      'rescheduleRequest': {
        'newScheduledAt': Timestamp.fromDate(newScheduledAt),
        'requestedBy': 'client',
        'status': 'pending',
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (workerId != null && workerId.isNotEmpty) {
      final notifRef = _db
          .collection('notifications')
          .doc(workerId)
          .collection('items')
          .doc();
      batch.set(notifRef, {
        'title': 'وقت تبدیلی کی درخواست',
        'body': 'کسٹمر نے بکنگ کا وقت تبدیل کرنے کی درخواست کی ہے۔',
        'type': 'bookingStatus',
        'refId': bookingId,
        'read': false,
        'fromUid': clientId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Client cancels a booking in ONE transaction with fee, refund/dueAmount, event, and stats.
  Future<void> cancelBookingByClient({
    required String bookingId,
    required String clientId,
    required String reason,
    bool freeTimeoutCancel = false,
  }) async {
    final settings = await PlatformSettingsService(_db).getSettings();
    final numberService = NumberService(_db);
    final statsService = StatsService(_db);

    await _db.runTransaction((tx) async {
      final bookingRef = _col.doc(bookingId);
      final bSnap = await tx.get(bookingRef);
      if (!bSnap.exists) throw Exception('Booking not found');
      final bData = bSnap.data() as Map<String, dynamic>;
      final status = (bData['status'] as String?) ?? 'requested';
      final paymentStatus = (bData['paymentStatus'] as String?) ?? 'unpaid';
      final paymentMethod = (bData['paymentMethod'] as String?) ?? 'cash';
      final workerId = bData['workerId'] as String?;
      final priceMap = bData['price'] is Map ? bData['price'] as Map : null;
      final totalAmount = (priceMap?['total'] as num?)?.toInt() ??
          (bData['amount'] as num?)?.toInt() ??
          0;

      if (status != 'requested' &&
          status != 'pending' &&
          status != 'accepted' &&
          status != 'confirmed' &&
          status != 'onTheWay') {
        throw Exception('Is marhale par booking cancel nahi ho sakti');
      }

      final int cancelFee =
          (status == 'requested' || status == 'pending' || freeTimeoutCancel)
              ? 0
              : settings.cancelFee;

      final Map<String, dynamic> bookingUpdate = {
        'status': 'cancelled',
        'cancelledBy': 'client',
        'cancelReason': reason,
        'cancelFee': cancelFee,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (paymentStatus == 'held' && totalAmount > 0) {
        final refundAmount =
            (totalAmount - cancelFee) > 0 ? (totalAmount - cancelFee) : 0;
        final refundNum =
            await numberService.nextInTransaction(tx, 'payments', 'TXN');
        final refundRef = _db.collection('payments').doc();
        tx.set(refundRef, {
          'number': refundNum,
          'bookingId': bookingId,
          'payerId': 'platform',
          'payerName': 'SahulatGhar',
          'payeeId': clientId,
          'payeeName': bData['clientName'] ?? 'Client',
          'amount': refundAmount,
          'commission': cancelFee,
          'net': refundAmount,
          'gateway': paymentMethod,
          'type': 'refund',
          'status': 'pendingApproval',
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (cancelFee > 0) {
          final commNum =
              await numberService.nextInTransaction(tx, 'payments', 'TXN');
          tx.set(_db.collection('payments').doc(), {
            'number': commNum,
            'bookingId': bookingId,
            'payerId': clientId,
            'payerName': bData['clientName'] ?? 'Client',
            'payeeId': 'platform',
            'payeeName': 'SahulatGhar',
            'amount': cancelFee,
            'commission': cancelFee,
            'net': cancelFee,
            'gateway': paymentMethod,
            'type': 'commission',
            'status': 'released',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        bookingUpdate['paymentStatus'] = 'refunding';
      } else if (cancelFee > 0 &&
          paymentMethod.toLowerCase().contains('cash')) {
        final userRef = _db.collection('users').doc(clientId);
        tx.update(userRef, {'dueAmount': FieldValue.increment(cancelFee)});
      }

      tx.update(bookingRef, bookingUpdate);

      tx.set(bookingRef.collection('events').doc(), {
        'status': 'cancelled',
        'label': 'Booking Cancelled ($reason)',
        'at': FieldValue.serverTimestamp(),
        'byUid': clientId,
        'photos': <String>[],
      });

      if (workerId != null && workerId.isNotEmpty) {
        tx.set(
            _db
                .collection('notifications')
                .doc(workerId)
                .collection('items')
                .doc(),
            {
              'title': 'بکنگ منسوخ ہو گئی',
              'body': 'کسٹمر نے بکنگ منسوخ کر دی ہے۔',
              'type': 'bookingCancelled',
              'refId': bookingId,
              'read': false,
              'fromUid': clientId,
              'createdAt': FieldValue.serverTimestamp(),
            });
      }

      statsService.addToTransaction(
        tx,
        statsService.buildIncrementMap(bookingsCancelled: 1),
      );
    });
  }

  Stream<BookingModel?> watchBooking(String bookingId) {
    final cleanId = bookingId.trim();
    if (cleanId.isEmpty) return Stream.value(null);
    return _col.doc(cleanId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return BookingModel.fromFirestore(doc);
    });
  }

  Stream<List<Map<String, dynamic>>> watchBookingEvents(String bookingId) {
    final cleanId = bookingId.trim();
    if (cleanId.isEmpty) return Stream.value([]);
    return _col
        .doc(cleanId)
        .collection('events')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => d.data()).toList();
      list.sort((a, b) {
        final aAt = a['at'];
        final bAt = b['at'];
        final aMs = aAt is Timestamp ? aAt.millisecondsSinceEpoch : 0;
        final bMs = bAt is Timestamp ? bAt.millisecondsSinceEpoch : 0;
        return aMs.compareTo(bMs);
      });
      return list;
    });
  }

  Stream<List<BookingModel>> watchWorkerActiveBookings(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .where('status', whereIn: [
          'accepted',
          'confirmed',
          'onTheWay',
          'arrived',
          'inProgress',
        ])
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(BookingModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }

  Stream<List<BookingModel>> clientBookings(String clientId) {
    return _col.where('clientId', isEqualTo: clientId).snapshots().map((snap) {
      final list = snap.docs.map(BookingModel.fromFirestore).toList();
      list.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  Stream<List<BookingModel>> workerBookings(String workerId) {
    return _col.where('workerId', isEqualTo: workerId).snapshots().map((snap) {
      final list = snap.docs.map(BookingModel.fromFirestore).toList();
      list.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await _col.doc(bookingId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Worker status transition with audit event logging
  Future<void> transitionStatus({
    required String bookingId,
    required String newStatus,
    required String byUid,
    String? label,
    List<String> photos = const [],
    String? clientId,
  }) async {
    final batch = _db.batch();
    final bookingRef = _col.doc(bookingId);
    final eventRef = bookingRef.collection('events').doc();

    batch.update(bookingRef, {
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(eventRef, {
      'status': newStatus,
      'label': label ?? newStatus,
      'at': FieldValue.serverTimestamp(),
      'byUid': byUid,
      'photos': photos,
    });

    await batch.commit();

    // Send push notification if clientId is known
    if (clientId != null && clientId.isNotEmpty) {
      try {
        final notifBody = switch (newStatus) {
          'onTheWay' => 'کاریگر آپ کے پتے پر روانہ ہو چکا ہے۔',
          'arrived' => 'کاریگر آپ کے پتے پر پہنچ گیا ہے۔',
          'inProgress' => 'کاریگر نے کام شروع کر دیا ہے۔',
          'completedByWorker' =>
            'کاریگر نے کام مکمل کر لیا ہے، براہ کرم تصدیق کریں۔',
          _ => 'بکنگ کا اسٹیٹس تبدیل ہو گیا ہے۔',
        };
        await _notificationService.sendNotification(
          uid: clientId,
          title: 'بکنگ اپ ڈیٹ',
          body: notifBody,
          type: 'bookingStatus',
          refId: bookingId,
          fromUid: byUid,
        );
      } catch (_) {}
    }
  }

  /// Complete Job by Worker with proof photos & cash collected confirmation
  Future<void> completeBookingByWorker({
    required String bookingId,
    required String byUid,
    required String afterPhotoUrl,
    String? beforePhotoUrl,
    String? notes,
    String? duration,
    int? finalBill,
    bool cashCollected = false,
    String? clientId,
  }) async {
    final batch = _db.batch();
    final bookingRef = _col.doc(bookingId);
    final eventRef = bookingRef.collection('events').doc();

    final photos = <String>[];
    if (beforePhotoUrl != null && beforePhotoUrl.isNotEmpty) {
      photos.add(beforePhotoUrl);
    }
    if (afterPhotoUrl.isNotEmpty) {
      photos.add(afterPhotoUrl);
    }

    batch.update(bookingRef, {
      'status': 'completedByWorker',
      'completion': {
        'beforePhotos': beforePhotoUrl != null ? [beforePhotoUrl] : [],
        'afterPhotos': [afterPhotoUrl],
        'notes': notes ?? '',
        if (duration != null && duration.trim().isNotEmpty)
          'duration': duration.trim(),
        if (finalBill != null && finalBill > 0) 'finalBill': finalBill,
      },
      'cashCollected': cashCollected,
      'workerJobsCounted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (byUid.isNotEmpty) {
      batch.update(_db.collection('workers').doc(byUid), {
        'jobsCompleted': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    batch.set(eventRef, {
      'status': 'completedByWorker',
      'label': 'Job Completed by Worker',
      'at': FieldValue.serverTimestamp(),
      'byUid': byUid,
      'photos': photos,
    });

    await batch.commit();

    // Mark the worker's bid as completed if this booking came from a job bid
    try {
      final bSnap = await bookingRef.get();
      final jobId = (bSnap.data() as Map<String, dynamic>?)?['jobId']
          ?.toString()
          .trim();
      if (jobId != null && jobId.isNotEmpty) {
        await _db
            .collection('workers')
            .doc(byUid)
            .collection('bids')
            .doc(jobId)
            .update({
          'status': 'completed',
          'updatedAt': FieldValue.serverTimestamp(),
        }).catchError((_) {});
      }
    } catch (_) {}

    if (clientId != null && clientId.isNotEmpty) {
      try {
        await _notificationService.sendNotification(
          uid: clientId,
          title: 'کام مکمل ہو گیا',
          body:
              'کاریگر نے کام مکمل کر لیا ہے۔ برائے مہربانی جائزہ لے کر تصدیق فرمائیں۔',
          type: 'bookingStatus',
          refId: bookingId,
          fromUid: byUid,
        );
      } catch (_) {}
    }
  }

  /// Worker review for the client (atomic transaction updating client's rating)
  Future<void> submitClientReview({
    required String bookingId,
    required String workerId,
    required String clientId,
    required double rating,
    required List<String> tags,
    required String text,
  }) async {
    final reviewRef =
        _db.collection('reviews').doc('${bookingId}_worker_to_client');
    final clientRef = _db.collection('users').doc(clientId);

    await _db.runTransaction((tx) async {
      final revSnap = await tx.get(reviewRef);
      if (revSnap.exists) {
        throw Exception('Aap pehle hi review de chuke hain');
      }
      final clientSnap = await tx.get(clientRef);

      tx.set(reviewRef, {
        'bookingId': bookingId,
        'fromUid': workerId,
        'toUid': clientId,
        'direction': 'worker_to_client',
        'rating': rating,
        'tags': tags,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (clientSnap.exists) {
        final data = clientSnap.data() ?? <String, dynamic>{};
        final rMap = data['rating'] is Map
            ? Map<String, dynamic>.from(data['rating'] as Map)
            : <String, dynamic>{};
        final oldSum = (rMap['sum'] as num?)?.toDouble() ?? 0.0;
        final oldCount = (rMap['count'] as num?)?.toInt() ?? 0;
        final newSum = oldSum + rating;
        final newCount = oldCount + 1;
        final newAvg = double.parse((newSum / newCount).toStringAsFixed(2));
        tx.update(clientRef, {
          'rating': {'sum': newSum, 'count': newCount, 'avg': newAvg},
        });
      }
    });

    try {
      await _notificationService.sendNotification(
        uid: clientId,
        title: 'نئی ریٹنگ موصول ہوئی',
        body: 'کاریگر نے آپ کے کام پر رائے دی ہے۔',
        type: 'reviewReceived',
        refId: bookingId,
        fromUid: workerId,
      );
    } catch (_) {}
  }

  /// Phase 6: Submit manual JazzCash/EasyPaisa payment proof + optional promo while unpaid.
  Future<void> submitDigitalPayment({
    required String bookingId,
    required String clientId,
    required String clientName,
    required String gateway, // jazzcash | easypaisa
    required String txnRef,
    required String proofUrl,
    String? promoCode,
  }) async {
    final numberService = NumberService(_db);
    await _db.runTransaction((tx) async {
      final bookingRef = _col.doc(bookingId);
      final bSnap = await tx.get(bookingRef);
      if (!bSnap.exists) throw Exception('Booking not found');
      final bData = bSnap.data() as Map<String, dynamic>;
      final payStatus = (bData['paymentStatus'] as String?) ?? 'unpaid';
      if (payStatus != 'unpaid') {
        throw Exception('Adagi pehle hi bheji ja chuki hai');
      }

      final priceMap = bData['price'] is Map
          ? Map<String, dynamic>.from(bData['price'] as Map)
          : <String, dynamic>{};
      int serviceCharge = (priceMap['service'] as num?)?.toInt() ??
          (bData['amount'] as num?)?.toInt() ??
          0;
      int discount = (priceMap['discount'] as num?)?.toInt() ?? 0;
      int platformFee = (priceMap['platformFee'] as num?)?.toInt() ?? 50;
      String? appliedPromo = bData['promoCode'] as String?;

      if (appliedPromo == null &&
          promoCode != null &&
          promoCode.trim().isNotEmpty) {
        final code = promoCode.trim().toUpperCase();
        final promoRef = _db.collection('promoCodes').doc(code);
        final pSnap = await tx.get(promoRef);
        if (pSnap.exists) {
          final pData = pSnap.data()!;
          final active = pData['active'] == true;
          final expiresAt = pData['expiresAt'] as Timestamp?;
          final minAmount = (pData['minAmount'] as num?)?.toInt() ?? 0;
          final maxUses = (pData['maxUses'] as num?)?.toInt() ?? 0;
          final usedCount = (pData['usedCount'] as num?)?.toInt() ?? 0;
          if (active &&
              (expiresAt == null ||
                  expiresAt.toDate().isAfter(DateTime.now())) &&
              serviceCharge >= minAmount &&
              (maxUses == 0 || usedCount < maxUses)) {
            discount = PromoCodeService.computeDiscount(pData, serviceCharge);
            appliedPromo = code;
            tx.update(promoRef, {'usedCount': usedCount + 1});
          }
        }
      }

      final total = (serviceCharge - discount) + platformFee;
      final payNum =
          await numberService.nextInTransaction(tx, 'payments', 'TXN');
      final payRef = _db.collection('payments').doc();

      tx.set(payRef, {
        'number': payNum,
        'bookingId': bookingId,
        'payerId': clientId,
        'payerName': clientName,
        'payeeId': bData['workerId'] ?? '',
        'payeeName': bData['workerName'] ?? 'Worker',
        'amount': total,
        'commission': 0,
        'net': total,
        'gateway': gateway,
        'type': 'payment',
        'status': 'pendingVerification',
        'txnRef': txnRef,
        'proofUrl': proofUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final bookingUpdate = <String, dynamic>{
        'paymentMethod': gateway,
        'paymentStatus': 'verifying',
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (appliedPromo != null && bData['promoCode'] == null) {
        bookingUpdate['promoCode'] = appliedPromo;
        bookingUpdate['price'] = {
          'service': serviceCharge,
          'discount': discount,
          'platformFee': platformFee,
          'total': total,
        };
        bookingUpdate['amount'] = total;
      }
      tx.update(bookingRef, bookingUpdate);
    });
  }

  /// Phase 6 Core Money Transaction: Approve and Release (ONE transaction).
  Future<void> approveAndReleaseTransaction({
    required String bookingId,
    required String clientId,
  }) async {
    final numberService = NumberService(_db);
    final statsService = StatsService(_db);
    final now = DateTime.now();
    final yyyyMM = '${now.year}${now.month.toString().padLeft(2, '0')}';

    // Pre-fetch held payment doc if digital
    final heldSnap = await _db
        .collection('payments')
        .where('bookingId', isEqualTo: bookingId)
        .where('status', isEqualTo: 'held')
        .limit(1)
        .get();
    final heldPaymentDoc =
        heldSnap.docs.isNotEmpty ? heldSnap.docs.first : null;

    await _db.runTransaction((tx) async {
      final bookingRef = _col.doc(bookingId);
      final bSnap = await tx.get(bookingRef);
      if (!bSnap.exists) throw Exception('Booking not found');
      final bData = bSnap.data() as Map<String, dynamic>;

      if ((bData['clientId'] as String?) != clientId) {
        throw Exception('Unauthorized');
      }
      if ((bData['status'] as String?) != 'completedByWorker') {
        throw Exception('Worker ne abhi kaam complete mark nahi kiya');
      }
      final disputeId = bData['disputeId'] as String?;
      if (disputeId != null && disputeId.isNotEmpty) {
        throw Exception('Open dispute mojood hai');
      }

      final workerId = (bData['workerId'] as String?) ?? '';
      final workerName = (bData['workerName'] as String?) ?? 'Worker';
      final clientName = (bData['clientName'] as String?) ?? 'Client';
      final bookingNumber = (bData['number'] as String?) ?? bookingId;
      final paymentMethod = (bData['paymentMethod'] as String?) ?? 'cash';
      final isDigital = paymentMethod != 'cash' &&
          !paymentMethod.toLowerCase().contains('cash');

      final priceMap = bData['price'] is Map
          ? Map<String, dynamic>.from(bData['price'] as Map)
          : <String, dynamic>{};
      final serviceCharge = (priceMap['service'] as num?)?.toInt() ??
          (bData['amount'] as num?)?.toInt() ??
          0;
      final discount = (priceMap['discount'] as num?)?.toInt() ?? 0;
      final platformFee = (priceMap['platformFee'] as num?)?.toInt() ?? 50;
      final total = (priceMap['total'] as num?)?.toInt() ??
          (serviceCharge - discount + platformFee);

      final commission = ((serviceCharge * 5) / 100).round();
      final workerNet = serviceCharge - commission;
      final platformRevenue = platformFee + commission - discount;

      DocumentSnapshot? wSnap;
      DocumentSnapshot? walletSnap;
      if (workerId.isNotEmpty) {
        wSnap = await tx.get(_db.collection('workers').doc(workerId));
        walletSnap = await tx.get(_db.collection('wallets').doc(workerId));
      }

      final invoiceNum = await numberService.nextInTransaction(
        tx,
        'invoices_${now.year}',
        'SG-${now.year}',
        padWidth: 4,
      );

      final completion = bData['completion'] is Map
          ? Map<String, dynamic>.from(bData['completion'] as Map)
          : <String, dynamic>{};
      final rawItems = completion['lineItems'] as List?;
      final invoiceItems = (rawItems != null && rawItems.isNotEmpty)
          ? rawItems
          : [
              {
                'label':
                    (bData['serviceTitle'] ?? bData['service'] ?? 'Service')
                        .toString(),
                'amount': serviceCharge,
              },
              if (discount > 0)
                {'label': 'Promo Discount', 'amount': -discount},
              {'label': 'Platform Fee', 'amount': platformFee},
            ];

      tx.update(bookingRef, {
        'status': 'paid',
        'paymentStatus': 'released',
        'approvedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(bookingRef.collection('events').doc(), {
        'status': 'paid',
        'label': 'Client Approved & Payment Released',
        'at': FieldValue.serverTimestamp(),
        'byUid': clientId,
        'photos': <String>[],
      });

      if (workerId.isNotEmpty &&
          wSnap != null &&
          wSnap.exists &&
          bData['workerJobsCounted'] != true) {
        tx.update(_db.collection('workers').doc(workerId), {
          'jobsCompleted': FieldValue.increment(1),
        });
      }

      tx.set(_db.collection('invoices').doc(bookingId), {
        'number': invoiceNum,
        'bookingId': bookingId,
        'bookingNumber': bookingNumber,
        'clientId': clientId,
        'workerId': workerId,
        'clientName': clientName,
        'workerName': workerName,
        'items': invoiceItems,
        'total': total,
        'paymentMethod': paymentMethod,
        'issuedAt': FieldValue.serverTimestamp(),
      });

      if (workerId.isNotEmpty) {
        if (isDigital) {
          final relNum =
              await numberService.nextInTransaction(tx, 'payments', 'TXN');
          final commNum =
              await numberService.nextInTransaction(tx, 'payments', 'TXN');

          if (heldPaymentDoc != null) {
            tx.update(heldPaymentDoc.reference, {'status': 'released'});
          }

          tx.set(_db.collection('payments').doc(), {
            'number': relNum,
            'bookingId': bookingId,
            'payerId': 'platform',
            'payerName': 'SahulatGhar',
            'payeeId': workerId,
            'payeeName': workerName,
            'amount': workerNet,
            'commission': commission,
            'net': workerNet,
            'gateway': paymentMethod,
            'type': 'release',
            'status': 'released',
            'createdAt': FieldValue.serverTimestamp(),
          });

          tx.set(_db.collection('payments').doc(), {
            'number': commNum,
            'bookingId': bookingId,
            'payerId': clientId,
            'payerName': clientName,
            'payeeId': 'platform',
            'payeeName': 'SahulatGhar',
            'amount': platformRevenue,
            'commission': commission,
            'net': platformRevenue,
            'gateway': paymentMethod,
            'type': 'commission',
            'status': 'released',
            'createdAt': FieldValue.serverTimestamp(),
          });

          final walletRef = _db.collection('wallets').doc(workerId);
          if (walletSnap != null && walletSnap.exists) {
            tx.update(walletRef, {
              'available': FieldValue.increment(workerNet),
              'totalEarned': FieldValue.increment(workerNet),
              'monthly.$yyyyMM': FieldValue.increment(workerNet),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          } else {
            tx.set(walletRef, {
              'available': workerNet,
              'pending': 0,
              'totalEarned': workerNet,
              'commissionDue': 0,
              'monthly': {yyyyMM: workerNet},
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        } else {
          final walletRef = _db.collection('wallets').doc(workerId);
          final cashCommissionDue = commission + platformFee;
          if (walletSnap != null && walletSnap.exists) {
            tx.update(walletRef, {
              'commissionDue': FieldValue.increment(cashCommissionDue),
              'totalEarned': FieldValue.increment(workerNet),
              'monthly.$yyyyMM': FieldValue.increment(workerNet),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          } else {
            tx.set(walletRef, {
              'available': 0,
              'pending': 0,
              'totalEarned': workerNet,
              'commissionDue': cashCommissionDue,
              'monthly': {yyyyMM: workerNet},
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }

        tx.set(
          _db
              .collection('notifications')
              .doc(workerId)
              .collection('items')
              .doc(),
          {
            'title': 'ادائیگی موصول ہو گئی ($bookingNumber)',
            'body':
                'کسٹمر نے کام منظور کر لیا ہے۔ Rs $workerNet آپ کے اکاؤنٹ میں شامل ہو گئے۔',
            'type': 'paymentReceived',
            'refId': bookingId,
            'read': false,
            'fromUid': clientId,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
      }

      statsService.addToTransaction(
        tx,
        statsService.buildIncrementMap(
          bookingsCompleted: 1,
          commissionRevenue: platformRevenue,
          grossValue: total,
          escrowReleased: isDigital ? workerNet : 0,
        ),
      );
    });
  }

  /// Phase 6: Atomic Client-to-Worker Review transaction.
  Future<void> submitClientReviewTransaction({
    required String bookingId,
    required String clientId,
    required String workerId,
    required double rating,
    required String text,
    List<String> tags = const [],
  }) async {
    await _db.runTransaction((tx) async {
      final bookingRef = _col.doc(bookingId);
      final bSnap = await tx.get(bookingRef);
      if (!bSnap.exists) throw Exception('Booking not found');
      final bData = bSnap.data() as Map<String, dynamic>;
      if ((bData['status'] as String?) != 'paid') {
        throw Exception('Sirf paid booking par review diya ja sakta hai');
      }
      if (bData['clientReviewed'] == true) {
        throw Exception('Aap pehle hi review de chuke hain');
      }

      final workerRef = _db.collection('workers').doc(workerId);
      final wSnap = workerId.isNotEmpty ? await tx.get(workerRef) : null;

      tx.set(_db.collection('reviews').doc('${bookingId}_client_to_worker'), {
        'bookingId': bookingId,
        'fromUid': clientId,
        'toUid': workerId,
        'direction': 'client_to_worker',
        'rating': rating,
        'tags': tags,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (wSnap != null && wSnap.exists) {
        final wData = wSnap.data() ?? {};
        final rMap = wData['rating'] is Map
            ? Map<String, dynamic>.from(wData['rating'] as Map)
            : <String, dynamic>{};
        final oldSum = (rMap['sum'] as num?)?.toDouble() ?? 0.0;
        final oldCount = (rMap['count'] as num?)?.toInt() ?? 0;
        final newSum = oldSum + rating;
        final newCount = oldCount + 1;
        final newAvg = double.parse((newSum / newCount).toStringAsFixed(2));
        tx.update(workerRef, {
          'rating': {'sum': newSum, 'count': newCount, 'avg': newAvg},
        });
      }

      tx.update(bookingRef, {
        'clientReviewed': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (workerId.isNotEmpty) {
        tx.set(
          _db
              .collection('notifications')
              .doc(workerId)
              .collection('items')
              .doc(),
          {
            'title': 'نئی ریٹنگ موصول ہوئی',
            'body': 'کسٹمر نے آپ کو $rating ⭐ ریٹنگ دی ہے۔',
            'type': 'reviewReceived',
            'refId': bookingId,
            'read': false,
            'fromUid': clientId,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );
      }
    });
  }

  Future<void> assignWorker(
      String bookingId, String workerId, String workerName) async {
    await _col.doc(bookingId).update({
      'workerId': workerId,
      'workerName': workerName,
      'status': BookingStatus.confirmed.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<BookingModel?> getBooking(String bookingId) async {
    final doc = await _col.doc(bookingId).get();
    if (!doc.exists) return null;
    return BookingModel.fromFirestore(doc);
  }
}
