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

// The Bloc sends this to itself when the audio player starts or stops.
class _PlayerPlayingChanged extends PlayerEvent {
  const _PlayerPlayingChanged(this.isPlaying);

  final bool isPlaying;

  @override
  List<Object?> get props => [isPlaying];
}

// STATE = what the screen should show.
// currentSong = the song we are on (playing or paused).
// isPlaying = true when sound is on, false when paused or finished.
class PlayerState extends Equatable {
  const PlayerState({this.currentSong, this.isPlaying = false});

  final Song? currentSong;
  final bool isPlaying;

  @override
  List<Object?> get props => [currentSong, isPlaying];
}

// BLOC = gets events, controls the audio player, sends a new state.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(const PlayerState()) {
    on<PlayerSongSelected>(_onSongSelected);
    on<PlayerPlayPauseToggled>(_onPlayPauseToggled);
    on<_PlayerPlayingChanged>(_onPlayingChanged);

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
  }

  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<dynamic> _subscription;

  Future<void> _onSongSelected(
    PlayerSongSelected event,
    Emitter<PlayerState> emit,
  ) async {
    // Same song: nothing to do.
    if (event.song.id == state.currentSong?.id) return;

    // New song: load it and play.
    emit(PlayerState(currentSong: event.song));
    try {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(event.song.uri)));
      // No "await" here. play() only finishes when the song ends.
      _player.play();
    } catch (_) {
      // Song could not play. Nothing is playing now.
      emit(const PlayerState());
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
    emit(
      PlayerState(currentSong: state.currentSong, isPlaying: event.isPlaying),
    );
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    _player.dispose();
    return super.close();
  }
}