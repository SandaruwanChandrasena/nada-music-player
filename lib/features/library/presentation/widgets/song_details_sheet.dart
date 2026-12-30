import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../domain/entities/song.dart';

// Opens the sheet with everything about one song.
void showSongDetails(BuildContext context, Song song) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _SongDetailsSheet(song: song),
  );
}

// The text we share: the song name, and the artist if we know it.
String songShareText(Song song) {
  return song.artist == 'Unknown artist'
      ? '🎵 ${song.title}'
      : '🎵 ${song.title} - ${song.artist}';
}

// "audio/mpeg" -> "MP3".
String songTypeName(String mimeType) {
  return switch (mimeType) {
    'audio/mpeg' => 'MP3',
    'audio/mp4' => 'M4A',
    'audio/flac' => 'FLAC',
    'audio/ogg' => 'OGG',
    'audio/x-wav' || 'audio/wav' => 'WAV',
    '' => 'Unknown',
    _ => mimeType.split('/').last.toUpperCase(),
  };
}

// Seconds from Android -> "30 Dec 2026".
String songAddedDate(int seconds) {
  if (seconds <= 0) return 'Unknown';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

// 215 seconds -> "3:35". One hour or more -> "1:02:03".
String _length(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

class _SongDetailsSheet extends StatelessWidget {
  const _SongDetailsSheet({required this.song});

  final Song song;

  // Same channel as MainActivity.kt. Android shows its share list.
  static const _channel =
      MethodChannel('com.sandaruwan.musicplayer/media_store');

  Future<void> _share() async {
    await _channel.invokeMethod<void>(
      'shareText',
      {'text': songShareText(song)},
    );
  }

  @override
  Widget build(BuildContext context) {
    final folder = song.folder.replaceFirst('/storage/emulated/0/', '');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            song.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _row('Artist', song.artist),
          _row('Album', song.album),
          _row('Length', _length(song.duration)),
          _row('Type', songTypeName(song.mimeType)),
          _row('Folder', folder),
          _row('Added', songAddedDate(song.dateAdded)),
          const SizedBox(height: 16),
          TapBounce(
            scale: 0.95,
            child: FilledButton.icon(
              icon: const Icon(Icons.share_rounded),
              label: const Text('Share song name'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _share,
            ),
          ),
        ],
      ),
    );
  }

  // One line: name on the left, value on the right.
  Widget _row(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              name,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}