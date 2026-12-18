import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

// The audio handler. It owns the audio player and talks to Android.
// Android shows the notification from what this class tells it.
// The Bloc uses [player] to play songs and sets [mediaItem] to say which song it is.
class NadaAudioHandler extends BaseAudioHandler with SeekHandler {
  NadaAudioHandler() {
    // Every time the player changes, tell Android (so the notification updates).
    _player.playbackEventStream.listen((_) {
      playbackState.add(_buildState());
    });
  }

  final AudioPlayer _player = AudioPlayer();

  // The Bloc plays songs with this player.
  AudioPlayer get player => _player;

  PlaybackState _buildState() {
    return PlaybackState(
      // Notification buttons. Now only play / pause (next and previous: Part 4D).
      controls: [
        if (_player.playing) MediaControl.pause else MediaControl.play,
      ],
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    );
  }

  // Called when the notification (or a headphone button) says play, pause or seek.
  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  // Called when the notification is swiped away.
  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}