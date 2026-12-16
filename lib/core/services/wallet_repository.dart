import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/wallet_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository();
});

final workerWalletStreamProvider = StreamProvider.autoDispose<WalletModel?>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.watch(walletRepositoryProvider).watchWallet(user.uid);
});

final workerPayoutsStreamProvider =
    StreamProvider.autoDispose<List<PayoutItemModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.watch(walletRepositoryProvider).watchPayouts(user.uid, limit: 20);
});

class WalletRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Stream single worker's wallet
  Stream<WalletModel?> watchWallet(String uid) {
    return _db.collection('wallets').doc(uid).snapshots().map((doc) {
      if (!doc.exists) {
        return WalletModel(uid: uid);
      }
      return WalletModel.fromFirestore(doc);
    });
  }

  /// Paginated / limited stream of payout requests for a worker (limit 20)
  Stream<List<PayoutItemModel>> watchPayouts(String uid, {int limit = 20}) {
    return _db
        .collection('wallets')
        .doc(uid)
        .collection('payouts')
        .orderBy('requestedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(PayoutItemModel.fromFirestore).toList());
  }

  /// Read platform minWithdraw setting (defaults to 500)
  Future<int> getMinWithdraw() async {
    try {
      final doc = await _db.collection('settings').doc('platform').get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        return (data['minWithdraw'] as num?)?.toInt() ?? 500;
      }
    } catch (_) {}
    return 500;
  }

  /// Request withdrawal in a single Firestore Transaction:
  /// Decreases wallets/{uid}.available by amount and increases pending
  /// Creates wallets/{uid}/payouts/{id} with status 'requested'
  Future<void> requestWithdrawal({
    required String uid,
    required int amount,
    required String method,
    required String accountMasked,
    int minWithdraw = 500,
  }) async {
    final walletRef = _db.collection('wallets').doc(uid);
    final payoutRef = walletRef.collection('payouts').doc();

    // Check if there is already a pending requested payout before starting transaction
    final pendingSnap = await walletRef
        .collection('payouts')
        .where('status', isEqualTo: 'requested')
        .limit(1)
        .get();

    if (pendingSnap.docs.isNotEmpty) {
      throw Exception('پہلے سے رقم نکلوانے کی ایک درخواست زیرِ جائزہ ہے۔');
    }

    await _db.runTransaction((tx) async {
      final snap = await tx.get(walletRef);
      int available = 0;
      int pending = 0;

      if (snap.exists) {
        final data = snap.data() ?? {};
        available = (data['available'] as num?)?.toInt() ?? 0;
        pending = (data['pending'] as num?)?.toInt() ?? 0;
      }

      if (amount < minWithdraw) {
        throw Exception('کم از کم رقم نکالنے کی حد Rs $minWithdraw ہے۔');
      }
      if (amount > available) {
        throw Exception('دستیاب بیلنس ناکافی ہے۔');
      }

      // Decrease available balance atomically and lock in pending
      tx.set(
        walletRef,
        {
          'available': available - amount,
          'pending': pending + amount,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      // Create payout record
      tx.set(payoutRef, {
        'amount': amount,
        'method': method,
        'accountMasked': accountMasked,
        'status': 'requested',
        'requestedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
