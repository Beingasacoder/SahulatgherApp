import 'package:flutter/material.dart';

// Splash & Onboarding
import 'package:sahulatgher/view/splash/splash_screen.dart';
import 'package:sahulatgher/view/onbording/language_screen.dart';
import 'package:sahulatgher/view/onbording/onbording.dart';
import 'package:sahulatgher/view/onbording/phone_login.dart';
import 'package:sahulatgher/view/onbording/otp_varifecatin.dart';
import 'package:sahulatgher/view/onbording/location_screen.dart';
import 'package:sahulatgher/view/onbording/location_permission.dart';
import 'package:sahulatgher/view/onbording/role_selection.dart';

// Client Screens
import 'package:sahulatgher/view/client/Home_nav/page_routing.dart';
import 'package:sahulatgher/view/client/Home_nav/home_secreen.dart';
import 'package:sahulatgher/view/client/Home_nav/all_categories_screen.dart';
import 'package:sahulatgher/view/client/Home_nav/eletrition_secreen.dart';
import 'package:sahulatgher/view/client/Home_nav/Confirm_booking.dart';
import 'package:sahulatgher/view/client/Home_nav/Booking.dart';
import 'package:sahulatgher/view/client/Home_nav/household_worker.dart';
import 'package:sahulatgher/view/client/Home_nav/post_secreen.dart';
import 'package:sahulatgher/view/client/Home_nav/rating.dart';
import 'package:sahulatgher/view/client/Home_nav/surch_filer.dart';
import 'package:sahulatgher/view/client/Home_nav/worker_screen.dart';
import 'package:sahulatgher/view/client/booking_nav/bid_secreen.dart';
import 'package:sahulatgher/view/client/booking_nav/booking_nav_secreen.dart';
import 'package:sahulatgher/view/client/booking_nav/My_booking.dart';
import 'package:sahulatgher/view/client/booking_nav/book_tracking.dart';
import 'package:sahulatgher/view/client/booking_nav/job_detail_secreen.dart';
import 'package:sahulatgher/view/client/chat_nav/chat_screen.dart' as client_chat;
import 'package:sahulatgher/view/client/chat_nav/home_screen.dart';
import 'package:sahulatgher/view/client/profile_nav/adress_screen.dart';
import 'package:sahulatgher/view/client/profile_nav/complain_secreen.dart';
import 'package:sahulatgher/view/client/profile_nav/help.dart';
import 'package:sahulatgher/view/client/profile_nav/home_profile_secreen.dart';
import 'package:sahulatgher/view/client/profile_nav/notifecation_secreen.dart';
import 'package:sahulatgher/view/client/profile_nav/profile_edit.dart';
import 'package:sahulatgher/view/client/profile_nav/payment/payment.dart';
import 'package:sahulatgher/view/client/profile_nav/payment/recipet.dart';
import 'package:sahulatgher/view/client/profile_nav/payment/status_payment.dart';

// Worker Screens
import 'package:sahulatgher/view/worker%20portion/onbording/certifecate.dart';
import 'package:sahulatgher/view/worker%20portion/onbording/step1.dart';
import 'package:sahulatgher/view/worker%20portion/onbording/step2.dart';
import 'package:sahulatgher/view/worker%20portion/onbording/step3.dart';
import 'package:sahulatgher/view/worker%20portion/onbording/step4.dart';
import 'package:sahulatgher/view/worker%20portion/varifecation.dart/workerVarifecation.dart';
import 'package:sahulatgher/view/worker%20portion/mianshell_worker.dart' as worker_shell;
import 'package:sahulatgher/view/worker%20portion/dashbord/active_jobs.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/avalibility.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_big.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_dashbord.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_detail.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Job_compleat.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_notifecation.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_profile.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/bids%20screen/submit_bid.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/chat%20screen/chat_screen.dart' as worker_chat;
import 'package:sahulatgher/view/worker%20portion/dashbord/chat%20screen/massage_list.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/profile%20screen/profile_edit.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker%20profile/rating_profile.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Setting%20Nav/payment.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Setting%20Nav/payout.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Setting%20Nav/seeting.dart';

// Business Screens
import 'package:sahulatgher/view/Business%20Screens/bussiness_routing.dart' as business_shell;
import 'package:sahulatgher/view/Business%20Screens/jobs_post/chat_screen.dart' as business_chat;
import 'package:sahulatgher/view/Business%20Screens/jobs_post/job_detailed.dart' as business_job;
import 'package:sahulatgher/view/Business%20Screens/jobs_post/job_post.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/business_alert.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/business_invoice.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/business_varifecation.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/Profile%20&%20Settings.dart';
import 'package:sahulatgher/view/Business%20Screens/rejester/dashbord_screen.dart';
import 'package:sahulatgher/view/Business%20Screens/rejester/rejister_screen.dart';
import 'package:sahulatgher/view/Business%20Screens/staff/staff.dart';

import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
        return _buildRoute(const AddAddressScreen(), settings);

      case AppRoutes.roleSelection:
        return _buildRoute(const RoleSelectionScreen(), settings);

      // Client
      case AppRoutes.clientMainShell:
        return _buildRoute(const MainShell(), settings);

      case AppRoutes.clientHome:
        return _buildRoute(HomeScreen(), settings);

      case AppRoutes.clientCategoryGrid:
        return _buildRoute(const AllCategoriesScreen(), settings);

      case AppRoutes.clientElectrician:
        return _buildRoute(const ElectricianScreen(), settings);

      case AppRoutes.clientConfirmBooking:
        return _buildRoute(const ConfirmBookingScreen(), settings);

      case AppRoutes.clientBookingSuccess:
        return _buildRoute(const BookingSuccessScreen(), settings);

      case AppRoutes.clientBookTracking:
        return _buildRoute(const Geoo(), settings);

      case AppRoutes.clientJobDetail:
        return _buildRoute(const JobDetailsScreen(), settings);

      case AppRoutes.clientAllBids:
        return _buildRoute(const AllBidsScreen(), settings);

      case AppRoutes.clientMyBookings:
        return _buildRoute(const MyBookingsScreen(), settings);

      case AppRoutes.clientBusinessBookings:
        return _buildRoute(const BusinessBookingsScreen(), settings);

      case AppRoutes.clientMessages:
        return _buildRoute(const MessagesScreen(), settings);

      case AppRoutes.clientChat:
        final name = (settings.arguments is String)
            ? settings.arguments as String
            : 'Muhammad Asif';
        return _buildRoute(client_chat.ChatScreen(name: name), settings);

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

      case AppRoutes.clientReceipt:
        return _buildRoute(const ReceiptScreen(), settings);

      case AppRoutes.clientPaymentStatus:
        return _buildRoute(const PaymentStatusScreen(), settings);

      case AppRoutes.clientHelp:
        return _buildRoute(const HelpSupportScreen(), settings);

      case AppRoutes.clientComplaint:
        return _buildRoute(const ComplaintScreen(), settings);

      case AppRoutes.clientSearchFilter:
        return _buildRoute(const SearchFilterScreen(), settings);

      case AppRoutes.clientHousehold:
        return _buildRoute(const HouseholdWorkScreen(), settings);

      case AppRoutes.clientJobPost:
        return _buildRoute(const JobPostScreen(), settings);

      case AppRoutes.clientReview:
        return _buildRoute(const ReviewScreen(), settings);

      case AppRoutes.clientWorkerDetail:
        return _buildRoute(const WorkerDetailScreen(), settings);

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
        final initialIndex = (settings.arguments is int) ? settings.arguments as int : 0;
        return _buildRoute(worker_shell.WorkerMainShell(initialIndex: initialIndex), settings);

      case AppRoutes.workerDashboard:
        return _buildRoute(WorkerDashboardScreen(), settings);

      case AppRoutes.workerBids:
        return _buildRoute(const WorkerBidsScreen(), settings);

      case AppRoutes.workerSubmitBid:
        return _buildRoute(const WorkerSubmitBidScreen(), settings);

      case AppRoutes.workerActiveJobs:
        return _buildRoute(const WorkerActiveJobsScreen(), settings);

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
        return _buildRoute(const WorkerKaamMukammalScreen(), settings);

      case AppRoutes.workerChat:
        return _buildRoute(const worker_chat.WorkerChatDetailScreen(), settings);

      case AppRoutes.workerMessages:
        return _buildRoute(const WorkerMessagesListScreen(), settings);

      // Business
      case AppRoutes.businessRegistration:
        return _buildRoute(const BusinessRegistrationScreen(), settings);

      case AppRoutes.businessMainShell:
        final initialIndex = (settings.arguments is int) ? settings.arguments as int : 0;
        return _buildRoute(business_shell.WorkerMainShell(initialIndex: initialIndex), settings);

      case AppRoutes.businessDashboard:
        return _buildRoute(BusinessDashboardScreen(), settings);

      case AppRoutes.businessStaff:
        return _buildRoute(StaffManagementScreen(), settings);

      case AppRoutes.businessJobPost:
        return _buildRoute(const BulkJobPostScreen(), settings);

      case AppRoutes.businessJobDetails:
        return _buildRoute(const business_job.JobDetailsScreen(), settings);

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
  static Future<T?> push<T>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.of(context, rootNavigator: true).pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> pushReplacement<T, TO>(BuildContext context, String routeName, {TO? result, Object? arguments}) {
    return Navigator.of(context, rootNavigator: true).pushReplacementNamed<T, TO>(routeName, result: result, arguments: arguments);
  }

  static Future<T?> pushAndRemoveUntil<T>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil<T>(routeName, (route) => false, arguments: arguments);
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context, rootNavigator: true).pop(result);
  }
}
