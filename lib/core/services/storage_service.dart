import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

class StorageService {
  final _storage = FirebaseStorage.instance;

  Future<String> uploadProfilePicture(String uid, File file) async {
    final ref = _storage.ref('profiles/$uid/profile.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadCnic(String uid, File file) async {
    final ref = _storage.ref('workers/$uid/cnic.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadCertificate(String uid, File file) async {
    final ref = _storage.ref('workers/$uid/certificate.pdf');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadJobPhoto(String bookingId, File file) async {
    final name = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref('jobs/$bookingId/$name.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadBusinessDocument({
    required String businessId,
    required String documentType,
    required File file,
  }) async {
    final name = DateTime.now().millisecondsSinceEpoch;
    final ext = file.path.split('.').last;
    final ref = _storage
        .ref('businesses/$businessId/verification/${documentType}_$name.$ext');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> deleteFile(String downloadUrl) async {
    final ref = _storage.refFromURL(downloadUrl);
    await ref.delete();
  }
}
