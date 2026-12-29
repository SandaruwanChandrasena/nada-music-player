import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_event.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../bloc/animation_cubit.dart';
import '../bloc/folder_filter_bloc.dart';
import '../bloc/vibration_cubit.dart';
import 'music_folders_screen.dart';

// The Settings tab: the app card, "Library" rows and "About" rows.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Keep this the same as "version" in pubspec.yaml.
  static const String _version = '1.0.0';

  @override
  Widget build(BuildContext context) {
    // watch = build again when the songs or the ticked folders change.
    final library = context.watch<LibraryBloc>().state;
    final vibration = context.watch<VibrationCubit>().state;
    final animations = context.watch<AnimationCubit>().state;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const _AppCard(),
            const SizedBox(height: 24),
            const _SectionName('Library'),
            _Group(
              rows: [
                _Row(
                  icon: Icons.folder_outlined,
                  title: 'Music folders',
                  subtitle: _foldersText(context, library),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MusicFoldersScreen(),
                      ),
                    );
                  },
                ),
                _Row(
                  icon: Icons.refresh_rounded,
                  title: 'Scan for new songs',
                  subtitle: _scanText(library),
                  // null = no tap while it is already scanning.
                  onTap: library is LibraryLoading
                      ? null
                      : () => context
                          .read<LibraryBloc>()
                          .add(const LibraryLoadRequested()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionName('Feel'),
            _Group(
              rows: [
                _Row(
                  icon: Icons.vibration_rounded,
                  title: 'Vibration',
                  subtitle: 'A short buzz when you tap buttons',
                  trailing: Switch(
                    value: vibration,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => _toggleVibration(context),
                  ),
                  onTap: () => _toggleVibration(context),
                ),
                _Row(
                  icon: Icons.animation_rounded,
                  title: 'Animations',
                  subtitle: 'Turn off if your phone is slow',
                  trailing: Switch(
                    value: animations,
                    activeTrackColor: AppColors.primary,
                    onChanged: (on) =>
                        context.read<AnimationCubit>().setOn(on),
                  ),
                  onTap: () =>
                      context.read<AnimationCubit>().setOn(!animations),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionName('About'),
            const _Group(
              rows: [
                _Row(
                  icon: Icons.lock_outline_rounded,
                  title: 'Privacy',
                  subtitle: 'Your music stays on your phone',
                ),
                _Row(
                  icon: Icons.info_outline_rounded,
                  title: 'Version',
                  subtitle: _version,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Turns vibration on or off. Buzzes once when it is turned on.
  void _toggleVibration(BuildContext context) {
    final cubit = context.read<VibrationCubit>();
    final on = !cubit.state;
    cubit.setOn(on);
    if (on) HapticFeedback.lightImpact();
  }

  // Text under "Music folders", like "3 of 4 selected".
  String _foldersText(BuildContext context, LibraryState library) {
    final filter = context.watch<FolderFilterBloc>().state;
    if (library is! LibraryLoaded) {
      return 'Choose which folders to play';
    }
    final folders = library.songs.map((s) => s.folder).toSet();
    final selected = folders.where(filter.isTicked).length;
    return '$selected of ${folders.length} selected';
  }

  // Text under "Scan for new songs".
  String _scanText(LibraryState library) {
    return switch (library) {
      LibraryLoading() => 'Scanning...',
      LibraryLoaded(:final songs) =>
        songs.length == 1 ? '1 song found' : '${songs.length} songs found',
      LibraryError() => 'Could not scan. Tap to try again',
    };
  }
}

// The card with the Nada picture and name.
class _AppCard extends StatelessWidget {
  const _AppCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2C2B), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/icon/nada_icon.png',
              width: 68,
              height: 68,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nada',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Free · No ads · Offline',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The small name above a group, like "Library".
class _SectionName extends StatelessWidget {
  const _SectionName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        name,
        style: const TextStyle(fontSize: 13, color: AppColors.glow),
      ),
    );
  }
}

// A rounded card that holds rows, with a thin line between them.
class _Group extends StatelessWidget {
  const _Group({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      // Keeps the tap effect inside the round corners.
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 68, color: AppColors.divider),
            rows[i],
          ],
        ],
      ),
    );
  }
}

// One row: round icon, title, small text. An arrow only if it opens a screen
// or does something.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  // Shown on the right instead of the arrow, like a switch.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TapBounce(
      enabled: onTap != null,
      scale: 0.97,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.primary.withValues(alpha: 0.18),
          child: Icon(icon, size: 20, color: AppColors.glow),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        trailing: trailing ??
            (onTap == null
                ? null
                : const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  )),
        onTap: onTap,
      ),
    );
  }
}