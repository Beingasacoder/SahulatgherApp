import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/language.dart';
import 'package:sahulatgher/models/post_model.dart';
import 'package:sahulatgher/views/client/home/show_filter.dart';

final splashprovider = FutureProvider<bool>((Ref ref) async {
  await Future.delayed(const Duration(seconds: 3));
  return false;
});

// onbording provider

final onboardingProvider = NotifierProvider<OnboardingNotifier, int>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void updatePage(int index) {
    state = index;
  }
}

// OTP Provider

final otpProvider = NotifierProvider<OtpNotifier, List<String>>(
  OtpNotifier.new,
);

class OtpNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ['', '', '', '', '', ''];

  void updateDigit(int index, String value) {
    final updatedOtp = List<String>.from(state);
    updatedOtp[index] = value;
    state = updatedOtp;
  }
}
// Role Selection Provider

final roleSelectionProvider = NotifierProvider<RoleSelectionNotifier, int>(
  RoleSelectionNotifier.new,
);

class RoleSelectionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void selectRole(int index) {
    state = index;
  }
}

//Language Provider

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.english;

  void selectLanguage(AppLanguage language) {
    state = language;
  }
}

// Bottomnavbar provider

final bottomNavProvider = NotifierProvider<BottomNavNotifier, int>(
  BottomNavNotifier.new,
);

class BottomNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void changeTab(int index) {
    state = index;
  }
}

// post provider

final jobPostProvider = NotifierProvider<JobPostNotifier, JobPostModel>(
  JobPostNotifier.new,
);

class JobPostNotifier extends Notifier<JobPostModel> {
  @override
  JobPostModel build() {
    return const JobPostModel();
  }

  void selectCategory(String category) {
    state = state.copyWith(category: category);
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  void updateBudget(String budget) {
    state = state.copyWith(budget: budget);
  }

  void resetForm() {
    state = const JobPostModel();
  }
}

// Surch filter

class SearchFilterNotifier extends Notifier<SearchFilters> {
  @override
  SearchFilters build() {
    return SearchFilters.none;
  }

  void updateFilters(SearchFilters filters) {
    state = filters;
  }

  void resetFilters() {
    state = SearchFilters.none;
  }
}

final searchFilterProvider =
    NotifierProvider<SearchFilterNotifier, SearchFilters>(
  SearchFilterNotifier.new,
);

// Client rating

final reviewProvider = NotifierProvider<ReviewNotifier, int>(
  ReviewNotifier.new,
);

class ReviewNotifier extends Notifier<int> {
  @override
  int build() => 4;

  void updateRating(int rating) {
    state = rating;
  }

  void resetRating() {
    state = 0;
  }
}

// My booking provider

final businessBookingTabProvider = StateProvider<int>((ref) => 0);
