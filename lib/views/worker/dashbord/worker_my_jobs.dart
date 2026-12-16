import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

final _contractPartyProvider = FutureProvider.autoDispose.family<
    ({String name, String phone}),
    ({String partyType, String partyId})>((ref, args) async {
  if (args.partyId.isEmpty) return (name: '', phone: '');
  final db = FirebaseFirestore.instance;
  try {
    if (args.partyType == 'client') {
      final snap = await db.collection('users').doc(args.partyId).get();
      final data = snap.data() ?? {};
      return (
        name: (data['name'] ?? data['fullName'] ?? '').toString().trim(),
        phone: (data['phone'] ?? '').toString().trim(),
      );
    } else {
      final snap = await db.collection('businesses').doc(args.partyId).get();
      final data = snap.data() ?? {};
      return (
        name: (data['companyName'] ?? '').toString().trim(),
        phone: (data['phone'] ?? '').toString().trim(),
      );
    }
  } catch (_) {
    return (name: '', phone: '');
  }
});

final _fallbackContractProvider = FutureProvider.autoDispose
    .family<DocumentSnapshot<Map<String, dynamic>>?, String>(
        (ref, contractId) async {
  if (contractId.isEmpty) return null;
  try {
    final doc = await FirebaseFirestore.instance
        .collection('contracts')
        .doc(contractId)
        .get();
    return doc.exists ? doc : null;
  } catch (_) {
    return null;
  }
});

class WorkerMyJobsScreen extends ConsumerWidget {
  const WorkerMyJobsScreen({super.key});

  static String formatTimestamp(dynamic val) {
    if (val is Timestamp) {
      final dt = val.toDate();
      const months = [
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
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    }
    return val?.toString().trim() ?? '';
  }

  static String formatTrialEndDate(Map<String, dynamic> data) {
    final direct = formatTimestamp(data['trialEndsAt']);
    if (direct.isNotEmpty) return direct;
    if (data['startDate'] is Timestamp) {
      final tDays = (data['trialDays'] as num?)?.toInt() ?? 3;
      return formatTimestamp(
        Timestamp.fromDate(
          (data['startDate'] as Timestamp).toDate().add(Duration(days: tDays)),
        ),
      );
    }
    return '';
  }

  static String formatAddress(dynamic workAddress) {
    if (workAddress is! Map) return '';
    return [workAddress['line'], workAddress['area'], workAddress['city']]
        .where((e) => e != null && e.toString().trim().isNotEmpty)
        .map((e) => e.toString().trim())
        .join(', ');
  }

  static String formatShift(dynamic shift) {
    if (shift is! Map) return '';
    final s1 = (shift['start'] ?? '').toString().trim();
    final s2 = (shift['end'] ?? '').toString().trim();
    if (s1.isNotEmpty && s2.isNotEmpty) return '$s1 - $s2';
    return '';
  }

  static String formatWorkDays(dynamic workDays) {
    if (workDays is List) {
      return workDays
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .join(', ');
    }
    return '';
  }

  Future<void> _requestEndContract(
    BuildContext context, {
    required String contractId,
    required bool isUrdu,
    required int noticeDays,
  }) async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isUrdu ? 'معاہدہ ختم کرنے کی درخواست' : 'Request to End Contract',
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: isUrdu
                ? 'وجہ درج کریں...'
                : 'Enter reason for ending contract...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final t = ctrl.text.trim();
              if (t.isEmpty) return;
              Navigator.pop(ctx, t);
            },
            child: Text(isUrdu ? 'جمع کروائیں' : 'Submit'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (reason == null || reason.isEmpty) return;

    try {
      final effectiveDate = DateTime.now().add(Duration(days: noticeDays));
      await FirebaseFirestore.instance
          .collection('contracts')
          .doc(contractId)
          .update({
        'endRequest': {
          'by': 'worker',
          'reason': reason,
          'requestedAt': FieldValue.serverTimestamp(),
          'effectiveDate': Timestamp.fromDate(effectiveDate),
        },
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isUrdu
                  ? 'معاہدہ ختم کرنے کی درخواست ایڈمن کو بھیج دی گئی ہے۔'
                  : 'End contract request submitted for admin review.',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showContractDetails(
    BuildContext context, {
    required String contractId,
    required Map<String, dynamic> data,
    required String resolvedPartyName,
    required String resolvedPartyPhone,
    required bool isUrdu,
    required int noticeDays,
  }) {
    final status = (data['status'] ?? 'active').toString().trim().toLowerCase();
    final isActive = status == 'active';
    final hasEndRequest = data['endRequest'] is Map;
    final roleTitle = (data['roleTitle'] ?? '').toString().trim();
    final monthlyAmount = (data['monthlyAmount'] as num?)?.toInt() ?? 0;
    final address = formatAddress(data['workAddress']);
    final shift = formatShift(data['shift']);
    final workDays = formatWorkDays(data['workDays']);
    final startDate = formatTimestamp(data['startDate']);
    final trialEndDate = formatTrialEndDate(data);
    final endedAt = formatTimestamp(data['endedAt']);
    final endReason = data['endRequest'] is Map
        ? ((data['endRequest'] as Map)['reason'] ?? '').toString().trim()
        : '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        roleTitle.isNotEmpty
                            ? roleTitle
                            : (isUrdu ? 'ماہانہ معاہدہ' : 'Monthly Contract'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    _StatusBadge(
                      isActive: isActive,
                      hasEndRequest: hasEndRequest,
                      status: status,
                      isUrdu: isUrdu,
                    ),
                  ],
                ),
                if (resolvedPartyName.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    resolvedPartyName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (monthlyAmount > 0)
                  _DetailRow(
                    icon: Icons.payments_outlined,
                    label: isUrdu ? 'ماہانہ تنخواہ' : 'Monthly Salary',
                    value: 'Rs $monthlyAmount/mo',
                  ),
                if (address.isNotEmpty)
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: isUrdu ? 'کام کا پتہ' : 'Work Address',
                    value: address,
                  ),
                if (shift.isNotEmpty)
                  _DetailRow(
                    icon: Icons.access_time_outlined,
                    label: isUrdu ? 'شفٹ کا وقت' : 'Shift Timing',
                    value: shift,
                  ),
                if (workDays.isNotEmpty)
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: isUrdu ? 'کام کے دن' : 'Work Days',
                    value: workDays,
                  ),
                if (startDate.isNotEmpty)
                  _DetailRow(
                    icon: Icons.play_circle_outline,
                    label: isUrdu ? 'شروع کی تاریخ' : 'Start Date',
                    value: startDate,
                  ),
                if (trialEndDate.isNotEmpty)
                  _DetailRow(
                    icon: Icons.verified_outlined,
                    label: isUrdu ? 'ٹرائل اختتام' : 'Trial Ends',
                    value: trialEndDate,
                  ),
                if (endedAt.isNotEmpty)
                  _DetailRow(
                    icon: Icons.event_busy_outlined,
                    label: isUrdu ? 'ختم ہونے کی تاریخ' : 'Ended Date',
                    value: endedAt,
                  ),
                if (endReason.isNotEmpty)
                  _DetailRow(
                    icon: Icons.info_outline,
                    label: isUrdu ? 'ختم کرنے کی وجہ' : 'End Request Reason',
                    value: endReason,
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (resolvedPartyPhone.isNotEmpty)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => LocationNativeService.dialPhone(
                              resolvedPartyPhone),
                          icon: const Icon(Icons.phone_outlined, size: 17),
                          label: Text(isUrdu ? 'کال کریں' : 'Call'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.green,
                            side: const BorderSide(color: AppColors.green),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    if (resolvedPartyPhone.isNotEmpty &&
                        isActive &&
                        !hasEndRequest)
                      const SizedBox(width: 10),
                    if (isActive && !hasEndRequest)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _requestEndContract(
                              context,
                              contractId: contractId,
                              isUrdu: isUrdu,
                              noticeDays: noticeDays,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(color: Colors.red.shade200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            isUrdu
                                ? 'معاہدہ ختم کرنے کی درخواست'
                                : 'Request to End Contract',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final activeContractId = (worker?.contractId ?? '').trim();
    final fallbackDoc = activeContractId.isNotEmpty
        ? ref.watch(_fallbackContractProvider(activeContractId)).value
        : null;
    final noticeDays = (ref.watch(platformSettingsProvider).value ??
            const PlatformSettingsModel())
        .unskilled
        .noticeDays;
    final hPad = Responsive.horizontalPadding(context);
    final maxWidth = Responsive.contentMaxWidth(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: AppColors.splashBackground,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          centerTitle: true,
          automaticallyImplyLeading: false,
          elevation: 0,
          title: Text(
            isUrdu ? 'میری جابز' : 'My Jobs',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        body: uid.isEmpty
            ? Center(
                child: Text(
                  isUrdu ? 'براہ کرم لاگ ان کریں' : 'Please sign in',
                  style: const TextStyle(color: AppColors.textGrey),
                ),
              )
            : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('contracts')
                    .where('workerId', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData &&
                      fallbackDoc == null) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List<DocumentSnapshot<Map<String, dynamic>>> docs = [
                    ...(snapshot.data?.docs ?? const []),
                  ];
                  if (fallbackDoc != null &&
                      fallbackDoc.exists &&
                      !docs.any((d) => d.id == fallbackDoc.id)) {
                    docs.add(fallbackDoc);
                  }

                  docs.sort((a, b) {
                    int rank(String s) {
                      if (s == 'active') return 0;
                      if (s == 'pending') return 1;
                      return 2;
                    }

                    final aStatus =
                        (a.data()?['status'] ?? '').toString().toLowerCase();
                    final bStatus =
                        (b.data()?['status'] ?? '').toString().toLowerCase();
                    final rCmp = rank(aStatus).compareTo(rank(bStatus));
                    if (rCmp != 0) return rCmp;
                    final aTs =
                        a.data()?['startDate'] ?? a.data()?['createdAt'];
                    final bTs =
                        b.data()?['startDate'] ?? b.data()?['createdAt'];
                    final aMs =
                        aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
                    final bMs =
                        bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
                    return bMs.compareTo(aMs);
                  });

                  if (docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: AppColors.navy.withValues(alpha: 0.06),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.business_center_outlined,
                                size: 34,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              isUrdu
                                  ? 'ابھی کوئی معاہدہ یا جاب نہیں'
                                  : 'No Contracts or Jobs Yet',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isUrdu
                                  ? 'جب آپ کو کسی کلائنٹ یا کاروبار کے ساتھ تفویض کیا جائے گا تو آپ کے معاہدے اور جاب کی تفصیلات یہاں نظر آئیں گی۔'
                                  : 'Your assigned monthly contracts and job details will appear here.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: ListView.separated(
                        padding: EdgeInsets.all(hPad),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() ?? {};
                          return _ContractJobCard(
                            contractId: doc.id,
                            data: data,
                            isUrdu: isUrdu,
                            onTap: (partyName, partyPhone) =>
                                _showContractDetails(
                              context,
                              contractId: doc.id,
                              data: data,
                              resolvedPartyName: partyName,
                              resolvedPartyPhone: partyPhone,
                              isUrdu: isUrdu,
                              noticeDays: noticeDays,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ContractJobCard extends ConsumerWidget {
  final String contractId;
  final Map<String, dynamic> data;
  final bool isUrdu;
  final void Function(String partyName, String partyPhone) onTap;

  const _ContractJobCard({
    required this.contractId,
    required this.data,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partyType = (data['partyType'] ?? 'business').toString().trim();
    final partyId =
        (data['partyId'] ?? data['businessId'] ?? '').toString().trim();
    final partyInfo = ref
        .watch(_contractPartyProvider((partyType: partyType, partyId: partyId)))
        .value;

    final rawName = (data['assignedByName'] ?? '').toString().trim();
    final partyName =
        (partyInfo?.name.isNotEmpty ?? false) ? partyInfo!.name : rawName;
    final rawPhone = (data['clientPhone'] ?? '').toString().trim();
    final partyPhone =
        rawPhone.isNotEmpty ? rawPhone : (partyInfo?.phone ?? '');

    final status = (data['status'] ?? 'active').toString().trim().toLowerCase();
    final isActive = status == 'active';
    final hasEndRequest = data['endRequest'] is Map;
    final roleTitle = (data['roleTitle'] ?? '').toString().trim();
    final monthlyAmount = (data['monthlyAmount'] as num?)?.toInt() ?? 0;
    final address = WorkerMyJobsScreen.formatAddress(data['workAddress']);
    final shift = WorkerMyJobsScreen.formatShift(data['shift']);
    final workDays = WorkerMyJobsScreen.formatWorkDays(data['workDays']);
    final startDate = WorkerMyJobsScreen.formatTimestamp(data['startDate']);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => onTap(partyName, partyPhone),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? AppColors.green.withValues(alpha: 0.35)
                : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    roleTitle.isNotEmpty
                        ? roleTitle
                        : (isUrdu ? 'ماہانہ معاہدہ' : 'Monthly Contract'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                _StatusBadge(
                  isActive: isActive,
                  hasEndRequest: hasEndRequest,
                  status: status,
                  isUrdu: isUrdu,
                ),
              ],
            ),
            if (partyName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                partyName,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGrey,
                ),
              ),
            ],
            if (monthlyAmount > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Rs $monthlyAmount/mo',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
            ],
            if (address.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      address,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (shift.isNotEmpty || workDays.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 15,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      [shift, workDays].where((s) => s.isNotEmpty).join(' • '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (startDate.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                isUrdu ? 'شروع: $startDate' : 'Start: $startDate',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.blueGrey,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  isUrdu ? 'تفصیلات دیکھیں' : 'View Job Details',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AppColors.navy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  final bool hasEndRequest;
  final String status;
  final bool isUrdu;

  const _StatusBadge({
    required this.isActive,
    required this.hasEndRequest,
    required this.status,
    required this.isUrdu,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    if (isActive && hasEndRequest) {
      bg = AppColors.orange.withValues(alpha: 0.14);
      fg = AppColors.orange;
      label = isUrdu ? 'اختتام کی درخواست' : 'End Requested';
    } else if (isActive) {
      bg = AppColors.green.withValues(alpha: 0.14);
      fg = AppColors.green;
      label = isUrdu ? 'فعال' : 'Active';
    } else if (status == 'pending') {
      bg = AppColors.orange.withValues(alpha: 0.14);
      fg = AppColors.orange;
      label = isUrdu ? 'کلائنٹ کی تصدیق زیر التوا' : 'Pending';
    } else {
      bg = Colors.grey.withValues(alpha: 0.16);
      fg = AppColors.textGrey;
      label = isUrdu
          ? 'ختم شدہ'
          : (status.isEmpty
              ? 'Ended'
              : '${status[0].toUpperCase()}${status.substring(1)}');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
