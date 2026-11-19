import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/viewmodels/booking/book_tracking_provider.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/book_tracking.dart';

class BookTrackingScreen extends ConsumerStatefulWidget {
  final String? bookingId;

  const BookTrackingScreen({super.key, this.bookingId});

  @override
  ConsumerState<BookTrackingScreen> createState() => _BookTrackingScreenState();
}

class _BookTrackingScreenState extends ConsumerState<BookTrackingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeArgs = ModalRoute.of(context)?.settings.arguments;
      final effectiveId = widget.bookingId ?? (routeArgs is String ? routeArgs : null);
      if (effectiveId != null && effectiveId.isNotEmpty) {
        ref.read(bookTrackingProvider.notifier).setBookingId(effectiveId);
      }
    });
  }

  void _onCallWorker(String phone) {
    final strings = ref.read(appStringsProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.isUrdu ? 'فون کال: $phone' : 'Calling worker: $phone',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onChatWorker(String name) {
    Navigator.of(context).pushNamed(
      AppRoutes.clientChat,
      arguments: name,
    );
  }

  void _onHelpTap() {
    Navigator.of(context).pushNamed(AppRoutes.clientHelp);
  }

  void _onCancelBooking() {
    Navigator.of(context).pushNamed(AppRoutes.clientBookingChange);
  }

  @override
  Widget build(BuildContext context) {
    final tracking = ref.watch(bookTrackingProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.horizontalPadding(context);

    // Display title "Booking #1234"
    final rawId = tracking.bookingId.replaceAll('#', '').trim();
    final displayId = rawId.isNotEmpty ? rawId : '1234';
    final title = isUrdu ? 'بکنگ #$displayId' : 'Booking #$displayId';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A), size: 22),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_horiz, color: Color(0xFF0F172A)),
              onPressed: () {},
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. ETA and Map Preview Card
                    TrackingEtaMapCard(
                      estimatedTime: tracking.estimatedTime,
                    ),

                    const SizedBox(height: 12),

                    // 2. Worker Information Card (Muhammad Ali)
                    TrackingWorkerCard(
                      tracking: tracking,
                      onCall: () => _onCallWorker(tracking.workerPhone),
                      onChat: () => _onChatWorker(tracking.workerName),
                    ),

                    const SizedBox(height: 12),

                    // 3. Journey to Job Progress Card (Kaam Ki Taraf Safar)
                    TrackingJourneyCard(
                      currentStep: tracking.currentStep,
                    ),

                    const SizedBox(height: 18),

                    // 4. Action Buttons (Maddat & Cancel Booking)
                    TrackingActionButtons(
                      onHelp: _onHelpTap,
                      onCancel: _onCancelBooking,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
