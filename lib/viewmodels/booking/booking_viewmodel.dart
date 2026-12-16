import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/notification_service.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

// Provider for BookingService
final bookingServiceProvider =
    Provider<BookingService>((ref) => BookingService());
final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

// Stream of client's bookings
final clientBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(bookingServiceProvider).clientBookings(user.uid);
});

// Stream of worker's bookings
final workerBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(bookingServiceProvider).workerBookings(user.uid);
});

// Booking ViewModel state
class BookingState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final String? lastCreatedBookingId;

  const BookingState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.lastCreatedBookingId,
  });

  BookingState copyWith(
      {bool? isLoading,
      String? errorMessage,
      String? successMessage,
      String? lastCreatedBookingId}) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      lastCreatedBookingId: lastCreatedBookingId ?? this.lastCreatedBookingId,
    );
  }
}

class BookingViewModel extends Notifier<BookingState> {
  @override
  BookingState build() => const BookingState();

  Future<String?> createBooking({
    required String service,
    required String address,
    required String date,
    required String time,
    double amount = 0,
    String? clientName,
    String? workerName,
    String? workerId,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) throw Exception('Not logged in');

      final booking = BookingModel(
        id: '',
        clientId: user.uid,
        workerId: workerId,
        service: service,
        address: address,
        date: date,
        time: time,
        amount: amount,
        clientName: clientName,
        workerName: workerName,
        notes: notes,
      );

      final id = await ref.read(bookingServiceProvider).createBooking(booking);
      state = state.copyWith(
          isLoading: false,
          successMessage: 'Booking created!',
          lastCreatedBookingId: id);
      return id;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> cancelBooking(String bookingId, String? workerId) async {
    state = state.copyWith(isLoading: true);
    try {
      await ref
          .read(bookingServiceProvider)
          .updateStatus(bookingId, BookingStatus.cancelled);
      state =
          state.copyWith(isLoading: false, successMessage: 'Booking cancelled');
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> completeBooking(String bookingId) async {
    state = state.copyWith(isLoading: true);
    try {
      await ref
          .read(bookingServiceProvider)
          .updateStatus(bookingId, BookingStatus.completed);
      state = state.copyWith(
          isLoading: false, successMessage: 'Booking completed!');
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final bookingViewModelProvider =
    NotifierProvider<BookingViewModel, BookingState>(BookingViewModel.new);
