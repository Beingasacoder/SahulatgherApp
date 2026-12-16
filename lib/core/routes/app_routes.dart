class AppRoutes {
  AppRoutes._();

  // Initial / Splash
  static const String splash = '/';

  // Onboarding & Authentication
  static const String language = '/language';
  static const String onboarding = '/onboarding';
  static const String phoneLogin = '/phone-login';
  static const String otpVerification = '/otp-verification';
  static const String locationPermission = '/location-permission';
  static const String addAddress = '/add-address';
  static const String roleSelection = '/role-selection';

  // Client Routes
  static const String clientMainShell = '/client/main';
  static const String clientHome = '/client/home';
  static const String clientCategoryGrid = '/client/category-grid';
  static const String clientSubcategories = '/client/subcategories';
  static const String clientSavedWorkers = '/client/saved-workers';
  static const String clientElectrician = '/client/electrician';
  static const String clientMapSearch = '/client/map-search';
  static const String clientConfirmBooking = '/client/confirm-booking';
  static const String clientBookingSuccess = '/client/booking-success';
  static const String clientBookTracking = '/client/book-tracking';
  static const String clientJobDetail = '/client/job-detail';
  static const String clientAllBids = '/client/all-bids';
  static const String clientMyBookings = '/client/my-bookings';
  static const String clientBookingChange = '/client/booking-change';
  static const String clientBusinessBookings = '/client/business-bookings';
  static const String clientMessages = '/client/messages';
  static const String clientChat = '/client/chat';
  static const String clientProfile = '/client/profile';
  static const String clientEditProfile = '/client/edit-profile';
  static const String clientSavedAddresses = '/client/saved-addresses';
  static const String clientNotifications = '/client/notifications';
  static const String clientPayment = '/client/payment';
  static const String clientPaymentHistory = '/client/payment-history';
  static const String clientReceipt = '/client/receipt';
  static const String clientPaymentStatus = '/client/payment-status';
  static const String clientHelp = '/client/help';
  static const String clientComplaint = '/client/complaint';
  static const String clientSearchFilter = '/client/search-filter';
  static const String clientHousehold = '/client/household';
  static const String clientWorkerAssigned = '/client/worker-assigned';
  static const String clientJobPost = '/client/job-post';
  static const String clientReview = '/client/review';
  static const String clientWorkerDetail = '/client/worker-detail';

  // Worker Routes
  static const String workerCertificates = '/worker/certificates';
  static const String workerStep1 = '/worker/step1';
  static const String workerStep2 = '/worker/step2';
  static const String workerStep3 = '/worker/step3';
  static const String workerStep4 = '/worker/step4';
  static const String workerVerification = '/worker/verification';
  static const String workerMainShell = '/worker/main';
  static const String workerDashboard = '/worker/dashboard';
  static const String workerBids = '/worker/bids';
  static const String workerSubmitBid = '/worker/submit-bid';
  static const String workerActiveJobs = '/worker/active-jobs';
  static const String workerMeriActiveJobs = '/worker/meri-active-jobs';
  static const String workerBookingDetail = '/worker/booking-detail';
  static const String workerAvailability = '/worker/availability';
  static const String workerNotifications = '/worker/notifications';
  static const String workerProfile = '/worker/profile';
  static const String workerProfileEdit = '/worker/profile-edit';
  static const String workerReviews = '/worker/reviews';
  static const String workerEarnings = '/worker/earnings';
  static const String workerPayout = '/worker/payout';
  static const String workerSettings = '/worker/settings';
  static const String workerJobDetails = '/worker/job-details';
  static const String workerJobComplete = '/worker/job-complete';
  static const String workerChat = '/worker/chat';
  static const String workerMessages = '/worker/messages';

  // Business Routes
  static const String businessRegistration = '/business/register';
  static const String businessMainShell = '/business/main';
  static const String businessDashboard = '/business/dashboard';
  static const String businessStaff = '/business/staff';
  static const String businessStaffContracts = '/business/staff-contracts';
  static const String businessJobPost = '/business/job-post';
  static const String businessJobDetails = '/business/job-details';
  static const String businessProfile = '/business/profile';
  static const String businessVerification = '/business/verification';
  static const String businessInvoice = '/business/invoice';
  static const String businessAlerts = '/business/alerts';
  static const String businessChat = '/business/chat';
}

