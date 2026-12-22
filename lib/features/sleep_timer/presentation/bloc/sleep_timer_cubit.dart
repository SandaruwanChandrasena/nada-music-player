import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// STATE = what the screen needs to know about the sleep timer.
// endsAt = the time the music should stop. null = no timer is running.
// remaining = how much time is left.
class SleepTimerState extends Equatable {
  const SleepTimerState({this.endsAt, this.remaining = Duration.zero});

  final DateTime? endsAt;
  final Duration remaining;

  // true while a timer is running.
  bool get isActive => endsAt != null;

  @override
  List<Object?> get props => [endsAt, remaining];
}

// CUBIT = a small Bloc. It has no events. The screen calls its functions
// (start, cancel) directly, and the Cubit sends a new state.
class SleepTimerCubit extends Cubit<SleepTimerState> {
  // onFinished runs when the time is up. app.dart makes it pause the music.
  SleepTimerCubit({required this.onFinished}) : super(const SleepTimerState());

  final void Function() onFinished;
  Timer? _ticker;

  // Start (or restart) the timer, for example 15 minutes.
  void start(Duration length) {
    _ticker?.cancel();
    emit(SleepTimerState(
      endsAt: DateTime.now().add(length),
      remaining: length,
    ));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  // Turn the timer off.
  void cancel() {
    _ticker?.cancel();
    _ticker = null;
    emit(const SleepTimerState());
  }

  // Runs every second. We compare with the clock, so the time stays correct
  // even if one tick comes late.
  void _tick() {
    final endsAt = state.endsAt;
    if (endsAt == null) return;
    final left = endsAt.difference(DateTime.now());
    if (left <= Duration.zero) {
      cancel();
      onFinished();
    } else {
      emit(SleepTimerState(endsAt: endsAt, remaining: left));
    }
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}