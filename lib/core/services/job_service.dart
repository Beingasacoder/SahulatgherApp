import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/models/worker/onboarding/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_detail.dart';

class JobService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('jobs');

  Future<String> createJob({
    required String clientId,
    required String clientName,
    required String category,
    required String title,
    required String description,
    String budget = 'Negotiable',
    String location = 'Lahore, Pakistan',
    double? lat,
    double? lng,
    String? geohash,
    List<String>? photos,
    bool isUrgent = false,
  }) async {
    final doc = await _col.add({
      'source': 'client',
      'clientId': clientId,
      'clientName': clientName,
      'category': category,
      'title': title,
      'description': description,
      'budget': budget,
      'location': location,
      if (lat != null && lat != 0) 'lat': lat,
      if (lng != null && lng != 0) 'lng': lng,
      if (geohash != null && geohash.isNotEmpty) 'geohash': geohash,
      'status': 'open',
      'bidsCount': 0,
      'isUrgent': isUrgent,
      'photos': photos ?? [],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Stream open jobs matching worker preferences or falling back to all open jobs
  Stream<List<WorkerDashboardJob>> streamDashboardJobs({
    WorkerModel? worker,
    bool isUrdu = false,
    int limit = 20,
  }) {
    return _col
        .where('status', whereIn: ['open', 'Open', 'Pending'])
        .limit(50)
        .snapshots()
        .map((snap) {
          final docs = snap.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final createdAt = data['createdAt'] as Timestamp?;
            final postedTime = _formatTimeAgo(createdAt, isUrdu);
            final isBusiness = data['source'] == 'business';
            final budgetStr = isBusiness
                ? _formatBudget(
                    data['salaryMonthly'] ?? data['budgetMin'] ?? data['budget'],
                    isUrdu)
                : _formatBudget(data['budget'], isUrdu);
            final rawCat = (data['category'] ??
                    data['categoryName'] ??
                    data['categoryId'] ??
                    'General')
                .toString();
            final isUrgent =
                data['isUrgent'] == true || data['urgency'] == 'urgent';

            final rawLoc = data['location'];
            final locText = rawLoc is String && rawLoc.trim().isNotEmpty
                ? rawLoc
                : ((data['area']?.toString().isNotEmpty == true)
                    ? '${data['area']}, ${data['city'] ?? ''}'
                    : (data['address'] ??
                        data['city'] ??
                        (isUrdu ? 'لاہور' : 'Lahore'))
                        .toString());
            final timeFrameText = isBusiness
                ? (isUrdu ? 'ماہانہ معاہدہ' : 'Monthly Contract')
                : (isUrgent ? (isUrdu ? 'فوری' : 'Urgent') : postedTime);

            double? jobLat = (data['lat'] as num?)?.toDouble();
            double? jobLng = (data['lng'] as num?)?.toDouble();
            if ((jobLat == null || jobLng == null) && rawLoc is Map) {
              jobLat = (rawLoc['lat'] as num?)?.toDouble();
              jobLng = (rawLoc['lng'] as num?)?.toDouble();
            }
            double? distKm;
            if (worker != null &&
                worker.lat != null &&
                worker.lng != null &&
                worker.lat != 0 &&
                worker.lng != 0 &&
                jobLat != null &&
                jobLng != null &&
                jobLat != 0 &&
                jobLng != 0) {
              distKm = double.parse(
                const Distance()
                    .as(
                      LengthUnit.Kilometer,
                      LatLng(worker.lat!, worker.lng!),
                      LatLng(jobLat, jobLng),
                    )
                    .toStringAsFixed(1),
              );
            }

            return {
              'job': WorkerDashboardJob(
                id: doc.id,
                title: data['title'] ?? 'Job',
                category: rawCat.toUpperCase(),
                location: locText,
                estimatedBudget: isBusiness ? '$budgetStr/mo' : budgetStr,
                timeFrame: timeFrameText,
                description: data['description'] ?? '',
                postedTime: postedTime,
                isUrgent: isUrgent,
                status: 'Open',
                source: isBusiness ? 'business' : 'client',
                businessName: data['businessName']?.toString(),
                businessVerified: data['businessVerified'] == true,
                workersNeeded: (data['workersNeeded'] as num?)?.toInt() ?? 1,
                filledCount: (data['filledCount'] as num?)?.toInt() ?? 0,
                distanceKm: distKm,
              ),
              'category': rawCat.toLowerCase(),
              'createdAt': createdAt,
              'distanceKm': distKm,
            };
          }).toList();

          // Sort nearest first when distance is available, otherwise newest first
          docs.sort((a, b) {
            final aDist = a['distanceKm'] as double?;
            final bDist = b['distanceKm'] as double?;
            if (aDist != null && bDist != null) {
              final cmp = aDist.compareTo(bDist);
              if (cmp != 0) return cmp;
            } else if (aDist != null) {
              return -1;
            } else if (bDist != null) {
              return 1;
            }
            final aTime = a['createdAt'] as Timestamp?;
            final bTime = b['createdAt'] as Timestamp?;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });

          // Category filter: match worker's profession/category if available
          final workerCat = worker?.profession.trim().toLowerCase();
          List<WorkerDashboardJob> result = [];

          if (workerCat != null && workerCat.isNotEmpty) {
            final matched = docs
                .where((item) {
                  final jobCat = item['category'] as String;
                  return jobCat.contains(workerCat) ||
                      workerCat.contains(jobCat);
                })
                .map((item) => item['job'] as WorkerDashboardJob)
                .toList();

            if (matched.isNotEmpty) {
              result = matched;
            }
          }

          // Fallback to all open jobs if no category match or no category set
          if (result.isEmpty) {
            result =
                docs.map((item) => item['job'] as WorkerDashboardJob).toList();
          }

          if (result.length > limit) {
            result = result.sublist(0, limit);
          }

          return result;
        });
  }

  /// Single job stream for Job Details Screen
  Stream<WorkerJobDetailsModel?> streamJobDetails(String jobId,
      {bool isUrdu = false}) {
    final cleanId = jobId.trim();
    if (cleanId.isEmpty) return Stream.value(null);
    return _col.doc(cleanId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data() as Map<String, dynamic>;
      final createdAt = data['createdAt'] as Timestamp?;
      final postedTime = _formatTimeAgo(createdAt, false);
      final urduPostedTime = _formatTimeAgo(createdAt, true);
      final isBusiness = data['source'] == 'business';
      final rawBudget = isBusiness
          ? (data['salaryMonthly'] ?? data['budgetMin'] ?? data['budget'])
          : data['budget'];
      final baseBudgetStr = _formatBudget(rawBudget, false);
      final baseUrduBudgetStr = _formatBudget(rawBudget, true);
      final budgetStr = isBusiness ? '$baseBudgetStr/mo' : baseBudgetStr;
      final urduBudgetStr =
          isBusiness ? '$baseUrduBudgetStr/ماہ' : baseUrduBudgetStr;
      final isUrgent = data['isUrgent'] == true || data['urgency'] == 'urgent';

      final rawLoc = data['location'];
      final cityStr = (data['city'] ?? '').toString().trim();
      final areaStr = (data['area'] ?? '').toString().trim();
      final addrStr = (data['address'] ?? '').toString().trim();
      final locText = (rawLoc is String && rawLoc.trim().isNotEmpty)
          ? rawLoc.trim()
          : (areaStr.isNotEmpty && cityStr.isNotEmpty)
              ? '$areaStr, $cityStr'
              : (addrStr.isNotEmpty
                  ? addrStr
                  : (cityStr.isNotEmpty ? cityStr : 'Lahore'));

      final rawSkills = (data['skills'] is List)
          ? List<String>.from(data['skills'])
          : <String>[];
      final resolvedSkills = rawSkills.isNotEmpty
          ? rawSkills
          : [(data['category'] ?? data['categoryId'] ?? 'General').toString()];

      return WorkerJobDetailsModel(
        id: doc.id,
        title: (data['title'] ?? 'Job').toString(),
        urduTitle: (data['urduTitle'] ?? data['title'])?.toString(),
        postedTime: postedTime,
        urduPostedTime: urduPostedTime,
        clientName:
            (data['clientName'] ?? data['businessName'] ?? 'Customer')
                .toString(),
        location: locText,
        urduLocation: (data['urduLocation'] is String &&
                (data['urduLocation'] as String).trim().isNotEmpty)
            ? (data['urduLocation'] as String).trim()
            : locText,
        budget: budgetStr,
        urduBudget: urduBudgetStr,
        timeFrame: isBusiness
            ? 'Monthly Contract'
            : (isUrgent ? 'Urgent' : (data['timeFrame'] ?? 'Same Day').toString()),
        urduTimeFrame: isBusiness
            ? 'ماہانہ معاہدہ'
            : (isUrgent ? 'فوری' : (data['urduTimeFrame'] ?? 'آج ہی').toString()),
        description: (data['description'] ?? '').toString(),
        urduDescription:
            (data['urduDescription'] ?? data['description'])?.toString(),
        isUrgent: isUrgent,
        skills: resolvedSkills,
        urduSkills: (data['urduSkills'] is List)
            ? List<String>.from(data['urduSkills'])
            : null,
        photos: (data['photos'] is List)
            ? List<String>.from(data['photos'])
            : const [],
      );
    });
  }

  Stream<Map<String, dynamic>?> watchJobMap(String jobId) {
    final cleanId = jobId.trim();
    if (cleanId.isEmpty) return Stream.value(null);
    return _col.doc(cleanId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return {'id': doc.id, ...(doc.data() as Map<String, dynamic>? ?? {})};
    });
  }

  Stream<List<Map<String, dynamic>>> watchPendingBidsForJob(
    String jobId, {
    int limit = 20,
  }) {
    final cleanId = jobId.trim();
    if (cleanId.isEmpty) return Stream.value(const []);
    return _col
        .doc(cleanId)
        .collection('bids')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map(
              (d) => {'id': d.id, ...(d.data() as Map<String, dynamic>? ?? {})})
          .toList();
      list.sort((a, b) {
        final aPrice = (a['price'] as num?)?.toDouble() ?? 0.0;
        final bPrice = (b['price'] as num?)?.toDouble() ?? 0.0;
        return aPrice.compareTo(bPrice);
      });
      return list.take(limit).toList();
    });
  }

  Future<void> rejectBid({
    required String jobId,
    required String workerId,
    required String clientId,
  }) async {
    final batch = _db.batch();
    batch.update(_col.doc(jobId).collection('bids').doc(workerId), {
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.collection('workers').doc(workerId).collection('bids').doc(jobId),
      {'status': 'rejected', 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
    batch.set(
      _db.collection('notifications').doc(workerId).collection('items').doc(),
      {
        'title': 'بولی مسترد ہو گئی',
        'body': 'کسٹمر نے آپ کی بولی مسترد کر دی ہے۔',
        'type': 'bidRejected',
        'refId': jobId,
        'read': false,
        'fromUid': clientId,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
    await batch.commit();
  }

  Future<void> closeJob(String jobId) async {
    await _col.doc(jobId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> clientJobs(String clientId) {
    return _col
        .where('source', isEqualTo: 'client')
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
      list.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  static String _formatTimeAgo(Timestamp? timestamp, bool isUrdu) {
    if (timestamp == null) return isUrdu ? 'ابھی' : 'Just now';
    final now = DateTime.now();
    final dt = timestamp.toDate();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return isUrdu ? 'ابھی' : 'Just now';
    if (diff.inMinutes < 60) {
      return isUrdu
          ? '${diff.inMinutes} منٹ پہلے'
          : '${diff.inMinutes} mins ago';
    }
    if (diff.inHours < 24) {
      return isUrdu ? '${diff.inHours} گھنٹے پہلے' : '${diff.inHours}h ago';
    }
    return isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays}d ago';
  }

  static String formatBudget(dynamic budget, bool isUrdu) {
    if (budget == null) return isUrdu ? 'قابلِ گفت و شنید' : 'Negotiable';
    if (budget is num) {
      return isUrdu ? 'روپے ${budget.toInt()}' : 'Rs ${budget.toInt()}';
    }
    final str = budget.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'negotiable') {
      return isUrdu ? 'قابلِ گفت و شنید' : 'Negotiable';
    }
    if (str.toLowerCase().contains('payment not provided') ||
        str.contains('ادائیگی فراہم نہیں')) {
      return isUrdu ? 'ادائیگی فراہم نہیں کی گئی' : 'Payment not provided';
    }
    if (str.startsWith('Rs') || str.startsWith('روپے')) return str;
    final numVal = int.tryParse(str.replaceAll(RegExp(r'[^0-9]'), ''));
    if (numVal != null && numVal > 0 && !str.contains('-')) {
      return isUrdu ? 'روپے $numVal' : 'Rs $numVal';
    }
    return isUrdu ? 'روپے $str' : 'Rs $str';
  }

  static String _formatBudget(dynamic budget, bool isUrdu) =>
      formatBudget(budget, isUrdu);
}

final jobServiceProvider = Provider<JobService>((ref) {
  return JobService();
});

final singleJobDetailsStreamProvider = StreamProvider.autoDispose
    .family<WorkerJobDetailsModel?, String>((ref, jobId) {
  final jobService = ref.watch(jobServiceProvider);
  return jobService.streamJobDetails(jobId);
});
