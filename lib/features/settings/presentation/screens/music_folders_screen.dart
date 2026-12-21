import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/search/text_search.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../bloc/folder_filter_bloc.dart';

// The "Music folders" screen: every folder that has songs, with a tick box.
// A search bar finds folders by name.
class MusicFoldersScreen extends StatefulWidget {
  const MusicFoldersScreen({super.key});

  @override
  State<MusicFoldersScreen> createState() => _MusicFoldersScreenState();
}

class _MusicFoldersScreenState extends State<MusicFoldersScreen> {
  final TextEditingController _controller = TextEditingController();
  // What the user typed in the search bar.
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: AppColors.textPrimary,
                    onPressed: () => Navigator.of(context).pop(),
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
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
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
                  if (libraryState is! LibraryLoaded ||
                      libraryState.songs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No songs found.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    );
                  }

                  // Count the songs in each folder.
                  final counts = <String, int>{};
                  for (final song in libraryState.songs) {
                    counts[song.folder] = (counts[song.folder] ?? 0) + 1;
                  }
                  final folders = counts.keys.toList()
                    ..sort((a, b) => _folderName(a)
                        .toLowerCase()
                        .compareTo(_folderName(b).toLowerCase()));

                  // Only the folders that match the search.
                  final shown = folders
                      .where((folder) => textMatchesQuery(
                            '${_folderName(folder)} ${_shortPath(folder)}',
                            _query,
                          ))
                      .toList();

                  if (shown.isEmpty) {
                    return const Center(
                      child: Text(
                        'No folders match your search.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      // Tick or untick the folders you see, all at once.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context
                                    .read<FolderFilterBloc>()
                                    .add(FolderAllTicked(shown.toSet())),
                                child: Text(searching ? 'Tick these' : 'Tick all'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context
                                    .read<FolderFilterBloc>()
                                    .add(FolderAllUnticked(shown.toSet())),
                                child: Text(
                                  searching ? 'Untick these' : 'Untick all',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: BlocBuilder<FolderFilterBloc, FolderFilterState>(
                          builder: (context, filterState) {
                            return ListView.builder(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              itemCount: shown.length,
                              itemBuilder: (context, index) {
                                final folder = shown[index];
                                return CheckboxListTile(
                                  value: filterState.isTicked(folder),
                                  onChanged: (_) => context
                                      .read<FolderFilterBloc>()
                                      .add(FolderToggled(folder)),
                                  activeColor: AppColors.primary,
                                  checkColor: AppColors.background,
                                  side: const BorderSide(
                                    color: AppColors.textMuted,
                                    width: 2,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  title: Text(
                                    _folderName(folder),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        counts[folder] == 1
                                            ? '1 song'
                                            : '${counts[folder]} songs',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        _shortPath(folder),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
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