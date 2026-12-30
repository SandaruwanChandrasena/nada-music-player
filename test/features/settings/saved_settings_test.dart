import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/library/presentation/bloc/song_sort_cubit.dart';
import 'package:musicplayer/features/settings/presentation/bloc/animation_cubit.dart';
import 'package:musicplayer/features/settings/presentation/bloc/vibration_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The choices must still be there after the app is closed and opened.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('vibration is on at first, and off is saved', () async {
    final first = VibrationCubit();
    await pumpEventQueue();
    expect(first.state, isTrue);
    await first.setOn(false);

    final again = VibrationCubit();
    await pumpEventQueue();
    expect(again.state, isFalse);
    await first.close();
    await again.close();
  });

  test('animations are on at first, and off is saved', () async {
    final first = AnimationCubit();
    await pumpEventQueue();
    expect(first.state, isTrue);
    await first.setOn(false);

    final again = AnimationCubit();
    await pumpEventQueue();
    expect(again.state, isFalse);
    await first.close();
    await again.close();
  });

  test('the song sort is saved', () async {
    final first = SongSortCubit();
    await pumpEventQueue();
    await first.change(by: SongSortBy.duration, reversed: true);

    final again = SongSortCubit();
    await pumpEventQueue();
    expect(again.state,
        const SongSort(by: SongSortBy.duration, reversed: true));
    await first.close();
    await again.close();
  });
}
