import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';

enum VerificationError {
  locked,
  uploadFailed,
  alreadyRegistered,
  cnicInvalid,
}

class VerificationException implements Exception {
  final VerificationError error;
  final String? message;
  const VerificationException(this.error, [this.message]);

  @override
  String toString() => message ?? error.name;
}

final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  final cloudinary = ref.read(cloudinaryServiceProvider);
  return VerificationRepository(cloudinary);
});

class VerificationRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService cloudinary;

  VerificationRepository(this.cloudinary);

  static const coreDocs = ['cnicFront', 'cnicBack', 'selfie'];

  /// Upload document with CloudinaryService and record in Firestore transaction
  Future<void> uploadDocument({
    required String uid,
    required String docId,
    required File file,
    String? label,
  }) async {
    try {
      final userSnap = await _db.collection('users').doc(uid).get();
      final workerSnap = await _db.collection('workers').doc(uid).get();
      if (isAccountSuspended(
        userStatus: userSnap.data()?['status']?.toString(),
        workerStatus: workerSnap.data()?['status']?.toString(),
      )) {
        throw const VerificationException(
          VerificationError.locked,
          'Your account is permanently suspended. You cannot upload documents or verify.',
        );
      }
    } catch (e) {
      if (e is VerificationException) rethrow;
    }

    final res = await cloudinary.uploadImage(file, folder: 'workers/docs');
    final ref = _db.doc('workers/$uid/documents/$docId');

    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final old = snap.data();
        if (old != null && old['status'] == 'approved') {
          throw const VerificationException(VerificationError.locked, 'This document is already approved and locked.');
        }
        final currentVer = (old?['version'] as num?)?.toInt() ?? 0;
        if (old == null) {
          tx.set(ref, {
            'docType': docId.startsWith('skill_') ? 'skill' : docId,
            'label': label ?? docId,
            'url': res.url,
            'publicId': res.publicId,
            'status': 'uploaded',
            'version': 1,
            'uploadedAt': FieldValue.serverTimestamp(),
          });
        } else {
          final oldUrl = (old['url'] ?? '').toString().trim();
          tx.update(ref, {
            if (oldUrl.isNotEmpty && oldUrl != res.url) 'previousUrl': oldUrl,
            if (oldUrl.isNotEmpty && oldUrl != res.url)
              'uploadHistory': FieldValue.arrayUnion([
                {
                  'url': oldUrl,
                  'version': currentVer,
                  'status': (old['status'] ?? '').toString(),
                  'reason': (old['rejectReason'] ?? '').toString(),
                  'replacedAt': Timestamp.now(),
                }
              ]),
            'url': res.url,
            'publicId': res.publicId,
            'status': 'uploaded',
            'version': currentVer + 1,
            'uploadedAt': FieldValue.serverTimestamp(),
            'rejectReason': FieldValue.delete(),
          });
        }
      });
    } on VerificationException {
      rethrow;
    } catch (e) {
      // Direct set fallback to ensure upload is never lost
      await ref.set({
        'docType': docId.startsWith('skill_') ? 'skill' : docId,
        'label': label ?? docId,
        'url': res.url,
        'publicId': res.publicId,
        'status': 'uploaded',
        'version': 1,
        'uploadedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    try {
      await _trySubmit(uid);
    } catch (e) {
      // _trySubmit is non-fatal to document upload
    }
  }

  /// Automatically updates verification status to 'submitted' when all core documents exist
  Future<void> _trySubmit(String uid) async {
    final workerRef = _db.doc('workers/$uid');
    try {
      await _db.runTransaction((tx) async {
        final worker = await tx.get(workerRef);
        final v = (worker.data()?['verification'] ?? {}) as Map<String, dynamic>;
        final status = (v['status'] ?? 'draft').toString();
        if (status != 'draft' && status != 'rejected' && status != 'approved') {
          return;
        }

        for (final id in coreDocs) {
          final d = await tx.get(_db.doc('workers/$uid/documents/$id'));
          final s = d.data()?['status'];
          if (s != 'uploaded' && s != 'approved') return; // Not yet complete
        }

        tx.update(workerRef, {
          'verification.status': 'submitted',
          'verification.submittedAt': FieldValue.serverTimestamp(),
          'verification.attempt': ((v['attempt'] ?? 0) as int) + 1,
          'verificationStatus': 'submitted',
        });
      });
    } catch (_) {
      // Fallback direct update
      try {
        await workerRef.set({
          'verification': {
            'status': 'submitted',
            'submittedAt': FieldValue.serverTimestamp(),
          },
          'verificationStatus': 'submitted',
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  /// Hashes 13 digits CNIC with SHA-256
  static String hashCnic(String digits) {
    return sha256.convert(utf8.encode(digits)).toString();
  }

  /// Saves CNIC in workers/{uid}/private/identity and registers cnicIndex/{sha256} in a WriteBatch
  Future<void> saveIdentityAndRegisterCnic({
    required String uid,
    required String cnicNumber,
    required String fullName,
  }) async {
    final digits = cnicNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 13) {
      throw const VerificationException(
        VerificationError.cnicInvalid,
        'CNIC must be exactly 13 digits.',
      );
    }

    final hash = hashCnic(digits);
    final cnicIndexRef = _db.doc('cnicIndex/$hash');
    final identityRef = _db.doc('workers/$uid/private/identity');
    final workerRef = _db.doc('workers/$uid');

    // Pre-check if already claimed by someone else
    try {
      final existingIndex = await cnicIndexRef.get();
      if (existingIndex.exists && existingIndex.data()?['uid'] != uid) {
        throw const VerificationException(
          VerificationError.alreadyRegistered,
          'This CNIC is already registered with another account.',
        );
      }
    } catch (e) {
      if (e is VerificationException) rethrow;
    }

    final batch = _db.batch();

    // 1. Write cnicIndex entry
    batch.set(cnicIndexRef, {
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Write private identity doc
    batch.set(identityRef, {
      'cnicNumber': digits,
      'fullNameOnCnic': fullName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 3. Ensure CNIC is deleted from public worker profile doc for privacy
    batch.set(workerRef, {
      'cnic': FieldValue.delete(),
      'cnicUrl': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const VerificationException(
          VerificationError.alreadyRegistered,
          'This CNIC is already registered with another account.',
        );
      }
      rethrow;
    }
  }

  /// Atomic single WriteBatch for Onboarding Step 2:
  /// 1. workers/{uid} (profile fields, onboarding step 'portfolio', removes cnic)
  /// 2. workers/{uid}/private/identity (cnicNumber, fullNameOnCnic)
  /// 3. cnicIndex/{sha256(digits)} (uid, createdAt)
  /// 4. users/{uid} (name, city, role: worker)
  Future<void> saveStep2Registration({
    required String uid,
    required String fullName,
    required String cnicNumber,
    required String city,
    required String workArea,
    required int experienceYears,
    required double dailyRate,
    required double visitFee,
    required String about,
    required List<String> skills,
    required String phone,
    Map<String, dynamic>? location,
    double? monthlyRate,
    String? workerType,
    bool initializeEmployedByNull = false,
  }) async {
    final digits = cnicNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 13) {
      throw const VerificationException(
        VerificationError.cnicInvalid,
        'CNIC must be exactly 13 digits.',
      );
    }

    final hash = hashCnic(digits);
    final cnicIndexRef = _db.doc('cnicIndex/$hash');
    final identityRef = _db.doc('workers/$uid/private/identity');
    final workerRef = _db.doc('workers/$uid');
    final userRef = _db.doc('users/$uid');

    // Pre-check if already claimed by someone else
    try {
      final existingIndex = await cnicIndexRef.get();
      if (existingIndex.exists && existingIndex.data()?['uid'] != uid) {
        throw const VerificationException(
          VerificationError.alreadyRegistered,
          'ye CNIC pehle se registered hai',
        );
      }
    } catch (e) {
      if (e is VerificationException) rethrow;
    }

    final batch = _db.batch();

    // 1. Write cnicIndex entry
    batch.set(cnicIndexRef, {
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Write private identity doc
    batch.set(identityRef, {
      'cnicNumber': digits,
      'fullNameOnCnic': fullName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 3. Write workers/{uid} doc
    final workerData = <String, dynamic>{
      'fullName': fullName,
      'nameLower': fullName.toLowerCase(),
      'name': fullName, // backward compat
      'city': city,
      'skills': skills,
      'experienceYears': experienceYears,
      'dailyRate': dailyRate,
      if (monthlyRate != null) 'monthlyRate': monthlyRate,
      if (workerType != null) 'type': workerType,
      if (initializeEmployedByNull) 'employedBy': null,
      'visitFee': visitFee,
      'about': about,
      'bio': about, // backward compat
      'workAreas': [workArea],
      'workArea': workArea, // backward compat
      'verification': {'status': 'draft', 'attempt': 0},
      'verificationStatus': 'draft', // backward compat
      'onboarding': {'step': 'portfolio'},
      'updatedAt': FieldValue.serverTimestamp(),
      'cnic': FieldValue.delete(),
      'cnicUrl': FieldValue.delete(),
    };
    if (location != null) {
      workerData['location'] = location;
      if (location['lat'] != null) workerData['lat'] = location['lat'];
      if (location['lng'] != null) workerData['lng'] = location['lng'];
      if (location['geohash'] != null) workerData['geohash'] = location['geohash'];
    }
    batch.set(workerRef, workerData, SetOptions(merge: true));

    // 4. Update user doc
    batch.set(userRef, {
      'name': fullName,
      'city': city,
      'role': 'worker',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const VerificationException(
          VerificationError.alreadyRegistered,
          'ye CNIC pehle se registered hai',
        );
      }
      rethrow;
    }
  }

  /// Migrates legacy workers/{uid}.cnic to workers/{uid}/private/identity
  Future<void> migrateWorkerCnicIfPresent(String uid) async {
    try {
      final workerDoc = await _db.doc('workers/$uid').get();
      final data = workerDoc.data();
      if (data == null) return;

      final rawCnic = (data['cnic'] as String?)?.trim();
      final rawCnicUrl = data['cnicUrl'] as String?;
      final name = (data['name'] as String?) ?? '';

      if (rawCnic != null && rawCnic.isNotEmpty) {
        final digits = rawCnic.replaceAll(RegExp(r'[^0-9]'), '');
        if (digits.length == 13) {
          await saveIdentityAndRegisterCnic(
            uid: uid,
            cnicNumber: digits,
            fullName: name,
          );
        } else {
          // Just remove malformed cnic from public worker doc
          await _db.doc('workers/$uid').update({
            'cnic': FieldValue.delete(),
            if (rawCnicUrl != null) 'cnicUrl': FieldValue.delete(),
          });
        }
      }
    } catch (_) {}
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchWorker(String uid) =>
      _db.doc('workers/$uid').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchDocuments(String uid) =>
      _db.collection('workers/$uid/documents').snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchIdentity(String uid) =>
      _db.doc('workers/$uid/private/identity').snapshots();
}

/// 5 slots progress and status calculation
class VerificationSlots {
  static const slots = [
    'cnicFront',
    'cnicBack',
    'policeCertificate',
    'selfie',
    'skill',
  ];

  /// docs: documentId -> data
  static Map<String, Map<String, dynamic>?> build(
      Map<String, Map<String, dynamic>> docs) {
    final skillDocs =
        docs.entries.where((e) => e.key.startsWith('skill_')).toList();
    return {
      'cnicFront': docs['cnicFront'],
      'cnicBack': docs['cnicBack'],
      'policeCertificate': docs['policeCertificate'],
      'selfie': docs['selfie'],
      'skill': skillDocs.isEmpty ? null : skillDocs.first.value,
    };
  }

  static int completed(Map<String, Map<String, dynamic>?> s) =>
      s.values.where((d) => d != null).length;

  static String label(Map<String, dynamic>? d, {bool isUrdu = false}) {
    if (d == null) return isUrdu ? 'منتظر' : 'Pending';
    final status = d['status'];
    switch (status) {
      case 'approved':
        return isUrdu ? 'تصدیق شدہ' : 'Verified';
      case 'rejected':
        return isUrdu ? 'مسترد' : 'Rejected';
      default:
        return isUrdu ? 'جائزہ جاری ہے' : 'Under Review';
    }
  }
}
