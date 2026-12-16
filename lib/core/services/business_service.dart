import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/number_service.dart';
import 'package:sahulatgher/core/services/stats_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/models/business/business_jobs.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final businessServiceProvider =
    Provider<BusinessService>((ref) => BusinessService());

final currentBusinessProfileProvider =
    StreamProvider.autoDispose<Map<String, dynamic>?>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('businesses')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.exists ? doc.data() : null);
});

final currentBusinessModelProvider =
    StreamProvider.autoDispose<BusinessModel?>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('businesses')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.exists ? BusinessModel.fromFirestore(doc) : null);
});

/// Active only while Verification screen is open (.autoDispose).
final businessDocumentsStreamProvider =
    StreamProvider.autoDispose.family<List<BusinessDocModel>, String>(
  (ref, uid) {
    if (uid.isEmpty) return Stream.value(const []);
    return FirebaseFirestore.instance
        .collection('businesses')
        .doc(uid)
        .collection('documents')
        .snapshots()
        .map((snap) => snap.docs.map(BusinessDocModel.fromFirestore).toList());
  },
);

class BusinessService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('businesses');

  static const List<String> requiredDocIds = [
    'secp',
    'addressProof',
    'contactCnic',
  ];

  Future<Map<String, dynamic>?> getBusiness(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return doc.data() as Map<String, dynamic>?;
  }

  Future<BusinessModel?> getBusinessModel(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return BusinessModel.fromFirestore(doc);
  }

  Stream<Map<String, dynamic>?> businessStream(String uid) {
    return _col.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>?;
    });
  }

  /// Phase 2: Register or update business profile following the exact Data Contract.
  Future<void> registerBusiness({
    required String uid,
    required String companyName,
    required String contactPerson,
    required String phone,
    required String businessType,
    String? ntnNumber,
    required String city,
    String area = '',
    double? lat,
    double? lng,
    StatsService? statsService,
  }) async {
    final cleanName = companyName.trim();
    final cleanCity = city.trim().isNotEmpty ? city.trim() : 'Lahore';
    final cleanArea = area.trim();

    final coords = (lat != null && lng != null)
        ? {'lat': lat, 'lng': lng}
        : GeohashHelper.getCityCoordinates(cleanCity, cleanArea);
    final location = GeohashHelper.buildLocationData(
      lat: coords['lat']!,
      lng: coords['lng']!,
    );

    final bizRef = _col.doc(uid);
    final taxRef = bizRef.collection('private').doc('tax');
    final stats = statsService ?? StatsService(_db);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(bizRef);
      if (!snap.exists) {
        tx.set(bizRef, {
          'companyName': cleanName,
          'companyNameLower': cleanName.toLowerCase(),
          'contactPerson': contactPerson.trim(),
          'phone': phone.trim(),
          'businessType': businessType.trim(),
          'city': cleanCity,
          'area': cleanArea,
          'location': location,
          'verification': {
            'status': 'draft',
            'attempt': 0,
          },
          'badges': {
            'ntnVerified': false,
          },
          'isVerified': false,
          'counters': {
            'active': 0,
            'leave': 0,
            'terminated': 0,
          },
          'openPosts': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Increment daily stats on new business registration
        stats.addToTransaction(tx, {
          'newBusinesses': FieldValue.increment(1),
          'usersByCity.business': FieldValue.increment(1),
        });
      } else {
        tx.set(
          bizRef,
          {
            'companyName': cleanName,
            'companyNameLower': cleanName.toLowerCase(),
            'contactPerson': contactPerson.trim(),
            'phone': phone.trim(),
            'businessType': businessType.trim(),
            'city': cleanCity,
            'area': cleanArea,
            'location': location,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      if (ntnNumber != null && ntnNumber.trim().isNotEmpty) {
        tx.set(
          taxRef,
          {
            'ntnNumber': ntnNumber.trim(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    });
  }

  /// Phase 2: Upload verification document to Cloudinary (`businesses/docs`)
  /// and save/update `businesses/{uid}/documents/{docId}` in a transaction,
  /// then run auto-submit check in its own transaction.
  Future<bool> uploadAndSaveDocument({
    required String uid,
    required String docId,
    required String docType,
    required String label,
    required File file,
    required CloudinaryService cloudinary,
  }) async {
    final uploadRes = await cloudinary.uploadImage(
      file,
      folder: 'businesses/docs',
    );

    final docRef = _col.doc(uid).collection('documents').doc(docId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (snap.exists) {
        final data = snap.data() ?? {};
        if (data['status'] == 'approved') {
          throw Exception('Approved document is locked and cannot be changed.');
        }
        final nextVersion = ((data['version'] as num?)?.toInt() ?? 0) + 1;
        final oldUrl = (data['url'] ?? '').toString().trim();
        tx.update(docRef, {
          if (oldUrl.isNotEmpty && oldUrl != uploadRes.url)
            'previousUrl': oldUrl,
          if (oldUrl.isNotEmpty && oldUrl != uploadRes.url)
            'uploadHistory': FieldValue.arrayUnion([
              {
                'url': oldUrl,
                'version': (data['version'] as num?)?.toInt() ?? 1,
                'status': (data['status'] ?? '').toString(),
                'reason': (data['rejectReason'] ?? '').toString(),
                'replacedAt': Timestamp.now(),
              }
            ]),
          'docType': docType,
          'label': label,
          'url': uploadRes.url,
          'publicId': uploadRes.publicId,
          'status': 'uploaded',
          'version': nextVersion,
          'uploadedAt': FieldValue.serverTimestamp(),
          'rejectReason': FieldValue.delete(),
        });
      } else {
        tx.set(docRef, {
          'docType': docType,
          'label': label,
          'url': uploadRes.url,
          'publicId': uploadRes.publicId,
          'status': 'uploaded',
          'version': 1,
          'uploadedAt': FieldValue.serverTimestamp(),
        });
      }
    });

    return tryAutoSubmitVerification(uid);
  }

  /// Auto-submits verification when secp, addressProof and contactCnic exist
  /// with status uploaded or approved and verification.status is draft or rejected.
  Future<bool> tryAutoSubmitVerification(String uid) async {
    final bizRef = _col.doc(uid);
    final secpRef = bizRef.collection('documents').doc('secp');
    final addrRef = bizRef.collection('documents').doc('addressProof');
    final cnicRef = bizRef.collection('documents').doc('contactCnic');

    return _db.runTransaction((tx) async {
      final bizSnap = await tx.get(bizRef);
      if (!bizSnap.exists) return false;

      final bizData = bizSnap.data() as Map<String, dynamic>? ?? {};
      final ver = bizData['verification'] is Map
          ? Map<String, dynamic>.from(bizData['verification'] as Map)
          : <String, dynamic>{};
      final verStatus = (ver['status'] as String?) ?? 'draft';
      if (verStatus != 'draft' &&
          verStatus != 'rejected' &&
          verStatus != 'approved') {
        return false;
      }

      final secpSnap = await tx.get(secpRef);
      final addrSnap = await tx.get(addrRef);
      final cnicSnap = await tx.get(cnicRef);

      bool isReady(DocumentSnapshot s) {
        if (!s.exists) return false;
        final d = s.data() as Map<String, dynamic>? ?? {};
        final st = (d['status'] as String?) ?? '';
        return st == 'uploaded' || st == 'approved';
      }

      if (!isReady(secpSnap) || !isReady(addrSnap) || !isReady(cnicSnap)) {
        return false;
      }

      final currentAttempt = (ver['attempt'] as num?)?.toInt() ?? 0;
      tx.update(bizRef, {
        'verification.status': 'submitted',
        'verification.submittedAt': FieldValue.serverTimestamp(),
        'verification.attempt': currentAttempt + 1,
        'verification.rejectReason': FieldValue.delete(),
      });
      return true;
    });
  }

  /// Fetch private tax NTN for prefill
  Future<String?> getNtnNumber(String uid) async {
    final doc = await _col.doc(uid).collection('private').doc('tax').get();
    if (!doc.exists) return null;
    return doc.data()?['ntnNumber'] as String?;
  }

  /// Phase 3: Publish a Bulk Job Post + jobs/{jobId} per position + openPosts + 1
  Future<String> publishBulkJobPost({
    required BusinessModel business,
    required List<JobPositionModel> positions,
  }) async {
    if (!business.isApproved) {
      throw Exception('Business verification must be approved before posting.');
    }
    if (positions.isEmpty) {
      throw Exception('Add at least one position.');
    }

    final uid = business.uid;
    final batch = _db.batch();
    final postRef = _col.doc(uid).collection('jobPosts').doc();

    final List<Map<String, dynamic>> postPositions = [];
    int totalWorkers = 0;

    for (final pos in positions) {
      final salaryInt =
          int.tryParse(pos.salary.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      if (pos.title.trim().isEmpty ||
          pos.categoryId.trim().isEmpty ||
          salaryInt <= 0) {
        throw Exception(
            'Each position requires a title, category, and positive monthly salary.');
      }

      final isUnskilled = pos.workerType.toLowerCase() == 'unskilled' ||
          isHouseholdCategory(pos.category) ||
          isHouseholdCategory(pos.categoryId);

      final rawLoc = pos.location.trim();
      final locParts = rawLoc.isNotEmpty
          ? rawLoc.split(',').map((e) => e.trim()).toList()
          : <String>[];
      final posCity = locParts.isNotEmpty && locParts.last.isNotEmpty
          ? locParts.last
          : business.city;
      final posArea = locParts.length > 1
          ? locParts.sublist(0, locParts.length - 1).join(', ')
          : (rawLoc.isNotEmpty && rawLoc != posCity ? rawLoc : business.area);

      Map<String, dynamic> locMap;
      if (rawLoc.isEmpty && business.location != null) {
        locMap = business.location!;
      } else {
        final coords = GeohashHelper.getCityCoordinates(posCity, posArea);
        locMap = GeohashHelper.buildLocationData(
          lat: coords['lat']!,
          lng: coords['lng']!,
        );
      }

      final needed = pos.workersNeeded.clamp(1, 50);
      totalWorkers += needed;

      if (isUnskilled) {
        // Unskilled business posts go to Admin Panel (hiringRequests) for worker assignment
        final reqRef = _db.collection('hiringRequests').doc();
        final reqLoc = rawLoc.isNotEmpty
            ? rawLoc
            : (posArea.isNotEmpty ? '$posArea, $posCity' : posCity);
        batch.set(reqRef, {
          'clientId': uid,
          'businessId': uid,
          'source': 'business',
          'companyName': business.companyName,
          'jobPostId': postRef.id,
          'categoryId': pos.categoryId,
          'categoryName': pos.category.trim().isNotEmpty
              ? pos.category.trim()
              : pos.title.trim(),
          'title': pos.title.trim(),
          'notes': pos.description.trim(),
          'durationType': 'full_time',
          'location': reqLoc.length > 300 ? reqLoc.substring(0, 300) : reqLoc,
          'city': posCity,
          'area': posArea,
          'monthlyBudget': salaryInt,
          'workersNeeded': needed,
          'status': 'newRequest',
          'createdAt': FieldValue.serverTimestamp(),
        });

        postPositions.add({
          'hiringRequestId': reqRef.id,
          'routing': 'admin',
          'workerType': 'unskilled',
          'title': pos.title.trim(),
          'categoryId': pos.categoryId,
          'workersNeeded': needed,
          'salary': salaryInt,
        });
      } else {
        // Skilled business posts go to Skilled Workers' Feed (jobs)
        final jobRef = _db.collection('jobs').doc();
        batch.set(jobRef, {
          'source': 'business',
          'type': 'monthly',
          'workerType': 'skilled',
          'clientId': uid,
          'businessId': uid,
          'businessName': business.companyName,
          'businessVerified': business.isVerified,
          'jobPostId': postRef.id,
          'categoryId': pos.categoryId,
          'category': pos.category,
          'title': pos.title.trim(),
          'description': pos.description.trim(),
          'skills': [pos.categoryId],
          'salaryMonthly': salaryInt,
          'budgetMin': salaryInt,
          'budgetMax': salaryInt,
          'budget': 'Rs $salaryInt/month',
          'timeFrame': 'Monthly Contract',
          'workersNeeded': needed,
          'filledCount': 0,
          'city': posCity,
          'area': posArea,
          'location': locMap,
          'status': 'open',
          'bidsCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });

        postPositions.add({
          'jobId': jobRef.id,
          'routing': 'feed',
          'workerType': 'skilled',
          'title': pos.title.trim(),
          'categoryId': pos.categoryId,
          'workersNeeded': needed,
          'salary': salaryInt,
        });
      }
    }

    final postTitle = positions.length == 1
        ? '${positions.first.title.trim()} - Monthly Contract'
        : '${positions.length} Positions';

    batch.set(postRef, {
      'title': postTitle,
      'positions': postPositions,
      'totalRoles': positions.length,
      'totalWorkers': totalWorkers,
      'city': business.city,
      'area': business.area,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(_col.doc(uid), {
      'openPosts': FieldValue.increment(1),
    });

    await batch.commit();
    return postRef.id;
  }

  /// Phase 3: Fetch business jobPosts using get() (limit 20, newest first)
  Future<List<BusinessJobPostModel>> getJobPosts(
    String uid, {
    int limit = 20,
  }) async {
    final snap = await _col
        .doc(uid)
        .collection('jobPosts')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(BusinessJobPostModel.fromFirestore).toList();
  }

  /// Phase 3: Close a jobPost, set all its jobs to cancelled, and openPosts - 1
  Future<void> closeJobPost({
    required String uid,
    required BusinessJobPostModel post,
  }) async {
    if (post.status == 'closed') return;
    final batch = _db.batch();
    batch.update(_col.doc(uid).collection('jobPosts').doc(post.id), {
      'status': 'closed',
    });
    for (final pos in post.positions) {
      if (pos.jobId.isNotEmpty) {
        batch.update(_db.collection('jobs').doc(pos.jobId), {
          'status': 'cancelled',
        });
      }
    }
    batch.update(_col.doc(uid), {
      'openPosts': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  // ===================== PHASE 4: JOB DETAILS & APPLICANTS =====================

  /// Stream a single job document while JobDetailsScreen is open (.autoDispose).
  Stream<Map<String, dynamic>?> streamBusinessJob(String jobId) {
    if (jobId.isEmpty) return Stream.value(null);
    return _db.collection('jobs').doc(jobId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return {'id': doc.id, ...?doc.data()};
    });
  }

  /// Fetch latest open business jobId if navigated without an explicit jobId.
  Future<String?> getLatestBusinessJobId(String businessUid) async {
    final snap = await _db
        .collection('jobs')
        .where('clientId', isEqualTo: businessUid)
        .where('source', isEqualTo: 'business')
        .limit(20)
        .get();
    final openDocs = snap.docs.where((d) {
      final st = (d.data()['status'] ?? 'open').toString().toLowerCase();
      return st == 'open' || st == 'pending';
    }).toList();
    openDocs.sort((a, b) {
      final aTs = a.data()['createdAt'] as Timestamp?;
      final bTs = b.data()['createdAt'] as Timestamp?;
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });
    return openDocs.isNotEmpty ? openDocs.first.id : null;
  }

  /// Close a single business job (sets status to cancelled so it disappears from feeds & job details).
  Future<void> closeSingleBusinessJob(String jobId) async {
    if (jobId.isEmpty) return;
    await _db.collection('jobs').doc(jobId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream bids for the selected tab (limit 20) while JobDetailsScreen is open.
  Stream<List<Map<String, dynamic>>> streamJobBidsForTab(
    String jobId,
    int tabIndex, {
    int limit = 20,
  }) {
    if (jobId.isEmpty) return Stream.value(const []);
    final col = _db.collection('jobs').doc(jobId).collection('bids');
    Query query;
    if (tabIndex == 0) {
      query = col.where('status', isEqualTo: 'pending');
    } else if (tabIndex == 1) {
      query = col.where('status', whereIn: ['shortlisted', 'interview']);
    } else {
      query = col.where('status', isEqualTo: 'hired');
    }
    return query.limit(limit).snapshots().map(
          (snap) => snap.docs
              .map((d) => {'id': d.id, ...(d.data() as Map<String, dynamic>)})
              .toList(),
        );
  }

  /// Aggregation count() queries for the 3 tabs: [pending, shortlist+interview, hired].
  Future<List<int>> getJobBidTabCounts(String jobId) async {
    if (jobId.isEmpty) return const [0, 0, 0];
    final col = _db.collection('jobs').doc(jobId).collection('bids');
    final results = await Future.wait([
      col.where('status', isEqualTo: 'pending').count().get(),
      col.where('status', whereIn: ['shortlisted', 'interview']).count().get(),
      col.where('status', isEqualTo: 'hired').count().get(),
    ]);
    return results.map((r) => r.count ?? 0).toList();
  }

  /// Move a bid to shortlisted, interview, or rejected and notify the worker.
  Future<void> moveBidStatus({
    required String businessUid,
    required String businessName,
    required String jobId,
    required String jobTitle,
    required String workerId,
    required String newStatus, // shortlisted | interview | rejected
  }) async {
    final bidRef =
        _db.collection('jobs').doc(jobId).collection('bids').doc(workerId);
    final notifRef =
        _db.collection('notifications').doc(workerId).collection('items').doc();

    String notifType;
    String notifTitle;
    String notifBody;
    if (newStatus == 'shortlisted') {
      notifType = 'applicationShortlisted';
      notifTitle = 'Application Shortlisted!';
      notifBody = '$businessName shortlisted you for $jobTitle.';
    } else if (newStatus == 'interview') {
      notifType = 'applicationInterview';
      notifTitle = 'Interview Invitation';
      notifBody = '$businessName invited you for an interview for $jobTitle.';
    } else {
      notifType = 'bidRejected';
      notifTitle = 'Application Update';
      notifBody =
          '$businessName did not select your application for $jobTitle.';
    }

    final batch = _db.batch();
    batch.update(bidRef, {
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(notifRef, {
      'title': notifTitle,
      'body': notifBody,
      'type': notifType,
      'refId': jobId,
      'fromUid': businessUid,
      'read': false,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// Bulk Actions: Shortlist All pending bids (max 100 per press, chunked batches <= 400 writes).
  Future<int> shortlistAllPendingBids({
    required String businessUid,
    required String businessName,
    required String jobId,
    required String jobTitle,
  }) async {
    final snap = await _db
        .collection('jobs')
        .doc(jobId)
        .collection('bids')
        .where('status', isEqualTo: 'pending')
        .limit(100)
        .get();
    if (snap.docs.isEmpty) return 0;

    // 2 writes per bid (bid update + worker notification) => chunk size 200 (400 writes max)
    const chunkSize = 200;
    for (var i = 0; i < snap.docs.length; i += chunkSize) {
      final end =
          (i + chunkSize < snap.docs.length) ? i + chunkSize : snap.docs.length;
      final batch = _db.batch();
      for (var j = i; j < end; j++) {
        final doc = snap.docs[j];
        batch.update(doc.reference, {
          'status': 'shortlisted',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        final notifRef = _db
            .collection('notifications')
            .doc(doc.id)
            .collection('items')
            .doc();
        batch.set(notifRef, {
          'title': 'Application Shortlisted!',
          'body': '$businessName shortlisted you for $jobTitle.',
          'type': 'applicationShortlisted',
          'refId': jobId,
          'fromUid': businessUid,
          'read': false,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    return snap.docs.length;
  }

  /// ONE atomic transaction to hire a worker exclusively, create contract & staff,
  /// update counters/stats, notify both parties, and auto-reject remaining bids if full.
  Future<void> hireApplicant({
    required String businessUid,
    required String businessName,
    required String jobId,
    required String workerId,
    required String workerName,
    String? workerPhoto,
    required String roleTitle,
    required String categoryId,
    required int monthlyAmount,
    int contractTermMonths = 12,
    Map<String, String>? shift,
  }) async {
    final bizRef = _col.doc(businessUid);
    final jobRef = _db.collection('jobs').doc(jobId);
    final bidRef = jobRef.collection('bids').doc(workerId);
    final workerRef = _db.collection('workers').doc(workerId);
    final staffRef = bizRef.collection('staff').doc(workerId);
    final contractRef = _db.collection('contracts').doc();

    final now = DateTime.now();
    final monthId = '${now.year}${now.month.toString().padLeft(2, '0')}';
    final renewalDt =
        DateTime(now.year, now.month + contractTermMonths, now.day);
    final statsRef = bizRef.collection('stats').doc(monthId);

    bool becameFull = false;

    await _db.runTransaction((tx) async {
      final jobSnap = await tx.get(jobRef);
      if (!jobSnap.exists) throw Exception('Job not found.');
      final jobData = jobSnap.data() ?? {};
      if (jobData['clientId'] != businessUid) {
        throw Exception('Not authorized for this job.');
      }
      if (jobData['status'] != 'open') {
        throw Exception('This job is no longer open.');
      }
      final workersNeeded = (jobData['workersNeeded'] as num?)?.toInt() ?? 1;
      final filledCount = (jobData['filledCount'] as num?)?.toInt() ?? 0;
      if (filledCount >= workersNeeded) {
        throw Exception('All positions for this job are already filled.');
      }

      final bizSnap = await tx.get(bizRef);
      final bizData = bizSnap.data() as Map<String, dynamic>? ?? {};
      final verStatus = (bizData['verification'] is Map)
          ? (bizData['verification']['status'] as String? ?? 'draft')
          : 'draft';
      if (verStatus != 'approved') {
        throw Exception('Business verification must be approved to hire.');
      }

      final bidSnap = await tx.get(bidRef);
      if (!bidSnap.exists) throw Exception('Application not found.');
      final bidStatus = (bidSnap.data()?['status'] as String?) ?? '';
      if (bidStatus != 'shortlisted' && bidStatus != 'interview') {
        throw Exception(
            'Only shortlisted or interviewed applicants can be hired.');
      }

      final workerSnap = await tx.get(workerRef);
      if (!workerSnap.exists) throw Exception('Worker profile not found.');
      final workerData = workerSnap.data() ?? {};
      final existingEmployer = workerData['employedBy'] as String?;
      if (existingEmployer != null && existingEmployer.isNotEmpty) {
        throw Exception('This worker is already employed elsewhere.');
      }

      becameFull = (filledCount + 1) >= workersNeeded;

      tx.update(bidRef, {
        'status': 'hired',
        'contractId': contractRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.update(jobRef, {
        'filledCount': FieldValue.increment(1),
        if (becameFull) 'status': 'awarded',
      });

      tx.set(contractRef, {
        'partyType': 'business',
        'partyId': businessUid,
        'businessId': businessUid,
        'staffId': workerId,
        'workerId': workerId,
        'jobId': jobId,
        'bidId': workerId,
        'roleTitle': roleTitle,
        'monthlyAmount': monthlyAmount,
        'startDate': FieldValue.serverTimestamp(),
        'renewalDate': Timestamp.fromDate(renewalDt),
        'shift': shift ?? {'start': '09:00', 'end': '18:00'},
        'status': 'active',
        'assignedByName': businessName,
      });

      tx.set(staffRef, {
        'name': workerName,
        if (workerPhoto != null && workerPhoto.isNotEmpty)
          'photoUrl': workerPhoto,
        'roleTitle': roleTitle,
        'categoryId': categoryId,
        'status': 'active',
        'contractId': contractRef.id,
        'hiredAt': FieldValue.serverTimestamp(),
      });

      tx.update(workerRef, {
        'employedBy': businessUid,
        'contractId': contractRef.id,
      });

      tx.update(bizRef, {
        'counters.active': FieldValue.increment(1),
      });

      tx.set(
        statsRef,
        {
          'headcount': FieldValue.increment(1),
          'hires': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );

      final workerNotifRef = _db
          .collection('notifications')
          .doc(workerId)
          .collection('items')
          .doc();
      tx.set(workerNotifRef, {
        'title': 'You are Hired!',
        'body': '$businessName hired you as $roleTitle (Rs $monthlyAmount/mo).',
        'type': 'hired',
        'refId': contractRef.id,
        'fromUid': businessUid,
        'read': false,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final bizNotifRef = _db
          .collection('notifications')
          .doc(businessUid)
          .collection('items')
          .doc();
      tx.set(bizNotifRef, {
        'title': 'Hired: $workerName',
        'body': '$workerName joined as $roleTitle.',
        'type': 'hired',
        'refId': workerId,
        'fromUid': workerId,
        'read': false,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    // When the job becomes full, reject remaining pending/shortlisted/interview bids
    // in chunked batches (max 400 writes per batch) without notifications.
    if (becameFull) {
      final remainingSnap = await jobRef.collection('bids').where('status',
          whereIn: ['pending', 'shortlisted', 'interview']).get();
      const chunkSize = 400;
      for (var i = 0; i < remainingSnap.docs.length; i += chunkSize) {
        final end = (i + chunkSize < remainingSnap.docs.length)
            ? i + chunkSize
            : remainingSnap.docs.length;
        final batch = _db.batch();
        for (var j = i; j < end; j++) {
          batch.update(remainingSnap.docs[j].reference, {
            'status': 'rejected',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    }
  }

  // ===================== PHASE 5: STAFF, ATTENDANCE & CONTRACTS =====================

  /// Real-time stream of staff filtered by status ('all'|'active'|'leave'|'terminated'), limit 20.
  Stream<List<BusinessStaffModel>> streamStaff(
    String businessUid, {
    String statusFilter = 'all',
    int limit = 20,
  }) {
    if (businessUid.isEmpty) return Stream.value(const []);
    Query query = _col.doc(businessUid).collection('staff');
    if (statusFilter != 'all') {
      query = query.where('status', isEqualTo: statusFilter);
    }
    return query.limit(limit).snapshots().map((snap) {
      final list = snap.docs.map(BusinessStaffModel.fromFirestore).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  /// Fetch active staff once (for Attendance merge).
  Future<List<BusinessStaffModel>> getActiveStaffOnce(
    String businessUid, {
    int limit = 100,
  }) async {
    if (businessUid.isEmpty) return const [];
    final snap = await _col
        .doc(businessUid)
        .collection('staff')
        .where('status', isEqualTo: 'active')
        .limit(limit)
        .get();
    return snap.docs.map(BusinessStaffModel.fromFirestore).toList();
  }

  /// Toggle active <-> leave in ONE transaction (updates staff.status & counters; stats.headcount unchanged).
  Future<void> toggleStaffLeave({
    required String businessUid,
    required String workerId,
    required bool markOnLeave,
  }) async {
    final bizRef = _col.doc(businessUid);
    final staffRef = bizRef.collection('staff').doc(workerId);

    await _db.runTransaction((tx) async {
      final staffSnap = await tx.get(staffRef);
      if (!staffSnap.exists) throw Exception('Staff record not found.');
      final currentStatus = (staffSnap.data()?['status'] as String?) ?? '';

      if (markOnLeave && currentStatus != 'active') {
        throw Exception('Only active staff can be marked on leave.');
      }
      if (!markOnLeave && currentStatus != 'leave') {
        throw Exception('Staff is not currently on leave.');
      }

      tx.update(staffRef, {
        'status': markOnLeave ? 'leave' : 'active',
      });
      tx.update(bizRef, {
        'counters.active': FieldValue.increment(markOnLeave ? -1 : 1),
        'counters.leave': FieldValue.increment(markOnLeave ? 1 : -1),
      });
    });
  }

  /// Terminate staff in ONE transaction: staff terminated, contract ended,
  /// worker employedBy/contractId cleared, counters & stats updated, notification sent.
  Future<void> terminateStaff({
    required String businessUid,
    required String businessName,
    required String workerId,
    required String reason,
  }) async {
    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      throw Exception('Termination reason is required.');
    }

    final bizRef = _col.doc(businessUid);
    final staffRef = bizRef.collection('staff').doc(workerId);
    final workerRef = _db.collection('workers').doc(workerId);
    final now = DateTime.now();
    final monthId = '${now.year}${now.month.toString().padLeft(2, '0')}';
    final statsRef = bizRef.collection('stats').doc(monthId);

    await _db.runTransaction((tx) async {
      final staffSnap = await tx.get(staffRef);
      if (!staffSnap.exists) throw Exception('Staff record not found.');
      final staffData = staffSnap.data() ?? {};
      final currentStatus = (staffData['status'] as String?) ?? '';
      if (currentStatus != 'active' && currentStatus != 'leave') {
        throw Exception('Staff is already terminated.');
      }

      final contractId = (staffData['contractId'] as String?) ?? '';
      final roleTitle = (staffData['roleTitle'] as String?) ?? 'Staff';

      tx.update(staffRef, {
        'status': 'terminated',
        'endedAt': FieldValue.serverTimestamp(),
        'endReason': cleanReason,
      });

      if (contractId.isNotEmpty) {
        final contractRef = _db.collection('contracts').doc(contractId);
        tx.update(contractRef, {
          'status': 'ended',
          'endedAt': FieldValue.serverTimestamp(),
          'endReason': cleanReason,
        });
      }

      tx.update(workerRef, {
        'employedBy': null,
        'contractId': null,
      });

      tx.update(bizRef, {
        if (currentStatus == 'active')
          'counters.active': FieldValue.increment(-1)
        else
          'counters.leave': FieldValue.increment(-1),
        'counters.terminated': FieldValue.increment(1),
      });

      tx.set(
        statsRef,
        {
          'headcount': FieldValue.increment(-1),
          'terminations': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );

      final notifRef = _db
          .collection('notifications')
          .doc(workerId)
          .collection('items')
          .doc();
      tx.set(notifRef, {
        'title': 'Employment Ended',
        'body': '$businessName ended your contract ($roleTitle): $cleanReason',
        'type': 'employmentEnded',
        'refId': contractId,
        'fromUid': businessUid,
        'read': false,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Real-time listener on today's (or selected date's) attendance records, limit 100.
  Stream<Map<String, BusinessAttendanceRecord>> streamAttendanceRecords(
    String businessUid,
    String dateStr, {
    int limit = 100,
  }) {
    if (businessUid.isEmpty || dateStr.isEmpty) {
      return Stream.value(const {});
    }
    return _col
        .doc(businessUid)
        .collection('attendance')
        .doc(dateStr)
        .collection('records')
        .limit(limit)
        .snapshots()
        .map((snap) {
      final map = <String, BusinessAttendanceRecord>{};
      for (final d in snap.docs) {
        map[d.id] = BusinessAttendanceRecord.fromFirestore(d);
      }
      return map;
    });
  }

  /// Mark or update attendance for an active staff member and atomically update monthly stats.
  Future<void> markAttendance({
    required String businessUid,
    required String staffId,
    required String dateStr, // yyyy-MM-dd
    required String newStatus, // present | late | absent | leave
    String? checkIn,
    String? checkOut,
  }) async {
    final bizRef = _col.doc(businessUid);
    final staffRef = bizRef.collection('staff').doc(staffId);
    final recordRef = bizRef
        .collection('attendance')
        .doc(dateStr)
        .collection('records')
        .doc(staffId);
    final monthId = dateStr.replaceAll('-', '').substring(0, 6);
    final statsRef = bizRef.collection('stats').doc(monthId);

    await _db.runTransaction((tx) async {
      final staffSnap = await tx.get(staffRef);
      if (!staffSnap.exists || staffSnap.data()?['status'] != 'active') {
        throw Exception('Only active staff attendance can be marked.');
      }

      final prevSnap = await tx.get(recordRef);
      String? oldStatus;
      if (prevSnap.exists) {
        oldStatus = prevSnap.data()?['status']?.toString();
      }

      tx.set(recordRef, {
        'status': newStatus,
        if (checkIn != null && checkIn.isNotEmpty) 'checkIn': checkIn,
        if (checkOut != null && checkOut.isNotEmpty) 'checkOut': checkOut,
        'markedBy': 'business',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final markedDelta = oldStatus == null ? 1 : 0;
      final wasPresent = oldStatus == 'present' || oldStatus == 'late';
      final isPresent = newStatus == 'present' || newStatus == 'late';
      final presentDelta = (isPresent ? 1 : 0) - (wasPresent ? 1 : 0);
      final wasAbsent = oldStatus == 'absent';
      final isAbsent = newStatus == 'absent';
      final absentDelta = (isAbsent ? 1 : 0) - (wasAbsent ? 1 : 0);

      if (markedDelta != 0 || presentDelta != 0 || absentDelta != 0) {
        tx.set(
          statsRef,
          {
            if (markedDelta != 0)
              'attendanceMarked': FieldValue.increment(markedDelta),
            if (presentDelta != 0)
              'attendancePresent': FieldValue.increment(presentDelta),
            if (absentDelta != 0)
              'attendanceAbsent': FieldValue.increment(absentDelta),
          },
          SetOptions(merge: true),
        );
      }
    });
  }

  /// Fetch active contracts ordered by renewalDate ascending.
  Future<List<BusinessContractModel>> getActiveContracts(
    String businessUid, {
    int limit = 50,
  }) async {
    if (businessUid.isEmpty) return const [];
    final snap = await _db
        .collection('contracts')
        .where('partyId', isEqualTo: businessUid)
        .where('status', isEqualTo: 'active')
        .limit(limit)
        .get();
    final list = snap.docs.map(BusinessContractModel.fromFirestore).toList();
    list.sort((a, b) {
      final aDt = a.renewalDate;
      final bDt = b.renewalDate;
      if (aDt == null && bDt == null) return 0;
      if (aDt == null) return 1;
      if (bDt == null) return -1;
      return aDt.compareTo(bDt);
    });
    return list;
  }

  /// Renew an active contract by [contractTermMonths] (default 12 months).
  Future<void> renewContract({
    required String contractId,
    required DateTime currentRenewal,
    int contractTermMonths = 12,
  }) async {
    final nextRenewal = DateTime(
      currentRenewal.year,
      currentRenewal.month + contractTermMonths,
      currentRenewal.day,
    );
    await _db.collection('contracts').doc(contractId).update({
      'renewalDate': Timestamp.fromDate(nextRenewal),
    });
  }

  // ===================== PHASE 6: DASHBOARD & INVOICES =====================

  /// Real-time listener on current month's stats doc while Dashboard is visible.
  Stream<BusinessStatsModel> streamMonthlyStats(
    String businessUid,
    String monthId,
  ) {
    if (businessUid.isEmpty) {
      return Stream.value(BusinessStatsModel(monthId: monthId));
    }
    return _col
        .doc(businessUid)
        .collection('stats')
        .doc(monthId)
        .snapshots()
        .map((doc) => BusinessStatsModel.fromMap(doc.data(), monthId));
  }

  /// Real-time listener on top 3 active staff for Dashboard Active Staff List.
  Stream<List<BusinessStaffModel>> streamTopActiveStaff(
    String businessUid, {
    int limit = 3,
  }) {
    if (businessUid.isEmpty) return Stream.value(const []);
    return _col
        .doc(businessUid)
        .collection('staff')
        .where('status', isEqualTo: 'active')
        .limit(limit)
        .snapshots()
        .map(
          (snap) => snap.docs.map(BusinessStaffModel.fromFirestore).toList(),
        );
  }

  /// Fetch last 6 months of headcount stats via get(), carrying forward previous values.
  Future<List<({String monthLabel, int headcount})>> getLast6MonthsHeadcount(
    String businessUid, {
    int currentActiveFallback = 0,
  }) async {
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final now = DateTime.now();
    final months = <DateTime>[];
    for (int i = 5; i >= 0; i--) {
      months.add(DateTime(now.year, now.month - i, 1));
    }

    if (businessUid.isEmpty) {
      return months
          .map((d) => (monthLabel: monthNames[d.month - 1], headcount: 0))
          .toList();
    }

    final snaps = await Future.wait(months.map((d) {
      final mId = '${d.year}${d.month.toString().padLeft(2, '0')}';
      return _col.doc(businessUid).collection('stats').doc(mId).get();
    }));

    int lastVal = 0;
    final result = <({String monthLabel, int headcount})>[];
    for (int i = 0; i < months.length; i++) {
      final d = months[i];
      final snap = snaps[i];
      if (snap.exists && snap.data()?['headcount'] != null) {
        lastVal = (snap.data()!['headcount'] as num).toInt();
      } else if (i == months.length - 1 && lastVal == 0) {
        lastVal = currentActiveFallback;
      }
      result.add((monthLabel: monthNames[d.month - 1], headcount: lastVal));
    }
    return result;
  }

  /// Idempotent monthly invoice generation (runs at most once per day on screen open).
  Future<void> generateMonthlyInvoicesOncePerDay({
    required String businessUid,
    int invoiceDueDays = 7,
  }) async {
    if (businessUid.isEmpty) return;
    final now = DateTime.now();
    final dayKey =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final prefKey = 'biz_inv_gen_${businessUid}_$dayKey';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(prefKey) == true) return;

    final monthId = '${now.year}${now.month.toString().padLeft(2, '0')}';
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final monthLabel = '${monthNames[now.month - 1]} ${now.year}';

    final contracts = await getActiveContracts(businessUid);
    if (contracts.isEmpty) {
      await prefs.setBool(prefKey, true);
      return;
    }

    final activeStaff = await getActiveStaffOnce(businessUid);
    final staffById = {for (final s in activeStaff) s.workerId: s};
    final numberService = NumberService(_db);
    final dueDt = now.add(Duration(days: invoiceDueDays));

    for (final c in contracts) {
      final invId = '${c.id}_$monthId';
      final invRef = _col.doc(businessUid).collection('invoices').doc(invId);
      final staff = staffById[c.staffId];

      await _db.runTransaction((tx) async {
        final invSnap = await tx.get(invRef);
        if (invSnap.exists) return;

        final invNumber = await numberService.nextInTransaction(
          tx,
          'businessInvoices',
          'INV',
          padWidth: 3,
        );

        tx.set(invRef, {
          'number': invNumber,
          'title': '${c.roleTitle} - $monthLabel Salary',
          'contractId': c.id,
          'workerId': c.workerId,
          'workerName': staff?.name ?? 'Staff',
          'roleTitle': c.roleTitle,
          'categoryId': staff?.categoryId ?? '',
          'month': monthId,
          'amount': c.monthlyAmount,
          'status': 'due',
          'dueDate': Timestamp.fromDate(dueDt),
          'issuedAt': FieldValue.serverTimestamp(),
        });
      });
    }

    await prefs.setBool(prefKey, true);
  }

  /// Fetch business invoices via get() (limit 20, newest first).
  Future<List<BusinessInvoiceModel>> getInvoices(
    String businessUid, {
    int limit = 20,
  }) async {
    if (businessUid.isEmpty) return const [];
    final snap = await _col
        .doc(businessUid)
        .collection('invoices')
        .orderBy('issuedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(BusinessInvoiceModel.fromFirestore).toList();
  }

  /// Sum aggregation query for Wajib-ul-Ada (due + verifying invoices).
  Future<int> getPayableInvoicesSum(String businessUid) async {
    if (businessUid.isEmpty) return 0;
    final agg = await _col
        .doc(businessUid)
        .collection('invoices')
        .where('status', whereIn: ['due', 'verifying'])
        .aggregate(sum('amount'))
        .get();
    return (agg.getSum('amount') ?? 0).toInt();
  }

  /// Submit payment proof for an invoice: creates payments/{id} and moves invoice -> verifying in ONE WriteBatch.
  Future<void> submitInvoicePaymentProof({
    required String businessUid,
    required BusinessInvoiceModel invoice,
    required String gateway, // JazzCash | EasyPaisa
    required String txnRef,
    required File proofFile,
    required CloudinaryService cloudinary,
  }) async {
    final cleanTxn = txnRef.trim();
    if (cleanTxn.isEmpty) throw Exception('Transaction ID is required.');

    final upload = await cloudinary.uploadImage(
      proofFile,
      folder: 'payments/proofs',
    );
    final numberService = NumberService(_db);
    final payNumber = await numberService.next('payments', 'PAY', padWidth: 4);

    final payRef = _db.collection('payments').doc();
    final invRef = _col.doc(businessUid).collection('invoices').doc(invoice.id);

    final batch = _db.batch();
    batch.set(payRef, {
      'type': 'payment',
      'payerId': businessUid,
      'invoiceRef': {
        'businessId': businessUid,
        'invoiceId': invoice.id,
      },
      'gateway': gateway,
      'txnRef': cleanTxn,
      'proofUrl': upload.url,
      'amount': invoice.amount,
      'status': 'pendingVerification',
      'number': payNumber,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(invRef, {
      'status': 'verifying',
      'paymentId': payRef.id,
    });
    await batch.commit();
  }

  // ===================== PHASE 7: NOTIFICATIONS, CHAT & PROFILE =====================

  /// Mark a single notification as read.
  Future<void> markNotificationRead(String businessUid, String notifId) async {
    if (businessUid.isEmpty || notifId.isEmpty) return;
    await _db
        .collection('notifications')
        .doc(businessUid)
        .collection('items')
        .doc(notifId)
        .update({'read': true, 'isRead': true});
  }

  /// Mark up to 20 unread notifications as read.
  Future<void> markAllNotificationsRead(String businessUid) async {
    if (businessUid.isEmpty) return;
    final snap = await _db
        .collection('notifications')
        .doc(businessUid)
        .collection('items')
        .where('read', isEqualTo: false)
        .limit(20)
        .get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.update(d.reference, {'read': true, 'isRead': true});
    }
    await batch.commit();
  }

  /// Fetch latest 10 admin broadcasts relevant to businesses (via get()).
  Future<List<Map<String, dynamic>>> getLatestBroadcasts({
    int limit = 10,
  }) async {
    try {
      final snap = await _db
          .collection('broadcasts')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      final list = <Map<String, dynamic>>[];
      for (final d in snap.docs) {
        final data = d.data();
        final audience = data['audience']?.toString().toLowerCase();
        final roles = (data['targetRoles'] as List?)
            ?.map((e) => e.toString().toLowerCase())
            .toList();
        final matches =
            (audience == null && (roles == null || roles.isEmpty)) ||
                audience == 'all' ||
                audience == 'business' ||
                (roles != null &&
                    (roles.contains('all') || roles.contains('business')));
        if (matches) {
          list.add({'id': d.id, ...data});
        }
      }
      return list;
    } catch (_) {
      return const [];
    }
  }

  /// Derive synthetic Contract Renewal (next 30 days) and Invoice Overdue alerts.
  Future<List<NotificationModel>> getSyntheticBusinessAlerts(
    String businessUid,
  ) async {
    if (businessUid.isEmpty) return const [];
    final alerts = <NotificationModel>[];
    final now = DateTime.now();

    try {
      final contracts = await getActiveContracts(businessUid, limit: 30);
      final staffList = await getActiveStaffOnce(businessUid);
      final staffNames = {for (final s in staffList) s.workerId: s.name};

      for (final c in contracts) {
        final renewal = c.renewalDate;
        if (renewal == null) continue;
        final daysLeft = renewal.toDate().difference(now).inDays;
        if (daysLeft <= 30) {
          final wName = staffNames[c.staffId] ?? c.roleTitle;
          alerts.add(NotificationModel(
            id: 'synth_renewal_${c.id}',
            title: daysLeft < 0
                ? 'Contract Renewal Overdue'
                : 'Contract Renewal Reminder',
            body: daysLeft < 0
                ? '$wName (${c.roleTitle}) contract renewal is overdue.'
                : '$wName (${c.roleTitle}) contract renews in $daysLeft days.',
            type: 'contractRenewal',
            read: false,
            refId: c.id,
            createdAt: Timestamp.fromDate(now),
          ));
        }
      }
    } catch (_) {}

    try {
      final invSnap = await _col
          .doc(businessUid)
          .collection('invoices')
          .where('status', isEqualTo: 'due')
          .limit(20)
          .get();
      for (final d in invSnap.docs) {
        final inv = BusinessInvoiceModel.fromFirestore(d);
        if (inv.isOverdue) {
          alerts.add(NotificationModel(
            id: 'synth_overdue_${inv.id}',
            title: 'Invoice Overdue (${inv.number})',
            body:
                '${inv.title} — Rs ${inv.amount} is overdue. Please submit payment proof.',
            type: 'invoiceOverdue',
            read: false,
            refId: inv.id,
            createdAt: Timestamp.fromDate(now),
          ));
        }
      }
    } catch (_) {}

    return alerts;
  }

  /// Best-effort update of user's lastSeenAt timestamp.
  Future<void> touchLastSeen(String uid) async {
    if (uid.isEmpty) return;
    try {
      await _db.collection('users').doc(uid).update({
        'lastSeenAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  /// Send a business chat message (text and/or Cloudinary image) and notify on unreadCount 0 -> 1.
  Future<void> sendBusinessChatMessage({
    required String chatId,
    required String myUid,
    required String myName,
    required String otherUid,
    required String text,
    File? imageFile,
    CloudinaryService? cloudinary,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty && imageFile == null) return;

    String? imageUrl;
    if (imageFile != null && cloudinary != null) {
      final up = await cloudinary.uploadImage(imageFile, folder: 'chats');
      imageUrl = up.url;
    }

    final chatRef = _db.collection('chats').doc(chatId);
    final chatSnap = await chatRef.get();
    final unreadMap =
        (chatSnap.data()?['unreadCounts'] as Map<String, dynamic>?) ?? {};
    final prevUnread = (unreadMap[otherUid] as num?)?.toInt() ?? 0;

    final batch = _db.batch();
    final msgRef = chatRef.collection('messages').doc();
    final preview = cleanText.isNotEmpty ? cleanText : '📷 Image';

    batch.set(msgRef, {
      'senderId': myUid,
      'senderRole': 'business',
      'text': cleanText,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isRead': false,
      'timestamp': FieldValue.serverTimestamp(),
    });

    batch.update(chatRef, {
      'lastMessage': preview,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCounts.$otherUid': FieldValue.increment(1),
    });

    if (prevUnread <= 0 && otherUid.isNotEmpty) {
      final notifRef = _db
          .collection('notifications')
          .doc(otherUid)
          .collection('items')
          .doc();
      batch.set(notifRef, {
        'title': myName.isNotEmpty ? myName : 'New Message',
        'body': preview,
        'type': 'newMessage',
        'refId': chatId,
        'fromUid': myUid,
        'read': false,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    await touchLastSeen(myUid);
  }

  /// Update business settings fields (e.g. whatsappAlerts).
  Future<void> updateBusinessSettings(
    String businessUid,
    Map<String, dynamic> fields,
  ) async {
    if (businessUid.isEmpty || fields.isEmpty) return;
    await _col.doc(businessUid).update(fields);
  }
}
