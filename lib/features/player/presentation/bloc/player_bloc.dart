import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;

import '../../../library/domain/entities/song.dart';

// EVENT = something the user did. Here: "play this song".
sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlayerSongSelected extends PlayerEvent {
  const PlayerSongSelected(this.song);

  final Song song;

  @override
  List<Object?> get props => [song];
}

// STATE = what the screen should show. Here: which song is playing now.
class PlayerState extends Equatable {
  const PlayerState({this.currentSong});

  final Song? currentSong;

  @override
  List<Object?> get props => [currentSong];
}

// BLOC = gets events, plays the song, sends a new state.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(const PlayerState()) {
    on<PlayerSongSelected>(_onSongSelected);
  }

  final AudioPlayer _player = AudioPlayer();

  Future<void> _onSongSelected(
    PlayerSongSelected event,
    Emitter<PlayerState> emit,
  ) async {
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

  @override
  Future<void> close() {
    _player.dispose();
    return super.close();
  }
}