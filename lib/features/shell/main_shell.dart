import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../home/presentation/screens/home_screen.dart';
import '../library/presentation/screens/song_list_screen.dart';
import '../player/presentation/widgets/mini_player.dart';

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
    return Scaffold(
      // IndexedStack keeps every tab alive, so the song list keeps its place.
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          SongListScreen(),
          _SettingsPlaceholder(),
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
    );
  }
}

// Empty Settings tab. The real Settings screen comes in Stage 5.
class _SettingsPlaceholder extends StatelessWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            'Settings',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}