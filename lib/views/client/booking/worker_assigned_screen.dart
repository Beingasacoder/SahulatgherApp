import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/assigning_model.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/bid_provider.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/worker_asign.dart';

class _AssignmentBundle {
  final String? requestId;
  final String? contractId;
  final Map<String, dynamic> requestData;
  final Map<String, dynamic> contractData;
  final Map<String, dynamic> workerData;

  const _AssignmentBundle({
    this.requestId,
    this.contractId,
    this.requestData = const {},
    this.contractData = const {},
    this.workerData = const {},
  });
}

class _WorkerAssignedUiState {
  final bool confirming;
  final bool submittingAction;
  final int reloadTick;

  const _WorkerAssignedUiState({
    this.confirming = false,
    this.submittingAction = false,
    this.reloadTick = 0,
  });

  _WorkerAssignedUiState copyWith({
    bool? confirming,
    bool? submittingAction,
    int? reloadTick,
  }) {
    return _WorkerAssignedUiState(
      confirming: confirming ?? this.confirming,
      submittingAction: submittingAction ?? this.submittingAction,
      reloadTick: reloadTick ?? this.reloadTick,
    );
  }
}

class _WorkerAssignedNotifier extends AutoDisposeNotifier<_WorkerAssignedUiState> {
  @override
  _WorkerAssignedUiState build() => const _WorkerAssignedUiState();

  void setConfirming(bool value) => state = state.copyWith(confirming: value);
  void setSubmittingAction(bool value) =>
      state = state.copyWith(submittingAction: value);
  void bumpReload() => state = state.copyWith(reloadTick: state.reloadTick + 1);
}

final _workerAssignedUiProvider = NotifierProvider.autoDispose<
    _WorkerAssignedNotifier, _WorkerAssignedUiState>(
  _WorkerAssignedNotifier.new,
);

class WorkerAssignedScreen extends ConsumerStatefulWidget {
  final String? requestId;
  final WorkerAssignedModel? initialWorker;

  const WorkerAssignedScreen({
    super.key,
    this.requestId,
    this.initialWorker,
  });

  @override
  ConsumerState<WorkerAssignedScreen> createState() =>
      _WorkerAssignedScreenState();
}

class _WorkerAssignedScreenState extends ConsumerState<WorkerAssignedScreen> {
  Future<_AssignmentBundle>? _bundleFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bundleFuture ??= _loadBundle();
  }

  Future<_AssignmentBundle> _loadBundle() async {
    final db = FirebaseFirestore.instance;
    final uid = ref.read(firebaseUserProvider).value?.uid;
    String? reqId = widget.requestId;
    Map<String, dynamic> reqData = {};

    if (reqId != null && reqId.isNotEmpty) {
      final snap = await db.collection('hiringRequests').doc(reqId).get();
      if (snap.exists) reqData = snap.data() ?? {};
    } else if (uid != null && uid.isNotEmpty) {
      final snap = await db
          .collection('hiringRequests')
          .where('clientId', isEqualTo: uid)
          .limit(10)
          .get();
      if (snap.docs.isNotEmpty) {
        final sorted = snap.docs.toList()
          ..sort((a, b) {
            final aTs = a.data()['createdAt'] as Timestamp?;
            final bTs = b.data()['createdAt'] as Timestamp?;
            if (aTs == null && bTs == null) return 0;
            if (aTs == null) return 1;
            if (bTs == null) return -1;
            return bTs.compareTo(aTs);
          });
        final match = sorted.firstWhere(
          (d) {
            final st = (d.data()['status'] ?? '').toString();
            return st == 'confirmed' ||
                st == 'assigned' ||
                (d.data()['contractId'] ?? '').toString().isNotEmpty;
          },
          orElse: () => sorted.first,
        );
        reqId = match.id;
        reqData = match.data();
      }
    }

    final contractId = (reqData['contractId'] ?? '').toString().trim();
    Map<String, dynamic> contractData = {};
    if (contractId.isNotEmpty) {
      final cSnap = await db.collection('contracts').doc(contractId).get();
      if (cSnap.exists) contractData = cSnap.data() ?? {};
    }

    final workerId =
        (contractData['workerId'] ?? reqData['assignedWorkerId'] ?? '')
            .toString()
            .trim();
    Map<String, dynamic> workerData = {};
    if (workerId.isNotEmpty) {
      final wSnap = await db.collection('workers').doc(workerId).get();
      if (wSnap.exists) workerData = wSnap.data() ?? {};
    }

    return _AssignmentBundle(
      requestId: reqId,
      contractId: contractId.isNotEmpty ? contractId : null,
      requestData: reqData,
      contractData: contractData,
      workerData: workerData,
    );
  }

  Future<String?> _promptReason({
    required String title,
    required String hint,
    required AppStrings strings,
  }) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final txt = ctrl.text.trim();
              if (txt.isEmpty) return;
              Navigator.pop(ctx, txt);
            },
            child: Text(strings.isUrdu ? 'جمع کروائیں' : 'Submit'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  Future<void> _requestReplacement(String requestId, AppStrings strings) async {
    final reason = await _promptReason(
      title: strings.isUrdu ? 'ورکر تبدیل کریں' : 'Request Worker Replacement',
      hint: strings.isUrdu
          ? 'تبدیلی کی وجہ لکھیں...'
          : 'Enter reason for replacement...',
      strings: strings,
    );
    if (reason == null ||
        reason.isEmpty ||
        ref.read(_workerAssignedUiProvider).submittingAction) {
      return;
    }

    ref.read(_workerAssignedUiProvider.notifier).setSubmittingAction(true);
    try {
      await FirebaseFirestore.instance
          .collection('hiringRequests')
          .doc(requestId)
          .update({
        'replacementRequested': {
          'reason': reason,
          'at': FieldValue.serverTimestamp(),
        },
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'تبدیلی کی درخواست ایڈمن کو بھیج دی گئی ہے۔'
                : 'Replacement request recorded for coordinator review.',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      _bundleFuture = _loadBundle();
      ref.read(_workerAssignedUiProvider.notifier).bumpReload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_workerAssignedUiProvider.notifier).setSubmittingAction(false);
      }
    }
  }

  Future<void> _requestEndContract(
    String contractId,
    int noticeDays,
    AppStrings strings,
  ) async {
    final reason = await _promptReason(
      title: strings.isUrdu ? 'معاہدہ ختم کریں' : 'End Contract',
      hint: strings.isUrdu
          ? 'معاہدہ ختم کرنے کی وجہ لکھیں...'
          : 'Enter reason for ending contract...',
      strings: strings,
    );
    if (reason == null ||
        reason.isEmpty ||
        ref.read(_workerAssignedUiProvider).submittingAction) {
      return;
    }

    ref.read(_workerAssignedUiProvider.notifier).setSubmittingAction(true);
    try {
      final effectiveDate =
          DateTime.now().add(Duration(days: noticeDays));
      await FirebaseFirestore.instance
          .collection('contracts')
          .doc(contractId)
          .update({
        'endRequest': {
          'by': 'client',
          'reason': reason,
          'requestedAt': FieldValue.serverTimestamp(),
          'effectiveDate': Timestamp.fromDate(effectiveDate),
        },
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'معاہدہ ختم کرنے کی درخواست درج ہو گئی ہے۔'
                : 'Contract end request recorded ($noticeDays days notice).',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      _bundleFuture = _loadBundle();
      ref.read(_workerAssignedUiProvider.notifier).bumpReload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_workerAssignedUiProvider.notifier).setSubmittingAction(false);
      }
    }
  }

  Future<void> _confirmAndStart({
    required String? docId,
    required String? contractId,
    required AppStrings strings,
  }) async {
    if (ref.read(_workerAssignedUiProvider).confirming) return;
    ref.read(_workerAssignedUiProvider.notifier).setConfirming(true);
    try {
      if (docId != null && docId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('hiringRequests')
            .doc(docId)
            .update({
          'status': 'confirmed',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      if (contractId != null && contractId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('contracts')
            .doc(contractId)
            .update({
          'status': 'active',
          'confirmedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'ورکر کی تصدیق ہو گئی اور کام شروع کر دیا گیا ہے!'
                : 'Worker confirmed and started successfully!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.maybePop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_workerAssignedUiProvider.notifier).setConfirming(false);
      }
    }
  }

  String _formatTimestampOrString(dynamic value) {
    if (value is Timestamp) {
      final dt = value.toDate();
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
    return value?.toString().trim() ?? '';
  }

  WorkerAssignedModel _buildModel(
    _AssignmentBundle bundle,
    WorkerAssignedModel fallback,
    UnskilledPlatformSettings unskilledSettings,
    bool isUrdu,
  ) {
    final req = bundle.requestData;
    final contract = bundle.contractData;
    final worker = bundle.workerData;

    if (req.isEmpty && contract.isEmpty && worker.isEmpty) {
      return fallback;
    }

    final name = (worker['name'] ??
            worker['fullName'] ??
            contract['workerName'] ??
            req['assignedWorkerName'] ??
            fallback.name)
        .toString()
        .trim();
    final role = (contract['roleTitle'] ??
            worker['profession'] ??
            req['categoryName'] ??
            fallback.role)
        .toString()
        .trim();
    final image = (worker['photoUrl'] ?? worker['profilePicUrl'] ?? '')
        .toString()
        .trim();
    final statsMap = worker['stats'] is Map ? worker['stats'] as Map : null;
    final rawRating =
        worker['ratingAvg'] ?? worker['rating'] ?? statsMap?['ratingAvg'];
    final ratingNum = rawRating is num
        ? rawRating.toDouble()
        : double.tryParse(rawRating?.toString() ?? '') ?? 0.0;
    final ratingStr = ratingNum > 0
        ? '${ratingNum.toStringAsFixed(1)}/5'
        : (isUrdu ? 'نیا' : 'New');
    final tasks = worker['completedJobs'] ??
        worker['jobsCompleted'] ??
        statsMap?['jobsCompleted'] ??
        0;

    final startDateStr = _formatTimestampOrString(
      contract['startDate'] ?? req['startDate'] ?? fallback.startDate,
    );
    final salaryVal = contract['monthlyAmount'] ??
        worker['monthlyRate'] ??
        req['monthlyBudget'] ??
        15000;

    final shiftMap = contract['shift'] is Map
        ? Map<String, dynamic>.from(contract['shift'] as Map)
        : <String, dynamic>{};
    final shiftStart = (shiftMap['start'] ?? '').toString().trim();
    final shiftEnd = (shiftMap['end'] ?? '').toString().trim();
    final shiftStr = (shiftStart.isNotEmpty && shiftEnd.isNotEmpty)
        ? '$shiftStart - $shiftEnd'
        : fallback.workingHours;

    final daysList = (contract['workDays'] is List)
        ? (contract['workDays'] as List).map((e) => e.toString()).toList()
        : const <String>[];
    final workDaysStr = daysList.join(', ');

    String trialEndStr = _formatTimestampOrString(contract['trialEndsAt']);
    if (trialEndStr.isEmpty && contract['startDate'] is Timestamp) {
      final startDt = (contract['startDate'] as Timestamp).toDate();
      final tDays = (contract['trialDays'] as num?)?.toInt() ??
          unskilledSettings.trialDays;
      trialEndStr = _formatTimestampOrString(
        Timestamp.fromDate(startDt.add(Duration(days: tDays))),
      );
    }

    final coordName = (contract['assignedByName'] ??
            (req['assignedDispatcher'] is Map
                ? req['assignedDispatcher']['name']
                : null) ??
            fallback.coordinatorName)
        .toString()
        .trim();
    final coordParts = coordName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return WorkerAssignedModel(
      name: name,
      role: role,
      image: image,
      rating: ratingStr,
      completedTasks: isUrdu ? '$tasks مکمل کام' : '$tasks completed tasks',
      startDate: startDateStr,
      salary: isUrdu ? 'روپے $salaryVal / ماہانہ' : 'Rs $salaryVal / Month',
      workingHours: shiftStr,
      workDays: workDaysStr,
      trialEndDate: trialEndStr,
      coordinatorInitials: coordParts.isNotEmpty ? coordParts : 'AS',
      coordinatorName: coordName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final fallbackWorker =
        widget.initialWorker ?? ref.watch(workerAssignedProvider);
    final platformSettings = ref.watch(platformSettingsProvider).value ??
        const PlatformSettingsModel();
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navy),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          isUrdu ? 'ورکر تفویض ہو گیا' : 'Worker Assigned',
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.navy),
            tooltip: strings.helpAndSupport,
            onPressed: () => Navigator.of(context, rootNavigator: true)
                .pushNamed(AppRoutes.clientHelp),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<_AssignmentBundle>(
          future: _bundleFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final bundle = snapshot.data ?? const _AssignmentBundle();
            final displayWorker = _buildModel(
              bundle,
              fallbackWorker ?? workerAssignedData,
              platformSettings.unskilled,
              isUrdu,
            );
            final coordinatorId = (bundle.requestData['assignedDispatcher']
                        is Map
                    ? bundle.requestData['assignedDispatcher']['uid']
                    : null)
                ?.toString()
                .trim() ??
                '';

            final hasReplacementReq =
                bundle.requestData['replacementRequested'] is Map;
            final hasEndReq = bundle.contractData['endRequest'] is Map;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.contentMaxWidth(context),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Green Status Banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          isUrdu
                              ? 'اسٹاف نے آپ کے لیے ورکر منتخب کر لیا ہے!'
                              : 'Staff has selected a worker for you!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Worker Profile Card
                      WorkerProfileCard(worker: displayWorker),
                      const SizedBox(height: 14),

                      // Coordinator Card
                      CoordinatorCard(
                        worker: displayWorker,
                        onChat: () {
                          if (coordinatorId.isNotEmpty) {
                            Navigator.of(context, rootNavigator: true).pushNamed(
                              AppRoutes.clientChat,
                              arguments: {
                                'otherUserId': coordinatorId,
                                'otherName': displayWorker.coordinatorName,
                              },
                            );
                          } else {
                            Navigator.of(context, rootNavigator: true)
                                .pushNamed(AppRoutes.clientHelp);
                          }
                        },
                      ),
                      const SizedBox(height: 18),

                      // Confirm & Start Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.buttonHeight(context),
                        child: ElevatedButton(
                          onPressed:
                              ref.watch(_workerAssignedUiProvider).confirming
                              ? null
                              : () => _confirmAndStart(
                                    docId: bundle.requestId,
                                    contractId: bundle.contractId,
                                    strings: strings,
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child:
                              ref.watch(_workerAssignedUiProvider).confirming
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isUrdu
                                      ? 'تصدیق کریں اور شروع کریں'
                                      : 'Confirm & Start',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),

                      if (bundle.requestId != null &&
                          bundle.requestId!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: ref
                                      .watch(_workerAssignedUiProvider)
                                      .submittingAction ||
                                  hasReplacementReq
                              ? null
                              : () => _requestReplacement(
                                    bundle.requestId!,
                                    strings,
                                  ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.navy,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            hasReplacementReq
                                ? (isUrdu
                                    ? 'تبدیلی کی درخواست زیر غور ہے'
                                    : 'Replacement Requested')
                                : (isUrdu
                                    ? 'ورکر تبدیل کریں'
                                    : 'Request Worker Replacement'),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],

                      if (bundle.contractId != null &&
                          bundle.contractId!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: ref
                                      .watch(_workerAssignedUiProvider)
                                      .submittingAction ||
                                  hasEndReq
                              ? null
                              : () => _requestEndContract(
                                    bundle.contractId!,
                                    platformSettings.unskilled.noticeDays,
                                    strings,
                                  ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(
                                color: Colors.red.shade200),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            hasEndReq
                                ? (isUrdu
                                    ? 'معاہدہ ختم کرنے کی درخواست زیر غور ہے'
                                    : 'End Contract Requested')
                                : (isUrdu
                                    ? 'معاہدہ ختم کریں'
                                    : 'End Contract'),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],

                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () =>
                            Navigator.of(context, rootNavigator: true)
                                .pushNamed(AppRoutes.clientHelp),
                        icon: const Icon(Icons.support_agent_outlined,
                            size: 18, color: AppColors.navy),
                        label: Text(
                          strings.helpAndSupport,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
