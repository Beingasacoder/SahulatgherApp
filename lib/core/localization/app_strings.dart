import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/models/language.dart';
export 'package:sahulatgher/viewmodels/home/provider.dart'
    show languageProvider;
export 'package:sahulatgher/models/language.dart' show AppLanguage;

class AppStrings {
  final AppLanguage language;
  const AppStrings(this.language);

  bool get isUrdu => language == AppLanguage.urdu;
  bool get isEnglish => language == AppLanguage.english;
  TextDirection get direction => isUrdu ? TextDirection.rtl : TextDirection.ltr;

  // General / App Name
  String get appName => isUrdu ? 'سہولت گھر' : 'SahulatGhar';
  String get languageName => isUrdu ? 'اردو' : 'English';
  String get changeLanguage => isUrdu ? 'زبان تبدیل کریں' : 'Change Language';
  String get selectLanguage =>
      isUrdu ? 'اپنی زبان منتخب کریں' : 'Choose your preferred language';
  String get selectLanguageSubtitle => isUrdu
      ? 'سہولت گھر کو اپنی پسندیدہ زبان میں استعمال کریں'
      : 'Every home need, all in one place';
  String get english => 'English';
  String get urdu => 'اردو';

  // Common Actions
  String get continueText => isUrdu ? 'جاری رکھیں' : 'Continue';
  String get back => isUrdu ? 'پیچھے' : 'Back';
  String get save => isUrdu ? 'محفوظ کریں' : 'Save';
  String get saveChanges => isUrdu ? 'تبدیلیاں محفوظ کریں' : 'Save Changes';
  String get cancel => isUrdu ? 'منسوخ کریں' : 'Cancel';
  String get submit => isUrdu ? 'جمع کروائیں' : 'Submit';
  String get edit => isUrdu ? 'ترمیم' : 'Edit';
  String get search => isUrdu ? 'تلاش کریں' : 'Search';
  String get searchServicesHint =>
      isUrdu ? 'خدمات یا کاریگر تلاش کریں...' : 'Search for services...';
  String get searchChatsHint =>
      isUrdu ? 'چیٹ یا کلائنٹس تلاش کریں...' : 'Search chats or clients...';
  String get seeAll => isUrdu ? 'سب دیکھیں' : 'See All';
  String get seeAllCategories => isUrdu
      ? 'تمام شعبہ جات دیکھیں (31 شعبے)'
      : 'See All Categories (31 Categories)';
  String get logout => isUrdu ? 'لاگ آؤٹ' : 'Log Out';
  String get status => isUrdu ? 'حالت' : 'Status';
  String get filter => isUrdu ? 'فلٹر' : 'Filter';

  // Onboarding & Auth
  String get skip => isUrdu ? 'چھوڑیں' : 'Skip';
  String get getStarted => isUrdu ? 'شروع کریں' : 'Start';
  String get onbordingTitle1 =>
      isUrdu ? 'اپنی ضرورت بتائیں' : 'Tell your needs';
  String get onbordingDesc1 => isUrdu
      ? 'گھریلو کام سے لے کر کاروباری عملے تک — 31 شعبہ جات میں سے باآسانی مدد حاصل کریں۔'
      : 'From housework to business staffing — choose from 31 categories and find help easily.';
  String get onbordingTitle2 =>
      isUrdu ? 'تصدیق شدہ کاریگر چنیں' : 'Choose verified Workers';
  String get onbordingDesc2 => isUrdu
      ? 'شناختی کارڈ سے تصدیق شدہ ماہر کاریگر — براہ راست رابطہ کریں یا بولی حاصل کریں۔ محفوظ اور معیاری کام۔'
      : 'Choose CNIC verified, rated workers — Hire directly or post jobs and get bids.';
  String get onbordingTitle3 => isUrdu
      ? 'محفوظ ادائیگیاں اور تسلی بخش کام'
      : 'Fair compensation for hard work';
  String get onbordingDesc3 => isUrdu
      ? 'محفوظ ادائیگی کا نظام۔ تسلی بخش کام کی تکمیل کے بعد ہی رقم کاریگر کو منتقل ہوتی ہے۔'
      : 'Enjoy secure escrow payments. Payment is transferred only after job completion.';
  String get allowLocationTitle =>
      isUrdu ? 'لوکیشن کی اجازت دیں' : 'Allow Location Access';
  String get allowLocationSubtitle => isUrdu
      ? 'قریبی ماہر کاریگر دکھانے کے لیے ہمیں آپ کی لوکیشن درکار ہے۔'
      : 'We need your location to help you find skilled professionals nearby. Your location will only be used to show nearby services.';
  String get allowLocationButton =>
      isUrdu ? 'لوکیشن کی اجازت دیں' : 'Allow Location';
  String get maybeLater => isUrdu ? 'شاید بعد میں' : 'Maybe Later';
  String get locationDisclaimer => isUrdu
      ? 'آپ فون کی سیٹنگز سے کسی بھی وقت یہ تبدیل کر سکتے ہیں۔'
      : 'You can change this setting anytime from your phone settings.';
  String get whoAreYou => isUrdu ? 'آپ کون ہیں؟' : 'Who are you?';
  String get whoAreYouSubtitle => isUrdu
      ? 'اپنی ضرورت کے مطابق منتخب کریں'
      : 'Choose your role to continue';
  String get welcomeToSahulat =>
      isUrdu ? 'خوش آمدید!\nسہولت گھر میں' : 'Welcome!\nto SahulatGhar';
  String get enterPhoneSubtitle => isUrdu
      ? 'اپنا موبائل نمبر درج کریں اور معیاری سہولیات کا تجربہ حاصل کریں۔'
      : 'Enter your number and experience the premium SahulatGher.';
  String get phoneHint => '3XX XXXXXXX';
  String get sendOtp => isUrdu ? 'کوڈ حاصل کریں' : 'Send OTP';
  String get otpTitle => isUrdu ? 'تصدیقی کوڈ' : 'Send us';
  String get otpSubtitle => isUrdu
      ? 'ہم نے آپ کے نمبر پر 6 ہندسوں کا تصدیقی کوڈ بھیجا ہے:'
      : 'We sent a 6-digit code to';
  String get verifyAndProceed =>
      isUrdu ? 'تصدیق کریں اور آگے بڑھیں' : 'Verify & Continue';
  String get resendCode => isUrdu ? 'دوبارہ کوڈ بھیجیں' : 'Resend Code';
  String get didntGetCode =>
      isUrdu ? 'کوڈ موصول نہیں ہوا؟' : "Didn't receive code?";

  // Client Home
  String get greeting => isUrdu ? 'خوش آمدید' : 'Welcome';
  String get categories => isUrdu ? 'شعبہ جات' : 'Categories';
  String get serviceCategories =>
      isUrdu ? 'سروس کیٹیگریز' : 'Service Categories';
  String get directHire => isUrdu ? 'براہ راست رابطہ' : 'Direct Hire';
  String get directHireSubtitle => isUrdu
      ? 'پروفائلز دیکھیں اور براہ راست ماہرین کو بک کریں۔'
      : 'View profiles and book professionals directly.';
  String get postJob => isUrdu ? 'کام کا اشتہار دیں' : 'Post a Job';
  String get postJobSubtitle => isUrdu
      ? 'اپنی ضرورت بتائیں اور کاریگروں سے آفرز حاصل کریں۔'
      : 'Post your requirements and get bids from workers.';
  String get quickBooking => isUrdu ? 'فوری بکنگ' : 'Quick Booking';
  String get popularServices => isUrdu ? 'مقبول خدمات' : 'Popular Services';
  String get topRatedWorkers => isUrdu ? 'بہترین کاریگر' : 'Top Rated Workers';
  String get verified => isUrdu ? 'تصدیق شدہ' : 'Verified';

  // Bottom Navigation
  String get navHome => isUrdu ? 'گھر' : 'Home';
  String get navBookings => isUrdu ? 'بکنگز' : 'Bookings';
  String get navChat => isUrdu ? 'چیٹ' : 'Chat';
  String get navProfile => isUrdu ? 'پروفائل' : 'Profile';
  String get navJobs => isUrdu ? 'کام' : 'Jobs';
  String get navBids => isUrdu ? 'بولیاں' : 'My Bids';
  String get navMyJobs => isUrdu ? 'میری جابز' : 'My Jobs';
  String get navEarnings => isUrdu ? 'آمدنی' : 'Earnings';
  String get navStaff => isUrdu ? 'عملہ' : 'Staff';
  String get navPostJob => isUrdu ? 'ملازمت' : 'Post Job';

  // Business Portal
  String get registerBusiness =>
      isUrdu ? 'کاروبار رجسٹر کریں' : 'Register Business';
  String get createBusinessAccount =>
      isUrdu ? 'بزنس اکاؤنٹ بنائیں' : 'Create Business Account';
  String get companyName => isUrdu ? 'کمپنی کا نام' : 'Company Name';
  String get companyNameHint =>
      isUrdu ? 'جیسے کہ پاک بلڈرز' : 'e.g. Pak Builders';
  String get contactPerson => isUrdu ? 'رابطہ کار شخص' : 'Contact Person';
  String get contactPersonHint =>
      isUrdu ? 'اپنا پورا نام درج کریں' : 'Enter your full name';
  String get businessType => isUrdu ? 'کاروبار کی نوعیت' : 'Business Type';
  String get businessTypeHint =>
      isUrdu ? 'جیسے کہ کنسٹرکشن' : 'e.g. Construction & Real Estate';
  String get ntnNumber =>
      isUrdu ? 'این ٹی این نمبر (اختیاری)' : 'NTN Number (Optional)';
  String get cityArea => isUrdu ? 'شہر / علاقہ' : 'City / Area';
  String get businessDashboard =>
      isUrdu ? 'بزنس ڈیش بورڈ' : 'Business Dashboard';
  String get dashboard => isUrdu ? 'ڈیش بورڈ' : 'Dashboard';
  String get navJob => isUrdu ? 'جاب' : 'Job';
  String get activeStaff => isUrdu ? 'موجودہ عملہ' : 'Active Staff';
  String get openPosts => isUrdu ? 'اوپن جابز' : 'Open Posts';
  String get monthlySpend => isUrdu ? 'ماہانہ خرچ' : 'Monthly Spend';
  String get quickActions => isUrdu ? 'فوری اقدامات' : 'Quick Actions';
  String get addStaff => isUrdu ? 'عملہ شامل کریں' : 'Add Staff';
  String get createPost => isUrdu ? 'اشتہار دیں' : 'Create Post';
  String get staffManagement => isUrdu ? 'عملے کا انتظام' : 'Staff Management';
  String get allStaff => isUrdu ? 'تمام عملہ' : 'All Staff';
  String get allFilter => isUrdu ? 'تمام' : 'All';
  String get leaveFilter => isUrdu ? 'رخصت' : 'Leave';
  String get termFilter => isUrdu ? 'فارغ' : 'Term';
  String get onDuty => isUrdu ? 'ڈیوٹی پر' : 'On Duty';
  String get offDuty => isUrdu ? 'چھٹی پر' : 'Off Duty';
  String get newBulkJobPost =>
      isUrdu ? 'نئی ملازمتوں کا اشتہار' : 'New Bulk Job Post';
  String get bulkJobSubtitle => isUrdu
      ? 'اپنے ادارے کے لیے متعدد اسامیوں پر اشتہار دیں۔'
      : 'Post multiple positions for your corporate space.';
  String get addAnotherPosition =>
      isUrdu ? 'مزید اسامی شامل کریں' : 'Add Another Position';
  String get postJobs => isUrdu ? 'جابز پوسٹ کریں' : 'Post Jobs';
  String get companyDetails =>
      isUrdu ? 'کمپنی کی تفصیلات اور NTN' : 'Company Details & NTN';
  String get authorizedUsers => isUrdu ? 'مجاز صارفین' : 'Authorized Users';
  String get billingAndAutoPay =>
      isUrdu ? 'بلنگ اور آٹو پے' : 'Billing & Auto-Pay';
  String get whatsappAlerts => isUrdu ? 'واٹس ایپ الرٹس' : 'WhatsApp Alerts';
  String get staffOverview =>
      isUrdu ? 'عملہ اور اخراجات کا جائزہ' : 'Staff and Expenses Overview';
  String get staffHeadcount =>
      isUrdu ? 'عملے کی تعداد · جنوری تا جون' : 'Staff Headcount · Jan–Jun';
  String get attendanceThisMonth =>
      isUrdu ? 'حاضری · اس مہینے' : 'Attendance · This Month';
  String get spendByCategory =>
      isUrdu ? 'شعبہ وار خرچ · روپے' : 'Spend by Category · Rs';
  String get totalSpend =>
      isUrdu ? 'کل خرچ: 45,000 روپے' : 'Total spend: Rs 45,000';
  String get attendance => isUrdu ? 'حاضری' : 'Attendance';
  String get absentStat =>
      isUrdu ? '87 / 100 · 13% غیر حاضر' : '87 / 100 · 13% absent';
  String get profileAndSettings =>
      isUrdu ? 'پروفائل اور سیٹنگز' : 'Profile & Settings';
  String get verifiedPartner =>
      isUrdu ? 'سہولت گھر تصدیق شدہ پارٹنر' : 'SahulatGhar Verified Partner';
  String get businessRegInfo => isUrdu
      ? 'کاروباری رجسٹریشن کی معلومات'
      : 'Business registration information';
  String get adminAndManagerRoles =>
      isUrdu ? 'ایڈمن اور مینیجر کے کردار' : 'Admin and manager roles';
  String get jazzCashAutoPayActive => isUrdu
      ? 'جاز کیش خودکار ادائیگی فعال ہے'
      : 'JazzCash automatic payment active';
  String get receiveDailySummaries =>
      isUrdu ? 'روزانہ سمری حاصل کریں' : 'Receive daily summaries';
  String get logoutConfirmTitle => isUrdu ? 'لاگ آؤٹ' : 'Logout';
  String get logoutConfirmMessage => isUrdu
      ? 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟'
      : 'Are you sure you want to logout?';
  String get active => isUrdu ? 'فعال' : 'Active';
  String get positionDetails =>
      isUrdu ? 'اسامی کی تفصیلات' : 'Position Details';
  String get positionTitle => isUrdu ? 'اسامی کا نام' : 'Position Title';
  String get workersNeeded => isUrdu ? 'درکار کاریگر' : 'Workers Needed';
  String get monthlySalary =>
      isUrdu ? 'ماہانہ تنخواہ (فی کاریگر)' : 'Monthly Salary (per worker)';
  String get category => isUrdu ? 'شعبہ' : 'Category';
  String get location => isUrdu ? 'مقام' : 'Location';

  // Worker Onboarding Extra
  String get selectYourWork =>
      isUrdu ? 'اپنا کام منتخب کریں' : 'Select Your Work';
  String get chooseYourCategory =>
      isUrdu ? 'شعبہ منتخب کریں' : 'Choose Your Category';
  String get next => isUrdu ? 'آگے بڑھیں' : 'Next';
  String get showYourWork => isUrdu ? 'اپنا کام دکھائیں' : 'Show Your Work';
  String get uploadWorkPhotos => isUrdu
      ? 'اپنے کیے گئے کام کی تصاویر اپلوڈ کریں'
      : 'Upload photos of your past work';
  String get reviewYourProfile =>
      isUrdu ? 'پروفائل کا جائزہ لیں' : 'Review Your Profile';
  String get reviewProfileSubtitle => isUrdu
      ? 'وہ پروفائل کارڈ جو صارفین کو نظر آئے گا'
      : 'Check your public profile card visible to customers.';
  String get completeProfile =>
      isUrdu ? 'پروفائل مکمل کریں' : 'Complete Profile';
  String get categoryDescription => isUrdu
      ? 'اپنا شعبہ منتخب کریں تاکہ کلائنٹس آپ کی خدمات حاصل کر سکیں۔'
      : 'Select the category you specialize in so customers can find your services.';
  String get skilledWorkers => isUrdu ? 'ماہر کاریگر' : 'Skilled Workers';
  String get unskilledWorkers => isUrdu ? 'عام ورکرز' : 'Unskilled Workers';
  String get workPortfolio => isUrdu ? 'کام کا پورٹ فولیو' : 'Work Portfolio';
  String get uploadedPhotos => isUrdu ? 'اپلوڈ شدہ تصاویر' : 'Uploaded Photos';
  String get myPortfolio => isUrdu ? 'میرا پورٹ فولیو' : 'My Portfolio';
  String get addMorePhotos =>
      isUrdu ? '+ مزید تصاویر شامل کریں' : '+ Add More Photos';
  String get finalReview => isUrdu ? 'آخری جائزہ' : 'Final Review';
  String get complete100 => isUrdu ? '100% مکمل' : '100% Complete';
  String get canEditLater => isUrdu
      ? 'آپ بعد میں اپنی پروفائل ایڈٹ کر سکتے ہیں۔'
      : 'You can edit your profile later.';

  // Categories Screen
  String get allCategoriesTitle => isUrdu ? 'تمام شعبہ جات' : 'All Categories';
  String get homeServices => isUrdu ? 'گھریلو خدمات' : 'Home Services';
  String get skilledTrades => isUrdu ? 'ماہر کاریگر' : 'Skilled Trades';
  String get lowestRatesBanner => isUrdu
      ? 'مناسب ترین ریٹس اور تصدیق شدہ کاریگر'
      : 'Lowest rates & top verified workers';
  String get workersCount => isUrdu ? 'کاریگر' : 'workers';
  String get fromRs => isUrdu ? 'کم از کم روپے' : 'from Rs';

  // Roles
  String get selectYourRole =>
      isUrdu ? 'اپنا کردار منتخب کریں' : 'Select Your Role';
  String get clientRole => isUrdu ? 'گاہک' : 'Client';
  String get clientRoleDesc => isUrdu
      ? 'گھریلو سروسز اور تصدیق شدہ کاریگر بک کریں'
      : 'Book household services and verified workers';
  String get workerRole => isUrdu ? 'کاریگر' : 'Worker';
  String get workerRoleDesc => isUrdu
      ? 'کام تلاش کریں اور بولیاں لگا کر کمائیں'
      : 'Find jobs, submit bids and earn money';
  String get businessRole => isUrdu ? 'کاروبار' : 'Business';
  String get businessRoleDesc => isUrdu
      ? 'کمپنی رجسٹریشن اور ٹیم مینجمنٹ'
      : 'Company registration and staff management';

  // Messages / Chat
  String get messages => isUrdu ? 'پیغامات' : 'Messages';
  String get chatSubtitle => isUrdu
      ? 'اپنے کلائنٹس سے براہ راست بات چیت کریں'
      : 'Chat directly with your clients';
  String get writeMessage => isUrdu ? 'پیغام لکھیں...' : 'Write a message...';
  String get online => isUrdu ? 'آن لائن' : 'Online';
  String get offline => isUrdu ? 'آف لائن' : 'Offline';

  // Bookings Tab
  String get myBookings => isUrdu ? 'میری بکنگز' : 'My Bookings';
  String get tabAll => isUrdu ? 'تمام' : 'All';
  String get tabUpcoming => isUrdu ? 'آنے والی' : 'Upcoming';
  String get tabInProgress => isUrdu ? 'جاری' : 'In Progress';
  String get tabCompleted => isUrdu ? 'مکمل' : 'Completed';
  String get tabCancelled => isUrdu ? 'منسوخ' : 'Cancelled';
  String get bookAgain => isUrdu ? 'دوبارہ بک کریں' : 'Book Again';
  String get viewReceipt => isUrdu ? 'رسید دیکھیں' : 'View Receipt';
  String get trackWorker => isUrdu ? 'کاریگر کو ٹریک کریں' : 'Track Worker';
  String get noBookingsFound =>
      isUrdu ? 'کوئی بکنگ موجود نہیں ہے' : 'No bookings found';

  // Profile Menu
  String get createProfile => isUrdu ? 'پروفائل بنائیں' : 'Create Profile';
  String get editProfile => isUrdu ? 'پروفائل میں ترمیم' : 'Edit Profile';
  String get editProfileSubtitle => isUrdu
      ? 'نام اور پروفائل تصویر تبدیل کریں'
      : 'Change your name and profile photo';
  String get myAddresses => isUrdu ? 'میرے پتے' : 'My Addresses';
  String get myAddressesSubtitle => isUrdu
      ? 'گھر اور دفتر کے پتے محفوظ کریں'
      : 'Save your home and office addresses';
  String get addNewAddress => isUrdu ? 'نیا پتہ شامل کریں' : 'Add New Address';
  String get fullAddress => isUrdu ? 'مکمل پتہ' : 'Full Address';
  String get addressHint =>
      isUrdu ? 'اپنا مکمل پتہ درج کریں' : 'Enter your complete address';
  String get addressType => isUrdu ? 'پتے کی قسم' : 'Address Type';
  String get nearbyLandmark =>
      isUrdu ? 'قریبی مشہور جگہ (اختیاری)' : 'Nearby Landmark (Optional)';
  String get landmarkHint =>
      isUrdu ? 'قریبی جگہ درج کریں' : 'Enter a nearby landmark';
  String get phoneNumber => isUrdu ? 'فون نمبر' : 'Phone Number';
  String get saveAddress => isUrdu ? 'پتہ محفوظ کریں' : 'Save Address';
  String get paymentMethods => isUrdu ? 'ادائیگی کے طریقے' : 'Payment Methods';
  String get paymentMethodsSubtitle =>
      isUrdu ? 'ایزی پیسہ، جاز کیش یا کارڈز' : 'EasyPaisa, JazzCash, or Cards';
  String get notifications => isUrdu ? 'اطلاعات' : 'Notifications';
  String get notificationsSubtitle =>
      isUrdu ? 'الرٹس اور نئی اپ ڈیٹس دیکھیں' : 'Manage alerts and updates';
  String get helpAndSupport => isUrdu ? 'مدد اور رہنمائی' : 'Help & Support';
  String get helpSubtitle =>
      isUrdu ? 'اکثر پوچھے گئے سوالات اور رابطہ' : 'FAQs and customer support';
  String get complaints => isUrdu ? 'شکایات' : 'Complaints';
  String get complaintsSubtitle => isUrdu
      ? 'مسئلہ رپورٹ کریں یا رائے دیں'
      : 'Report an issue or give feedback';
  String get appLanguage => isUrdu ? 'ایپ کی زبان' : 'App Language';
  String get appLanguageSubtitle =>
      isUrdu ? 'اردو یا English' : 'English / اردو';
  String get settings => isUrdu ? 'سیٹنگز' : 'Settings';
  String get help => isUrdu ? 'مدد' : 'Help';

  // Worker Dashboard & Steps
  String get workerDashboard => isUrdu ? 'کاریگر ڈیش بورڈ' : 'Worker Dashboard';
  String get availableJobs => isUrdu ? 'دستیاب کام' : 'Available Jobs';
  String get submitBid => isUrdu ? 'بولی لگائیں' : 'Submit Bid';
  String get myBids => isUrdu ? 'میری بولیاں' : 'My Bids';
  String get sahulatBids => isUrdu ? 'بولیاں' : 'Sahulat Bids';
  String get bidsSubtitle => isUrdu
      ? 'آپ کی تمام جمع کروائی گئی بولیاں اور تفصیلات'
      : 'All your submitted bids and their details';
  String get totalBids => isUrdu ? 'کل بولیاں' : 'Total Bids';
  String get accepted => isUrdu ? 'منظور شدہ' : 'Accepted';
  String get pending => isUrdu ? 'زیر التواء' : 'Pending';
  String get rejected => isUrdu ? 'مسترد شدہ' : 'Rejected';
  String get newBids => isUrdu ? 'نئی بولیاں' : 'New Bids';
  String get noBidsFound =>
      isUrdu ? 'کوئی بولی موجود نہیں ہے' : 'No bids in this category';
  String get todaysEarnings => isUrdu ? 'آج کی آمدنی' : "Today's Earnings";
  String get activeBids => isUrdu ? 'ایکٹو بولیاں' : 'Active Bids';
  String get completedJobs => isUrdu ? 'مکمل کام' : 'Completed Jobs';
  String get rating => isUrdu ? 'ریٹنگ' : 'Rating';
  String get viewNewJobs => isUrdu ? 'نئے کام\nدیکھیں' : 'View New\nJobs';
  String get viewYourBids => isUrdu ? 'اپنی بولیاں\nدیکھیں' : 'View Your\nBids';
  String get newJobsInArea =>
      isUrdu ? 'آپ کے علاقے میں نئے کام' : 'New Jobs in Your Area';
  String get viewActiveJobs => isUrdu ? 'جاری کام دیکھیں' : 'View Active Jobs';
  String get availableForWork =>
      isUrdu ? 'کام کے لیے دستیاب' : 'Available for Work';
  String get step1Title => isUrdu ? 'ذاتی معلومات' : 'Personal Information';
  String get step2Title =>
      isUrdu ? 'تجربہ اور تعارف' : 'Experience & Introduction';
  String get step3Title => isUrdu ? 'شعبہ اور مہارت' : 'Skills & Services';
  String get step4Title => isUrdu ? 'اسناد اپلوڈ کریں' : 'Upload Documents';
  String get writeYourIntro =>
      isUrdu ? 'اپنا تعارف لکھیں' : 'Write Your Introduction';
  String get fullName => isUrdu ? 'پورا نام' : 'Full Name';
  String get experience => isUrdu ? 'تجربہ' : 'Experience';
  String get aboutYourself => isUrdu ? 'اپنے بارے میں' : 'About Yourself';
  String get workArea => isUrdu ? 'کام کا علاقہ' : 'Work Area';
  String get completeJob => isUrdu ? 'کام مکمل کریں' : 'Complete Job';
  String get jobCompleted => isUrdu ? 'کام مکمل' : 'Job Completed';
  String get submitCompletedJob =>
      isUrdu ? 'مکمل کام جمع کروائیں' : 'Submit Completed Job';
  String get uploadProofPhoto =>
      isUrdu ? 'ثبوت کی تصویر اپلوڈ کریں' : 'Upload Proof Photo';
  String get electricians => isUrdu ? 'الیکٹریشنز' : 'Electricians';
  String get nearMe => isUrdu ? 'قریبی' : 'Near me';
  String get rating4Plus => isUrdu ? 'ریٹنگ ۴+' : 'Rating 4+';
  String get availableToday => isUrdu ? 'آج دستیاب' : 'Available today';
  String get availableProfessionals =>
      isUrdu ? 'دستیاب ماہرین' : 'Available Professionals';
  String get found => isUrdu ? 'دستیاب' : 'found';
  String get bookNow => isUrdu ? 'ابھی بک کریں' : 'Book Now';
  String get customerReviews => isUrdu ? 'صارفین کی آراء' : 'Customer Reviews';
  String get startingPricePerVisit =>
      isUrdu ? 'فی چکر کی ابتدائی قیمت' : 'Starting price per visit';
  String get jobsCompleted => isUrdu ? 'مکمل کردہ کام' : 'Jobs completed';
  String get kmAway => isUrdu ? 'کلومیٹر دور' : 'km away';
  String get reviews => isUrdu ? 'آراء' : 'reviews';
  String get accept => isUrdu ? 'قبول کریں' : 'Accept';
  String get reject => isUrdu ? 'مسترد کریں' : 'Reject';
  String get complainBookingPrompt =>
      isUrdu ? 'کس بکنگ میں مسئلہ ہے؟' : 'Which Booking Has an Issue?';
  String get issueType => isUrdu ? 'مسئلے کی قسم' : 'Issue Type';
  String get description => isUrdu ? 'تفصیل' : 'Description';
  String get describeIssueHint => isUrdu
      ? 'اپنے مسئلے کی تفصیل یہاں لکھیں...'
      : 'Describe your issue in detail...';
  String get evidencePhoto => isUrdu ? 'ثبوت / تصویر' : 'Evidence / Photo';
  String get submitComplaint =>
      isUrdu ? 'شکایت جمع کروائیں' : 'Submit Complaint';
  String get chooseSupportOption => isUrdu
      ? 'مسئلے کے حل کے لیے آپشن منتخب کریں:'
      : 'Choose an option to resolve your issue:';
  String get orContactDirectly =>
      isUrdu ? 'یا ہم سے براہ راست رابطہ کریں:' : 'Or contact us directly:';
  String get messageOnWhatsApp =>
      isUrdu ? 'واٹس ایپ پر میسج کریں' : 'Message us on WhatsApp';
  String get callUs => isUrdu ? 'کال کریں' : 'Call us';
  String get noNotificationsYet =>
      isUrdu ? 'ابھی کوئی نوٹیفکیشن نہیں ہے' : 'No Notifications Yet';
  String get markAllAsRead => isUrdu ? 'سب پڑھ لیں' : 'Mark all as read';
  String get selected => isUrdu ? 'منتخب شدہ' : 'Selected';
  String get noAddressesYet =>
      isUrdu ? 'ابھی کوئی پتہ شامل نہیں کیا گیا' : 'No addresses added yet';
  String get enterFullAddressHint =>
      isUrdu ? 'اپنا مکمل پتہ درج کریں' : 'Enter your complete address';
  String get enterLandmarkHint =>
      isUrdu ? 'قریبی مشہور مقام درج کریں' : 'Enter a nearby landmark';
  String get enterPhoneHint =>
      isUrdu ? 'اپنا فون نمبر درج کریں' : 'Enter your phone number';
  String get emailAddressOptional =>
      isUrdu ? 'ای میل ایڈریس (اختیاری)' : 'Email Address (Optional)';
  String get yourCity => isUrdu ? 'آپ کا شہر' : 'Your City';
  String get saveProfile => isUrdu ? 'پروفائل محفوظ کریں' : 'Save Profile';
  String get fieldRequired =>
      isUrdu ? 'یہ خانہ پر کرنا لازمی ہے' : 'This field is required';
  String get changeProfilePhoto =>
      isUrdu ? 'پروفائل تصویر تبدیل کریں' : 'Change Profile Photo';
  String get uploadProfilePhoto =>
      isUrdu ? 'پروفائل تصویر اپلوڈ کریں' : 'Upload Profile Photo';
  String get home => isUrdu ? 'گھر' : 'Home';
  String get office => isUrdu ? 'دفتر' : 'Office';
  String get other => isUrdu ? 'دیگر' : 'Other';
  String get businessRegistrationNotice => isUrdu
      ? 'بزنس رجسٹریشن کے بعد آپ کو بلیو ویریفکیشن بیج ملے گا تاکہ ورکرز آپ کے بزنس پر اعتماد کر سکیں۔'
      : 'After business registration, you can receive a blue verification badge to help workers trust your business.';
  String get pleaseCompleteRequiredFields => isUrdu
      ? 'برائے مہربانی تمام مطلوبہ خانے پر کریں۔'
      : 'Please complete all required fields.';
  String get validPhoneRequired => isUrdu
      ? 'براہ کرم ۱۰ ہندسوں پر مشتمل درست فون نمبر درج کریں۔'
      : 'Please enter a valid 10-digit phone number.';
  String get businessRegisteredSuccess => isUrdu
      ? 'بزنس رجسٹریشن کامیابی کے ساتھ جمع ہو گئی ہے!'
      : 'Business registration submitted successfully!';
  String get ntnHint => isUrdu ? '۹ ہندسوں کا این ٹی این' : '9-digit NTN';
  String get cityHint => isUrdu ? 'لاہور' : 'Lahore';
  String get notificationsAndAlerts =>
      isUrdu ? 'اطلاعات اور الرٹس' : 'Notifications & Alerts';
  String get today => isUrdu ? 'آج' : 'Today';
  String get thisWeek => isUrdu ? 'اس ہفتے' : 'This Week';
  String get previous => isUrdu ? 'پچھلے' : 'Previous';
  String get paymentsAndInvoices =>
      isUrdu ? 'ادائیگیاں اور انوائسز' : 'Payments & Invoices';
  String get totalExpensesMonth =>
      isUrdu ? 'کل اخراجات (ماہانہ)' : 'Total Expenses (Month)';
  String get amountPayable => isUrdu ? 'واجب الادا رقم' : 'Amount Payable';
  String get invoiceDetails => isUrdu ? 'انوائس کی تفصیلات' : 'Invoice Details';
  String get defaultPaymentMethod =>
      isUrdu ? 'پیمنٹ کا بنیادی طریقہ' : 'Default Payment Method';
  String get autoDebitPayment =>
      isUrdu ? 'خودکار کٹوتی (آٹو ڈیبٹ)' : 'Auto-Debit Payment';
  String get invoiceAutoDeliveryNote => isUrdu
      ? 'انوائس ہر ماہ خودکار طریقے سے فراہم کی جاتی ہے'
      : 'Invoice statements are delivered automatically every month';
  String get companyVerification =>
      isUrdu ? 'کمپنی کی تصدیق' : 'Company Verification';
  String get companyVerificationBanner => isUrdu
      ? 'تصدیق کے بعد آپ کی کمپنی کو تصدیق شدہ بیج ملے گا تاکہ ورکرز آسانی سے اعتماد کر سکیں۔'
      : 'Your company will receive a verified badge after verification. Workers can then trust your company.';
  String get uploaded => isUrdu ? 'اپلوڈ شدہ' : 'Uploaded';
  String get notUploaded => isUrdu ? 'غیر اپلوڈ شدہ' : 'Not Uploaded';
  String get submitForReview =>
      isUrdu ? 'جائزہ کے لیے جمع کروائیں' : 'Submit for Review';
  String get selectAllDocumentsWarning => isUrdu
      ? 'براہ کرم تمام مطلوبہ دستاویزات منتخب کریں۔'
      : 'Please select all required documents.';
  String get documentsSubmittedForReview => isUrdu
      ? 'دستاویزات جائزہ کے لیے جمع ہو چکی ہیں۔'
      : 'Documents submitted for review.';
  String get typeAMessage => isUrdu ? 'پیغام لکھیں...' : 'Type a message...';
  String get serviceProvider =>
      isUrdu ? 'سروس فراہم کنندہ' : 'Service Provider';
  String get close => isUrdu ? 'بند کریں' : 'Close';
  String get lastSeen => isUrdu ? 'آخری بار دیکھا گیا' : 'Last seen';
  String get verifiedBadgeNote =>
      isUrdu ? 'تصدیق شدہ پارٹنر' : 'Verified Partner';
  String get overdue => isUrdu ? 'میعاد ختم' : 'Overdue';
  String get paid => isUrdu ? 'ادا شدہ' : 'Paid';

  // Worker screens & details
  String get todaysPerformance =>
      isUrdu ? 'آج کی کارکردگی' : "Today's Performance";
  String get jobDetails => isUrdu ? 'کام کی تفصیلات' : 'Job Details';
  String get urgent => isUrdu ? 'فوری' : 'Urgent';
  String get client => isUrdu ? 'گاہک' : 'Client';
  String get estimatedBudget => isUrdu ? 'تخمینہ شدہ بجٹ' : 'Estimated Budget';
  String get timeFrame => isUrdu ? 'مقررہ وقت' : 'Time Frame';
  String get requiredSkills => isUrdu ? 'مطلوبہ مہارتیں' : 'Required Skills';
  String get applyNow => isUrdu ? 'ابھی اپلائی کریں' : 'Apply Now';
  String get bidSubmittedSuccess => isUrdu
      ? 'آپ کی بولی کامیابی کے ساتھ جمع ہو گئی ہے!'
      : 'You have submitted your bid successfully!';
  String get jobAppliedSuccess => isUrdu
      ? 'آپ نے اس کام کے لیے کامیابی سے اپلائی کر دیا ہے!'
      : 'You have applied for this job successfully!';
  String get submitYourBid =>
      isUrdu ? 'اپنی بولی جمع کروائیں' : 'Submit Your Bid';
  String get yourPrice => isUrdu ? 'آپ کی قیمت' : 'Your Price';
  String get howLongWillJobTake =>
      isUrdu ? 'یہ کام کتنا وقت لے گا؟' : 'How long will the job take?';
  String get messageToClient => isUrdu ? 'گاہک کو پیغام' : 'Message to Client';
  String get writeProposalHint => isUrdu
      ? 'تجویز یا کام کی تفصیل لکھیں...'
      : 'Write a proposal message or description...';
  String get portfolioImagesOptional =>
      isUrdu ? 'پورٹ فولیو کی تصاویر (اختیاری)' : 'Portfolio Images (Optional)';
  String get pleaseEnterBidAmount => isUrdu
      ? 'براہ کرم اپنی بولی کی رقم درج کریں۔'
      : 'Please enter your bid amount.';
  String get reviewsAndRatings =>
      isUrdu ? 'جائزے اور ریٹنگز' : 'Reviews & Ratings';
  String get reviewsCount => isUrdu ? 'جائزے' : 'reviews';
  String get bestRated => isUrdu ? 'بہترین ریٹنگ' : 'Best Rated';
  String get lowestRated => isUrdu ? 'کم ترین ریٹنگ' : 'Lowest Rated';
  String get viewReviewsAndRatings =>
      isUrdu ? 'جائزے اور ریٹنگز دیکھیں' : 'View Reviews & Ratings';
  String get professionalSkills =>
      isUrdu ? 'پیشہ ورانہ مہارتیں' : 'Professional Skills';
  String get about => isUrdu ? 'کے بارے میں' : 'About';
  String get aboutMe => isUrdu ? 'میرے بارے میں' : 'About Me (Bio)';
  String get serviceAreas => isUrdu ? 'سروس کے علاقے' : 'Service Areas';
  String get allNotificationsMarkedRead => isUrdu
      ? 'تمام اطلاعات کو پڑھا ہوا نشان زد کر دیا گیا۔'
      : 'All notifications marked as read.';
  String get noNotificationsAvailable =>
      isUrdu ? 'کوئی اطلاع دستیاب نہیں ہے۔' : 'No notifications available.';
  String get thisMonth => isUrdu ? 'اس مہینے' : 'This Month';
  String get totalEarnings => isUrdu ? 'کل آمدنی' : 'Total Earnings';
  String get monthlyEarnings => isUrdu ? 'ماہانہ آمدنی' : 'Monthly Earnings';
  String get withdrawEarnings =>
      isUrdu ? 'آمدنی نکلوائیں' : 'Withdraw Earnings';
  String get recentPayments => isUrdu ? 'حالیہ ادائیگیاں' : 'Recent Payments';
  String get paymentHistorySoon => isUrdu
      ? 'ادائیگی کی مکمل تاریخ جلد دستیاب ہوگی۔'
      : 'All payment history will be available soon.';
  String get payoutAccounts =>
      isUrdu ? 'ادائیگی کے اکاؤنٹس' : 'Payout Accounts';
  String get choosePayoutAccount => isUrdu
      ? 'اپنا ادائیگی کا اکاؤنٹ منتخب کریں'
      : 'Choose Your Payout Account';
  String get earningsTransferNote => isUrdu
      ? 'آپ کی آمدنی براہ راست اس اکاؤنٹ میں منتقل کی جائے گی۔'
      : 'Your earnings will be transferred directly to this account.';
  String get accountOrMobileNumber =>
      isUrdu ? 'اکاؤنٹ / موبائل نمبر' : 'Account / Mobile Number';
  String get enterAccountOrMobileNumber => isUrdu
      ? 'اکاؤنٹ یا موبائل نمبر درج کریں'
      : 'Enter account or mobile number';
  String get savePayoutDetails =>
      isUrdu ? 'ادائیگی کی تفصیلات محفوظ کریں' : 'Save Payout Details';
  String get pleaseEnterAccountDetails => isUrdu
      ? 'براہ کرم اپنے اکاؤنٹ کی تفصیلات درج کریں۔'
      : 'Please enter your account details.';
  String get payoutAccountSavedSuccess => isUrdu
      ? 'ادائیگی کا اکاؤنٹ کامیابی سے محفوظ ہو گیا!'
      : 'Payout account saved successfully!';
  String get onlineActive => isUrdu ? 'آن لائن (فعال)' : 'Online (Active)';
  String get notificationPreferences =>
      isUrdu ? 'اطلاعات کی ترجیحات' : 'Notification Preferences';
  String get alertsAndUpdates =>
      isUrdu ? 'الرٹس اور اپ ڈیٹس' : 'Alerts and updates';
  String get languageUrduEnglish =>
      isUrdu ? 'زبان (اردو / انگریزی)' : 'Language (Urdu / English)';
  String get chooseAppLanguage =>
      isUrdu ? 'ایپ کی زبان منتخب کریں' : 'Choose your app language';
  String get cityLocation => isUrdu ? 'شہر (مقام)' : 'City (Location)';
  String get setYourArea => isUrdu ? 'اپنا علاقہ متعین کریں' : 'Set your area';
  String get contactSupportTeam =>
      isUrdu ? 'ہماری سپورٹ ٹیم سے رابطہ کریں' : 'Contact our support team';
  String get profileUpdatedSuccess => isUrdu
      ? 'پروفائل کامیابی سے اپ ڈیٹ ہو گئی!'
      : 'Profile updated successfully!';
  String get experienceLabel => isUrdu ? 'تجربہ' : 'Experience';
  String get completedLabel => isUrdu ? 'مکمل شدہ' : 'Completed';

  // Household Work screen
  String get householdWork => isUrdu ? 'گھریلو کام' : 'Household Work';
  String get findHouseholdHelp =>
      isUrdu ? 'گھریلو مددگار تلاش کریں' : 'Find Household Help';
  String get householdHelpSubtitle => isUrdu
      ? 'صحیح پیشہ ور تلاش کرنے کے لیے اپنی ضروریات بتائیں۔'
      : 'Tell us your requirements to find the right professional.';
  String get workDuration => isUrdu ? 'کام کی مدت' : 'Work Duration';
  String get fullTime => isUrdu ? 'مکمل وقت' : 'Full-time';
  String get partTime => isUrdu ? 'جزوی وقت' : 'Part-time';
  String get startDate => isUrdu ? 'شروع کرنے کی تاریخ' : 'Start Date';
  String get asSoonAsPossible => isUrdu ? 'جلد از جلد' : 'As soon as possible';
  String get yourLocation => isUrdu ? 'آپ کا مقام' : 'Your Location';
  String get enterAreaOrAddress =>
      isUrdu ? 'اپنا علاقہ یا پتہ درج کریں' : 'Enter your area or address';
  String get monthlyBudgetPkr =>
      isUrdu ? 'ماہانہ بجٹ (روپے)' : 'Monthly Budget (PKR)';
  String get monthlyBudgetHint =>
      isUrdu ? 'مثلاً 15,000 - 18,000' : 'e.g. 15,000 - 18,000';
  String get householdGuaranteeNotice => isUrdu
      ? 'ہماری ٹیم آپ کی ضروریات کے مطابق تصدیق شدہ کارکن فراہم کرے گی۔ آپ کو براہ راست کارکنوں سے نمٹنے کی ضرورت نہیں ہے۔'
      : 'Our team will assign a verified worker according to your requirements. You do not need to deal with workers directly.';
  String get submitRequest => isUrdu ? 'درخواست جمع کروائیں' : 'Submit Request';
  String get loadingSahulat => 'Loading Sahulat...';

  // Worker Registration Screen
  String get registrationTitle => isUrdu ? 'رجسٹریشن' : 'Registration';
  String get workerStep2Title => isUrdu
      ? 'معلومات درج کریں (مرحلہ 2 از 3)'
      : 'Profile Details (Step 2 of 3)';
  String get sixtySixPercentCompleted => isUrdu ? '66% مکمل' : '66% Completed';
  String get fullNameLabelWithSub =>
      isUrdu ? 'مکمل نام (Full Name)' : 'Mukammal Naam (Full Name)';
  String get fullNamePlaceholder => isUrdu ? 'مثلاً محمد آصف' : 'Muhammad Asif';
  String get cnicLabelWithSub =>
      isUrdu ? 'شناختی کارڈ نمبر (CNIC)' : 'CNIC Number';
  String get cnicHintPlaceholder => '35201-XXXXXXX-X';
  String get cityLabelWithSub =>
      isUrdu ? 'آپ کا شہر (City)' : 'Aapka Shehar (City)';
  String get cityPlaceholder => isUrdu ? 'لاہور' : 'Lahore';
  String get workAreaLabelWithSub =>
      isUrdu ? 'کام کا علاقہ (Work Area)' : 'Work Area (Service Area)';
  String get workAreaPlaceholder => isUrdu
      ? 'مثلاً گلبرگ، ڈی ایچ اے، ماڈل ٹاؤن'
      : 'e.g. Gulberg, DHA, Model Town';
  String get selectSkillsLabelWithSub =>
      isUrdu ? 'ہنر / شعبہ منتخب کریں' : 'Select Skill / Category';
  String get experienceYearsLabelWithSub =>
      isUrdu ? 'تجربہ (سال)' : 'Tajurba (Years)';
  String get experienceYearsPlaceholder => isUrdu ? '5 سال' : '5 Saal';
  String get dailyRateLabelWithSub =>
      isUrdu ? 'روزانہ اجرت (روپے)' : 'Daily Rate (Rs)';
  String get dailyRatePlaceholder => isUrdu ? '1500 روپے' : 'Rs 1,500';
  String get aboutYourselfLabelWithSub =>
      isUrdu ? 'اپنے بارے میں (About Yourself)' : 'About Yourself (Bio)';
  String get aboutYourselfHint => isUrdu
      ? 'اپنے کام اور تجربے کا مختصر تعارف لکھیں...'
      : 'Write a brief description of your work and experience...';
  String get workerRegisterNextBtn => isUrdu ? 'اگلا مرحلہ' : 'Next';
  String get workerRegisterSuccess => isUrdu
      ? 'رجسٹریشن کی تفصیلات محفوظ ہو گئیں!'
      : 'Worker registration saved successfully!';
  String get pleaseFillAllFields => isUrdu
      ? 'براہ کرم تمام خانے پُر کریں'
      : 'Please fill all required fields';
  String get invalidCnicError => isUrdu
      ? 'براہ کرم درست شناختی کارڈ نمبر درج کریں'
      : 'Please enter a valid 13-digit CNIC';
  String get selectAtLeastOneSkill => isUrdu
      ? 'براہ کرم کم از کم ایک ہنر منتخب کریں'
      : 'Please select at least one skill';

  // Map Search Screen
  String get mapSearchTitle => isUrdu ? 'نقشے پر تلاش' : 'Map Search';
  String get searchWorkerNearbyHint => isUrdu
      ? 'اپنی لوکیشن کے پاس مستری ڈھونڈیں'
      : 'Find worker near your location';
  String get nearbyFilter => isUrdu ? 'قریبی' : 'Nearby';
  String get availableFilter => isUrdu ? 'دستیاب' : 'Available';
  String get nearbyWorkers => isUrdu ? 'پاس کے ورکرز' : 'Nearby Workers';
  String workersOnlineText(int count) =>
      isUrdu ? '$count ورکرز آن لائن' : '$count Workers Online';
  String get cnicVerifiedBadge => isUrdu ? 'شناختی تصدیق' : 'CNIC...';
  String get perVisit => isUrdu ? 'فی وزٹ' : '/visit';
  String get book => isUrdu ? 'بک کریں' : 'Book';
  String get changeBookingTitle =>
      isUrdu ? 'بکنگ تبدیل یا منسوخ کریں' : 'Change / Cancel Booking';

  // Category specific titles
  String get plumbers => isUrdu ? 'پلمبرز' : 'Plumbers';
  String get carpenters => isUrdu ? 'کارپینٹرز' : 'Carpenters';
  String get painters => isUrdu ? 'پینٹرز' : 'Painters';
  String get maids => isUrdu ? 'ماسی / صفائی ملازمین' : 'Maids & Cleaners';
  String get acTechnicians => isUrdu ? 'اے سی ٹیکنیشنز' : 'AC Technicians';
  String get drivers => isUrdu ? 'ڈرائیورز' : 'Drivers';
  String get cooks => isUrdu ? 'باورچی' : 'Cooks';

  // Booking Tracking Screen
  String bookingTrackingTitle(String id) =>
      isUrdu ? 'بکنگ #$id' : 'Booking #$id';
  String arrivingInText(String time) =>
      isUrdu ? '$time میں پہنچیں گے' : 'Arriving in $time';
  String get journeyToJob => isUrdu ? 'کام کی طرف سفر' : 'Journey to Job';
  String get stepRequestSent =>
      isUrdu ? 'درخواست بھیجی گئی (Request Sent)' : 'Request Sent';
  String get stepWorkerAssigned =>
      isUrdu ? 'مستری مل گیا (Worker Assigned)' : 'Worker Assigned';
  String get stepOnTheWay =>
      isUrdu ? 'راستے میں ہیں (On the Way)' : 'On the Way';
  String get stepArrived =>
      isUrdu ? 'پہنچ گئے (Arrived)' : 'Arrived at Location';
  String get stepWorkStarted =>
      isUrdu ? 'کام شروع ہو گیا (Work Started)' : 'Work Started';
  String get maddatHelp => isUrdu ? 'مدد' : 'Need Help';
  String get cancelBookingAction =>
      isUrdu ? 'بکنگ منسوخ کریں' : 'Cancel Booking';
  String get electricianBijliMistri =>
      isUrdu ? 'بجلی مستری (الیکٹریشن)' : 'Electrician';

  // Business - Staff & Contracts Screen
  String get staffAndContracts =>
      isUrdu ? 'اسٹاف اور معاہدے' : 'Staff & Contracts';
  String get tabAttendance => isUrdu ? 'حاضری' : 'Attendance';
  String get tabContracts => isUrdu ? 'معاہدے' : 'Contracts';
  String get statusPresent => isUrdu ? 'حاضر' : 'Present';
  String get statusLate => isUrdu ? 'لیٹ' : 'Late';
  String get statusAbsent => isUrdu ? 'غیر حاضر' : 'Absent';
  String get activeContractsTitle =>
      isUrdu ? 'فعال معاہدے' : 'Active Contracts';
  String get renewalDateLabel => isUrdu ? 'تجدید کی تاریخ' : 'Renewal Date';

  // Business - Corporate Job Details Screen
  String get corporateJobDetails =>
      isUrdu ? 'ملازمت کی تفصیلات' : 'Job Details';
  String get tabApplicants => isUrdu ? 'امیدوار' : 'Applicants';
  String get tabShortlist => isUrdu ? 'شارٹ لسٹ' : 'Shortlist';
  String get tabHired => isUrdu ? 'بھرتی شدہ' : 'Hired';
  String get btnShortlist => isUrdu ? 'شارٹ لسٹ' : 'Shortlist';
  String get btnInterview => isUrdu ? 'انٹرویو' : 'Interview';
  String get btnBulkShortlistAll => isUrdu
      ? 'تمام امیدواروں کو شارٹ لسٹ کریں'
      : 'Bulk Actions: Shortlist All';
  String get requiredWorkersLabel =>
      isUrdu ? 'درکار کاریگر' : 'Required Workers';
  String get filledWorkersLabel => isUrdu ? 'پر ہو گئیں' : 'Filled';

  // Business - Chat Screen
  String get typeMessageHint => isUrdu ? 'پیغام لکھیں...' : 'Type a message...';
  String get lastSeenPrefix => isUrdu ? 'آخری بار دیکھا گیا' : 'Last seen';
}

final appStringsProvider = Provider<AppStrings>((ref) {
  final language = ref.watch(languageProvider);
  return AppStrings(language);
});
