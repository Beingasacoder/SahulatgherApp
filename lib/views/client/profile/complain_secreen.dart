import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/complaint.dart';

final _clientComplaintBookingsProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) async* {
  final uid = ref.watch(firebaseUserProvider).value?.uid;
  if (uid == null || uid.isEmpty) {
    yield const [];
    return;
  }
  await for (final snap in FirebaseFirestore.instance
      .collection('bookings')
      .where('clientId', isEqualTo: uid)
      .limit(30)
      .snapshots()) {
    final list = snap.docs
        .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
        .toList();
    list.sort((a, b) {
      final aTs = a['createdAt'] as Timestamp?;
      final bTs = b['createdAt'] as Timestamp?;
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });

    final contractItems = <Map<String, dynamic>>[];
    try {
      final cSnap = await FirebaseFirestore.instance
          .collection('contracts')
          .where('partyId', isEqualTo: uid)
          .where('status', isEqualTo: 'active')
          .limit(10)
          .get();
      for (final c in cSnap.docs) {
        final cd = c.data();
        contractItems.add({
          'id': 'contract:${c.id}',
          'contractId': c.id,
          'isContract': true,
          'number': 'Monthly Booking',
          'serviceTitle': (cd['roleTitle'] ?? 'Monthly Staff').toString(),
          'workerId': (cd['workerId'] ?? '').toString(),
          'workerName': (cd['workerName'] ?? '').toString(),
          'status': (cd['status'] ?? 'active').toString(),
        });
      }
    } catch (_) {}

    yield [...contractItems, ...list.take(20)];
  }
});

final _clientDisputesProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final uid = ref.watch(firebaseUserProvider).value?.uid;
  if (uid == null || uid.isEmpty) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('disputes')
      .where('clientId', isEqualTo: uid)
      .limit(20)
      .snapshots()
      .map((snap) {
    final list = snap.docs
        .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
        .toList();
    list.sort((a, b) {
      final aTs = a['createdAt'] as Timestamp?;
      final bTs = b['createdAt'] as Timestamp?;
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });
    return list;
  });
});

class _ComplaintUiState {
  final File? evidencePhoto;
  final String? selectedBookingId;
  final bool submitting;

  const _ComplaintUiState({
    this.evidencePhoto,
    this.selectedBookingId,
    this.submitting = false,
  });
}

class _ComplaintUiNotifier extends AutoDisposeNotifier<_ComplaintUiState> {
  @override
  _ComplaintUiState build() => const _ComplaintUiState();

  void setEvidencePhoto(File? file) => state = _ComplaintUiState(
        evidencePhoto: file,
        selectedBookingId: state.selectedBookingId,
        submitting: state.submitting,
      );

  void setSelectedBookingId(String? id) => state = _ComplaintUiState(
        evidencePhoto: state.evidencePhoto,
        selectedBookingId: id,
        submitting: state.submitting,
      );

  void setSubmitting(bool value) => state = _ComplaintUiState(
        evidencePhoto: state.evidencePhoto,
        selectedBookingId: state.selectedBookingId,
        submitting: value,
      );
}

final _complaintUiProvider =
    NotifierProvider.autoDispose<_ComplaintUiNotifier, _ComplaintUiState>(
  _ComplaintUiNotifier.new,
);

class ComplaintScreen extends ConsumerStatefulWidget {
  final String? initialBookingId;

  const ComplaintScreen({super.key, this.initialBookingId});

  @override
  ConsumerState<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends ConsumerState<ComplaintScreen> {
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.initialBookingId != null) {
        ref
            .read(_complaintUiProvider.notifier)
            .setSelectedBookingId(widget.initialBookingId);
      }
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint(List<Map<String, dynamic>> liveBookings) async {
    final strings = ref.read(appStringsProvider);
    final description = _descriptionController.text.trim();
    final uid = ref.read(firebaseUserProvider).value?.uid;

    if (uid == null || uid.isEmpty) {
      _showMessage(
        strings.isUrdu
            ? 'برائے مہربانی پہلے لاگ ان کریں۔'
            : 'Please sign in first.',
      );
      return;
    }

    if (description.isEmpty) {
      _showMessage(
        strings.isUrdu
            ? 'برائے مہربانی شکایت کی تفصیل درج کریں۔'
            : 'Please enter your complaint details.',
      );
      return;
    }

    Map<String, dynamic>? booking;
    if (liveBookings.isNotEmpty) {
      final selectedId = ref.read(_complaintUiProvider).selectedBookingId ??
          liveBookings.first['id'] as String;
      booking = liveBookings.firstWhere(
        (b) => b['id'] == selectedId,
        orElse: () => liveBookings.first,
      );
    }

    final complaint = ref.read(complaintProvider);
    final issues = ref.read(complaintIssuesProvider);
    final issue = issues[complaint.selectedIssue];
    final userProfile = ref.read(currentUserProfileProvider).value;
    final authUser = ref.read(firebaseUserProvider).value;
    final clientName =
        (userProfile?.name ?? authUser?.displayName ?? '').trim();
    final clientPhone =
        (userProfile?.phone ?? authUser?.phoneNumber ?? '').trim();

    ref.read(_complaintUiProvider.notifier).setSubmitting(true);
    try {
      final evidenceUrls = <String>[];
      final photo = ref.read(_complaintUiProvider).evidencePhoto;
      if (photo != null) {
        final upload = await ref.read(cloudinaryServiceProvider).uploadImage(
              photo,
              folder: 'disputes/evidence',
            );
        evidenceUrls.add(upload.url);
      }

      final db = FirebaseFirestore.instance;
      final isContract = booking?['isContract'] == true;
      final contractId = (booking?['contractId'] as String?) ?? '';
      if (isContract && contractId.isNotEmpty) {
        final openDispute = await db
            .collection('disputes')
            .where('contractId', isEqualTo: contractId)
            .where('status', isEqualTo: 'open')
            .limit(1)
            .get();
        if (openDispute.docs.isNotEmpty) {
          if (!mounted) return;
          _showMessage(
            strings.isUrdu
                ? 'اس معاہدے پر ایک شکایت پہلے سے کھلی ہوئی ہے۔'
                : 'An open dispute already exists for this contract.',
          );
          return;
        }
      }

      final issueLower = issue.title.toLowerCase();
      final priority = (issueLower.contains('safety') ||
              issueLower.contains('harass') ||
              issueLower.contains('not arrive'))
          ? 'high'
          : (issueLower.contains('payment') || issueLower.contains('overcharg')
              ? 'medium'
              : 'low');

      final disputeRef = db.collection('disputes').doc();
      final workerId = (booking?['workerId'] as String?) ?? '';
      final workerName = (booking?['workerName'] as String?) ?? '';
      final bookingId = isContract
          ? 'contract_$contractId'
          : ((booking?['id'] as String?) ?? 'general');
      final bookingNumber = (booking?['number'] as String?) ??
          (booking != null ? bookingId : 'General');
      final currentStatus = (booking?['status'] as String?) ?? '';

      final batch = db.batch();
      batch.set(disputeRef, {
        if (isContract && contractId.isNotEmpty) 'contractId': contractId,
        'bookingId': bookingId,
        'bookingNumber': bookingNumber,
        'clientId': uid,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'workerId': workerId,
        'workerName': workerName,
        'raisedBy': uid,
        'raisedByRole': 'client',
        'assignedToAdmin': true,
        'priority': priority,
        'reason': issue.title,
        'description': description,
        'evidenceUrls': evidenceUrls,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final ticketDesc = description.length > 990
          ? description.substring(0, 990)
          : description;
      batch.set(db.collection('supportTickets').doc(disputeRef.id), {
        'uid': uid,
        'role': 'client',
        'userName': clientName,
        'userPhone': clientPhone,
        'category': issue.title,
        'bookingId': bookingId,
        'bookingNumber': bookingNumber,
        'disputeId': disputeRef.id,
        'description': ticketDesc,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (booking != null && currentStatus == 'completedByWorker') {
        final bookingRef = db.collection('bookings').doc(bookingId);
        batch.update(bookingRef, {
          'status': 'disputed',
          'disputeId': disputeRef.id,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        batch.set(bookingRef.collection('events').doc(), {
          'status': 'disputed',
          'label': 'Dispute filed by client',
          'at': FieldValue.serverTimestamp(),
          'byUid': uid,
          'photos': evidenceUrls,
        });
      }

      await batch.commit();

      if (workerId.isNotEmpty) {
        await ref.read(notificationServiceProvider).sendNotification(
              uid: workerId,
              title: 'Dispute Filed',
              body:
                  'Client ne booking $bookingNumber par shikayat darj ki hai.',
              type: 'disputeUpdate',
              refId: bookingId,
              fromUid: uid,
            );
      }

      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      _descriptionController.clear();
      ref.read(complaintProvider.notifier).resetForm();
      Navigator.maybePop(context);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'آپ کی شکایت کامیابی کے ساتھ درج کر دی گئی ہے۔'
                : 'Your complaint has been submitted successfully.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _showMessage(
          strings.isUrdu
              ? 'شکایت جمع کروانے میں مسئلہ آیا: $e'
              : 'Failed to submit complaint: $e',
        );
      }
    } finally {
      if (mounted) {
        ref.read(_complaintUiProvider.notifier).setSubmitting(false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(complaintProvider);
    final issues = ref.watch(complaintIssuesProvider);
    final strings = ref.watch(appStringsProvider);
    final bookingsAsync = ref.watch(_clientComplaintBookingsProvider);
    final liveBookings = bookingsAsync.value ?? const <Map<String, dynamic>>[];

    final uiState = ref.watch(_complaintUiProvider);
    final dropdownValue = liveBookings
            .any((b) => b['id'] == uiState.selectedBookingId)
        ? uiState.selectedBookingId
        : (liveBookings.isNotEmpty ? liveBookings.first['id'] as String : null);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          strings.complaints,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      Responsive.horizontalPadding(context),
                      12,
                      Responsive.horizontalPadding(context),
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ComplaintLabel(strings.complainBookingPrompt),
                        const SizedBox(height: 12),
                        if (bookingsAsync.isLoading)
                          const LinearProgressIndicator()
                        else if (liveBookings.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              strings.isUrdu
                                  ? 'کوئی بکنگ موجود نہیں'
                                  : 'No bookings available yet',
                              style: const TextStyle(color: AppColors.textGrey),
                            ),
                          )
                        else
                          DropdownButtonFormField<String>(
                            initialValue: dropdownValue,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.navy,
                            ),
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: liveBookings.map((booking) {
                              final id = booking['id'] as String;
                              final numLabel =
                                  (booking['number'] as String?) ?? id;
                              final title =
                                  (booking['serviceTitle'] as String?) ??
                                      'Service';
                              final worker =
                                  (booking['workerName'] as String?) ?? '';
                              final label = worker.isNotEmpty
                                  ? '$numLabel — $title ($worker)'
                                  : '$numLabel — $title';
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Text(
                                  label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(_complaintUiProvider.notifier)
                                    .setSelectedBookingId(value);
                              }
                            },
                          ),
                        SizedBox(height: Responsive.hp(context, 2.5)),
                        ComplaintLabel(strings.issueType),
                        const SizedBox(height: 10),
                        for (int i = 0; i < issues.length; i++)
                          ComplaintIssueTile(
                            title: strings.isUrdu
                                ? (issues[i].urduTitle ?? issues[i].title)
                                : issues[i].title,
                            selected: formState.selectedIssue == i,
                            onTap: () {
                              ref
                                  .read(complaintProvider.notifier)
                                  .selectIssue(i);
                            },
                          ),
                        SizedBox(height: Responsive.hp(context, 2)),
                        ComplaintLabel(strings.description),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: strings.describeIssueHint,
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        SizedBox(height: Responsive.hp(context, 2)),
                        ComplaintLabel(strings.evidencePhoto),
                        const SizedBox(height: 10),
                        ComplaintUploadBox(
                          imageFile: uiState.evidencePhoto,
                          onTap: () async {
                            final file =
                                await ImagePickerHelper.pickImageWithDialog(
                                    context);
                            if (file != null) {
                              ref
                                  .read(_complaintUiProvider.notifier)
                                  .setEvidencePhoto(file);
                            }
                          },
                          onRemove: () {
                            ref
                                .read(_complaintUiProvider.notifier)
                                .setEvidencePhoto(null);
                          },
                        ),
                        SizedBox(height: Responsive.hp(context, 2)),
                        Consumer(
                          builder: (context, ref, _) {
                            final disputes =
                                ref.watch(_clientDisputesProvider).value ??
                                    const <Map<String, dynamic>>[];
                            if (disputes.isEmpty)
                              return const SizedBox.shrink();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ComplaintLabel(
                                  strings.isUrdu
                                      ? 'میری درج شدہ شکایات'
                                      : 'My Submitted Complaints',
                                ),
                                const SizedBox(height: 10),
                                for (final d in disputes)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                (d['reason'] ?? '').toString(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.navy,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: (d['status'] ==
                                                        'resolved')
                                                    ? AppColors.green
                                                        .withValues(alpha: 0.12)
                                                    : AppColors.orange
                                                        .withValues(
                                                            alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                (d['status'] ?? 'open')
                                                    .toString()
                                                    .toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: (d['status'] ==
                                                          'resolved')
                                                      ? AppColors.green
                                                      : AppColors.orange,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (d['description'] ?? '').toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    8,
                    Responsive.horizontalPadding(context),
                    16,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                          AppColors.navy,
                        ),
                      ),
                      onPressed: uiState.submitting
                          ? null
                          : () => _submitComplaint(liveBookings),
                      child: uiState.submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              strings.submitComplaint,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: Responsive.fontSize(context, 16),
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
