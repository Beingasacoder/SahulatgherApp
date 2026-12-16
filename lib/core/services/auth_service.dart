import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sahulatgher/core/utils/phone_helper.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Checks whether [phone] is permanently banned in `bannedPhones`.
  /// Normalizes to `03XXXXXXXXX` and also checks `+92` E.164 / `phone` field variants.
  Future<bool> isPhoneBanned(String phone) async {
    final normalized = PhoneHelper.normalizePhone(phone);
    if (normalized.isEmpty) return false;

    final col = _db.collection('bannedPhones');

    final doc = await col.doc(normalized).get();
    if (doc.exists) return true;

    final e164 = PhoneHelper.toE164(normalized);
    if (e164.isNotEmpty && e164 != normalized) {
      final e164Doc = await col.doc(e164).get();
      if (e164Doc.exists) return true;
    }

    final trimmedRaw = phone.trim();
    if (trimmedRaw.isNotEmpty &&
        trimmedRaw != normalized &&
        trimmedRaw != e164) {
      final rawDoc = await col.doc(trimmedRaw).get();
      if (rawDoc.exists) return true;
    }

    final querySnap =
        await col.where('phone', isEqualTo: normalized).limit(1).get();
    return querySnap.docs.isNotEmpty;
  }

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently signed-in user (null if not signed in)
  User? get currentUser => _auth.currentUser;

  /// Send OTP to [phoneNumber] (e.g. '+923001234567')
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String error) onError,
    required void Function(PhoneAuthCredential credential) onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoVerified,
      verificationFailed: (FirebaseAuthException e) {
        onError(e.message ?? 'Verification failed');
      },
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// Sign in using a [PhoneAuthCredential]
  Future<UserCredential?> signInWithCredential(
    PhoneAuthCredential credential,
  ) async {
    return await _auth.signInWithCredential(credential);
  }

  /// Sign out the current user
  Future<void> signOut() async => await _auth.signOut();
}
