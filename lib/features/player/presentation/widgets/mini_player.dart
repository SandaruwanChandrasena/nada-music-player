import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../bloc/player_bloc.dart';
import '../screens/now_playing_screen.dart';

// Small floating player above the bottom bar.
// Shows the current song. Hidden when nothing is playing.
// Tap the card to open the Now Playing screen.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      // Rebuild only when the song or a button changes.
      // Not on every position tick (only the ring needs that).
      buildWhen: (before, after) =>
          before.currentSong != after.currentSong ||
          before.isPlaying != after.isPlaying ||
          before.hasNext != after.hasNext,
      builder: (context, state) {
        final song = state.currentSong;
        if (song == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Material(
            color: AppColors.card,
            shape: const StadiumBorder(),
            // Keeps the tap effect inside the round card.
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NowPlayingScreen(),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 6, 8),
                child: Row(
                  children: [
                    // Round cover, like a small disc.
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.artworkFallbackGradient,
                        border: Border.all(
                          color: AppColors.background,
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        Icons.music_note_rounded,
                        size: 20,
                        color: AppColors.glow,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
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
                          Text(
                            song.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TapBounce(
                      buzz: true,
                      child: IconButton(
                        tooltip: 'Previous',
                        visualDensity: VisualDensity.compact,
                        color: AppColors.textPrimary,
                        icon: const Icon(Icons.skip_previous_rounded),
                        onPressed: () => context
                            .read<PlayerBloc>()
                            .add(const PlayerPreviousRequested()),
                      ),
                    ),
                    TapBounce(
                      buzz: true,
                      child: _PlayRing(isPlaying: state.isPlaying),
                    ),
                    TapBounce(
                      buzz: true,
                      enabled: state.hasNext,
                      child: IconButton(
                        tooltip: 'Next',
                        visualDensity: VisualDensity.compact,
                        color: AppColors.textPrimary,
                        disabledColor: AppColors.textMuted,
                        icon: const Icon(Icons.skip_next_rounded),
                        // Grey and off on the last song.
                        onPressed: state.hasNext
                            ? () => context
                                .read<PlayerBloc>()
                                .add(const PlayerNextRequested())
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Play / pause button with a ring that shows how much of the song has played.
class _PlayRing extends StatelessWidget {
  const _PlayRing({required this.isPlaying});

  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isPlaying ? 'Pause' : 'Play',
      padding: EdgeInsets.zero,
      onPressed: () =>
          context.read<PlayerBloc>().add(const PlayerPlayPauseToggled()),
      icon: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Only the ring is redrawn while the song plays.
            SizedBox.expand(
              child: BlocBuilder<PlayerBloc, PlayerState>(
                buildWhen: (before, after) =>
                    before.position != after.position ||
                    before.duration != after.duration,
                builder: (context, state) {
                  final total = state.duration.inMilliseconds;
                  final done = total > 0
                      ? state.position.inMilliseconds / total
                      : 0.0;
                  return CircularProgressIndicator(
                    value: done.clamp(0.0, 1.0).toDouble(),
                    strokeWidth: 3,
                    color: AppColors.primary,
                    backgroundColor: AppColors.divider,
                  );
                },
              ),
            ),
            Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: 24,
              color: AppColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}