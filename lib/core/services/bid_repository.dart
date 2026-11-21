import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BidStatus { pending, accepted, rejected, withdrawn }

enum BidError {
  notVerified,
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

    final statusString = m['status']?.toString().toLowerCase().trim() ?? 'pending';
    final status = BidStatus.values.firstWhere(
      (s) => s.name == statusString,
      orElse: () => BidStatus.pending,
    );

    return Bid(
      id: id,
      jobId: m['jobId']?.toString() ?? '',
      jobTitle: m['jobTitle']?.toString() ?? 'Job Details',
      jobCategoryId: m['jobCategoryId']?.toString(),
      clientId: m['clientId']?.toString(),
      clientName: m['clientName']?.toString() ?? 'Client',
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
      throw const BidException(BidError.invalidPrice, 'Price must be a positive integer.');
    }

    final jobRef = _db.collection('jobs').doc(jobId);
    final workerRef = _db.collection('workers').doc(uid);
    final bidRef = _bidRef(jobId, uid);

    try {
      await _db.runTransaction((tx) async {
        final workerSnap = await tx.get(workerRef);
        final workerData = workerSnap.data();
        final verificationStatus = (workerData?['verificationStatus'] ??
                workerData?['verification']?['status'])
            ?.toString()
            .toLowerCase();

        if (verificationStatus != 'approved') {
          throw const BidException(
            BidError.notVerified,
            'Your account is not approved yet. Complete verification first.',
          );
        }

        final jobSnap = await tx.get(jobRef);
        final j = jobSnap.data();
        if (j == null || (j['status'] != 'open' && j['status'] != null)) {
          throw const BidException(
            BidError.jobClosed,
            'This job is no longer open for bids.',
          );
        }

        final existingBidSnap = await tx.get(bidRef);
        if (existingBidSnap.exists) {
          throw const BidException(
            BidError.alreadyBid,
            'You have already submitted a bid for this job.',
          );
        }

        tx.set(bidRef, {
          'workerId': uid,
          'jobId': jobId,
          'jobTitle': j['title'] ?? 'Electrical Repair Needed',
          'jobCategoryId': j['categoryId'] ?? '',
          'clientId': j['clientId'] ?? '',
          'clientName': j['clientName'] ?? 'Client',
          'price': price,
          'etaLabel': etaLabel,
          'message': message,
          'portfolio': portfolio,
          'status': 'pending',
          'workerSnapshot': workerSnapshot,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        tx.update(jobRef, {'bidsCount': FieldValue.increment(1)});
      });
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
      throw const BidException(BidError.invalidPrice, 'Price must be a positive integer.');
    }

    final ref = _bidRef(jobId, uid);
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists || snap.data()?['status'] != 'pending') {
          throw const BidException(
            BidError.notPending,
            'Only pending bids can be edited.',
          );
        }

        tx.update(ref, {
          'price': price,
          'etaLabel': etaLabel,
          'message': message,
          'portfolio': portfolio,
          'updatedAt': FieldValue.serverTimestamp(),
        });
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

        tx.update(ref, {
          'status': 'withdrawn',
          'updatedAt': FieldValue.serverTimestamp(),
        });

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
    try {
      final s = await _bidRef(jobId, uid).get();
      return s.exists ? Bid.fromMap(s.id, s.data()!) : null;
    } catch (_) {
      return null;
    }
  }

  /// 5. Watch My Bids (CollectionGroup query with workerId, status, and createdAt desc)
  Stream<List<Bid>> watchMyBids(String uid, List<String> statuses) {
    return _db
        .collectionGroup('bids')
        .where('workerId', isEqualTo: uid)
        .where('status', whereIn: statuses)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((s) => s.docs.map((d) => Bid.fromMap(d.id, d.data())).toList());
  }

  /// 6. Load More pagination
  Future<List<Bid>> loadMoreMyBids(
    String uid,
    List<String> statuses,
    DocumentSnapshot lastDoc, {
    int limit = 20,
  }) async {
    final snap = await _db
        .collectionGroup('bids')
        .where('workerId', isEqualTo: uid)
        .where('status', whereIn: statuses)
        .orderBy('createdAt', descending: true)
        .startAfterDocument(lastDoc)
        .limit(limit)
        .get();

    return snap.docs.map((d) => Bid.fromMap(d.id, d.data())).toList();
  }
}

final bidRepositoryProvider = Provider<BidRepository>((ref) {
  return BidRepository();
});
