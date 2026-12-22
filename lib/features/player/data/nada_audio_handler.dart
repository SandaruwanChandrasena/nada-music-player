import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

// The audio handler. It owns the audio player and talks to Android.
// Android shows the notification from what this class tells it.
// The Bloc uses [player] to play songs and calls [showSong] to say which song it is.
class NadaAudioHandler extends BaseAudioHandler with SeekHandler {
  NadaAudioHandler() {
    // Every time the player changes, tell Android (so the notification updates).
    _player.playbackEventStream.listen((_) {
      playbackState.add(_buildState());
    });
  }

  final AudioPlayer _player = AudioPlayer();

  // The Bloc sets these. They run when the notification's next or previous is tapped.
  void Function()? onSkipToNext;
  void Function()? onSkipToPrevious;

  // The Bloc plays songs with this player.
  AudioPlayer get player => _player;

  // The current song, without the sleep timer text.
  MediaItem? _song;
  // When the sleep timer will stop the music. null = timer off.
  DateTime? _stopsAt;

  // Show this song in the notification.
  void showSong(MediaItem song) {
    _song = song;
    _updateNotificationText();
  }

  // Show or remove "Stops 10:30 PM" in the notification.
  void showStopTime(DateTime? stopsAt) {
    _stopsAt = stopsAt;
    _updateNotificationText();
  }

  void _updateNotificationText() {
    final song = _song;
    if (song == null) return; // No song yet, so no notification.
    final stopsAt = _stopsAt;
    mediaItem.add(
      stopsAt == null
          ? song
          : song.copyWith(
              artist: '${song.artist} · Stops ${_clock(stopsAt)}',
            ),
    );
  }

  // 22:30 -> "10:30 PM".
  String _clock(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  PlaybackState _buildState() {
    return PlaybackState(
      // Notification buttons: previous, play / pause, next.
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: const [0, 1, 2],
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

  // Next and previous: the Bloc owns the queue, so we pass the tap to the Bloc.
  @override
  Future<void> skipToNext() async => onSkipToNext?.call();

  @override
  Future<void> skipToPrevious() async => onSkipToPrevious?.call();

  // Called when the notification is swiped away.
  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}