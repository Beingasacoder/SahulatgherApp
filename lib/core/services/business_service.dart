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
}
