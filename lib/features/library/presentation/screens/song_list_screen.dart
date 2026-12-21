import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/song.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';
import '../bloc/library_state.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/screens/now_playing_screen.dart';
import '../../../settings/presentation/bloc/folder_filter_bloc.dart';
import '../../../settings/presentation/screens/music_folders_screen.dart';

// All songs on the phone, in a plain list.
class SongListScreen extends StatelessWidget {
  const SongListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, state) {
            if (state is LibraryLoaded) {
              // Show only the songs from ticked folders.
              return BlocBuilder<FolderFilterBloc, FolderFilterState>(
                builder: (context, filter) => _SongList(
                  songs: filter.filter(state.songs),
                  phoneHasSongs: state.songs.isNotEmpty,
                ),
              );
            }
            if (state is LibraryError) {
              return _Message(
                text: state.message,
                buttonText: 'Try again',
                onPressed: () => _reload(context),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

void _reload(BuildContext context) {
  context.read<LibraryBloc>().add(const LibraryLoadRequested());
}

class _SongList extends StatelessWidget {
  const _SongList({required this.songs, required this.phoneHasSongs});

  final List<Song> songs;
  // true = the phone has songs, but no folder is ticked.
  final bool phoneHasSongs;

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty && phoneHasSongs) {
      return _Message(
        text: 'No folders selected.\nPick a folder to see your songs.',
        buttonText: 'Choose folders',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MusicFoldersScreen()),
        ),
      );
    }
    if (songs.isEmpty) {
      return _Message(
        text: 'No songs found on your phone.',
        buttonText: 'Scan again',
        onPressed: () => _reload(context),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Songs',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                songs.length == 1 ? '1 song' : '${songs.length} songs',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) =>
                _SongTile(song: songs[index], queue: songs),
          ),
        ),
      ],
    );
  }
}

class _SongTile extends StatelessWidget {
  const _SongTile({required this.song, required this.queue});

  final Song song;
  // The whole list. It becomes the play queue when this song is tapped.
  final List<Song> queue;

  @override
  Widget build(BuildContext context) {
    // Is this the current song (playing or paused)? Is sound on?
    final isCurrent = context.select(
      (PlayerBloc bloc) => bloc.state.currentSong?.id == song.id,
    );
    final isPlaying = context.select(
      (PlayerBloc bloc) =>
          bloc.state.currentSong?.id == song.id && bloc.state.isPlaying,
    );
    return InkWell(
      onTap: () {
        // Play the song (if it is new) and open the Now Playing screen.
        context.read<PlayerBloc>().add(PlayerSongSelected(song, queue: queue));
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NowPlayingScreen()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                !isCurrent
                    ? Icons.music_note_rounded
                    : (isPlaying
                        ? Icons.volume_up_rounded
                        : Icons.pause_rounded),
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isCurrent
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _formatTime(song.duration),
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.buttonText,
    required this.onPressed,
  });

  final String text;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onPressed, child: Text(buttonText)),
          ],
        ),
      ),
    );
  }
}

// 215 seconds -> "3:35". One hour or more -> "1:02:03".
String _formatTime(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}