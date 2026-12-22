import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_message.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_event.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/screens/now_playing_screen.dart';
import '../../../settings/presentation/bloc/folder_filter_bloc.dart';

// Home tab: greeting, "Play all", "Shuffle", song count and "Quick picks".
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Morning before 12:00, afternoon before 17:00, evening after that.
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    // Only songs from ticked folders.
    final library = context.watch<LibraryBloc>().state;
    final filter = context.watch<FolderFilterBloc>().state;
    final songs =
        library is LibraryLoaded ? filter.filter(library.songs) : const <Song>[];
    final hasSongs = songs.isNotEmpty;
    // Asks the Bloc to read the songs again.
    void reload() {
      context.read<LibraryBloc>().add(const LibraryLoadRequested());
    }
    // true = the phone has songs, but no folder is ticked.
    final noFolders =
        library is LibraryLoaded && library.songs.isNotEmpty && !hasSongs;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            Text(
              _greeting(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play all'),
                    onPressed: hasSongs
                        ? () => context
                            .read<PlayerBloc>()
                            .add(PlayerQueueStarted(songs))
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.shuffle_rounded),
                    label: const Text('Shuffle'),
                    onPressed: hasSongs
                        ? () => context.read<PlayerBloc>().add(
                              PlayerQueueStarted(songs, shuffle: true),
                            )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (library is LibraryLoading)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (library is LibraryError)
              EmptyMessage(
                icon: Icons.error_outline_rounded,
                title: 'Could not load your songs',
                text: 'Please try again.',
                buttonText: 'Try again',
                onPressed: reload,
              )
            else if (library is LibraryLoaded && library.songs.isEmpty)
              EmptyMessage(
                icon: Icons.music_off_rounded,
                title: 'No songs found',
                text: 'Add music to your phone, then scan.',
                buttonText: 'Scan again',
                onPressed: reload,
              )
            else if (hasSongs) ...[
              _CountCard(songs: songs),
              const SizedBox(height: 24),
              _QuickPicks(songs: songs),
            ] else if (noFolders)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text(
                  'No folders selected.\nChoose folders in Settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Card with the song count, like "124 songs in 4 folders".
class _CountCard extends StatelessWidget {
  const _CountCard({required this.songs});

  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    final folderCount = songs.map((s) => s.folder).toSet().length;
    final songText = songs.length == 1 ? '1 song' : '${songs.length} songs';
    final folderText =
        folderCount == 1 ? 'in 1 folder' : 'in $folderCount folders';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.library_music_rounded, color: AppColors.primary),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                songText,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                folderText,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 5 random songs. They change only when the song list changes
// (not every time the screen redraws).
class _QuickPicks extends StatefulWidget {
  const _QuickPicks({required this.songs});

  final List<Song> songs;

  @override
  State<_QuickPicks> createState() => _QuickPicksState();
}

class _QuickPicksState extends State<_QuickPicks> {
  List<Song> _source = const [];
  List<Song> _picks = const [];

  // Same songs in the same order?
  bool _sameSongs(List<Song> a, List<Song> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_sameSongs(_source, widget.songs)) {
      _source = widget.songs;
      _picks = (List<Song>.of(widget.songs)..shuffle()).take(5).toList();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick picks',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        for (final song in _picks) _QuickPickTile(song: song, queue: _picks),
      ],
    );
  }
}

class _QuickPickTile extends StatelessWidget {
  const _QuickPickTile({required this.song, required this.queue});

  final Song song;
  // The 5 quick picks. They become the play queue when a song is tapped.
  final List<Song> queue;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        context.read<PlayerBloc>().add(PlayerSongSelected(song, queue: queue));
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NowPlayingScreen()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.music_note_rounded,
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
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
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
          ],
        ),
      ),
    );
  }
}