import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// STATE = what the screen needs to know about the sleep timer.
// endsAt = the clock time the music should stop. null = not set.
class SleepTimerState extends Equatable {
  const SleepTimerState({this.endsAt});

  final DateTime? endsAt;

  // true while a stop time is set.
  bool get isActive => endsAt != null;

  @override
  List<Object?> get props => [endsAt];
}

// CUBIT = a small Bloc. It has no events. The screen calls its functions
// (startAt, cancel) directly, and the Cubit sends a new state.
class SleepTimerCubit extends Cubit<SleepTimerState> {
  // onFinished runs when the time comes. app.dart makes it pause the music.
  SleepTimerCubit({required this.onFinished}) : super(const SleepTimerState());

  final void Function() onFinished;
  Timer? _ticker;

  // Stop the music at this clock time.
  void startAt(DateTime endsAt) {
    _ticker?.cancel();
    emit(SleepTimerState(endsAt: endsAt));
    // Look at the phone clock twice a second.
    _ticker = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _checkClock(),
    );
  }

  // Turn the timer off.
  void cancel() {
    _ticker?.cancel();
    _ticker = null;
    emit(const SleepTimerState());
  }

  void _checkClock() {
    final endsAt = state.endsAt;
    if (endsAt == null) return;
    if (DateTime.now().isBefore(endsAt)) return;
    cancel();
    onFinished();
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}