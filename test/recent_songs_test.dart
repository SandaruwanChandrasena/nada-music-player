import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/features/home/data/recent_songs_storage.dart';
import 'package:musicplayer/features/home/presentation/bloc/recent_songs_cubit.dart';
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/player/presentation/bloc/player_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A player state with this song.
PlayerState playing(int id, {bool isPlaying = true}) {
  return PlayerState(
    isPlaying: isPlaying,
    currentSong: Song(
      id: id,
      title: 'Song $id',
      artist: 'Artist',
      album: 'Album',
      albumId: 1,
      durationMs: 1000,
      uri: 'content://songs/$id',
      folder: 'Music',
      mimeType: 'audio/mpeg',
      dateAdded: 1,
    ),
  );
}

void main() {
  late StreamController<PlayerState> player;
  late RecentSongsCubit cubit;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    player = StreamController<PlayerState>.broadcast();
    cubit = RecentSongsCubit(RecentSongsStorage(), player.stream);
  });
  tearDown(() async {
    await cubit.close();
    await player.close();
  });

  Future<void> send(PlayerState state) async {
    player.add(state);
    await pumpEventQueue();
  }

  test('the newest song is first, with no doubles', () async {
    await send(playing(1));
    await send(playing(2));
    await send(playing(1));
    expect(cubit.state, [1, 2]);
  });

  test('a song that is not playing is not saved', () async {
    await send(playing(1, isPlaying: false));
    expect(cubit.state, []);
  });

  test('keeps only 10 songs', () async {
    for (var id = 1; id <= 12; id++) {
      await send(playing(id));
    }
    expect(cubit.state, [12, 11, 10, 9, 8, 7, 6, 5, 4, 3]);
  });

  test('the list is saved', () async {
    await send(playing(5));
    expect(await RecentSongsStorage().load(), [5]);
  });
}
