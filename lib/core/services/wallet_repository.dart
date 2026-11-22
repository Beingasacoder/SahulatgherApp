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
      if (!doc.exists) return null;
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

  /// Request withdrawal in a single Firestore Transaction:
  /// Decreases wallets/{uid}.available by amount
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

    await _db.runTransaction((tx) async {
      final snap = await tx.get(walletRef);
      if (!snap.exists) {
        throw Exception('Wallet not found');
      }

      final data = snap.data() ?? {};
      final available = (data['available'] as num?)?.toInt() ?? 0;

      if (amount < minWithdraw) {
        throw Exception('Kam az kam Rs $minWithdraw nikali ja sakti hai.');
      }
      if (amount > available) {
        throw Exception('Mojooda balance kam hai.');
      }

      // Check if there is already a pending requested payout
      final pendingSnap = await walletRef
          .collection('payouts')
          .where('status', isEqualTo: 'requested')
          .limit(1)
          .get();

      if (pendingSnap.docs.isNotEmpty) {
        throw Exception('Pehle se aik withdrawal darkhwast zer-e-ghor hai.');
      }

      // Decrease available balance atomically
      tx.update(walletRef, {
        'available': available - amount,
        'updatedAt': FieldValue.serverTimestamp(),
      });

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
