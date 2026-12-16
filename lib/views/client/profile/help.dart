import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/support_ticket_guard.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/support/support_ticket_chat_screen.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/help_widget.dart';

class _ClientHelpUiState {
  final int? selectedIssueIndex;
  final bool submitting;

  const _ClientHelpUiState({
    this.selectedIssueIndex,
    this.submitting = false,
  });
}

class _ClientHelpNotifier extends AutoDisposeNotifier<_ClientHelpUiState> {
  @override
  _ClientHelpUiState build() => const _ClientHelpUiState();

  void selectIssue(int? index) {
    state = _ClientHelpUiState(
      selectedIssueIndex: index,
      submitting: state.submitting,
    );
  }

  void setSubmitting(bool value) {
    state = _ClientHelpUiState(
      selectedIssueIndex: state.selectedIssueIndex,
      submitting: value,
    );
  }

  void resetIssue() {
    state = _ClientHelpUiState(
      selectedIssueIndex: null,
      submitting: state.submitting,
    );
  }
}

final _clientHelpStateProvider =
    NotifierProvider.autoDispose<_ClientHelpNotifier, _ClientHelpUiState>(
  _ClientHelpNotifier.new,
);

final _clientUserDocProvider = StreamProvider.autoDispose
    .family<DocumentSnapshot<Map<String, dynamic>>, String>((ref, uid) {
  return FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
});

class HelpSupportScreen extends ConsumerStatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  ConsumerState<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends ConsumerState<HelpSupportScreen> {
  final TextEditingController _descCtrl = TextEditingController();

  static const List<({String en, String ur})> _appIssues = [
    (
      en: 'App Crash / Bug / Slow Performance',
      ur: 'ایپ کریش، خرابی یا سست کارکردگی',
    ),
    (
      en: 'Login / OTP Verification Issue',
      ur: 'لاگ ان یا او ٹی پی ویریفیکیشن کا مسئلہ',
    ),
    (
      en: 'Payment or Refund Issue',
      ur: 'ادائیگی یا رقم واپسی کا مسئلہ',
    ),
    (
      en: 'Booking or Worker Dispute',
      ur: 'بکنگ یا ورکر سے متعلق تنازعہ',
    ),
    (
      en: 'Account or Address Issue',
      ur: 'اکاؤنٹ یا پتہ کا مسئلہ',
    ),
    (
      en: 'Notifications Not Receiving',
      ur: 'نوٹیفکیشن موصول نہ ہونے کا مسئلہ',
    ),
    (
      en: 'Location / Map Issue',
      ur: 'لوکیشن یا میپ کا مسئلہ',
    ),
    (
      en: 'Other App Issue',
      ur: 'ایپ کا کوئی اور مسئلہ',
    ),
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _showMessage(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  Future<void> _generateSupportTicket(bool isUrdu) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage(
        context,
        isUrdu ? 'براہ کرم پہلے لاگ ان کریں' : 'Please sign in first',
        isError: true,
      );
      return;
    }
    final selectedIdx = ref.read(_clientHelpStateProvider).selectedIssueIndex;
    if (selectedIdx == null) {
      _showMessage(
        context,
        isUrdu
            ? 'براہ کرم ایپ سے متعلق مسئلہ منتخب کریں'
            : 'Please select an app-related issue',
        isError: true,
      );
      return;
    }
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      _showMessage(
        context,
        isUrdu
            ? 'براہ کرم اپنے مسئلے کی تفصیل لکھیں'
            : 'Please describe your issue',
        isError: true,
      );
      return;
    }

    ref.read(_clientHelpStateProvider.notifier).setSubmitting(true);
    try {
      final allowed = await isSupportTicketGenerationAllowed(user.uid);
      if (!allowed) {
        if (mounted) {
          _showMessage(
            context,
            isUrdu
                ? 'ایڈمن کی طرف سے سپورٹ ٹکٹ بنانا بند ہے۔'
                : 'Support ticket generation is currently disabled by Admin.',
            isError: true,
          );
        }
        return;
      }
      final db = FirebaseFirestore.instance;
      final userDoc = await db.collection('users').doc(user.uid).get();
      final userData = userDoc.data() ?? {};
      final userName = (userData['name'] ??
              userData['fullName'] ??
              user.displayName ??
              'Client')
          .toString()
          .trim();
      final issue = _appIssues[selectedIdx];

      final ticketRef = await db.collection('supportTickets').add({
        'uid': user.uid,
        'userId': user.uid,
        'userName': userName.isEmpty ? 'Client' : userName,
        'role': 'client',
        'category': issue.en,
        'categoryUrdu': issue.ur,
        'description': desc,
        'status': 'open',
        'source': 'client_help_support',
        'hasAdminReply': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await ticketRef.collection('messages').add({
        'senderId': user.uid,
        'senderName': userName.isEmpty ? 'Client' : userName,
        'senderRole': 'client',
        'text': desc,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _descCtrl.clear();
      if (!mounted) return;
      ref.read(_clientHelpStateProvider.notifier).resetIssue();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'سپورٹ ٹکٹ جمع ہو گیا! ایڈمن کے جواب کے بعد چیٹ کھل جائے گی۔'
                : 'Support ticket submitted! Chat will open once Admin replies.',
          ),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        _showMessage(
          context,
          isUrdu
              ? 'ٹکٹ بنانے میں ناکامی: $e'
              : 'Failed to create ticket: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        ref.read(_clientHelpStateProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final settings = ref.watch(platformSettingsProvider).value;
    final supportPhone = settings?.supportPhone ?? '';
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final helpState = ref.watch(_clientHelpStateProvider);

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
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu
                        ? 'ایپ سے متعلق مسئلہ منتخب کریں'
                        : 'Select App Problem',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 17),
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isUrdu
                        ? 'اپنا مسئلہ منتخب کریں اور تفصیل لکھیں۔ ایڈمن کے جواب کے بعد سپورٹ چیٹ کھل جائے گی۔'
                        : 'Choose your app issue and describe it below. Support chat will open once Admin replies.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUrdu ? 'مسئلہ کی قسم' : 'Problem Category',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: helpState.selectedIssueIndex,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: isUrdu
                                ? 'مسئلہ منتخب کریں...'
                                : 'Choose an app issue...',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                          ),
                          items: List.generate(_appIssues.length, (i) {
                            final item = _appIssues[i];
                            return DropdownMenuItem<int>(
                              value: i,
                              child: Text(
                                isUrdu ? item.ur : item.en,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            );
                          }),
                          onChanged: (val) => ref
                              .read(_clientHelpStateProvider.notifier)
                              .selectIssue(val),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isUrdu ? 'تفصیل لکھیں' : 'Description',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descCtrl,
                          maxLines: 4,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: isUrdu
                                ? 'اپنا مسئلہ تفصیل سے بیان کریں...'
                                : 'Explain your issue in detail...',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Builder(builder: (context) {
                          final ticketAllowed = ref
                                  .watch(supportTicketAllowedProvider(uid ?? ''))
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
                                    border:
                                        Border.all(color: Colors.red.shade200),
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
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: (!ticketAllowed ||
                                          helpState.submitting)
                                      ? null
                                      : () => _generateSupportTicket(isUrdu),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: helpState.submitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.confirmation_num_outlined,
                                    size: 19),
                            label: Text(
                              isUrdu
                                  ? 'سپورٹ ٹکٹ بنائیں'
                                  : 'Generate Support Ticket',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  SupportOptionTile(
                    title: isUrdu
                        ? 'شکایت یا تنازعہ درج کروائیں'
                        : 'File a Complaint / Dispute',
                    onTap: () {
                      Navigator.of(context, rootNavigator: true)
                          .pushNamed(AppRoutes.clientComplaint);
                    },
                  ),

                  if (uid != null) ...[
                    const SizedBox(height: 20),
                    _ClientSupportTicketsSection(uid: uid, isUrdu: isUrdu),
                  ],

                  SizedBox(height: Responsive.hp(context, 2)),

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

                  // WhatsApp Button
                  SupportActionButton(
                    title: strings.messageOnWhatsApp,
                    onPressed: () async {
                      final phone = supportPhone.isNotEmpty
                          ? supportPhone
                          : '+923156651556';
                      final ok = await LocationNativeService.openWhatsApp(
                        phone,
                        message: isUrdu
                            ? 'السلام علیکم، مجھے سہولت گھر سپورٹ درکار ہے۔'
                            : 'Assalam o Alaikum, I need help with SahulatGhar.',
                      );
                      if (!ok && context.mounted) {
                        Clipboard.setData(ClipboardData(text: phone));
                        _showMessage(
                          context,
                          isUrdu
                              ? 'واٹس ایپ نمبر کاپی کر لیا گیا: $phone'
                              : 'WhatsApp number copied: $phone',
                        );
                      }
                    },
                  ),

                  SizedBox(height: Responsive.hp(context, 1.5)),

                  // Call Button
                  SupportActionButton(
                    title: strings.callUs,
                    onPressed: () async {
                      final phone = supportPhone.isNotEmpty
                          ? supportPhone
                          : '+923156651556';
                      final ok = await LocationNativeService.dialPhone(phone);
                      if (!ok && context.mounted) {
                        Clipboard.setData(ClipboardData(text: phone));
                        _showMessage(
                          context,
                          isUrdu
                              ? 'ہیلپ لائن نمبر کاپی کر لیا گیا: $phone'
                              : 'Helpline number copied: $phone',
                        );
                      }
                    },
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

class _ClientSupportTicketsSection extends ConsumerWidget {
  final String uid;
  final bool isUrdu;

  const _ClientSupportTicketsSection({
    required this.uid,
    required this.isUrdu,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userData = ref.watch(_clientUserDocProvider(uid)).value?.data() ?? {};
    final userStatus =
        (userData['status'] ?? '').toString().trim().toLowerCase();
    final isUserSuspended = userData['isSuspended'] == true ||
        userData['suspended'] == true ||
        userStatus == 'suspended' ||
        userStatus == 'banned';
    final suspendedAtTs = userData['suspendedAt'] as Timestamp?;

    final docs =
        ref.watch(activeSupportTicketsProvider(uid)).value ?? const [];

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
                const SizedBox(height: 8),
                if (docs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      isUrdu
                          ? 'ابھی کوئی سپورٹ ٹکٹ نہیں ہے۔'
                          : 'No support tickets yet.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textGrey,
                      ),
                    ),
                  )
                else
                  ...docs.map((doc) {
                    final d = doc.data();
                    final status =
                        (d['status'] ?? 'open').toString().trim().toLowerCase();
                    final createdAt = d['createdAt'] as Timestamp?;
                    final closedBySuspension = d['closedBySuspension'] ==
                            true ||
                        (isUserSuspended &&
                            suspendedAtTs != null &&
                            createdAt != null &&
                            createdAt.compareTo(suspendedAtTs) <= 0);
                    final isTicketSuspended =
                        status == 'suspended' || d['suspended'] == true;
                    final isEnded = closedBySuspension ||
                        isTicketSuspended ||
                        status == 'closed' ||
                        status == 'resolved' ||
                        status == 'rejected';
                    final hasAdminReply = (d['adminReply'] ?? d['reply'] ?? '')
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

                    final category = isUrdu
                        ? ((d['categoryUrdu'] ?? d['category'] ?? 'سپورٹ')
                            .toString())
                        : ((d['category'] ?? 'Support').toString());
                    final desc = (d['description'] ?? '').toString().trim();

                    final badgeText = isTicketSuspended || closedBySuspension
                        ? (isUrdu ? 'معطل/بند' : 'SUSPENDED')
                        : (isEnded
                            ? (isUrdu ? 'بند' : 'CLOSED')
                            : (isAwaitingReply
                                ? (isUrdu ? 'ایڈمن کا انتظار' : 'AWAITING REPLY')
                                : (isUrdu ? 'کھلا ہے' : 'OPEN')));

                    final badgeColor = isEnded
                        ? Colors.red.shade600
                        : (isAwaitingReply
                            ? Colors.orange.shade700
                            : AppColors.green);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isEnded
                              ? Colors.red.shade200
                              : (isAwaitingReply
                                  ? Colors.orange.shade200
                                  : AppColors.border),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        onTap: () {
                          if (isAwaitingReply) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isUrdu
                                      ? 'ایڈمن کے جواب کا انتظار ہے۔ جواب آنے کے بعد چیٹ کھل جائے گی۔'
                                      : 'Waiting for Admin reply. Chat will open once Admin responds.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => SupportTicketChatScreen(
                                ticketId: doc.id,
                                initialCategory: category,
                                initialAdminName:
                                    (d['adminName'] ?? '').toString(),
                              ),
                            ),
                          );
                        },
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badgeText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (desc.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                desc,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                            if (isAwaitingReply) ...[
                              const SizedBox(height: 4),
                              Text(
                                isUrdu
                                    ? 'ایڈمن کے جواب کے بعد چیٹ کھلے گی'
                                    : 'Chat opens once Admin replies',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                            ],
                          ],
                        ),
                        trailing: Icon(
                          isAwaitingReply
                              ? Icons.lock_clock_outlined
                              : Icons.chevron_right_rounded,
                          color: isAwaitingReply
                              ? Colors.orange.shade700
                              : AppColors.textGrey,
                        ),
                      ),
                    );
                  }),
              ],
            );
  }
}
