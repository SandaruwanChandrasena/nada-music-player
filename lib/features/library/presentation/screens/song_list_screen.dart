import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/search/text_search.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_message.dart';
import '../../../../core/widgets/scroll_pop.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../domain/entities/song.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';
import '../bloc/library_state.dart';
import '../bloc/song_sort_cubit.dart';
import '../widgets/song_details_sheet.dart';
import '../widgets/sort_button.dart';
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
              // The technical error text is not shown to the user.
              return EmptyMessage(
                icon: Icons.error_outline_rounded,
                title: 'Could not load your songs',
                text: 'Please try again.',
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

class _SongList extends StatefulWidget {
  const _SongList({required this.songs, required this.phoneHasSongs});

  final List<Song> songs;
  // true = the phone has songs, but no folder is ticked.
  final bool phoneHasSongs;

  @override
  State<_SongList> createState() => _SongListState();
}

class _SongListState extends State<_SongList> {
  final TextEditingController _controller = TextEditingController();
  // What the user typed in the search bar.
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _controller.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final songs = widget.songs;
    if (songs.isEmpty && widget.phoneHasSongs) {
      return EmptyMessage(
        icon: Icons.folder_off_rounded,
        title: 'No folders selected',
        text: 'Pick a folder to see your songs.',
        buttonText: 'Choose folders',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MusicFoldersScreen()),
        ),
      );
    }
    if (songs.isEmpty) {
      return EmptyMessage(
        icon: Icons.music_off_rounded,
        title: 'No songs found',
        text: 'Add music to your phone, then scan.',
        buttonText: 'Scan again',
        onPressed: () => _reload(context),
      );
    }

    // Songs that match the search (no search text = all songs),
    // in the order the user picked. watch = redraw when the sort changes.
    final sort = context.watch<SongSortCubit>().state;
    final shown = sort.apply(
      songs
          .where((song) => textMatchesQuery(
                '${song.title} ${song.artist} ${song.album}',
                _query,
              ))
          .toList(),
    );
    final searching = _query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          // Title and count on the left, sort button on the right.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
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
                      searching
                          ? '${shown.length} of ${songs.length} songs'
                          : (songs.length == 1
                              ? '1 song'
                              : '${songs.length} songs'),
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SortButton(),
            ],
          ),
        ),
        // Search bar.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: TextField(
            controller: _controller,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search songs',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textSecondary,
              ),
              suffixIcon: searching
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: _clearSearch,
                    )
                  : null,
              filled: true,
              fillColor: AppColors.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        // "Play all" and "Shuffle". With a search, they play the matches.
        if (shown.isNotEmpty) PlayButtons(songs: shown),
        Expanded(
          child: shown.isEmpty
              ? EmptyMessage(
                  icon: Icons.search_rounded,
                  title: 'No songs found',
                  text: 'Try another word.',
                  buttonText: 'Clear search',
                  onPressed: _clearSearch,
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  // Build a row only when it comes on screen.
                  scrollCacheExtent: popCacheExtent,
                  itemCount: shown.length,
                  itemBuilder: (context, index) => ScrollPop(
                    child: SongTile(song: shown[index], queue: shown),
                  ),
                ),
        ),
      ],
    );
  }
}

// Two round buttons above a song list. Also used by the folder screen.
class PlayButtons extends StatelessWidget {
  const PlayButtons({super.key, required this.songs});

  final List<Song> songs;

  // Starts these songs as the queue.
  void _play(BuildContext context, {bool shuffle = false}) {
    // Close the keyboard if the search bar is open.
    FocusManager.instance.primaryFocus?.unfocus();
    context
        .read<PlayerBloc>()
        .add(PlayerQueueStarted(songs, shuffle: shuffle));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: TapBounce(
              buzz: true,
              scale: 0.94,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Play all'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: const StadiumBorder(),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _play(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TapBounce(
              buzz: true,
              scale: 0.94,
              child: FilledButton.icon(
                icon: const Icon(Icons.shuffle_rounded),
                label: const Text('Shuffle'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.glow,
                  shape: const StadiumBorder(),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => _play(context, shuffle: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// One song row. Also used by the folder screen.
class SongTile extends StatelessWidget {
  const SongTile({super.key, required this.song, required this.queue});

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
    return TapBounce(
      scale: 0.97,
      child: InkWell(
        onTap: () {
          // Close the keyboard if the search bar is open.
          FocusManager.instance.primaryFocus?.unfocus();
          // Play the song (if it is new) and open the Now Playing screen.
          context.read<PlayerBloc>().add(PlayerSongSelected(song, queue: queue));
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NowPlayingScreen()),
          );
        },
        // Press and hold: song details and share.
        onLongPress: () {
          FocusManager.instance.primaryFocus?.unfocus();
          showSongDetails(context, song);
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