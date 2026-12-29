import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/search/text_search.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_message.dart';
import '../../../../core/widgets/scroll_pop.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_event.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../data/folder_filter_storage.dart';
import '../bloc/folder_filter_bloc.dart';
import 'folder_songs_screen.dart';

// Which folders the list shows: all, only ticked, or only unticked.
enum _Show { all, on, off }

// How the folders are ordered.
enum _Sort {
  nameAZ('Name (A to Z)', 'A to Z'),
  nameZA('Name (Z to A)', 'Z to A'),
  mostSongs('Most songs', 'Most songs'),
  fewestSongs('Fewest songs', 'Fewest songs');

  const _Sort(this.label, this.short);

  final String label; // in the sheet
  final String short; // on the button
}

// The "Music folders" screen: every folder that has songs, with a tick.
// A search bar finds folders by name. Three chips: All, On, Off.
class MusicFoldersScreen extends StatefulWidget {
  const MusicFoldersScreen({super.key});

  @override
  State<MusicFoldersScreen> createState() => _MusicFoldersScreenState();
}

class _MusicFoldersScreenState extends State<MusicFoldersScreen> {
  final TextEditingController _controller = TextEditingController();
  // What the user typed in the search bar.
  String _query = '';
  // The chip that is picked.
  _Show _show = _Show.all;
  // How the list is ordered. Saved on the phone.
  _Sort _sort = _Sort.nameAZ;
  final FolderFilterStorage _storage = FolderFilterStorage();

  @override
  void initState() {
    super.initState();
    _loadSort();
  }

  Future<void> _loadSort() async {
    final name = await _storage.loadSort();
    // The screen may be closed before loading ends.
    if (!mounted) return;
    setState(() {
      _sort = _Sort.values.firstWhere(
        (value) => value.name == name,
        orElse: () => _Sort.nameAZ,
      );
    });
  }

  // The sheet with the four choices.
  Future<void> _pickSort() async {
    // Close the keyboard if the search bar is open.
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<_Sort>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                'Sort by',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            for (final sort in _Sort.values)
              TapBounce(
                scale: 0.97,
                child: ListTile(
                  title: Text(sort.label),
                  selected: sort == _sort,
                  selectedColor: AppColors.primary,
                  selectedTileColor: AppColors.card,
                  textColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  trailing:
                      sort == _sort ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.of(context).pop(sort),
                ),
              ),
          ],
        ),
      ),
    );
    // null = the sheet was closed without a pick.
    if (picked == null || !mounted) return;
    setState(() => _sort = picked);
    await _storage.saveSort(picked.name);
  }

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
    final searching = _query.trim().isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  TapBounce(
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.textPrimary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Music folders',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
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
                  hintText: 'Search folders',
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
            Expanded(
              child: BlocBuilder<LibraryBloc, LibraryState>(
                builder: (context, libraryState) {
                  if (libraryState is LibraryLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (libraryState is! LibraryLoaded ||
                      libraryState.songs.isEmpty) {
                    return EmptyMessage(
                      icon: Icons.music_off_rounded,
                      title: 'No songs found',
                      text: 'Add music to your phone, then scan.',
                      buttonText: 'Scan again',
                      onPressed: () => context
                          .read<LibraryBloc>()
                          .add(const LibraryLoadRequested()),
                    );
                  }

                  // Count the songs in each folder.
                  final counts = <String, int>{};
                  for (final song in libraryState.songs) {
                    counts[song.folder] = (counts[song.folder] ?? 0) + 1;
                  }
                  int byName(String a, String b) => _folderName(a)
                      .toLowerCase()
                      .compareTo(_folderName(b).toLowerCase());
                  final folders = counts.keys.toList()
                    ..sort((a, b) {
                      final result = switch (_sort) {
                        _Sort.nameAZ => byName(a, b),
                        _Sort.nameZA => byName(b, a),
                        _Sort.mostSongs => counts[b]!.compareTo(counts[a]!),
                        _Sort.fewestSongs => counts[a]!.compareTo(counts[b]!),
                      };
                      // Same count = order by name.
                      return result != 0 ? result : byName(a, b);
                    });

                  // Only the folders that match the search.
                  final found = folders
                      .where((folder) => textMatchesQuery(
                            '${_folderName(folder)} ${_shortPath(folder)}',
                            _query,
                          ))
                      .toList();

                  return BlocBuilder<FolderFilterBloc, FolderFilterState>(
                    builder: (context, filterState) => _buildList(
                      context,
                      filterState,
                      folders,
                      found,
                      counts,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The chips, the "selected" line and the folder list.
  Widget _buildList(
    BuildContext context,
    FolderFilterState filterState,
    List<String> folders, // every folder
    List<String> found, // folders that match the search
    Map<String, int> counts,
  ) {
    final on = found.where(filterState.isTicked).toList();
    final off = found.where((f) => !filterState.isTicked(f)).toList();
    final shown = switch (_show) {
      _Show.all => found,
      _Show.on => on,
      _Show.off => off,
    };
    final selected = folders.where(filterState.isTicked).length;
    // With a search or a chip, the buttons change only the folders you see.
    final some = _query.trim().isNotEmpty || _show != _Show.all;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _chip('All ${found.length}', _Show.all),
              const SizedBox(width: 8),
              _chip('On ${on.length}', _Show.on),
              const SizedBox(width: 8),
              _chip('Off ${off.length}', _Show.off),
            ],
          ),
        ),
        // Sort button, under the chips.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: TapBounce(
              child: TextButton.icon(
                icon: const Icon(Icons.swap_vert_rounded, size: 18),
                label: Text(_sort.short),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.glow,
                  shape: const StadiumBorder(),
                ),
                onPressed: _pickSort,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$selected of ${folders.length} selected',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TapBounce(
                child: TextButton(
                  // null = grey and off, when the list is empty.
                  onPressed: shown.isEmpty
                      ? null
                      : () => context
                          .read<FolderFilterBloc>()
                          .add(FolderAllTicked(shown.toSet())),
                  child: Text(some ? 'Tick these' : 'Tick all'),
                ),
              ),
              TapBounce(
                child: TextButton(
                  onPressed: shown.isEmpty
                      ? null
                      : () => context
                          .read<FolderFilterBloc>()
                          .add(FolderAllUnticked(shown.toSet())),
                  child: Text(some ? 'Untick these' : 'Untick all'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? (found.isEmpty
                  ? EmptyMessage(
                      icon: Icons.search_rounded,
                      title: 'No folders found',
                      text: 'Try another word.',
                      buttonText: 'Clear search',
                      onPressed: _clearSearch,
                    )
                  : const EmptyMessage(
                      icon: Icons.folder_off_rounded,
                      title: 'No folders here',
                      text: 'Pick another filter above.',
                    ))
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  // Build a row only when it comes on screen.
                  scrollCacheExtent: popCacheExtent,
                  itemCount: shown.length,
                  itemBuilder: (context, index) {
                    final folder = shown[index];
                    return ScrollPop(
                      child: _FolderRow(
                        folder: folder,
                        songCount: counts[folder] ?? 0,
                        ticked: filterState.isTicked(folder),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // One filter chip. Teal with dark text when picked.
  Widget _chip(String label, _Show value) {
    final picked = _show == value;
    return TapBounce(
      child: ChoiceChip(
        label: Text(label),
        selected: picked,
        onSelected: (_) => setState(() => _show = value),
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.card,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          color: picked ? AppColors.background : AppColors.textSecondary,
        ),
      ),
    );
  }
}

// One folder: icon, name, song count and path, and the tick on the right.
// Tap the row to see the songs. Tap the circle to tick or untick.
class _FolderRow extends StatelessWidget {
  const _FolderRow({
    required this.folder,
    required this.songCount,
    required this.ticked,
  });

  final String folder;
  final int songCount;
  final bool ticked;

  @override
  Widget build(BuildContext context) {
    final songs = songCount == 1 ? '1 song' : '$songCount songs';
    return TapBounce(
      scale: 0.97,
      child: ListTile(
        onTap: () {
          // Close the keyboard if the search bar is open.
          FocusManager.instance.primaryFocus?.unfocus();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FolderSongsScreen(
                folder: folder,
                name: _folderName(folder),
              ),
            ),
          );
        },
        contentPadding: const EdgeInsets.only(left: 20, right: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: ticked ? AppColors.artworkFallbackGradient : null,
            color: ticked ? null : AppColors.card,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.folder_rounded,
            color: ticked ? AppColors.glow : AppColors.textMuted,
          ),
        ),
        title: Text(
          _folderName(folder),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: ticked ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          '$songs ›  ${_shortPath(folder)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        trailing: TapBounce(
          child: IconButton(
            tooltip: ticked ? 'Untick folder' : 'Tick folder',
            iconSize: 26,
            icon: Icon(
              ticked ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: ticked ? AppColors.primary : AppColors.textMuted,
            ),
            onPressed: () =>
                context.read<FolderFilterBloc>().add(FolderToggled(folder)),
          ),
        ),
      ),
    );
  }
}

// "/storage/emulated/0/WhatsApp/Media/Audio" -> "Audio"
String _folderName(String folder) {
  final parts = folder.split('/').where((p) => p.isNotEmpty).toList();
  return parts.isEmpty ? folder : parts.last;
}

// "/storage/emulated/0/WhatsApp/Media/Audio" -> "WhatsApp/Media/Audio"
String _shortPath(String folder) {
  return folder.replaceFirst('/storage/emulated/0/', '');
}