import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:musicplayer/features/library/domain/entities/song.dart';
import 'package:musicplayer/features/player/data/nada_audio_handler.dart';
import 'package:musicplayer/features/player/presentation/bloc/player_bloc.dart';

// A fake audio player. It plays no sound.
// A song with "bad" in its link cannot be loaded.
class FakePlayer extends Fake implements ja.AudioPlayer {
  @override
  Stream<ja.PlayerState> get playerStateStream => const Stream.empty();

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Future<Duration?> setAudioSource(
    ja.AudioSource audioSource, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async {
    final link = (audioSource as ja.UriAudioSource).uri.toString();
    if (link.contains('bad')) throw Exception('cannot play');
    return null;
  }

  @override
  Future<void> play() async {}

  @override
  Future<void> stop() async {}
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
}

Song song(int id, {bool bad = false}) {
  return Song(
    id: id,
    title: 'Song $id',
    artist: 'Artist',
    album: 'Album',
    albumId: 1,
    durationMs: 1000,
    uri: 'content://songs/${bad ? 'bad' : 'good'}/$id',
    folder: 'Music',
    mimeType: 'audio/mpeg',
    dateAdded: 1,
  );
}

void main() {
  late PlayerBloc bloc;

  setUp(() => bloc = PlayerBloc(FakeHandler()));
  tearDown(() => bloc.close());

  // Sends an event and waits until the Bloc has finished.
  Future<void> send(PlayerEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('a tapped bad song is skipped', () async {
    final songs = [song(1), song(2, bad: true), song(3)];
    await send(PlayerSongSelected(songs[1], queue: songs));
    expect(bloc.state.currentSong?.id, 3);
  });

  test('next jumps over a bad song', () async {
    final songs = [song(1), song(2, bad: true), song(3)];
    await send(PlayerSongSelected(songs[0], queue: songs));
    await send(const PlayerNextRequested());
    expect(bloc.state.currentSong?.id, 3);
  });

  test('previous jumps back over a bad song', () async {
    final songs = [song(1), song(2, bad: true), song(3)];
    await send(PlayerSongSelected(songs[2], queue: songs));
    await send(const PlayerPreviousRequested());
    expect(bloc.state.currentSong?.id, 1);
  });

  test('when no song can play, nothing is current', () async {
    final songs = [song(1, bad: true), song(2, bad: true)];
    await send(PlayerSongSelected(songs[0], queue: songs));
    expect(bloc.state.currentSong, isNull);
  });
}