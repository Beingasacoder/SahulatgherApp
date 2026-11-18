import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final workerServiceProvider = Provider<WorkerService>((ref) => WorkerService());

// Workers by category
final workersByCategoryProvider = StreamProvider.family<List<WorkerModel>, String>((ref, profession) {
  return ref.read(workerServiceProvider).workersByCategory(profession);
});

// All available workers
final allWorkersProvider = StreamProvider<List<WorkerModel>>((ref) {
  return ref.read(workerServiceProvider).allAvailableWorkers();
});

// Current worker's own profile
final myWorkerProfileProvider = FutureProvider<WorkerModel?>((ref) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return null;
  return ref.read(workerServiceProvider).getWorker(user.uid);
});

class WorkerProfileState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSaved;

  const WorkerProfileState({this.isLoading = false, this.errorMessage, this.isSaved = false});
  WorkerProfileState copyWith({bool? isLoading, String? errorMessage, bool? isSaved}) =>
    WorkerProfileState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, isSaved: isSaved ?? this.isSaved);
}

class WorkerViewModel extends Notifier<WorkerProfileState> {
  @override
  WorkerProfileState build() => const WorkerProfileState();

  Future<void> saveProfile(WorkerModel worker) async {
    state = state.copyWith(isLoading: true);
    try {
      await ref.read(workerServiceProvider).saveWorkerProfile(worker);
      state = state.copyWith(isLoading: false, isSaved: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> toggleAvailability(String uid, bool isAvailable) async {
    try {
      await ref.read(workerServiceProvider).updateAvailability(uid, isAvailable);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final workerViewModelProvider = NotifierProvider<WorkerViewModel, WorkerProfileState>(WorkerViewModel.new);
