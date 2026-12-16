import 'dart:io';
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

class StaffListNotifier extends Notifier<List<StaffModel>> {
  @override
  List<StaffModel> build() {
    return const [];
  }

  void addStaff(StaffModel staff) {
    state = [staff, ...state];
  }
}

final staffListProvider =
    NotifierProvider<StaffListNotifier, List<StaffModel>>(
  StaffListNotifier.new,
);

final filteredStaffProvider = Provider<List<StaffModel>>((ref) {
  final staffList = ref.watch(staffListProvider);
  final filter = ref.watch(staffFilterProvider);

  switch (filter) {
    case StaffFilter.all:
      return staffList;
    case StaffFilter.active:
      return staffList.where((s) => s.status == StaffStatus.active).toList();
    case StaffFilter.leave:
      return staffList.where((s) => s.status == StaffStatus.leave).toList();
    case StaffFilter.terminated:
      return staffList.where((s) => s.status == StaffStatus.terminated).toList();
  }
});

final staffCountsProvider = Provider<Map<StaffFilter, int>>((ref) {
  final list = ref.watch(staffListProvider);
  return {
    StaffFilter.all: list.length,
    StaffFilter.active: list.where((s) => s.status == StaffStatus.active).length,
    StaffFilter.leave: list.where((s) => s.status == StaffStatus.leave).length,
    StaffFilter.terminated:
        list.where((s) => s.status == StaffStatus.terminated).length,
  };
});

// posts provider

class BulkJobNotifier extends Notifier<List<JobPositionModel>> {
  @override
  List<JobPositionModel> build() => const [
        JobPositionModel(
          id: 'pos_1',
          workersNeeded: 1,
        ),
      ];

  void addPosition({int maxPositions = 10}) {
    if (state.length >= maxPositions) return;
    state = [
      ...state,
      JobPositionModel(id: DateTime.now().microsecondsSinceEpoch.toString()),
    ];
  }

  void removePosition(String id) {
    if (state.length <= 1) return;
    state = state.where((p) => p.id != id).toList();
  }

  void updatePosition(
    String id, {
    String? title,
    String? category,
    String? categoryId,
    String? workerType,
    int? workersNeeded,
    String? location,
    String? salary,
    String? description,
  }) {
    state = [
      for (final p in state)
        if (p.id == id)
          p.copyWith(
            title: title,
            category: category,
            categoryId: categoryId,
            workerType: workerType,
            workersNeeded: workersNeeded,
            location: location,
            salary: salary,
            description: description,
          )
        else
          p,
    ];
  }

  void enforceSingleMode() {
    if (state.isEmpty) return;
    state = [state.first.copyWith(workersNeeded: 1)];
  }

  void increment(String id) => _updateWorkers(id, 1);

  void decrement(String id) => _updateWorkers(id, -1);

  void _updateWorkers(String id, int delta) {
    state = [
      for (final p in state)
        if (p.id == id)
          p.copyWith(workersNeeded: (p.workersNeeded + delta).clamp(1, 50))
        else
          p,
    ];
  }

  void reset() {
    state = [
      JobPositionModel(
        id: 'pos_${DateTime.now().microsecondsSinceEpoch}',
        workersNeeded: 1,
      ),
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

final jobProvider = Provider<JobModel>((ref) {
  return const JobModel(
    title: '',
    salary: '',
    postedDate: '',
    location: '',
    requiredWorkers: 0,
    filledWorkers: 0,
  );
});

final applicantsProvider = Provider<List<ApplicantModel>>((ref) {
  return const [];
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

final attendanceDateProvider = Provider<String>((ref) {
  return '';
});

final attendanceProvider = Provider<List<AttendanceModel>>((ref) {
  return const [];
});

final contractsProvider = Provider<List<ContractModel>>((ref) {
  return const [];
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

final businessVerificationFilesProvider = StateProvider<Map<String, File>>(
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
    return const [];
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
