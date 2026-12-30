import 'dart:async';

import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/player/data/nada_audio_handler.dart';
import 'package:musicplayer/features/player/presentation/bloc/player_bloc.dart';

// A fake audio player. It plays no sound. It remembers what it was told.
class FakePlayer extends Fake implements ja.AudioPlayer {
  final states = StreamController<ja.PlayerState>.broadcast();
  final positions = StreamController<Duration>.broadcast();

  @override
  bool playing = false;

  Duration? lastSeek;
  double lastSpeed = 1.0;

  @override
  Stream<ja.PlayerState> get playerStateStream => states.stream;

  @override
  Stream<Duration> get positionStream => positions.stream;

  @override
  Future<Duration?> setAudioSource(
    ja.AudioSource audioSource, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async =>
      null;

  @override
  Future<void> play() async => playing = true;

  @override
  Future<void> pause() async => playing = false;

  @override
  Future<void> stop() async => playing = false;

  @override
  Future<void> seek(Duration? position, {int? index}) async =>
      lastSeek = position;

  @override
  Future<void> setSpeed(double speed) async => lastSpeed = speed;
}

// A fake handler, so no notification is needed.
class FakeHandler extends Fake implements NadaAudioHandler {
  @override
  final FakePlayer player = FakePlayer();

  @override
  void Function()? onSkipToNext;

  @override
  void Function()? onSkipToPrevious;

  @override
  void showSong(MediaItem song) {}

  @override
  Future<void> stop() async => player.stop();
}

Song song(int id) {
  return Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: 'Album',
    albumId: 1,
    durationMs: 60000,
    uri: 'content://songs/$id',
    folder: 'Music',
    mimeType: 'audio/mpeg',
    dateAdded: 1,
  );
}

void main() {
  final songs = [song(1), song(2), song(3)];
  late FakeHandler handler;
  late PlayerBloc bloc;

  setUp(() {
    handler = FakeHandler();
    bloc = PlayerBloc(handler);
  });
  tearDown(() => bloc.close());

  // Sends an event and waits until the Bloc has finished.
  Future<void> send(PlayerEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  // Taps the song with this place in the list (0 = first).
  Future<void> tap(int index) =>
      send(PlayerSongSelected(songs[index], queue: songs));

  // The audio player says the song reached its end.
  Future<void> endSong() async {
    handler.player.states
        .add(ja.PlayerState(true, ja.ProcessingState.completed));
    await pumpEventQueue();
  }

  int? current() => bloc.state.currentSong?.id;

  List<int> queueIds() => bloc.state.queue.map((s) => s.id).toList();

  test('tapping a song plays it', () async {
    await tap(1);
    expect(current(), 2);
    expect(handler.player.playing, isTrue);
  });

  test('next plays the next song', () async {
    await tap(0);
    await send(const PlayerNextRequested());
    expect(current(), 2);
  });

  test('next on the last song does nothing', () async {
    await tap(2);
    await send(const PlayerNextRequested());
    expect(current(), 3);
  });

  test('next on the last song goes to the first with repeat all', () async {
    await tap(2);
    await send(const PlayerRepeatToggled());
    await send(const PlayerNextRequested());
    expect(current(), 1);
  });

  test('previous goes back one song', () async {
    await tap(1);
    await send(const PlayerPreviousRequested());
    expect(current(), 1);
  });

  test('previous after 3 seconds restarts the song', () async {
    await tap(1);
    handler.player.positions.add(const Duration(seconds: 5));
    await pumpEventQueue();
    await send(const PlayerPreviousRequested());
    expect(current(), 2);
    expect(handler.player.lastSeek, Duration.zero);
  });

  test('play and pause button pauses, then plays again', () async {
    await tap(0);
    await send(const PlayerPlayPauseToggled());
    expect(handler.player.playing, isFalse);
    await send(const PlayerPlayPauseToggled());
    expect(handler.player.playing, isTrue);
  });

  test('repeat button goes off, all, one, off', () async {
    expect(bloc.state.repeatMode, PlayerRepeatMode.off);
    await send(const PlayerRepeatToggled());
    expect(bloc.state.repeatMode, PlayerRepeatMode.all);
    await send(const PlayerRepeatToggled());
    expect(bloc.state.repeatMode, PlayerRepeatMode.one);
    await send(const PlayerRepeatToggled());
    expect(bloc.state.repeatMode, PlayerRepeatMode.off);
  });

  test('shuffle keeps the current song first', () async {
    await tap(1);
    await send(const PlayerShuffleToggled());
    expect(queueIds().first, 2);
    expect(queueIds()..sort(), [1, 2, 3]);
  });

  test('shuffle off brings the list order back', () async {
    await tap(1);
    await send(const PlayerShuffleToggled());
    await send(const PlayerShuffleToggled());
    expect(queueIds(), [1, 2, 3]);
  });

  test('play all starts with the first song', () async {
    await send(PlayerQueueStarted(songs));
    expect(current(), 1);
    expect(bloc.state.isShuffleOn, isFalse);
  });

  test('the shuffle button on Home turns shuffle on', () async {
    await send(PlayerQueueStarted(songs, shuffle: true));
    expect(bloc.state.isShuffleOn, isTrue);
    expect(current(), queueIds().first);
  });

  test('when a song ends, the next one plays', () async {
    await tap(0);
    await endSong();
    expect(current(), 2);
  });

  test('repeat one plays the same song again', () async {
    await tap(0);
    await send(const PlayerRepeatToggled());
    await send(const PlayerRepeatToggled());
    await endSong();
    expect(current(), 1);
  });

  test('the last song ending pauses at the start', () async {
    await tap(2);
    await endSong();
    expect(current(), 3);
    expect(handler.player.playing, isFalse);
    expect(handler.player.lastSeek, Duration.zero);
  });

  test('stop clears the current song', () async {
    await tap(0);
    await send(const PlayerStopRequested());
    expect(current(), isNull);
  });

  test('speed is sent to the player and kept', () async {
    await tap(0);
    await send(const PlayerSpeedChanged(1.5));
    await send(const PlayerNextRequested());
    expect(handler.player.lastSpeed, 1.5);
    expect(bloc.state.speed, 1.5);
  });
}
