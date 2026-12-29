import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_message.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_event.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/screens/now_playing_screen.dart';
import '../../../settings/presentation/bloc/folder_filter_bloc.dart';
import '../bloc/recent_songs_cubit.dart';

// Home tab: greeting, a big card with "Play all" and "Shuffle",
// "Recently played", "Albums" and "Quick picks".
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
              // Big card: song count, "Play all" and "Shuffle".
              _LibraryCard(songs: songs),
              const SizedBox(height: 24),
              _RecentlyPlayed(songs: songs),
              _AlbumsRow(songs: songs),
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

// Big teal card: song count ("124 songs in 4 folders"),
// with "Play all" and "Shuffle" inside it.
class _LibraryCard extends StatelessWidget {
  const _LibraryCard({required this.songs});

  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    final folderCount = songs.map((s) => s.folder).toSet().length;
    final songWord = songs.length == 1 ? 'song' : 'songs';
    final folderText =
        folderCount == 1 ? '1 folder' : '$folderCount folders';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              AppColors.primary.withAlpha(85),
              AppColors.background,
            ),
            Color.alphaBlend(
              AppColors.primary.withAlpha(30),
              AppColors.background,
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${songs.length}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '$songWord in $folderText',
            style: const TextStyle(color: AppColors.glow),
          ),
          const SizedBox(height: 18),
          Row(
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
                    onPressed: () => context
                        .read<PlayerBloc>()
                        .add(PlayerQueueStarted(songs)),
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
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.glow,
                      shape: const StadiumBorder(),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => context
                        .read<PlayerBloc>()
                        .add(PlayerQueueStarted(songs, shuffle: true)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// The last 3 songs you played. Hidden until you play something.
class _RecentlyPlayed extends StatelessWidget {
  const _RecentlyPlayed({required this.songs});

  // Songs from ticked folders.
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<RecentSongsCubit>().state;
    // id -> song. A deleted or hidden song is not in here, so we skip it.
    final byId = {for (final song in songs) song.id: song};
    final recent = [
      for (final id in ids)
        if (byId[id] case final Song song) song,
    ].take(3).toList();
    if (recent.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recently played',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (final song in recent)
            _QuickPickTile(song: song, queue: recent),
        ],
      ),
    );
  }
}

// Albums side by side. Tap one to play its songs.
class _AlbumsRow extends StatelessWidget {
  const _AlbumsRow({required this.songs});

  // Songs from ticked folders.
  final List<Song> songs;

  // How many albums the row shows.
  static const int _max = 10;

  @override
  Widget build(BuildContext context) {
    // Put the songs of each album together.
    final byAlbum = <int, List<Song>>{};
    for (final song in songs) {
      byAlbum.putIfAbsent(song.albumId, () => []).add(song);
    }
    // Biggest albums first.
    final albums = byAlbum.values.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final shown = albums.take(_max).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Albums',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 164,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: shown.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _AlbumCard(songs: shown[index]),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// One album: a square tile, the name and the song count.
class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.songs});

  // The songs of this album. Never empty.
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: TapBounce(
        scale: 0.95,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.read<PlayerBloc>().add(PlayerQueueStarted(songs));
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const NowPlayingScreen()),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  gradient: AppColors.artworkFallbackGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.album_rounded,
                  size: 40,
                  color: AppColors.glow,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                songs.first.album,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                songs.length == 1 ? '1 song' : '${songs.length} songs',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
  // The list this song is in. It becomes the play queue when tapped.
  final List<Song> queue;

  @override
  Widget build(BuildContext context) {
    return TapBounce(
      scale: 0.97,
      child: InkWell(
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
      ),
    );
  }
}