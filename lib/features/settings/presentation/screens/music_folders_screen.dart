import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../bloc/folder_filter_bloc.dart';

// The "Music folders" screen: every folder that has songs, with a tick box.
class MusicFoldersScreen extends StatelessWidget {
  const MusicFoldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    ..sort((a, b) =>
                        _folderName(a).toLowerCase().compareTo(
                              _folderName(b).toLowerCase(),
                            ));

                  return Column(
                    children: [
                      // Tick or untick every folder at once.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context
                                    .read<FolderFilterBloc>()
                                    .add(const FolderAllTicked()),
                                child: const Text('Tick all'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context
                                    .read<FolderFilterBloc>()
                                    .add(FolderAllUnticked(counts.keys.toSet())),
                                child: const Text('Untick all'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: BlocBuilder<FolderFilterBloc, FolderFilterState>(
                        builder: (context, filterState) {
                          return ListView.builder(
                            itemCount: folders.length,
                            itemBuilder: (context, index) {
                              final folder = folders[index];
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
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                title: Text(
                                  _folderName(folder),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      counts[folder] == 1 ? '1 song' : '${counts[folder]} songs',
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