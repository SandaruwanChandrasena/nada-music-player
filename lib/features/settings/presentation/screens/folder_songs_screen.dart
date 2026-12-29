import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_message.dart';
import '../../../../core/widgets/scroll_pop.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../../library/presentation/bloc/song_sort_cubit.dart';
import '../../../library/presentation/screens/song_list_screen.dart';
import '../../../library/presentation/widgets/sort_button.dart';
import '../../../player/presentation/widgets/mini_player.dart';

// The songs inside one folder.
class FolderSongsScreen extends StatelessWidget {
  const FolderSongsScreen({
    super.key,
    required this.folder,
    required this.name,
  });

  // Full folder path, used to find its songs.
  final String folder;
  // Short name shown at the top.
  final String name;

  @override
  Widget build(BuildContext context) {
    // watch = redraw when the sort changes.
    final sort = context.watch<SongSortCubit>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, state) {
            final songs = state is LibraryLoaded
                ? sort.apply(
                    state.songs
                        .where((song) => song.folder == folder)
                        .toList(),
                  )
                : null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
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
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (songs == null)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (songs.isEmpty)
                  const Expanded(
                    child: EmptyMessage(
                      icon: Icons.music_off_rounded,
                      title: 'No songs here',
                      text: 'This folder has no songs now.',
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            songs.length == 1
                                ? '1 song'
                                : '${songs.length} songs',
                            style:
                                const TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                        const SortButton(),
                      ],
                    ),
                  ),
                  PlayButtons(songs: songs),
                  Expanded(
                    child: ListView.builder(
                      // Build a row only when it comes on screen.
                      scrollCacheExtent: popCacheExtent,
                      itemCount: songs.length,
                      itemBuilder: (context, index) => ScrollPop(
                        child: SongTile(song: songs[index], queue: songs),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const SafeArea(child: MiniPlayer()),
    );
  }
}