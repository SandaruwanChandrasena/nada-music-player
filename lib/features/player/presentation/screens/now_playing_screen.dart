import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../../../sleep_timer/presentation/widgets/sleep_timer_sheet.dart';
import '../bloc/player_bloc.dart';
import '../widgets/speed_button.dart';
import '../widgets/volume_button.dart';

// Big player screen: cover and title on teal, controls on a dark panel.
class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Teal behind the cover. The dark panel sits at the bottom.
      backgroundColor: Color.alphaBlend(
        AppColors.primary.withAlpha(50),
        AppColors.background,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top bar: back arrow + label
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  TapBounce(
                    child: IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      iconSize: 32,
                      color: AppColors.textPrimary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Now playing',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  // Same width as the back button, so the label stays centered.
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<PlayerBloc, PlayerState>(
                builder: (context, state) {
                  final song = state.currentSong;
                  if (song == null) {
                    return const Center(
                      child: Text(
                        'This song could not play.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      // Cover: a teal tile with a music note.
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: FractionallySizedBox(
                              widthFactor: 0.72,
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient:
                                          AppColors.artworkFallbackGradient,
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: const Icon(
                                      Icons.music_note_rounded,
                                      size: 80,
                                      color: AppColors.glow,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            Text(
                              song.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Dark panel: icons, seek bar, controls.
                      Container(
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
                            child: Column(
                              children: [
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    TapBounce(child: VolumeButton()),
                                    TapBounce(child: SpeedButton()),
                                    // Shows the stop time while one is set.
                                    TapBounce(child: SleepTimerButton()),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _SeekBar(
                                  position: state.position,
                                  duration: state.duration,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Shuffle: teal when on, grey when off.
                                    TapBounce(
                                      buzz: true,
                                      child: IconButton(
                                        iconSize: 28,
                                        color: state.isShuffleOn
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                        icon: const Icon(Icons.shuffle_rounded),
                                        onPressed: () => context
                                            .read<PlayerBloc>()
                                            .add(const PlayerShuffleToggled()),
                                      ),
                                    ),
                                    TapBounce(
                                      buzz: true,
                                      child: IconButton(
                                        iconSize: 32,
                                        color: AppColors.textPrimary,
                                        icon: const Icon(Icons.skip_previous_rounded),
                                        onPressed: () => context
                                            .read<PlayerBloc>()
                                            .add(const PlayerPreviousRequested()),
                                      ),
                                    ),
                                    TapBounce(
                                      buzz: true,
                                      child: _PlayPauseButton(isPlaying: state.isPlaying),
                                    ),
                                    TapBounce(
                                      buzz: true,
                                      enabled: state.hasNext,
                                      child: IconButton(
                                        iconSize: 32,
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
                                    // Repeat: grey = off, teal = all, teal "1" = one.
                                    TapBounce(
                                      buzz: true,
                                      child: IconButton(
                                        iconSize: 28,
                                        color: state.repeatMode == PlayerRepeatMode.off
                                            ? AppColors.textSecondary
                                            : AppColors.primary,
                                        icon: Icon(
                                          state.repeatMode == PlayerRepeatMode.one
                                              ? Icons.repeat_one_rounded
                                              : Icons.repeat_rounded,
                                        ),
                                        onPressed: () => context
                                            .read<PlayerBloc>()
                                            .add(const PlayerRepeatToggled()),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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

// Big round teal button. Icon on teal is dark (never white).
class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.isPlaying});

  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () =>
            context.read<PlayerBloc>().add(const PlayerPlayPauseToggled()),
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 40,
            color: AppColors.background,
          ),
        ),
      ),
    );
  }
}

// Seek bar with the time on both sides.
// While the finger is down, the bar follows the finger.
// When the finger lifts, the song jumps to that time.
class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.position, required this.duration});

  final Duration position;
  final Duration duration;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _dragMs; // null when the finger is not down

  @override
  Widget build(BuildContext context) {
    final maxMs = widget.duration.inMilliseconds > 0
        ? widget.duration.inMilliseconds.toDouble()
        : 1.0;
    final shownMs = (_dragMs ?? widget.position.inMilliseconds.toDouble())
        .clamp(0.0, maxMs)
        .toDouble();

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.textMuted.withAlpha(80),
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withAlpha(40),
            trackHeight: 4,
            // No side gap, so the bar lines up with the cover.
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Slider(
            value: shownMs,
            min: 0,
            max: maxMs,
            onChanged: (value) => setState(() => _dragMs = value),
            onChangeEnd: (value) {
              context.read<PlayerBloc>().add(
                    PlayerSeekRequested(Duration(milliseconds: value.round())),
                  );
              setState(() => _dragMs = null);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatTime(Duration(milliseconds: shownMs.round())),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            Text(
              _formatTime(widget.duration),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// 215 seconds -> "3:35". One hour or more -> "1:02:03".
String _formatTime(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}