import 'package:flutter/material.dart';

// Splash & Onboarding
import 'package:sahulatgher/views/splash/splash_screen.dart';
import 'package:sahulatgher/views/onboarding/language_screen.dart';
import 'package:sahulatgher/views/onboarding/onbording.dart';
import 'package:sahulatgher/views/onboarding/phone_login.dart';
import 'package:sahulatgher/views/onboarding/otp_varifecatin.dart';
import 'package:sahulatgher/views/onboarding/location_screen.dart';
import 'package:sahulatgher/views/onboarding/location_permission.dart';
import 'package:sahulatgher/views/onboarding/role_selection.dart';

// Client Screens
import 'package:sahulatgher/views/client/home/page_routing.dart';
import 'package:sahulatgher/views/client/home/home_secreen.dart';
import 'package:sahulatgher/views/client/home/all_categories_screen.dart';
import 'package:sahulatgher/views/client/home/eletrition_secreen.dart';
import 'package:sahulatgher/views/client/home/map_search_screen.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/views/client/home/confirm_booking.dart';
import 'package:sahulatgher/views/client/home/booking.dart';
import 'package:sahulatgher/views/client/home/household_worker.dart';
import 'package:sahulatgher/views/client/booking/worker_assigned_screen.dart';
import 'package:sahulatgher/views/client/home/post_secreen.dart';
import 'package:sahulatgher/views/client/home/rating.dart';
import 'package:sahulatgher/views/client/home/surch_filer.dart';
import 'package:sahulatgher/views/client/home/worker_screen.dart';
import 'package:sahulatgher/views/client/booking/bid_secreen.dart';
import 'package:sahulatgher/views/client/booking/booking_nav_secreen.dart';
import 'package:sahulatgher/views/client/booking/my_booking.dart';
import 'package:sahulatgher/views/client/booking/booking_change.dart';
import 'package:sahulatgher/views/client/booking/book_tracking.dart';
import 'package:sahulatgher/views/client/booking/job_detail_secreen.dart';
import 'package:sahulatgher/views/client/chat_nav/chat_screen.dart'
    as client_chat;
import 'package:sahulatgher/views/client/chat_nav/home_screen.dart';
import 'package:sahulatgher/views/client/profile/adress_screen.dart';
import 'package:sahulatgher/views/client/profile/complain_secreen.dart';
import 'package:sahulatgher/views/client/profile/help.dart';
import 'package:sahulatgher/views/client/profile/home_profile_secreen.dart';
import 'package:sahulatgher/views/client/profile/notifecation_secreen.dart';
import 'package:sahulatgher/views/client/profile/profile_edit.dart';
import 'package:sahulatgher/views/client/profile/payment/payment.dart';
import 'package:sahulatgher/views/client/profile/payment/payment_history.dart';
import 'package:sahulatgher/views/client/profile/payment/recipet.dart';
import 'package:sahulatgher/views/client/profile/payment/status_payment.dart';

// Worker Screens
import 'package:sahulatgher/views/worker/onboarding/certifecate.dart';
import 'package:sahulatgher/views/worker/onboarding/step1.dart';
import 'package:sahulatgher/views/worker/onboarding/step2.dart';
import 'package:sahulatgher/views/worker/onboarding/step3.dart';
import 'package:sahulatgher/views/worker/onboarding/step4.dart';
import 'package:sahulatgher/views/worker/verification/worker_verification.dart';
import 'package:sahulatgher/views/worker/mianshell_worker.dart' as worker_shell;
import 'package:sahulatgher/views/worker/dashbord/active_jobs.dart';
import 'package:sahulatgher/views/worker/dashbord/meri_active_jobs.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/worker_detail_widget.dart';
import 'package:sahulatgher/views/worker/dashbord/avalibility.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_big.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_dashbord.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_detail.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_job_compleat.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_notifecation.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile.dart';
import 'package:sahulatgher/views/worker/dashbord/bids/submit_bid.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/chat_screen.dart'
    as worker_chat;
import 'package:sahulatgher/views/worker/dashbord/chat/massage_list.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile/rating_profile.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payment.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payout.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/seeting.dart';

// Business Screens
import 'package:sahulatgher/views/business/bussiness_routing.dart'
    as business_shell;
import 'package:sahulatgher/views/business/jobs_post/chat_screen.dart'
    as business_chat;
import 'package:sahulatgher/views/business/jobs_post/job_detailed.dart'
    as business_job;
import 'package:sahulatgher/views/business/jobs_post/job_post.dart';
import 'package:sahulatgher/views/business/profile_managment/business_alert.dart';
import 'package:sahulatgher/views/business/profile_managment/business_invoice.dart';
import 'package:sahulatgher/views/business/profile_managment/business_varifecation.dart';
import 'package:sahulatgher/views/business/profile_managment/profile_and_settings.dart';
import 'package:sahulatgher/views/business/rejester/dashbord_screen.dart';
import 'package:sahulatgher/views/business/rejester/rejister_screen.dart';
import 'package:sahulatgher/views/business/staff/staff.dart';
import 'package:sahulatgher/views/business/staff/staff_management.dart';

import 'package:sahulatgher/models/firebase/address_model.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/views/client/home/saved_workers_screen.dart';
import 'package:sahulatgher/views/client/home/subcategory_list_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Splash & Onboarding
      case AppRoutes.splash:
        return _buildRoute(const SplashScreen(), settings);

      case AppRoutes.language:
        return _buildRoute(const LanguageSelectionScreen(), settings);

      case AppRoutes.onboarding:
        return _buildRoute(const OnboardingScreen(), settings);

      case AppRoutes.phoneLogin:
        return _buildRoute(const PhoneLoginScreen(), settings);

      case AppRoutes.otpVerification:
        final phone = settings.arguments as String?;
        return _buildRoute(
          OtpVerificationScreen(phone: phone ?? '+92 300 1234567'),
          settings,
        );

      case AppRoutes.locationPermission:
        return _buildRoute(const LocationPermissionScreen(), settings);

      case AppRoutes.addAddress:
        final addrArg = settings.arguments is AddressModel
            ? settings.arguments as AddressModel
            : null;
        return _buildRoute(
            AddAddressScreen(existingAddress: addrArg), settings);

      case AppRoutes.roleSelection:
        return _buildRoute(const RoleSelectionScreen(), settings);

      // Client
      case AppRoutes.clientMainShell:
        return _buildRoute(const MainShell(), settings);

      case AppRoutes.clientHome:
        return _buildRoute(HomeScreen(), settings);

      case AppRoutes.clientCategoryGrid:
        return _buildRoute(const AllCategoriesScreen(), settings);

      case AppRoutes.clientSubcategories:
        final parentCat = settings.arguments is CategoryFirebaseModel
            ? settings.arguments as CategoryFirebaseModel
            : null;
        return _buildRoute(SubcategoryListScreen(parent: parentCat), settings);

      case AppRoutes.clientSavedWorkers:
        return _buildRoute(const SavedWorkersScreen(), settings);

      case AppRoutes.clientElectrician:
        final categoryArg =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(ElectricianScreen(category: categoryArg), settings);

      case AppRoutes.clientMapSearch:
        final mapCategory =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(MapSearchScreen(category: mapCategory), settings);

      case AppRoutes.clientConfirmBooking:
        final bookingArg = settings.arguments is ConfirmBookingModel
            ? settings.arguments as ConfirmBookingModel
            : null;
        return _buildRoute(
            ConfirmBookingScreen(customBooking: bookingArg), settings);

      case AppRoutes.clientBookingSuccess:
        final bookingSuccessArg = settings.arguments is ConfirmBookingModel
            ? settings.arguments as ConfirmBookingModel
            : null;
        return _buildRoute(
            BookingSuccessScreen(booking: bookingSuccessArg), settings);

      case AppRoutes.clientBookTracking:
        final bookingIdArg =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(
            BookTrackingScreen(bookingId: bookingIdArg), settings);

      case AppRoutes.clientJobDetail:
        final jobIdArg =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(JobDetailsScreen(jobId: jobIdArg), settings);

      case AppRoutes.clientAllBids:
        return _buildRoute(const AllBidsScreen(), settings);

      case AppRoutes.clientMyBookings:
        return _buildRoute(const MyBookingsScreen(), settings);

      case AppRoutes.clientBookingChange:
        return _buildRoute(const BookingChangeScreen(), settings);

      case AppRoutes.clientBusinessBookings:
        return _buildRoute(const BusinessBookingsScreen(), settings);

      case AppRoutes.clientMessages:
        return _buildRoute(const MessagesScreen(), settings);

      case AppRoutes.clientChat:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            client_chat.ChatScreen(
              chatId: args['chatId']?.toString(),
              otherUserId: args['otherUserId']?.toString(),
              name: (args['otherName'] ?? args['name'] ?? 'Worker').toString(),
              bookingId: args['bookingId']?.toString(),
              jobTitle: args['jobTitle']?.toString(),
              isOnline: args['isOnline'] as bool? ?? true,
              photoUrl: args['photoUrl']?.toString(),
            ),
            settings,
          );
        }
        final strArg = args is String ? args : 'Worker';
        final looksLikeChatId = strArg.contains('_');
        return _buildRoute(
          client_chat.ChatScreen(
            chatId: looksLikeChatId ? strArg : null,
            name: looksLikeChatId ? 'Worker' : strArg,
          ),
          settings,
        );

      case AppRoutes.clientProfile:
        return _buildRoute(const ProfileTabScreen(), settings);

      case AppRoutes.clientEditProfile:
        return _buildRoute(const ProfileScreen(), settings);

      case AppRoutes.clientSavedAddresses:
        return _buildRoute(const MyAddressesScreen(), settings);

      case AppRoutes.clientNotifications:
        return _buildRoute(const NotificationsScreen(), settings);

      case AppRoutes.clientPayment:
        return _buildRoute(const PaymentScreen(), settings);

      case AppRoutes.clientPaymentHistory:
        return _buildRoute(const PaymentHistoryScreen(), settings);

      case AppRoutes.clientReceipt:
        return _buildRoute(const ReceiptScreen(), settings);

      case AppRoutes.clientPaymentStatus:
        return _buildRoute(const PaymentStatusScreen(), settings);

      case AppRoutes.clientHelp:
        return _buildRoute(const HelpSupportScreen(), settings);

      case AppRoutes.clientComplaint:
        final complaintBookingId =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(
          ComplaintScreen(initialBookingId: complaintBookingId),
          settings,
        );

      case AppRoutes.clientSearchFilter:
        return _buildRoute(const SearchFilterScreen(), settings);

      case AppRoutes.clientHousehold:
        return _buildRoute(const HouseholdWorkScreen(), settings);

      case AppRoutes.clientWorkerAssigned:
        final args = settings.arguments;
        final String? requestId = args is String
            ? args
            : (args is Map ? args['requestId'] as String? : null);
        return _buildRoute(
          WorkerAssignedScreen(requestId: requestId),
          settings,
        );

      case AppRoutes.clientJobPost:
        return _buildRoute(const JobPostScreen(), settings);

      case AppRoutes.clientReview:
        return _buildRoute(const ReviewScreen(), settings);

      case AppRoutes.clientWorkerDetail:
        final args = settings.arguments;
        final WorkerDetailModel? workerArg = args is WorkerDetailModel
            ? args
            : (args is ElectricianModel
                ? WorkerDetailModel.fromElectrician(args)
                : (args is Map && args['worker'] is WorkerDetailModel
                    ? args['worker'] as WorkerDetailModel
                    : null));
        final hideActions = args is Map && args['hideActions'] == true;
        return _buildRoute(
          WorkerDetailScreen(worker: workerArg, hideActions: hideActions),
          settings,
        );

      // Worker
      case AppRoutes.workerCertificates:
        return _buildRoute(const WorkerCertificatesUploadScreen(), settings);

      case AppRoutes.workerStep1:
        return _buildRoute(const WorkerOnboardingStep1Screen(), settings);

      case AppRoutes.workerStep2:
        return _buildRoute(const WorkerOnboardingStep2Screen(), settings);

      case AppRoutes.workerStep3:
        return _buildRoute(const WorkerOnboardingStep3Screen(), settings);

      case AppRoutes.workerStep4:
        return _buildRoute(const WorkerOnboardingStep4Screen(), settings);

      case AppRoutes.workerVerification:
        return _buildRoute(const WorkerVerificationStatusScreen(), settings);

      case AppRoutes.workerMainShell:
        final initialIndex =
            (settings.arguments is int) ? settings.arguments as int : 0;
        return _buildRoute(
            worker_shell.WorkerMainShell(initialIndex: initialIndex), settings);

      case AppRoutes.workerDashboard:
        return _buildRoute(WorkerDashboardScreen(), settings);

      case AppRoutes.workerBids:
        return _buildRoute(const WorkerBidsScreen(), settings);

      case AppRoutes.workerSubmitBid:
        return _buildRoute(const WorkerSubmitBidScreen(), settings);

      case AppRoutes.workerActiveJobs:
        return _buildRoute(const WorkerActiveJobsScreen(), settings);

      case AppRoutes.workerMeriActiveJobs:
        return _buildRoute(const MeriActiveJobsScreen(), settings);

      case AppRoutes.workerBookingDetail:
        final wBookingArg = settings.arguments is String
            ? settings.arguments as String
            : (settings.arguments is Map<String, dynamic>
                ? (settings.arguments as Map<String, dynamic>)['bookingId']
                    ?.toString()
                : null);
        return _buildRoute(
          WorkerBookingDetailScreen(bookingId: wBookingArg),
          settings,
        );

      case AppRoutes.workerAvailability:
        return _buildRoute(const WorkerAvailabilityScheduleScreen(), settings);

      case AppRoutes.workerNotifications:
        return _buildRoute(const WorkerNotificationsScreen(), settings);

      case AppRoutes.workerProfile:
        return _buildRoute(const WorkerMeraProfileScreen(), settings);

      case AppRoutes.workerProfileEdit:
        return _buildRoute(const WorkerProfileEditScreen(), settings);

      case AppRoutes.workerReviews:
        return _buildRoute(const WorkerReviewsRatingsScreen(), settings);

      case AppRoutes.workerEarnings:
        return _buildRoute(const WorkerEarningsScreen(), settings);

      case AppRoutes.workerPayout:
        return _buildRoute(const WorkerPayoutSetupScreen(), settings);

      case AppRoutes.workerSettings:
        return _buildRoute(const WorkerSettingsScreen(), settings);

      case AppRoutes.workerJobDetails:
        return _buildRoute(const WorkerJobDetailsScreen(), settings);

      case AppRoutes.workerJobComplete:
        if (settings.arguments is Map<String, dynamic>) {
          final m = settings.arguments as Map<String, dynamic>;
          return _buildRoute(
            WorkerKaamMukammalScreen(
              bookingId: m['bookingId']?.toString(),
              clientId: m['clientId']?.toString(),
              agreedPrice: (m['agreedPrice'] as num?)?.toInt(),
            ),
            settings,
          );
        }
        final jcBookingId = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          WorkerKaamMukammalScreen(bookingId: jcBookingId),
          settings,
        );

      case AppRoutes.workerChat:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return _buildRoute(
            worker_chat.WorkerChatDetailScreen(
              chatId: args['chatId']?.toString(),
              otherUserId: args['otherUserId']?.toString(),
              bookingId: args['bookingId']?.toString(),
              clientName: (args['clientName'] ?? args['name'] ?? 'Client').toString(),
              jobTitle: (args['jobTitle'] ?? 'Service Request').toString(),
            ),
            settings,
          );
        }
        return _buildRoute(
            const worker_chat.WorkerChatDetailScreen(), settings);

      case AppRoutes.workerMessages:
        return _buildRoute(const WorkerMessagesListScreen(), settings);

      // Business
      case AppRoutes.businessRegistration:
        return _buildRoute(const BusinessRegistrationScreen(), settings);

      case AppRoutes.businessMainShell:
        final initialIndex =
            (settings.arguments is int) ? settings.arguments as int : 0;
        return _buildRoute(
            business_shell.BusinessMainShell(initialIndex: initialIndex),
            settings);

      case AppRoutes.businessDashboard:
        return _buildRoute(BusinessDashboardScreen(), settings);

      case AppRoutes.businessStaff:
        return _buildRoute(const StaffManagementScreen(), settings);

      case AppRoutes.businessStaffContracts:
        final scArgs = settings.arguments;
        final initialTab = scArgs is Map<String, dynamic>
            ? (scArgs['initialTab'] as int? ?? 0)
            : 0;
        return _buildRoute(
            StaffContractsScreen(initialTab: initialTab), settings);

      case AppRoutes.businessJobPost:
        return _buildRoute(const BulkJobPostScreen(), settings);

      case AppRoutes.businessJobDetails:
        final bJobId =
            settings.arguments is String ? settings.arguments as String : null;
        return _buildRoute(
            business_job.JobDetailsScreen(jobId: bJobId), settings);

      case AppRoutes.businessProfile:
        return _buildRoute(const BusinessProfileSettingsScreen(), settings);

      case AppRoutes.businessVerification:
        return _buildRoute(const BusinessVerificationScreen(), settings);

      case AppRoutes.businessInvoice:
        return _buildRoute(const BusinessInvoicesScreen(), settings);

      case AppRoutes.businessAlerts:
        return _buildRoute(const BusinessAlertsScreen(), settings);

      case AppRoutes.businessChat:
        return _buildRoute(const business_chat.ChatScreen(), settings);

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget screen, RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => screen,
    );
  }

  // Navigation helpers (using rootNavigator: true for reliable app routing)
  static Future<T?> push<T>(BuildContext context, String routeName,
      {Object? arguments}) {
    return Navigator.of(context, rootNavigator: true)
        .pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> pushReplacement<T, TO>(
      BuildContext context, String routeName,
      {TO? result, Object? arguments}) {
    return Navigator.of(context, rootNavigator: true)
        .pushReplacementNamed<T, TO>(routeName,
            result: result, arguments: arguments);
  }

  static Future<T?> pushAndRemoveUntil<T>(
      BuildContext context, String routeName,
      {Object? arguments}) {
    return Navigator.of(context, rootNavigator: true)
        .pushNamedAndRemoveUntil<T>(routeName, (route) => false,
            arguments: arguments);
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context, rootNavigator: true).pop(result);
  }
}
