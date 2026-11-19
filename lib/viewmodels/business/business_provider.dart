import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/business/business_jobs.dart';
import 'package:sahulatgher/models/business/chat_screen.dart';
import 'package:sahulatgher/models/business/dashbord.dart';
import 'package:sahulatgher/models/business/job_detail.dart';
import 'package:sahulatgher/models/business/main_shell.dart';
import 'package:sahulatgher/models/business/rejister.dart';
import 'package:sahulatgher/models/business/staff_contract.dart';
import 'package:sahulatgher/models/business/staff_modal.dart';

class BusinessRegistrationNotifier extends Notifier<BusinessRegistrationModel> {
  @override
  BusinessRegistrationModel build() {
    return const BusinessRegistrationModel();
  }

  void updateCompanyName(String value) {
    state = state.copyWith(companyName: value);
  }

  void updateContactPerson(String value) {
    state = state.copyWith(contactPerson: value);
  }

  void updatePhoneNumber(String value) {
    state = state.copyWith(phoneNumber: value);
  }

  void updateBusinessType(String value) {
    state = state.copyWith(businessType: value);
  }

  void updateNtnNumber(String value) {
    state = state.copyWith(ntnNumber: value);
  }

  void updateCity(String value) {
    state = state.copyWith(city: value);
  }

  void resetForm() {
    state = const BusinessRegistrationModel();
  }
}

final businessRegistrationProvider =
    NotifierProvider<BusinessRegistrationNotifier, BusinessRegistrationModel>(
  BusinessRegistrationNotifier.new,
);

// shell main routing

final businessNavProvider = Provider<List<WorkerNavModel>>((ref) {
  return const [
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Dashboard.svg',
      fallbackIcon: Icons.dashboard_outlined,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Staff.svg',
      fallbackIcon: Icons.people_alt_outlined,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-My Bids.svg',
      fallbackIcon: Icons.work_outline_rounded,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Profile.svg',
      fallbackIcon: Icons.person_outline_rounded,
    ),
  ];
});

// Alias for backwards compatibility
final workerNavProvider = businessNavProvider;

// dashbord provider

final businessDashboardProvider = Provider<BusinessDashboardModel>((ref) {
  return const BusinessDashboardModel();
});

// staff provider

/// Currently selected filter chip (All / Active / Leave / Term).
class StaffFilterNotifier extends Notifier<StaffFilter> {
  @override
  StaffFilter build() => StaffFilter.all;

  void select(StaffFilter filter) => state = filter;
}

final staffFilterProvider = NotifierProvider<StaffFilterNotifier, StaffFilter>(
  StaffFilterNotifier.new,
);

/// Static dummy data (UI only, no logic).
final staffListProvider = Provider<List<StaffModel>>((ref) {
  return const [
    StaffModel(
      id: '1',
      name: 'Muhammad Ali',
      urduName: 'محمد علی',
      role: 'Mason / Mistri',
      urduRole: 'معمار / مستری',
      status: StaffStatus.active,
    ),
    StaffModel(
      id: '2',
      name: 'Kashif Mir',
      urduName: 'کاشف میر',
      role: 'Senior Electrician',
      urduRole: 'سینئر الیکٹریشن',
      status: StaffStatus.active,
    ),
    StaffModel(
      id: '3',
      name: 'Sarah Ahmed',
      urduName: 'سارہ احمد',
      role: 'HR Manager',
      urduRole: 'ایچ آر مینیجر',
      status: StaffStatus.active,
    ),
    StaffModel(
      id: '4',
      name: 'Zeeshan Bajwa',
      urduName: 'ذیشان باجوہ',
      role: 'Electrician',
      urduRole: 'الیکٹریشن',
      status: StaffStatus.active,
    ),
    StaffModel(
      id: '5',
      name: 'Eman Latif',
      urduName: 'ایمان لطیف',
      role: 'Customer Support',
      urduRole: 'کسٹمر سپورٹ',
      status: StaffStatus.active,
    ),
    StaffModel(
      id: '6',
      name: 'Tariq Raza',
      urduName: 'طارق رضا',
      role: 'Carpenter',
      urduRole: 'بڑھئی / کارپینٹر',
      status: StaffStatus.active,
    ),
  ];
});

// posts provider

class BulkJobNotifier extends Notifier<List<JobPositionModel>> {
  @override
  List<JobPositionModel> build() => const [
        JobPositionModel(
          id: '1',
          title: 'Security Guards',
          category: 'Office & Corporate',
          workersNeeded: 5,
          location: 'DHA Phase 8, Karachi',
          salary: 'Rs 20,000 - Rs 25,000/month',
        ),
      ];

  void addPosition() {
    state = [
      ...state,
      JobPositionModel(id: DateTime.now().microsecondsSinceEpoch.toString()),
    ];
  }

  void removePosition(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void increment(String id) => _updateWorkers(id, 1);

  void decrement(String id) => _updateWorkers(id, -1);

  void _updateWorkers(String id, int delta) {
    state = [
      for (final p in state)
        if (p.id == id)
          p.copyWith(workersNeeded: (p.workersNeeded + delta).clamp(1, 999))
        else
          p,
    ];
  }
}

final bulkJobProvider =
    NotifierProvider<BulkJobNotifier, List<JobPositionModel>>(
  BulkJobNotifier.new,
);

//job detail provider

/// Selected tab: 0 = Applicants, 1 = Shortlist, 2 = Hired.
class JobTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final jobTabProvider = NotifierProvider<JobTabNotifier, int>(
  JobTabNotifier.new,
);

/// Static dummy data (UI only).
final jobProvider = Provider<JobModel>((ref) {
  return const JobModel(
    title: 'Office Cleaning — Monthly Contract',
    salary: 'Rs 25,000/month',
    postedDate: '5 Nov 2024',
    location: 'Gulberg III, Lahore',
    requiredWorkers: 4,
    filledWorkers: 2,
  );
});

final applicantsProvider = Provider<List<ApplicantModel>>((ref) {
  return const [
    ApplicantModel(
      id: '1',
      name: 'Farhan Malik',
      rating: 4.7,
      specialty: 'Safai Expert',
      expectedSalary: 'Rs 6,000/mo',
    ),
    ApplicantModel(
      id: '2',
      name: 'Sana Bibi',
      rating: 4.5,
      specialty: 'Professional Cleaner',
      expectedSalary: 'Rs 5,500/mo',
    ),
    ApplicantModel(
      id: '3',
      name: 'Kashif Ali',
      rating: 4.2,
      specialty: 'Commercial Cleaner',
      expectedSalary: 'Rs 6,200/mo',
    ),
  ];
});

//
class StaffContractsTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final staffContractsTabProvider =
    NotifierProvider<StaffContractsTabNotifier, int>(
  StaffContractsTabNotifier.new,
);

/// Static dummy data (UI only).
final attendanceDateProvider = Provider<String>((ref) {
  return 'Today — 15 Nov 2024 (Friday)';
});

final attendanceProvider = Provider<List<AttendanceModel>>((ref) {
  return const [
    AttendanceModel(
      id: '1',
      name: 'Imran Sheikh',
      role: 'Electrician',
      checkIn: '8:55 AM',
      status: AttendanceStatus.present,
    ),
    AttendanceModel(
      id: '2',
      name: 'Sadia Noor',
      role: 'Cleaner',
      checkIn: '9:10 AM',
      status: AttendanceStatus.late,
    ),
    AttendanceModel(
      id: '3',
      name: 'Farhan Malik',
      role: 'Guard',
      checkIn: '—',
      status: AttendanceStatus.absent,
    ),
    AttendanceModel(
      id: '4',
      name: 'Kashif Ali',
      role: 'Plumber',
      checkIn: '8:45 AM',
      status: AttendanceStatus.present,
    ),
  ];
});

final contractsProvider = Provider<List<ContractModel>>((ref) {
  return const [
    ContractModel(
      id: '1',
      name: 'Imran Sheikh',
      role: 'Electrician',
      monthlyPay: 'Rs 25,000/mo',
      startDate: '1 Oct 2024',
      renewalDate: '1 Oct 2025',
    ),
    ContractModel(
      id: '2',
      name: 'Sadia Noor',
      role: 'Cleaner',
      monthlyPay: 'Rs 18,000/mo',
      startDate: '15 Oct 2024',
      renewalDate: '15 Oct 2025',
    ),
  ];
});

// Profile provider

final businessWhatsAppAlertProvider = StateProvider<bool>((ref) => true);

final businessLanguageProvider = StateProvider<String>((ref) => 'English');

final businessPaymentMethodProvider = StateProvider<String>(
  (ref) => 'JazzCash Mobile Wallet',
);

// business verification provider

final businessVerificationProvider = StateProvider<Map<String, String>>(
  (ref) => {},
);

final businessVerificationSubmittedProvider = StateProvider<bool>(
  (ref) => false,
);

// Chat provider

final chatProvider = NotifierProvider<ChatNotifier, List<ChatMessage>>(
  ChatNotifier.new,
);

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() {
    return [
      ChatMessage(
        message:
            'Assalam o alaikum Imran bhai, kal se office cleaning ka schedule change ho raha hai.',
        time: DateTime(2026, 11, 6, 14, 31),
        isMe: true,
      ),
      ChatMessage(
        message: 'Wa alaikum assalam! Ji batayein, kya changes hain?',
        time: DateTime(2026, 11, 6, 14, 33),
        isMe: false,
      ),
      ChatMessage(
        message: 'Monday se Friday, subah 7 baje aana hoga instead of 8.',
        time: DateTime(2026, 11, 6, 14, 35),
        isMe: true,
      ),
      ChatMessage(
        message: 'Ji theek hai, koi masla nahi. Kal se 7 baje aa jaonga.',
        time: DateTime(2026, 11, 6, 14, 36),
        isMe: false,
      ),
      ChatMessage(
        message:
            'Aur ek baat, monthly payment Rs 500 increase kar rahe hain new timing ke liye.',
        time: DateTime(2026, 11, 6, 14, 38),
        isMe: true,
      ),
      ChatMessage(
        message:
            'Shukriya! Bahut meharbani. Kal se naya schedule follow karonga.',
        time: DateTime(2026, 11, 6, 14, 40),
        isMe: false,
      ),
    ];
  }

  void sendMessage(String message) {
    if (message.trim().isEmpty) return;

    state = [
      ...state,
      ChatMessage(
        message: message.trim(),
        time: DateTime.now(),
        isMe: true,
      ),
    ];
  }
}

final chatModalProvider = NotifierProvider<ChatModalNotifier, bool>(
  ChatModalNotifier.new,
);

class ChatModalNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() {
    state = true;
  }

  void close() {
    state = false;
  }
}
