import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../home/presentation/screens/home_screen.dart';
import '../library/presentation/screens/song_list_screen.dart';
import '../player/presentation/bloc/player_bloc.dart';
import '../player/presentation/widgets/mini_player.dart';
import '../settings/presentation/bloc/folder_filter_bloc.dart';
import '../settings/presentation/screens/settings_screen.dart';

// The main frame of the app: 3 tabs, the mini player and the bottom bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // 0 = Home, 1 = Songs, 2 = Settings

  @override
  Widget build(BuildContext context) {
    // If the playing song's folder gets unticked, stop the music.
    return BlocListener<FolderFilterBloc, FolderFilterState>(
      // Only when that folder changes from ticked to unticked.
      // So a song opened from an unticked folder can keep playing.
      listenWhen: (before, after) {
        final current = context.read<PlayerBloc>().state.currentSong;
        return current != null &&
            before.isTicked(current.folder) &&
            !after.isTicked(current.folder);
      },
      listener: (context, filter) =>
          context.read<PlayerBloc>().add(const PlayerStopRequested()),
      child: Scaffold(
        // IndexedStack keeps every tab alive, so the song list keeps its place.
        body: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            SongListScreen(),
            SettingsScreen(),
          ],
        ),
        // Mini player sits just above the bottom bar.
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.card,
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon:
                      Icon(Icons.home_rounded, color: AppColors.primary),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.music_note_outlined),
                  selectedIcon:
                      Icon(Icons.music_note_rounded, color: AppColors.primary),
                  label: 'Songs',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon:
                      Icon(Icons.settings_rounded, color: AppColors.primary),
                  label: 'Settings',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}