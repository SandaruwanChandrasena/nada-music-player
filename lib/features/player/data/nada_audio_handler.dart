import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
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
    // A new speed also updates the notification's song bar.
    _player.speedStream.listen((_) {
      playbackState.add(_buildState());
    });
    _loadCover();
  }

  // The X button in the notification. Its picture is res/drawable/ic_close.xml.
  static const MediaControl _close = MediaControl(
    androidIcon: 'drawable/ic_close',
    label: 'Close',
    action: MediaAction.stop,
  );

  // The "+15" button. Only shown while the sleep timer is on.
  // Android 11 shows only standard actions, so we use "fast forward" for it.
  static const MediaControl _add15 = MediaControl(
    androidIcon: 'drawable/ic_plus15',
    label: 'Add 15 minutes',
    action: MediaAction.fastForward,
  );

  final AudioPlayer _player = AudioPlayer();

  // The Bloc sets these. They run when the notification's next or previous is tapped.
  void Function()? onSkipToNext;
  void Function()? onSkipToPrevious;
  // app.dart sets this. It runs when the notification is closed.
  void Function()? onClose;
  // app.dart sets this. It runs when "+15" is tapped.
  void Function()? onAddTime;

  // The Bloc plays songs with this player.
  AudioPlayer get player => _player;

  // The current song, without the sleep timer text.
  MediaItem? _song;
  // When the sleep timer will stop the music. null = timer off.
  DateTime? _stopsAt;
  // The Nada picture for the notification. null = not ready yet.
  Uri? _cover;

  // Android needs a real file, so copy the app picture into the cache once.
  Future<void> _loadCover() async {
    final data = await rootBundle.load('assets/icon/nada_icon.png');
    final file = File('${Directory.systemTemp.path}/nada_cover.png');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    _cover = Uri.file(file.path);
    _updateNotificationText();
  }

  // Show this song in the notification.
  void showSong(MediaItem song) {
    _song = song;
    _updateNotificationText();
  }

  // Show or remove "Stops 10:30 PM" in the notification.
  void showStopTime(DateTime? stopsAt) {
    _stopsAt = stopsAt;
    playbackState.add(_buildState()); // Show or hide "+15".
    _updateNotificationText();
  }

  void _updateNotificationText() {
    final song = _song;
    if (song == null) return; // No song yet, so no notification.
    final stopsAt = _stopsAt;
    mediaItem.add(
      song.copyWith(
        artUri: _cover,
        // The timer text comes first, so it is never cut off.
        artist: stopsAt == null
            ? song.artist
            : '🌙 ${_bold('Stops ${_clock(stopsAt)}')} · ${song.artist}',
      ),
    );
  }

  // Android gives us one text style. To look bold, we swap English letters
  // and numbers for the bold ones that exist as separate characters.
  String _bold(String text) {
    return String.fromCharCodes([
      for (final c in text.runes)
        if (c >= 0x41 && c <= 0x5A) // A to Z
          0x1D5D4 + c - 0x41
        else if (c >= 0x61 && c <= 0x7A) // a to z
          0x1D5EE + c - 0x61
        else if (c >= 0x30 && c <= 0x39) // 0 to 9
          0x1D7EC + c - 0x30
        else
          c,
    ]);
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
      // Notification buttons: previous, play / pause, next, (+15), close.
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        if (_stopsAt != null) _add15,
        _close,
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

  // The "+15" button (and a headset's fast forward button).
  @override
  Future<void> fastForward() async {
    // No timer: do the normal fast forward.
    if (_stopsAt == null) return super.fastForward();
    onAddTime?.call();
  }

  // Next and previous: the Bloc owns the queue, so we pass the tap to the Bloc.
  @override
  Future<void> skipToNext() async => onSkipToNext?.call();

  @override
  Future<void> skipToPrevious() async => onSkipToPrevious?.call();

  // Called by the X button, or when the notification is swiped away.
  @override
  Future<void> stop() async {
    onClose?.call(); // Turn the sleep timer off.
    await _player.stop();
    await super.stop();
  }
}