import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/address_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final addressServiceProvider = Provider<AddressService>((ref) => AddressService());

final clientAddressesProvider =
    StreamProvider.autoDispose<List<AddressModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.read(addressServiceProvider).watchAddresses(user.uid);
});

final defaultAddressProvider = Provider<AddressModel?>((ref) {
  final list = ref.watch(clientAddressesProvider).value ?? const [];
  if (list.isEmpty) return null;
  for (final addr in list) {
    if (addr.isDefault) return addr;
  }
  return list.first;
});

class AddressService {
  final FirebaseFirestore _db;
  AddressService([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference _col(String uid) =>
      _db.collection('users').doc(uid).collection('addresses');

  Stream<List<AddressModel>> watchAddresses(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: false)
        .limit(5)
        .snapshots()
        .map((snap) => snap.docs.map(AddressModel.fromFirestore).toList());
  }

  Future<void> saveAddress({
    required String uid,
    String? addressId,
    required String type,
    required String label,
    required String line,
    required String area,
    required String city,
    required double lat,
    required double lng,
    required String geohash,
  }) async {
    final col = _col(uid);
    if (addressId == null || addressId.isEmpty) {
      final existing = await col.get();
      if (existing.docs.length >= 5) {
        throw Exception('Maximum 5 addresses allowed');
      }
      final isFirst = existing.docs.isEmpty;
      await col.add({
        'type': type,
        'label': label,
        'line': line,
        'area': area,
        'city': city,
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'isDefault': isFirst,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await col.doc(addressId).update({
        'type': type,
        'label': label,
        'line': line,
        'area': area,
        'city': city,
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
      });
    }
  }

  Future<void> setDefaultAddress(String uid, String addressId) async {
    final col = _col(uid);
    final snap = await col.get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      final currentlyDefault = data['isDefault'] == true;
      if (doc.id == addressId && !currentlyDefault) {
        batch.update(doc.reference, {'isDefault': true});
      } else if (doc.id != addressId && currentlyDefault) {
        batch.update(doc.reference, {'isDefault': false});
      }
    }
    await batch.commit();
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    final col = _col(uid);
    final snap = await col.orderBy('createdAt', descending: false).get();
    if (snap.docs.length <= 1) {
      throw Exception('Last address cannot be deleted');
    }

    final targetDoc = snap.docs.where((d) => d.id == addressId).firstOrNull;
    if (targetDoc == null) return;

    final wasDefault =
        ((targetDoc.data() as Map<String, dynamic>?)?['isDefault']) == true;
    final remaining = snap.docs.where((d) => d.id != addressId).toList();

    final batch = _db.batch();
    batch.delete(targetDoc.reference);
    if (wasDefault && remaining.isNotEmpty) {
      batch.update(remaining.first.reference, {'isDefault': true});
    }
    await batch.commit();
  }
}
