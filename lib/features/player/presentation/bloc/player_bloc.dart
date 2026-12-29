import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;

import '../../../library/domain/entities/song.dart';
import '../../data/nada_audio_handler.dart';

// EVENT = something the user did. Here: "tap this song".
sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

// A song was tapped in the list. New song = load and play it.
// The song that is already current = do nothing.
// queue = the list the song was tapped in. It plays one by one.
class PlayerSongSelected extends PlayerEvent {
  const PlayerSongSelected(this.song, {this.queue = const []});

  final Song song;
  final List<Song> queue;

  @override
  List<Object?> get props => [song, queue];
}

// The play / pause button was pressed on the Now Playing screen.
class PlayerPlayPauseToggled extends PlayerEvent {
  const PlayerPlayPauseToggled();
}

// The seek bar was moved. Jump to this time in the song.
class PlayerSeekRequested extends PlayerEvent {
  const PlayerSeekRequested(this.position);

  final Duration position;

  @override
  List<Object?> get props => [position];
}

// The next button was pressed. Play the next song in the queue.
class PlayerNextRequested extends PlayerEvent {
  const PlayerNextRequested();
}

// The previous button was pressed.
// After 3 seconds of play: start this song again. Before that: go back one song.
class PlayerPreviousRequested extends PlayerEvent {
  const PlayerPreviousRequested();
}

// The shuffle button was pressed. On = random order. Off = list order.
class PlayerShuffleToggled extends PlayerEvent {
  const PlayerShuffleToggled();
}

// The repeat button was pressed. It goes: off, then all, then one, then off.
class PlayerRepeatToggled extends PlayerEvent {
  const PlayerRepeatToggled();
}

// Home buttons. Start playing a whole list from the beginning.
// shuffle = false: "Play all" (list order, first song first).
// shuffle = true: "Shuffle" (random song first, random order, shuffle turns on).
class PlayerQueueStarted extends PlayerEvent {
  const PlayerQueueStarted(this.songs, {this.shuffle = false});

  final List<Song> songs;
  final bool shuffle;

  @override
  List<Object?> get props => [songs, shuffle];
}

// Stop the music and clear the player. Used when the playing song's folder
// is unticked in Settings.
class PlayerStopRequested extends PlayerEvent {
  const PlayerStopRequested();
}

// A speed was picked on Now Playing. 1.0 = normal.
class PlayerSpeedChanged extends PlayerEvent {
  const PlayerSpeedChanged(this.speed);

  final double speed;

  @override
  List<Object?> get props => [speed];
}

// The Bloc sends this to itself when the audio player starts or stops.
class _PlayerPlayingChanged extends PlayerEvent {
  const _PlayerPlayingChanged(this.isPlaying);

  final bool isPlaying;

  @override
  List<Object?> get props => [isPlaying];
}

// The Bloc sends this to itself many times a second while a song plays.
class _PlayerPositionChanged extends PlayerEvent {
  const _PlayerPositionChanged(this.position);

  final Duration position;

  @override
  List<Object?> get props => [position];
}

// The Bloc sends this to itself when a song reaches its end.
class _PlayerSongFinished extends PlayerEvent {
  const _PlayerSongFinished();
}

// Repeat modes. off = stop at the end of the list.
// all = start the list again. one = play the same song again.
enum PlayerRepeatMode { off, all, one }

// STATE = what the screen should show.
// currentSong = the song we are on (playing or paused).
// queue = the songs that play one after another (random order if shuffle is on).
// isShuffleOn = true when shuffle is on.
// repeatMode = what happens at the end of a song or the list.
// isPlaying = true when sound is on, false when paused or finished.
// speed = how fast the song plays (1.0 = normal).
// position = how far into the song we are. duration = how long the song is.
class PlayerState extends Equatable {
  const PlayerState({
    this.currentSong,
    this.queue = const [],
    this.isShuffleOn = false,
    this.repeatMode = PlayerRepeatMode.off,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
  });

  final Song? currentSong;
  final List<Song> queue;
  final bool isShuffleOn;
  final PlayerRepeatMode repeatMode;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double speed;

  // Is there a song after this one in the queue?
  bool get hasNext {
    final current = currentSong;
    if (current == null) return false;
    // Repeat all: after the last song comes the first one.
    if (repeatMode == PlayerRepeatMode.all) return queue.isNotEmpty;
    final index = queue.indexWhere((s) => s.id == current.id);
    return index != -1 && index + 1 < queue.length;
  }

  // Same state, with some values changed.
  PlayerState copyWith({
    List<Song>? queue,
    bool? isShuffleOn,
    PlayerRepeatMode? repeatMode,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    double? speed,
  }) {
    return PlayerState(
      currentSong: currentSong,
      queue: queue ?? this.queue,
      isShuffleOn: isShuffleOn ?? this.isShuffleOn,
      repeatMode: repeatMode ?? this.repeatMode,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
    );
  }

  @override
  List<Object?> get props =>
      [currentSong, queue, isShuffleOn, repeatMode, isPlaying, position, duration, speed];
}

// BLOC = gets events, controls the audio player, sends a new state.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc(this._handler) : super(const PlayerState()) {
    on<PlayerSongSelected>(_onSongSelected);
    on<PlayerPlayPauseToggled>(_onPlayPauseToggled);
    on<PlayerSeekRequested>(_onSeekRequested);
    on<PlayerNextRequested>(_onNextRequested);
    on<PlayerShuffleToggled>(_onShuffleToggled);
    on<PlayerQueueStarted>(_onQueueStarted);
    on<PlayerRepeatToggled>(_onRepeatToggled);
    on<PlayerPreviousRequested>(_onPreviousRequested);
    on<PlayerStopRequested>(_onStopRequested);
    on<PlayerSpeedChanged>(_onSpeedChanged);
    on<_PlayerPlayingChanged>(_onPlayingChanged);
    on<_PlayerPositionChanged>(_onPositionChanged);
    on<_PlayerSongFinished>(_onSongFinished);

    // The notification's next and previous buttons act like the app's buttons.
    _handler.onSkipToNext = () => add(const PlayerNextRequested());
    _handler.onSkipToPrevious = () => add(const PlayerPreviousRequested());

    // The audio player tells us when it plays, pauses or finishes.
    _subscription = _player.playerStateStream.listen((playerState) {
      final finished = playerState.processingState == ProcessingState.completed;
      // Tell the Bloc only once per song end.
      if (finished && !_endHandled) {
        _endHandled = true;
        add(const _PlayerSongFinished());
      } else if (!finished) {
        _endHandled = false;
      }
      add(_PlayerPlayingChanged(playerState.playing && !finished));
    });

    // The audio player also tells us how far into the song we are.
    _positionSubscription = _player.positionStream.listen(
      (position) => add(_PlayerPositionChanged(position)),
    );
  }

  // The audio handler owns the player. It also shows the notification.
  final NadaAudioHandler _handler;
  AudioPlayer get _player => _handler.player;
  late final StreamSubscription<dynamic> _subscription;
  late final StreamSubscription<Duration> _positionSubscription;
  bool _endHandled = false;

  // The list in its normal order. Shuffle off brings this order back.
  List<Song> _originalQueue = const [];

  Future<void> _onSongSelected(
    PlayerSongSelected event,
    Emitter<PlayerState> emit,
  ) async {
    // Same song: nothing to do.
    if (event.song.id == state.currentSong?.id) return;

    // No list given: the queue is just this song.
    final queue = event.queue.isEmpty ? [event.song] : event.queue;
    _originalQueue = queue;
    // Shuffle is on: the tapped song plays first, the rest in random order.
    final playQueue =
        state.isShuffleOn ? _shuffled(queue, event.song) : queue;
    await _loadAndPlay(event.song, playQueue, emit);
  }

  // "Play all" or "Shuffle" from Home. Always starts, even if the song is
  // already the current one.
  Future<void> _onQueueStarted(
    PlayerQueueStarted event,
    Emitter<PlayerState> emit,
  ) async {
    if (event.songs.isEmpty) return;
    _originalQueue = event.songs;
    emit(state.copyWith(isShuffleOn: event.shuffle));

    final first = event.shuffle
        ? event.songs[Random().nextInt(event.songs.length)]
        : event.songs.first;
    final queue = event.shuffle ? _shuffled(event.songs, first) : event.songs;
    await _loadAndPlay(first, queue, emit);
  }

  // Loads one song, then plays it. Used for a tap and for "next song".
  // A song that cannot play is skipped. step: 1 = go forward, -1 = go back.
  Future<void> _loadAndPlay(
    Song song,
    List<Song> queue,
    Emitter<PlayerState> emit, {
    int step = 1,
  }) async {
    final failed = <Object>{}; // Songs that could not play this time.
    var direction = step;
    Song? candidate = song;

    while (candidate != null) {
      final trying = candidate;
      emit(PlayerState(
        currentSong: trying,
        queue: queue,
        isShuffleOn: state.isShuffleOn,
        repeatMode: state.repeatMode,
        duration: trying.duration,
        speed: state.speed,
      ));
      // Tell the notification which song this is.
      _handler.showSong(MediaItem(
        id: trying.uri,
        title: trying.title,
        artist: trying.artist,
        album: trying.album,
        duration: trying.duration,
      ));
      try {
        final length = await _player.setAudioSource(
          AudioSource.uri(Uri.parse(trying.uri)),
        );
        // The player knows the real length. Use it if we got one.
        if (length != null && state.currentSong?.id == trying.id) {
          emit(state.copyWith(duration: length));
        }
        // No "await" here. play() only finishes when the song ends.
        _player.play();
        return;
      } catch (_) {
        // The user picked another song while this one was loading.
        if (state.currentSong?.id != trying.id) return;
        failed.add(trying.id);
        candidate = _nextToTry(queue, trying, direction, failed);
        // Nothing good before it: look after it.
        if (candidate == null && direction < 0) {
          direction = 1;
          candidate = _nextToTry(queue, trying, direction, failed);
        }
      }
    }

    // No song could play.
    emit(PlayerState(
      isShuffleOn: state.isShuffleOn,
      repeatMode: state.repeatMode,
      speed: state.speed,
    ));
    await _player.stop();
  }

  // The closest song in this direction that has not failed. null = none.
  Song? _nextToTry(
    List<Song> queue,
    Song from,
    int direction,
    Set<Object> failed,
  ) {
    final start = queue.indexWhere((s) => s.id == from.id);
    if (start == -1) return null;
    for (var i = 1; i < queue.length; i++) {
      var index = start + direction * i;
      if (index < 0 || index >= queue.length) {
        // Only repeat all goes round to the other end.
        if (state.repeatMode != PlayerRepeatMode.all) return null;
        index %= queue.length;
      }
      if (!failed.contains(queue[index].id)) return queue[index];
    }
    return null;
  }

  void _onRepeatToggled(
    PlayerRepeatToggled event,
    Emitter<PlayerState> emit,
  ) {
    final next = switch (state.repeatMode) {
      PlayerRepeatMode.off => PlayerRepeatMode.all,
      PlayerRepeatMode.all => PlayerRepeatMode.one,
      PlayerRepeatMode.one => PlayerRepeatMode.off,
    };
    emit(state.copyWith(repeatMode: next));
  }

  // A random order. The current song stays first.
  List<Song> _shuffled(List<Song> songs, Song first) {
    final rest = songs.where((s) => s.id != first.id).toList()..shuffle();
    return [first, ...rest];
  }

  void _onShuffleToggled(
    PlayerShuffleToggled event,
    Emitter<PlayerState> emit,
  ) {
    final current = state.currentSong;
    if (current == null) return;
    final turnOn = !state.isShuffleOn;
    emit(state.copyWith(
      isShuffleOn: turnOn,
      queue: turnOn ? _shuffled(_originalQueue, current) : _originalQueue,
    ));
  }

  // A song ended. Play the next one in the queue.
  // Last song: stop and go back to the start.
  Future<void> _onSongFinished(
    _PlayerSongFinished event,
    Emitter<PlayerState> emit,
  ) async {
    final current = state.currentSong;
    if (current == null) return;

    // Repeat one: play the same song again.
    if (state.repeatMode == PlayerRepeatMode.one) {
      await _loadAndPlay(current, state.queue, emit);
      return;
    }

    final index = state.queue.indexWhere((s) => s.id == current.id);
    final hasNext = index != -1 && index + 1 < state.queue.length;
    if (hasNext) {
      await _loadAndPlay(state.queue[index + 1], state.queue, emit);
    } else if (state.repeatMode == PlayerRepeatMode.all && state.queue.isNotEmpty) {
      // Repeat all: end of the list, start again from the first song.
      await _loadAndPlay(state.queue.first, state.queue, emit);
    } else {
      _player.pause();
      _player.seek(Duration.zero);
    }
  }

  // The song at this place in the queue: +1 = next, -1 = previous.
  // Returns null when there is none.
  Song? _songAt(int offset) {
    final current = state.currentSong;
    if (current == null) return null;
    final index = state.queue.indexWhere((s) => s.id == current.id);
    final target = index + offset;
    if (index == -1 || target < 0 || target >= state.queue.length) return null;
    return state.queue[target];
  }

  Future<void> _onNextRequested(
    PlayerNextRequested event,
    Emitter<PlayerState> emit,
  ) async {
    var next = _songAt(1);
    // Repeat all: after the last song, go to the first one.
    if (next == null &&
        state.currentSong != null &&
        state.repeatMode == PlayerRepeatMode.all &&
        state.queue.isNotEmpty) {
      next = state.queue.first;
    }
    if (next == null) return;
    await _loadAndPlay(next, state.queue, emit);
  }

  Future<void> _onPreviousRequested(
    PlayerPreviousRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.currentSong == null) return;
    final previous = _songAt(-1);
    final playedLong = state.position > const Duration(seconds: 3);
    if (previous == null || playedLong) {
      // Start this song again.
      _player.seek(Duration.zero);
      emit(state.copyWith(position: Duration.zero));
      return;
    }
    await _loadAndPlay(previous, state.queue, emit, step: -1);
  }

  // Stop the music. Nothing is the current song now, so the mini player hides
  // and the notification goes away. Shuffle and repeat keep their setting.
  Future<void> _onStopRequested(
    PlayerStopRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.currentSong == null) return;
    await _handler.stop();
    emit(PlayerState(
      isShuffleOn: state.isShuffleOn,
      repeatMode: state.repeatMode,
      speed: state.speed,
    ));
  }

  // Faster or slower. The player keeps the voice natural,
  // and keeps this speed for the next songs too.
  void _onSpeedChanged(
    PlayerSpeedChanged event,
    Emitter<PlayerState> emit,
  ) {
    _player.setSpeed(event.speed);
    emit(state.copyWith(speed: event.speed));
  }

  void _onPlayPauseToggled(
    PlayerPlayPauseToggled event,
    Emitter<PlayerState> emit,
  ) {
    if (state.currentSong == null) return;
    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void _onPlayingChanged(
    _PlayerPlayingChanged event,
    Emitter<PlayerState> emit,
  ) {
    emit(state.copyWith(isPlaying: event.isPlaying));
  }

  void _onPositionChanged(
    _PlayerPositionChanged event,
    Emitter<PlayerState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  void _onSeekRequested(
    PlayerSeekRequested event,
    Emitter<PlayerState> emit,
  ) {
    if (state.currentSong == null) return;
    _player.seek(event.position);
    emit(state.copyWith(position: event.position));
  }

  @override
  Future<void> close() {
    _handler.onSkipToNext = null;
    _handler.onSkipToPrevious = null;
    _subscription.cancel();
    _positionSubscription.cancel();
    return super.close();
  }
}