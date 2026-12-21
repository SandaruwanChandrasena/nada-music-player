import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/player_bloc.dart';

// Big player screen: cover, title, artist, seek bar, previous / play / next.
class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: back arrow + label
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    iconSize: 32,
                    color: AppColors.textPrimary,
                    onPressed: () => Navigator.of(context).pop(),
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
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        // Cover: a teal tile with a music note.
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.artworkFallbackGradient,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: const Icon(
                                  Icons.music_note_rounded,
                                  size: 96,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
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
                        const SizedBox(height: 24),
                        _SeekBar(
                          position: state.position,
                          duration: state.duration,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Shuffle: teal when on, grey when off.
                            IconButton(
                              iconSize: 28,
                              color: state.isShuffleOn
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              icon: const Icon(Icons.shuffle_rounded),
                              onPressed: () => context
                                  .read<PlayerBloc>()
                                  .add(const PlayerShuffleToggled()),
                            ),
                            IconButton(
                              iconSize: 32,
                              color: AppColors.textPrimary,
                              icon: const Icon(Icons.skip_previous_rounded),
                              onPressed: () => context
                                  .read<PlayerBloc>()
                                  .add(const PlayerPreviousRequested()),
                            ),
                            _PlayPauseButton(isPlaying: state.isPlaying),
                            IconButton(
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
                            // Repeat: grey = off, teal = all, teal "1" = one.
                            IconButton(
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
                          ],
                        ),
                        const SizedBox(height: 16),
                        _VolumeBar(volume: state.volume),
                        const SizedBox(height: 24),
                      ],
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

// Volume slider: small speaker, slider, big speaker.
class _VolumeBar extends StatelessWidget {
  const _VolumeBar({required this.volume});

  final double volume;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          volume == 0 ? Icons.volume_off_rounded : Icons.volume_down_rounded,
          color: AppColors.textSecondary,
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.textMuted.withAlpha(80),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withAlpha(40),
              trackHeight: 4,
            ),
            child: Slider(
              value: volume,
              min: 0,
              max: 1,
              onChanged: (value) => context
                  .read<PlayerBloc>()
                  .add(PlayerVolumeChanged(value)),
            ),
          ),
        ),
        const Icon(Icons.volume_up_rounded, color: AppColors.textSecondary),
      ],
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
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