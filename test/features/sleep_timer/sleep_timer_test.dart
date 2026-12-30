import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

void main() {
  late SleepTimerCubit cubit;
  var finished = 0; // How many times the music was told to stop.

  setUp(() {
    finished = 0;
    cubit = SleepTimerCubit(onFinished: () => finished++);
  });
  tearDown(() => cubit.close());

  // The timer looks at the clock twice a second, so wait a bit longer.
  Future<void> wait() => Future.delayed(const Duration(milliseconds: 800));

  test('the timer is off at the start', () {
    expect(cubit.state.isActive, isFalse);
  });

  test('setting a time turns the timer on', () {
    final time = DateTime.now().add(const Duration(hours: 1));
    cubit.startAt(time);
    expect(cubit.state.isActive, isTrue);
    expect(cubit.state.endsAt, time);
  });

  test('when the time comes, the music is stopped once', () async {
    cubit.startAt(DateTime.now().add(const Duration(milliseconds: 100)));
    await wait();
    await wait();
    expect(finished, 1);
    expect(cubit.state.isActive, isFalse);
  });

  test('before the time, nothing happens', () async {
    cubit.startAt(DateTime.now().add(const Duration(hours: 1)));
    await wait();
    expect(finished, 0);
  });

  test('turning the timer off stops it', () async {
    cubit.startAt(DateTime.now().add(const Duration(milliseconds: 100)));
    cubit.cancel();
    await wait();
    expect(finished, 0);
    expect(cubit.state.isActive, isFalse);
  });
}
