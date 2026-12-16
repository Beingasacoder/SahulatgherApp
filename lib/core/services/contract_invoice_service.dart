import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/services/number_service.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';

final contractInvoiceServiceProvider =
    Provider<ContractInvoiceService>((ref) => ContractInvoiceService());

class ContractInvoiceService {
  final FirebaseFirestore _db;

  ContractInvoiceService([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  static const _months = [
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
    'Dec',
  ];

  /// Runs at most once per calendar day per user to ensure the current month's
  /// deterministic contractInvoices/{contractId_yyyyMM} exist for all active contracts.
  Future<void> ensureMonthlyInvoicesOnceDaily(String uid) async {
    if (uid.trim().isEmpty) return;
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final prefKey = 'contract_invoices_last_check_$uid';

    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(prefKey) == todayKey) return;

      final settingsSnap =
          await _db.collection('settings').doc('platform').get();
      final settings = PlatformSettingsModel.fromMap(settingsSnap.data());
      final invoiceDueDays = settings.unskilled.invoiceDueDays;

      final contractsSnap = await _db
          .collection('contracts')
          .where('partyId', isEqualTo: uid)
          .where('status', isEqualTo: 'active')
          .get();

      if (contractsSnap.docs.isEmpty) {
        await prefs.setString(prefKey, todayKey);
        return;
      }

      final yyyyMM = '${now.year}${now.month.toString().padLeft(2, '0')}';
      final monLabel = '${_months[now.month - 1]} ${now.year}';
      final numberService = NumberService(_db);

      for (final cDoc in contractsSnap.docs) {
        final cData = cDoc.data();
        final amount = (cData['monthlyAmount'] as num?)?.toInt() ?? 0;
        if (amount <= 0) continue;

        final invoiceId = '${cDoc.id}_$yyyyMM';
        final invRef = _db
            .collection('users')
            .doc(uid)
            .collection('contractInvoices')
            .doc(invoiceId);

        final roleTitle = (cData['roleTitle'] ?? 'Staff').toString().trim();
        final workerId = (cData['workerId'] ?? '').toString().trim();
        final workerName = (cData['workerName'] ?? '').toString().trim();

        try {
          await _db.runTransaction((tx) async {
            final existing = await tx.get(invRef);
            if (existing.exists) return;

            final invNumber = await numberService.nextInTransaction(
              tx,
              'monthlyInvoices',
              'INV',
              padWidth: 4,
            );
            final issuedAt = Timestamp.now();
            final dueDate = Timestamp.fromDate(
              now.add(Duration(days: invoiceDueDays)),
            );

            tx.set(invRef, {
              'number': invNumber,
              'title': '$roleTitle - $monLabel',
              'contractId': cDoc.id,
              'workerId': workerId,
              'workerName': workerName,
              'roleTitle': roleTitle,
              'month': yyyyMM,
              'amount': amount,
              'status': 'due',
              'issuedAt': issuedAt,
              'dueDate': dueDate,
            });
          });
        } catch (_) {
          // Skip individual contract failure so other contracts still process.
        }
      }

      await prefs.setString(prefKey, todayKey);
    } catch (_) {}
  }

  /// Streams all contract invoices for [uid].
  Stream<List<Map<String, dynamic>>> watchUserContractInvoices(String uid) {
    if (uid.trim().isEmpty) return Stream.value(const []);
    return _db
        .collection('users')
        .doc(uid)
        .collection('contractInvoices')
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
            .toList());
  }
}
