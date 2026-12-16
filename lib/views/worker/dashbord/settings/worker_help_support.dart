import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/support_ticket_guard.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/support/support_ticket_chat_screen.dart';

class _WorkerHelpUiState {
  final int selectedIssueIdx;
  final bool submittingTicket;

  const _WorkerHelpUiState({
    this.selectedIssueIdx = 0,
    this.submittingTicket = false,
  });

  _WorkerHelpUiState copyWith({int? selectedIssueIdx, bool? submittingTicket}) {
    return _WorkerHelpUiState(
      selectedIssueIdx: selectedIssueIdx ?? this.selectedIssueIdx,
      submittingTicket: submittingTicket ?? this.submittingTicket,
    );
  }
}

class _WorkerHelpUiNotifier extends AutoDisposeNotifier<_WorkerHelpUiState> {
  @override
  _WorkerHelpUiState build() => const _WorkerHelpUiState();

  void setIssue(int idx) => state = state.copyWith(selectedIssueIdx: idx);
  void setSubmitting(bool value) =>
      state = state.copyWith(submittingTicket: value);
}

final _workerHelpUiProvider =
    NotifierProvider.autoDispose<_WorkerHelpUiNotifier, _WorkerHelpUiState>(
      _WorkerHelpUiNotifier.new,
    );

class WorkerHelpSupportScreen extends ConsumerStatefulWidget {
  const WorkerHelpSupportScreen({super.key});

  @override
  ConsumerState<WorkerHelpSupportScreen> createState() =>
      _WorkerHelpSupportScreenState();
}

class _WorkerHelpSupportScreenState
    extends ConsumerState<WorkerHelpSupportScreen> {
  static const List<({String en, String ur})> _appIssues = [
    (en: 'App Crash / Bug / Slow Performance', ur: 'ایپ کریش، بگ یا سست رفتار'),
    (en: 'Login / OTP Verification Issue', ur: 'لاگ ان یا او ٹی پی کا مسئلہ'),
    (en: 'Payment or Withdrawal Issue', ur: 'ادائیگی یا رقم نکلوانے کا مسئلہ'),
    (en: 'Booking or Client Dispute', ur: 'بکنگ یا کلائنٹ سے شکایت'),
    (
      en: 'Account or Document Verification',
      ur: 'اکاؤنٹ یا دستاویزات کی تصدیق',
    ),
    (en: 'Notifications Not Receiving', ur: 'نوٹیفکیشن موصول نہ ہونے کا مسئلہ'),
    (en: 'Location / Map Issue', ur: 'لوکیشن یا میپ کا مسئلہ'),
    (en: 'Other App Issue', ur: 'ایپ سے متعلق کوئی اور مسئلہ'),
  ];

  final TextEditingController _descCtrl = TextEditingController();

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : AppColors.green,
      ),
    );
  }

  Future<void> _generateSupportTicket(bool isUrdu) async {
    final text = _descCtrl.text.trim();
    if (text.isEmpty) {
      _showMessage(
        context,
        isUrdu
            ? 'براہ کرم اپنے مسئلے کی تفصیل درج کریں۔'
            : 'Please describe your issue.',
        isError: true,
      );
      return;
    }

    final uid = ref.read(firebaseUserProvider).value?.uid ??
        FirebaseAuth.instance.currentUser?.uid ??
        '';
    final uiState = ref.read(_workerHelpUiProvider);
    if (uid.isEmpty || uiState.submittingTicket) return;

    final issue = _appIssues[uiState.selectedIssueIdx];
    ref.read(_workerHelpUiProvider.notifier).setSubmitting(true);
    try {
      final allowed = await isSupportTicketGenerationAllowed(uid);
      if (!allowed) {
        if (mounted) {
          final urdu = ref.read(appStringsProvider).isUrdu;
          _showMessage(
            context,
            urdu
                ? 'ایڈمن کی طرف سے سپورٹ ٹکٹ بنانا بند ہے۔'
                : 'Support ticket generation is currently disabled by Admin.',
            isError: true,
          );
        }
        return;
      }
      final ticketRef = await FirebaseFirestore.instance
          .collection('supportTickets')
          .add({
            'uid': uid,
            'role': 'worker',
            'category': issue.en,
            'description': text,
            'lastMessage': text,
            'lastMessageAt': FieldValue.serverTimestamp(),
            'status': 'open',
            'hasAdminReply': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
      await ticketRef.collection('messages').add({
        'senderId': uid,
        'senderRole': 'worker',
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _descCtrl.clear();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SupportTicketChatScreen(
            ticketId: ticketRef.id,
            initialCategory: issue.en,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        _showMessage(context, 'Error: $e', isError: true);
      }
    } finally {
      if (mounted) {
        ref.read(_workerHelpUiProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final settings = ref.watch(platformSettingsProvider).value;
    final supportPhone = (settings?.supportPhone ?? '').trim().isNotEmpty
        ? settings!.supportPhone.trim()
        : '+923156651556';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.helpAndSupport,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 19),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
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
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: Responsive.hp(context, 2)),
                  Text(
                    isUrdu
                        ? 'ایپ سے متعلق مسئلہ منتخب کریں'
                        : 'Select App Problem & Generate Ticket',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 18),
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? 'مسئلہ منتخب کریں' : 'Choose Problem',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: ref
                              .watch(_workerHelpUiProvider)
                              .selectedIssueIdx,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                          items: List.generate(_appIssues.length, (i) {
                            final item = _appIssues[i];
                            return DropdownMenuItem<int>(
                              value: i,
                              child: Text(
                                isUrdu ? item.ur : item.en,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }),
                          onChanged: (val) {
                            if (val != null) {
                              ref
                                  .read(_workerHelpUiProvider.notifier)
                                  .setIssue(val);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isUrdu ? 'مسئلے کی تفصیل' : 'Description',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descCtrl,
                          maxLines: 4,
                          maxLength: 500,
                          decoration: InputDecoration(
                            hintText: isUrdu
                                ? 'یہاں اپنے مسئلے کی مکمل تفصیل لکھیں...'
                                : 'Explain your app problem in detail...',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final uid =
                                ref.watch(firebaseUserProvider).value?.uid ??
                                '';
                            final ticketAllowed =
                                ref
                                    .watch(supportTicketAllowedProvider(uid))
                                    .asData
                                    ?.value ??
                                true;
                            return Column(
                              children: [
                                if (!ticketAllowed)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.red.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      isUrdu
                                          ? 'ایڈمن کی طرف سے سپورٹ ٹکٹ بنانا بند ہے۔'
                                          : 'Support ticket generation is currently disabled by Admin.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed:
                                        (!ticketAllowed ||
                                            ref
                                                .watch(_workerHelpUiProvider)
                                                .submittingTicket)
                                        ? null
                                        : () => _generateSupportTicket(isUrdu),
                                    icon:
                                        ref
                                            .watch(_workerHelpUiProvider)
                                            .submittingTicket
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.confirmation_number_outlined,
                                            size: 20,
                                          ),
                                    label: Text(
                                      isUrdu
                                          ? 'سپورٹ ٹکٹ بنائیں'
                                          : 'Generate Support Ticket',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.navy,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  _SupportTicketsSection(isUrdu: isUrdu),
                  SizedBox(height: Responsive.hp(context, 0.5)),
                  Center(
                    child: Text(
                      strings.orContactDirectly,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 14),
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.hp(context, 1.5)),
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.hp(context, 6.8).clamp(48.0, 60.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final ok = await LocationNativeService.openWhatsApp(
                          supportPhone,
                          message: isUrdu
                              ? 'السلام علیکم، مجھے سہولت گھر ورکر سپورٹ درکار ہے۔'
                              : 'Assalam o Alaikum, I need help with SahulatGhar Worker Support.',
                        );
                        if (!ok && context.mounted) {
                          Clipboard.setData(ClipboardData(text: supportPhone));
                          _showMessage(
                            context,
                            isUrdu
                                ? 'واٹس ایپ نمبر کاپی کر لیا گیا: $supportPhone'
                                : 'WhatsApp number copied: $supportPhone',
                          );
                        }
                      },
                      child: Text(
                        strings.messageOnWhatsApp,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.hp(context, 1.5)),
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.hp(context, 6.8).clamp(48.0, 60.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final ok = await LocationNativeService.dialPhone(
                          supportPhone,
                        );
                        if (!ok && context.mounted) {
                          Clipboard.setData(ClipboardData(text: supportPhone));
                          _showMessage(
                            context,
                            isUrdu
                                ? 'ہیلپ لائن نمبر کاپی کر لیا گیا: $supportPhone'
                                : 'Helpline number copied: $supportPhone',
                          );
                        }
                      },
                      child: Text(
                        strings.callUs,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.hp(context, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SupportTicketsSection extends ConsumerWidget {
  final bool isUrdu;

  const _SupportTicketsSection({required this.isUrdu});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) return const SizedBox.shrink();

    final docs =
        ref.watch(activeSupportTicketsProvider(uid)).value ?? const [];
    if (docs.isEmpty) return const SizedBox.shrink();

    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUrdu ? 'میرے سپورٹ ٹکٹس' : 'My Support Tickets',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 10),
            for (final doc in docs) ...[
              Builder(
                builder: (context) {
                  final d = doc.data();
                  final cat = (d['category'] ?? 'Support').toString().trim();
                  final status = d['suspended'] == true
                      ? 'suspended'
                      : (d['status'] ?? 'open').toString().trim();
                  final isEnded =
                      status.toLowerCase() == 'closed' ||
                      status.toLowerCase() == 'resolved' ||
                      status.toLowerCase() == 'rejected' ||
                      status.toLowerCase() == 'suspended';
                  final hasAdminReply =
                      (d['adminReply'] ?? d['reply'] ?? '')
                          .toString()
                          .trim()
                          .isNotEmpty ||
                      d['hasAdminReply'] == true ||
                      (d['lastSenderRole'] ?? '')
                              .toString()
                              .trim()
                              .toLowerCase() ==
                          'admin';
                  final isAwaitingReply = !isEnded && !hasAdminReply;
                  final adminName =
                      (d['adminName'] ??
                              d['assignedAdminName'] ??
                              d['responderName'] ??
                              '')
                          .toString()
                          .trim();
                  final preview =
                      (d['adminReply'] ??
                              d['reply'] ??
                              d['lastMessage'] ??
                              d['description'] ??
                              '')
                          .toString()
                          .trim();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    elevation: 0,
                    color: Colors.white,
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SupportTicketChatScreen(
                              ticketId: doc.id,
                              initialCategory: cat,
                              initialAdminName: adminName.isNotEmpty
                                  ? adminName
                                  : null,
                            ),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: AppColors.navy.withValues(alpha: 0.1),
                        child: const Icon(
                          Icons.support_agent_rounded,
                          color: AppColors.navy,
                        ),
                      ),
                      title: Text(
                        adminName.isNotEmpty ? '$adminName • $cat' : cat,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.navy,
                        ),
                      ),
                      subtitle: preview.isNotEmpty
                          ? Text(
                              preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            )
                          : null,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isEnded
                              ? Colors.grey.withValues(alpha: 0.15)
                              : (isAwaitingReply
                                    ? Colors.orange.withValues(alpha: 0.14)
                                    : AppColors.green.withValues(alpha: 0.14)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isAwaitingReply
                              ? (isUrdu ? 'ایڈمن کا انتظار' : 'AWAITING REPLY')
                              : status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isEnded
                                ? AppColors.textGrey
                                : (isAwaitingReply
                                      ? Colors.orange.shade800
                                      : AppColors.green),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 8),
          ],
        );
  }
}
