import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../library/domain/entities/song.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../settings/presentation/bloc/folder_filter_bloc.dart';

// Home tab: greeting, "Play all" and "Shuffle".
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              // The buttons need the song list. Off until songs are loaded.
              // They use only the songs from ticked folders.
              BlocBuilder<LibraryBloc, LibraryState>(
                builder: (context, state) {
                  final filter = context.watch<FolderFilterBloc>().state;
                  final songs = state is LibraryLoaded
                      ? filter.filter(state.songs)
                      : const <Song>[];
                  final hasSongs = songs.isNotEmpty;
                  return Row(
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
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}