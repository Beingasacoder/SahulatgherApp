import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookingChangeState {
  final bool cancelSelected;
  final int selectedReason;
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;

  const BookingChangeState({
    this.cancelSelected = true,
    this.selectedReason = 0,
    this.selectedDate,
    this.selectedTime,
  });

  BookingChangeState copyWith({
    bool? cancelSelected,
    int? selectedReason,
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
  }) {
    return BookingChangeState(
      cancelSelected: cancelSelected ?? this.cancelSelected,
      selectedReason: selectedReason ?? this.selectedReason,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
    );
  }
}

class BookingChangeNotifier extends Notifier<BookingChangeState> {
  @override
  BookingChangeState build() {
    return const BookingChangeState();
  }

  void changeMode(bool cancel) {
    state = state.copyWith(cancelSelected: cancel);
  }

  void selectReason(int index) {
    state = state.copyWith(selectedReason: index);
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void selectTime(TimeOfDay time) {
    state = state.copyWith(selectedTime: time);
  }
}

final bookingChangeProvider =
    NotifierProvider<BookingChangeNotifier, BookingChangeState>(
      BookingChangeNotifier.new,
    );
