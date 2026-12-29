import 'package:material_ui/material_ui.dart';
import 'package:volume_controller/volume_controller.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';

// Round volume button on Now Playing. Tap it to open the volume sheet.
class VolumeButton extends StatelessWidget {
  const VolumeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Volume',
      icon: const Icon(Icons.volume_up_rounded),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.glow,
        fixedSize: const Size(52, 52),
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: AppColors.surface,
        builder: (_) => const _VolumeSheet(),
      ),
    );
  }
}

// The sheet: a slider that shows and changes the PHONE's media volume,
// so it moves together with the phone's volume buttons.
class _VolumeSheet extends StatefulWidget {
  const _VolumeSheet();

  @override
  State<_VolumeSheet> createState() => _VolumeSheetState();
}

class _VolumeSheetState extends State<_VolumeSheet> {
  // The volume before mute. It is static, so unmute still works
  // after the sheet is closed and opened again.
  static double _lastVolume = 0.5;

  double _volume = 0.5;

  @override
  void initState() {
    super.initState();
    final controller = VolumeController.instance;
    // No Android volume pop-up when we move our own slider.
    controller.showSystemUI = false;
    // Called at start, and every time the phone volume changes.
    controller.addListener((volume) {
      if (!mounted) return;
      setState(() {
        _volume = volume;
        if (volume > 0) _lastVolume = volume;
      });
    }, fetchInitialVolume: true);
  }

  @override
  void dispose() {
    VolumeController.instance.removeListener();
    super.dispose();
  }

  void _setVolume(double volume) {
    setState(() => _volume = volume);
    VolumeController.instance.setVolume(volume);
  }

  // Speaker tapped: mute, or go back to the volume before mute.
  void _toggleMute() {
    if (_volume > 0) {
      _lastVolume = _volume;
      _setVolume(0);
    } else {
      _setVolume(_lastVolume);
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = _volume == 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Volume',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${(_volume * 100).round()}%',
                style: const TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Speaker with a line through it = muted.
              TapBounce(
                child: IconButton(
                  tooltip: muted ? 'Unmute' : 'Mute',
                  icon: Icon(
                    muted ? Icons.volume_off_rounded : Icons.volume_down_rounded,
                  ),
                  color: muted ? AppColors.primary : AppColors.textSecondary,
                  onPressed: _toggleMute,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.textMuted.withAlpha(80),
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withAlpha(40),
                    trackHeight: 8,
                  ),
                  child: Slider(
                    value: _volume.clamp(0.0, 1.0).toDouble(),
                    onChanged: _setVolume,
                  ),
                ),
              ),
              const Icon(
                Icons.volume_up_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}