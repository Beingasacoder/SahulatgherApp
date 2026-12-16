import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';

enum BidStatus {
  pending,
  shortlisted,
  interview,
  hired,
  accepted,
  completed,
  rejected,
  withdrawn,
}

enum BidError {
  notVerified,
  alreadyEmployed,
  jobClosed,
  alreadyBid,
  notPending,
  network,
  invalidPrice,
}

class BidException implements Exception {
  final BidError error;
  final String? message;

  const BidException(this.error, [this.message]);

  @override
  String toString() => message ?? error.name;
}

class Bid {
  final String id;
  final String jobId;
  final String jobTitle;
  final String? jobCategoryId;
  final String? clientId;
  final String clientName;
  final int price;
  final String etaLabel;
  final String message;
  final List<String> portfolio;
  final BidStatus status;
  final String? bookingId;
  final Map<String, dynamic>? workerSnapshot;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Bid({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    this.jobCategoryId,
    this.clientId,
    required this.clientName,
    required this.price,
    required this.etaLabel,
    required this.message,
    this.portfolio = const [],
    required this.status,
    this.bookingId,
    this.workerSnapshot,
    required this.createdAt,
    required this.updatedAt,
  });

  /// True if bid was edited after creation
  bool get edited => updatedAt.isAfter(createdAt);

  factory Bid.fromMap(String id, Map<String, dynamic> m) {
    DateTime parseTime(dynamic v) {
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return DateTime.now();
    }

    final rawPrice = m['price'];
    final priceInt = rawPrice is num
        ? rawPrice.toInt()
        : int.tryParse(rawPrice?.toString() ?? '0') ?? 0;

    final rawPortfolio = m['portfolio'];
    final portfolioList = (rawPortfolio is List)
        ? rawPortfolio.map((e) => e.toString()).toList()
        : <String>[];

    final statusString =
        m['status']?.toString().toLowerCase().trim() ?? 'pending';
    final status = BidStatus.values.firstWhere(
      (s) => s.name == statusString,
      orElse: () => BidStatus.pending,
    );

    final rawClientId =
        (m['clientId'] ?? m['userId'] ?? m['postedBy'])?.toString().trim();
    final rawClientName =
        (m['clientName'] ?? m['customerName'] ?? m['userName'])
            ?.toString()
            .trim();
    final finalClientName = (rawClientName != null && rawClientName.isNotEmpty)
        ? rawClientName
        : 'Client';

    final rawJobId = m['jobId']?.toString().trim() ?? '';
    final finalJobId = rawJobId.isNotEmpty
        ? rawJobId
        : (id.trim().isNotEmpty ? id.trim() : '');

    return Bid(
      id: id,
      jobId: finalJobId,
      jobTitle: m['jobTitle']?.toString() ?? 'Job Details',
      jobCategoryId: m['jobCategoryId']?.toString(),
      clientId:
          rawClientId != null && rawClientId.isNotEmpty ? rawClientId : null,
      clientName: finalClientName,
      price: priceInt,
      etaLabel: m['etaLabel']?.toString() ?? '',
      message: m['message']?.toString() ?? '',
      portfolio: portfolioList,
      status: status,
      bookingId: m['bookingId']?.toString(),
      workerSnapshot: m['workerSnapshot'] as Map<String, dynamic>?,
      createdAt: parseTime(m['createdAt']),
      updatedAt: parseTime(m['updatedAt']),
    );
  }

  factory Bid.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Bid.fromMap(doc.id, data);
  }

  Map<String, dynamic> toMap() => {
        'workerId': id,
        'jobId': jobId,
        'jobTitle': jobTitle,
        if (jobCategoryId != null) 'jobCategoryId': jobCategoryId,
        if (clientId != null) 'clientId': clientId,
        'clientName': clientName,
        'price': price,
        'etaLabel': etaLabel,
        'message': message,
        'portfolio': portfolio,
        'status': status.name,
        if (bookingId != null) 'bookingId': bookingId,
        if (workerSnapshot != null) 'workerSnapshot': workerSnapshot,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  Bid copyWith({
    String? id,
    String? jobId,
    String? jobTitle,
    String? jobCategoryId,
    String? clientId,
    String? clientName,
    int? price,
    String? etaLabel,
    String? message,
    List<String>? portfolio,
    BidStatus? status,
    String? bookingId,
    Map<String, dynamic>? workerSnapshot,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bid(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      jobTitle: jobTitle ?? this.jobTitle,
      jobCategoryId: jobCategoryId ?? this.jobCategoryId,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      price: price ?? this.price,
      etaLabel: etaLabel ?? this.etaLabel,
      message: message ?? this.message,
      portfolio: portfolio ?? this.portfolio,
      status: status ?? this.status,
      bookingId: bookingId ?? this.bookingId,
      workerSnapshot: workerSnapshot ?? this.workerSnapshot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BidRepository {
  final FirebaseFirestore _db;

  BidRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _bidRef(String jobId, String uid) =>
      _db.collection('jobs').doc(jobId).collection('bids').doc(uid);

  DocumentReference<Map<String, dynamic>> _workerBidRef(
          String uid, String jobId) =>
      _db.collection('workers').doc(uid).collection('bids').doc(jobId);

  /// 1. Submit Bid (Atomic Firestore transaction)
  /// - Worker must be approved
  /// - Job must be open
  /// - Worker must not have already bid
  /// - Atomically creates the bid document and increments jobs/{jobId}.bidsCount
  Future<void> submitBid({
    required String uid,
    required String jobId,
    required int price,
    required String etaLabel,
    required String message,
    required Map<String, dynamic> workerSnapshot,
    List<String> portfolio = const [],
  }) async {
    if (price <= 0) {
      throw const BidException(
          BidError.invalidPrice, 'Price must be a positive integer.');
    }

    final jobRef = _db.collection('jobs').doc(jobId);
    final workerRef = _db.collection('workers').doc(uid);
    final bidRef = _bidRef(jobId, uid);

    try {
      await _db.runTransaction((tx) async {
        final workerSnap = await tx.get(workerRef);
        final workerData = workerSnap.data();
        final rawVerifStatus = (workerData?['verificationStatus'] ??
                workerData?['verification']?['status'] ??
                workerData?['status'])
            ?.toString()
            .toLowerCase();

        final isUnskilled = workerData?['type'] == 'unskilled' ||
            isHouseholdCategory(
                (workerData?['primaryCategoryId'] ?? '').toString());
        final isWorkerVerified = workerData?['isVerified'] == true ||
            workerData?['isVerified'] == 'true' ||
            rawVerifStatus == 'approved' ||
            rawVerifStatus == 'verified';

        if (!isWorkerVerified && !isUnskilled) {
          throw const BidException(
            BidError.notVerified,
            'Your account is not approved yet. Complete verification first.',
          );
        }

        final jobSnap = await tx.get(jobRef);
        final j = jobSnap.data();
        final jStatus = (j?['status'] ?? 'open').toString().toLowerCase();
        if (j == null || (jStatus != 'open' && jStatus != 'pending')) {
          throw const BidException(
            BidError.jobClosed,
            'This job is no longer open for bids.',
          );
        }

        final isBusinessJob = j['source'] == 'business';
        final employedBy = workerData?['employedBy']?.toString().trim();
        if (isBusinessJob && employedBy != null && employedBy.isNotEmpty) {
          throw const BidException(
            BidError.alreadyEmployed,
            'You are currently employed under an active contract and cannot apply to another monthly job.',
          );
        }

        final existingBidSnap = await tx.get(bidRef);
        if (existingBidSnap.exists) {
          throw const BidException(
            BidError.alreadyBid,
            'You have already submitted a bid for this job.',
          );
        }

        final resolvedClientId = (j['clientId'] ?? j['userId'] ?? j['postedBy'])
                ?.toString()
                .trim() ??
            '';
        String resolvedClientName =
            (j['clientName'] ?? j['customerName'] ?? j['userName'])
                    ?.toString()
                    .trim() ??
                '';

        // If clientName is 'Client' or empty, look up the real name from /users/{clientId}
        if ((resolvedClientName.isEmpty ||
                resolvedClientName.toLowerCase() == 'client' ||
                resolvedClientName.toLowerCase() == 'customer') &&
            resolvedClientId.isNotEmpty) {
          try {
            final clientUserRef = _db.collection('users').doc(resolvedClientId);
            final clientUserSnap = await tx.get(clientUserRef);
            if (clientUserSnap.exists) {
              final uData = clientUserSnap.data();
              final uName =
                  (uData?['name'] ?? uData?['fullName'])?.toString().trim();
              if (uName != null && uName.isNotEmpty) {
                resolvedClientName = uName;
              }
            }
          } catch (_) {}
        }
        if (resolvedClientName.isEmpty) resolvedClientName = 'Client';

        final bidPayload = {
          'workerId': uid,
          'jobId': jobId,
          'jobTitle': j['title'] ?? 'Job',
          'jobCategoryId': j['categoryId'] ?? '',
          'clientId': resolvedClientId,
          'clientName': resolvedClientName,
          'price': price,
          'etaLabel': etaLabel,
          'message': message,
          'portfolio': portfolio,
          'status': 'pending',
          'workerSnapshot': workerSnapshot,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        // Dual write: jobs/{jobId}/bids/{uid} (for client) & workers/{uid}/bids/{jobId} (for worker)
        tx.set(bidRef, bidPayload);
        tx.set(_workerBidRef(uid, jobId), bidPayload);

        tx.update(jobRef, {'bidsCount': FieldValue.increment(1)});
      });

      // Dispatch client notification after successful transaction
      try {
        final jobDoc = await jobRef.get();
        final jobData = jobDoc.data();
        final clientId =
            (jobData?['clientId'] ?? jobData?['postedBy'])?.toString();
        final isBusinessJob = jobData?['source'] == 'business';
        if (clientId != null && clientId.isNotEmpty) {
          await _db
              .collection('notifications')
              .doc(clientId)
              .collection('items')
              .add({
            'title':
                isBusinessJob ? 'New Job Application' : 'New Bid Received! ⚡',
            'urduTitle': isBusinessJob
                ? 'نئی درخواست موصول ہوئی'
                : 'نئی بولی موصول ہوئی! ⚡',
            'body': isBusinessJob
                ? '${workerSnapshot['name'] ?? 'A worker'} applied for ${jobData?['title'] ?? 'your position'} (Rs $price/mo).'
                : '${workerSnapshot['name'] ?? 'A worker'} has submitted a bid of Rs $price.',
            'urduBody': isBusinessJob
                ? '${workerSnapshot['name'] ?? 'ایک کاریگر'} نے درخواست دی ہے (روپے $price/ماہ)۔'
                : '${workerSnapshot['name'] ?? 'ایک کاریگر'} نے $price روپے کی بولی جمع کروائی ہے۔',
            'type': isBusinessJob ? 'newApplication' : 'new_bid',
            'refId': jobId,
            'jobId': jobId,
            'fromUid': uid,
            'read': false,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (_) {
        // Notification failure does not invalidate successful bid submission
      }
    } on BidException {
      rethrow;
    } on FirebaseException catch (e) {
      throw BidException(BidError.network, e.message ?? 'Network error.');
    } catch (e) {
      throw BidException(BidError.network, e.toString());
    }
  }

  /// 2. Edit Bid (Pending bids only)
  Future<void> editBid({
    required String uid,
    required String jobId,
    required int price,
    required String etaLabel,
    required String message,
    List<String> portfolio = const [],
  }) async {
    if (price <= 0) {
      throw const BidException(
          BidError.invalidPrice, 'Price must be a positive integer.');
    }

    final ref = _bidRef(jobId, uid);
    final workerRef = _workerBidRef(uid, jobId);
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final currentStatus =
            (snap.data()?['status']?.toString() ?? '').toLowerCase();
        if (!snap.exists || currentStatus != 'pending') {
          throw const BidException(
            BidError.notPending,
            'Only pending bids can be edited.',
          );
        }

        final editPayload = {
          'workerId': uid,
          'status': 'pending',
          'price': price,
          'etaLabel': etaLabel,
          'message': message,
          'portfolio': portfolio,
          'updatedAt': FieldValue.serverTimestamp(),
        };

        tx.update(ref, editPayload);
        tx.set(workerRef, editPayload, SetOptions(merge: true));
      });
    } on BidException {
      rethrow;
    } on FirebaseException catch (e) {
      throw BidException(BidError.network, e.message ?? 'Network error.');
    } catch (e) {
      throw BidException(BidError.network, e.toString());
    }
  }

  /// 3. Withdraw Bid (Atomic Firestore transaction)
  /// - Pending only
  /// - Sets status: 'withdrawn'
  /// - Decrements jobs/{jobId}.bidsCount
  Future<void> withdrawBid({
    required String uid,
    required String jobId,
  }) async {
    final ref = _bidRef(jobId, uid);
    final workerRef = _workerBidRef(uid, jobId);
    final jobRef = _db.collection('jobs').doc(jobId);

    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists || snap.data()?['status'] != 'pending') {
          throw const BidException(
            BidError.notPending,
            'Only pending bids can be withdrawn.',
          );
        }

        final withdrawPayload = {
          'status': 'withdrawn',
          'updatedAt': FieldValue.serverTimestamp(),
        };

        tx.update(ref, withdrawPayload);
        tx.set(workerRef, withdrawPayload, SetOptions(merge: true));

        tx.update(jobRef, {'bidsCount': FieldValue.increment(-1)});
      });
    } on BidException {
      rethrow;
    } on FirebaseException catch (e) {
      throw BidException(BidError.network, e.message ?? 'Network error.');
    } catch (e) {
      throw BidException(BidError.network, e.toString());
    }
  }

  /// 4. Get worker's existing bid for a specific job
  Future<Bid?> getMyBidForJob(String jobId, String uid) async {
    final cleanJobId = jobId.trim();
    final cleanUid = uid.trim();
    if (cleanJobId.isEmpty || cleanUid.isEmpty) return null;
    try {
      final s = await _bidRef(cleanJobId, cleanUid).get();
      if (s.exists) return Bid.fromMap(s.id, s.data()!);
      final ws = await _workerBidRef(cleanUid, cleanJobId).get();
      return ws.exists ? Bid.fromMap(ws.id, ws.data()!) : null;
    } catch (_) {
      return null;
    }
  }

  /// Real-time stream of the current worker's active bid on [jobId].
  /// Listens to `jobs/{jobId}/bids/{uid}`, which is the canonical transaction doc.
  Stream<Bid?> streamMyBidForJob(String jobId, String uid) {
    final cleanJobId = jobId.trim();
    final cleanUid = uid.trim();
    if (cleanJobId.isEmpty || cleanUid.isEmpty) return Stream.value(null);
    return _bidRef(cleanJobId, cleanUid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      final bid = Bid.fromMap(snap.id, snap.data()!);
      return bid.status == BidStatus.withdrawn ? null : bid;
    });
  }

  /// 5. Watch My Bids
  /// Primary source: Worker's own subcollection /workers/{uid}/bids
  /// This eliminates index errors and avoids collectionGroup restrictions.
  Stream<List<Bid>> watchMyBids(String uid, List<String> statuses) {
    return _db
        .collection('workers')
        .doc(uid)
        .collection('bids')
        .snapshots()
        .map((s) => s.docs
            .map((d) => Bid.fromMap(d.id, d.data()))
            .where((b) => statuses.contains(b.status.name.toLowerCase()))
            .toList());
  }

  /// Watch My Bids with raw QuerySnapshot
  /// Reads directly from /workers/{uid}/bids so bids are never lost or rolled back.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyBidsSnapshots(
    String uid,
    List<String> statuses, {
    int limit = 20,
  }) {
    return _db.collection('workers').doc(uid).collection('bids').snapshots();
  }

  /// Syncs any legacy bids from /jobs/{jobId}/bids/{uid} into /workers/{uid}/bids
  Future<void> syncLegacyBids(String uid) async {
    try {
      final snap = await _db
          .collectionGroup('bids')
          .where('workerId', isEqualTo: uid)
          .get();
      for (final doc in snap.docs) {
        final data = doc.data();
        final jobId =
            data['jobId']?.toString() ?? doc.reference.parent.parent?.id;
        if (jobId != null && jobId.isNotEmpty) {
          final workerBidRef = _workerBidRef(uid, jobId);
          final existing = await workerBidRef.get();
          if (!existing.exists) {
            await workerBidRef.set(data, SetOptions(merge: true));
          }
        }
      }
    } catch (_) {
      // Non-blocking fallback
    }
  }

  /// 6. Load More pagination
  Future<List<Bid>> loadMoreMyBids(
    String uid,
    List<String> statuses,
    DocumentSnapshot lastDoc, {
    int limit = 20,
  }) async {
    final snap = await _db
        .collection('workers')
        .doc(uid)
        .collection('bids')
        .startAfterDocument(lastDoc)
        .limit(limit)
        .get();

    return snap.docs.map((d) => Bid.fromMap(d.id, d.data())).toList();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> loadMoreMyBidsSnapshots(
    String uid,
    List<String> statuses,
    DocumentSnapshot lastDoc, {
    int limit = 20,
  }) {
    return _db
        .collection('workers')
        .doc(uid)
        .collection('bids')
        .startAfterDocument(lastDoc)
        .limit(limit)
        .get();
  }

  /// Lightweight counts query for the 3 tabs
  Future<Map<String, int>> getMyBidsCounts(String uid) async {
    try {
      final pSnap = await _db
          .collectionGroup('bids')
          .where('workerId', isEqualTo: uid)
          .where('status', whereIn: ['pending', 'withdrawn'])
          .count()
          .get();
      final aSnap = await _db
          .collectionGroup('bids')
          .where('workerId', isEqualTo: uid)
          .where('status', isEqualTo: 'accepted')
          .count()
          .get();
      final rSnap = await _db
          .collectionGroup('bids')
          .where('workerId', isEqualTo: uid)
          .where('status', isEqualTo: 'rejected')
          .count()
          .get();

      return {
        'pending': pSnap.count ?? 0,
        'accepted': aSnap.count ?? 0,
        'rejected': rSnap.count ?? 0,
      };
    } catch (_) {
      return {'pending': 0, 'accepted': 0, 'rejected': 0};
    }
  }
}

final bidRepositoryProvider = Provider<BidRepository>((ref) {
  return BidRepository();
});
