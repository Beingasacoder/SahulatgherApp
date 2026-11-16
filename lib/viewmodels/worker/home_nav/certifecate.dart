import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/worker/onboarding/certifecate.dart';
import 'package:sahulatgher/models/worker/onboarding/step2.dart';
import 'package:sahulatgher/models/worker/onboarding/step3.dart';
import 'package:sahulatgher/models/worker/onboarding/step4.dart';

class WorkerCertificateNotifier extends Notifier<List<WorkerCertificateModel>> {
  @override
  List<WorkerCertificateModel> build() {
    return List<WorkerCertificateModel>.from(workerCertificates);
  }

  void uploadCertificate(int index, String filePath) {
    if (index < 0 || index >= state.length) return;
    final item = state[index];
    final fileName = filePath.split(RegExp(r'[\\/]')).last;
    final updated = item.copyWith(
      filePath: filePath,
      subtitle: fileName,
      isVerified: true,
    );
    final newList = List<WorkerCertificateModel>.from(state);
    newList[index] = updated;
    state = newList;
  }
}

final workerCertificateProvider =
    NotifierProvider<WorkerCertificateNotifier, List<WorkerCertificateModel>>(
      WorkerCertificateNotifier.new,
    );

// onbording step 1

class WorkerCategoryNotifier extends Notifier<String> {
  @override
  String build() {
    return 'Electrician';
  }

  void selectCategory(String category) {
    state = category;
  }
}

final workerCategoryProvider = NotifierProvider<WorkerCategoryNotifier, String>(
  WorkerCategoryNotifier.new,
);

// onbording step 2

class WorkerProfileNotifier extends Notifier<WorkerProfileModel> {
  @override
  WorkerProfileModel build() {
    return WorkerProfileModel.initial();
  }

  void updateName(String value) {
    state = state.copyWith(name: value);
  }

  void updateExperience(String value) {
    state = state.copyWith(experience: value);
  }

  void updateAbout(String value) {
    state = state.copyWith(about: value);
  }

  void updateWorkArea(String value) {
    state = state.copyWith(workArea: value);
  }
}

final workerProfileProvider =
    NotifierProvider<WorkerProfileNotifier, WorkerProfileModel>(
      WorkerProfileNotifier.new,
    );

//step 3 provider

class WorkerWorkSampleNotifier extends Notifier<List<WorkerWorkSampleModel>> {
  @override
  List<WorkerWorkSampleModel> build() {
    return List.unmodifiable(initialWorkSamples);
  }

  void removeSample(String id) {
    state = state.where((sample) => sample.id != id).toList();
  }

  void addSample(String imagePath) {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    state = [
      ...state,
      WorkerWorkSampleModel(
        id: newId,
        imagePath: imagePath,
        icon: Icons.photo,
        backgroundColor: Colors.transparent,
        iconColor: Colors.white,
      ),
    ];
  }

  void resetSamples() {
    state = List.unmodifiable(initialWorkSamples);
  }
}

final workerWorkSampleProvider =
    NotifierProvider<WorkerWorkSampleNotifier, List<WorkerWorkSampleModel>>(
      WorkerWorkSampleNotifier.new,
    );

// step 4 provider

final workerReviewProvider = Provider<WorkerOnboardingReviewModel>((ref) {
  final category = ref.watch(workerCategoryProvider);
  final profile = ref.watch(workerProfileProvider);
  final samples = ref.watch(workerWorkSampleProvider);

  return WorkerOnboardingReviewModel(
    name: profile.name,
    category: category,
    experience: profile.experience,
    workArea: profile.workArea,
    about: profile.about,
    photos: samples.map((sample) {
      return WorkerReviewPhoto(
        icon: sample.icon,
        backgroundColor: sample.backgroundColor,
        iconColor: sample.iconColor,
      );
    }).toList(),
  );
});
