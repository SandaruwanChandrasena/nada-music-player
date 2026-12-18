import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;

import '../../../library/domain/entities/song.dart';

// EVENT = something the user did. Here: "tap this song".
sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

// A song was tapped in the list. New song = load and play it.
// The song that is already current = do nothing.
class PlayerSongSelected extends PlayerEvent {
  const PlayerSongSelected(this.song);

  final Song song;

  @override
  List<Object?> get props => [song];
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

// STATE = what the screen should show.
// currentSong = the song we are on (playing or paused).
// isPlaying = true when sound is on, false when paused or finished.
// position = how far into the song we are. duration = how long the song is.
class PlayerState extends Equatable {
  const PlayerState({
    this.currentSong,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final Song? currentSong;
  final bool isPlaying;
  final Duration position;
  final Duration duration;

  // Same state, with some values changed.
  PlayerState copyWith({
    bool? isPlaying,
    Duration? position,
    Duration? duration,
  }) {
    return PlayerState(
      currentSong: currentSong,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [currentSong, isPlaying, position, duration];
}

// BLOC = gets events, controls the audio player, sends a new state.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(const PlayerState()) {
    on<PlayerSongSelected>(_onSongSelected);
    on<PlayerPlayPauseToggled>(_onPlayPauseToggled);
    on<PlayerSeekRequested>(_onSeekRequested);
    on<_PlayerPlayingChanged>(_onPlayingChanged);
    on<_PlayerPositionChanged>(_onPositionChanged);

    // The audio player tells us when it plays, pauses or finishes.
    _subscription = _player.playerStateStream.listen((playerState) {
      final finished = playerState.processingState == ProcessingState.completed;
      if (finished) {
        // Song ended: stop and go back to the start.
        // Tap the song again and it plays from the start.
        _player.pause();
        _player.seek(Duration.zero);
      }
      add(_PlayerPlayingChanged(playerState.playing && !finished));
    });

    // The audio player also tells us how far into the song we are.
    _positionSubscription = _player.positionStream.listen(
      (position) => add(_PlayerPositionChanged(position)),
    );
  }

  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<dynamic> _subscription;
  late final StreamSubscription<Duration> _positionSubscription;

  Future<void> _onSongSelected(
    PlayerSongSelected event,
    Emitter<PlayerState> emit,
  ) async {
    // Same song: nothing to do.
    if (event.song.id == state.currentSong?.id) return;

    // New song: load it and play.
    emit(PlayerState(currentSong: event.song, duration: event.song.duration));
    try {
      final length = await _player.setAudioSource(
        AudioSource.uri(Uri.parse(event.song.uri)),
      );
      // The player knows the real length. Use it if we got one.
      if (length != null && state.currentSong?.id == event.song.id) {
        emit(state.copyWith(duration: length));
      }
      // No "await" here. play() only finishes when the song ends.
      _player.play();
    } catch (_) {
      // Song could not play. Nothing is playing now.
      if (state.currentSong?.id == event.song.id) {
        emit(const PlayerState());
      }
    }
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
    _subscription.cancel();
    _positionSubscription.cancel();
    _player.dispose();
    return super.close();
  }
}