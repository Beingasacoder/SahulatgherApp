import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final businessServiceProvider =
    Provider<BusinessService>((ref) => BusinessService());

final currentBusinessProfileProvider =
    StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('businesses')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.exists ? doc.data() : null);
});

class BusinessService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('businesses');

  Future<void> saveBusinessProfile({
    required String uid,
    required String companyName,
    required String contactPerson,
    required String phone,
    required String businessType,
    String? ntnNumber,
    required String city,
  }) async {
    await _col.doc(uid).set({
      'businessId': uid,
      'companyName': companyName,
      'contactPerson': contactPerson,
      'phone': phone,
      'businessType': businessType,
      if (ntnNumber != null && ntnNumber.isNotEmpty) 'ntnNumber': ntnNumber,
      'city': city,
      'verificationStatus': 'verified',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getBusiness(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return doc.data() as Map<String, dynamic>?;
  }

  Stream<Map<String, dynamic>?> businessStream(String uid) {
    return _col.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>?;
    });
  }

  // Staff Attendance
  Future<void> recordStaffAttendance({
    required String businessId,
    required String staffId,
    required String staffName,
    required String role,
    required String status,
    required String checkIn,
  }) async {
    await _col.doc(businessId).collection('attendance').doc(staffId).set({
      'staffId': staffId,
      'name': staffName,
      'role': role,
      'status': status,
      'checkIn': checkIn,
      'date': DateTime.now().toIso8601String().split('T').first,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Contracts
  Future<String> createContract({
    required String businessId,
    required String staffName,
    required String role,
    required String monthlyPay,
    required String startDate,
    required String renewalDate,
  }) async {
    final doc = await _col.doc(businessId).collection('contracts').add({
      'name': staffName,
      'role': role,
      'monthlyPay': monthlyPay,
      'startDate': startDate,
      'renewalDate': renewalDate,
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  // Corporate Job Applicants
  Future<void> updateApplicantStatus({
    required String businessId,
    required String jobId,
    required String applicantId,
    required String status, // 'shortlisted', 'interviewed', 'hired'
  }) async {
    await _col
        .doc(businessId)
        .collection('jobs')
        .doc(jobId)
        .collection('applicants')
        .doc(applicantId)
        .set({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Business Verification Documents
  Future<void> saveBusinessVerificationDocuments({
    required String businessId,
    required Map<String, String> documentUrls,
  }) async {
    await _col.doc(businessId).set({
      'verificationDocuments': documentUrls,
      'verificationStatus': 'pending',
      'verificationSubmittedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
