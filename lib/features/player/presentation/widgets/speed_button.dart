import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
import '../bloc/player_bloc.dart';

// The slider and the - + buttons move between these two speeds.
const _minSpeed = 0.5;
const _maxSpeed = 2.0;
const _step = 0.05;

// Quick buttons under the slider.
const _presets = [0.75, 1.0, 1.25, 1.5, 2.0];

// Keeps a speed on a clean 0.05 step and inside the range.
double _clean(double speed) =>
    (speed.clamp(_minSpeed, _maxSpeed) * 20).round() / 20;

// Short text: 1.0 -> "1x", 1.25 -> "1.25x".
String _shortLabel(double speed) =>
    speed == speed.roundToDouble() ? '${speed.toInt()}x' : '${speed}x';

// Round speed button on Now Playing. Tap it to open the speed sheet.
class SpeedButton extends StatelessWidget {
  const SpeedButton({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocSelector = redraw only when this one value (speed) changes.
    return BlocSelector<PlayerBloc, PlayerState, double>(
      selector: (state) => state.speed,
      builder: (context, speed) {
        return IconButton(
          tooltip: 'Playback speed',
          icon: Text(
            _shortLabel(speed),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.glow,
            fixedSize: const Size(52, 52),
          ),
          onPressed: () {
            final bloc = context.read<PlayerBloc>();
            showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              showDragHandle: true,
              backgroundColor: AppColors.surface,
              builder: (_) => _SpeedSheet(bloc: bloc),
            );
          },
        );
      },
    );
  }
}

// The sheet: big number, slider with - and +, then quick buttons.
class _SpeedSheet extends StatefulWidget {
  const _SpeedSheet({required this.bloc});

  final PlayerBloc bloc;

  @override
  State<_SpeedSheet> createState() => _SpeedSheetState();
}

class _SpeedSheetState extends State<_SpeedSheet> {
  // The number shown in the sheet. It follows the finger while dragging.
  late double _speed = widget.bloc.state.speed;

  // Moves the number and the slider only. The song does not change yet.
  void _preview(double speed) => setState(() => _speed = _clean(speed));

  // Moves the sheet and changes the song speed.
  void _apply(double speed) {
    _preview(speed);
    widget.bloc.add(PlayerSpeedChanged(_speed));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        children: [
          const Text(
            'Playback speed',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            '${_speed.toStringAsFixed(2)}x',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.glow,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _roundButton(Icons.remove, 'Slower', _speed - _step),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.divider,
                    thumbColor: AppColors.primary,
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                  ),
                  child: Slider(
                    min: _minSpeed,
                    max: _maxSpeed,
                    divisions: ((_maxSpeed - _minSpeed) / _step).round(),
                    value: _speed,
                    onChanged: _preview,
                    // Change the song only when the finger lifts.
                    onChangeEnd: _apply,
                  ),
                ),
              ),
              _roundButton(Icons.add, 'Faster', _speed + _step),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < _presets.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _preset(_presets[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // The - and + buttons.
  Widget _roundButton(IconData icon, String tooltip, double target) {
    return TapBounce(
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textPrimary,
          fixedSize: const Size(44, 44),
        ),
        onPressed: () => _apply(target),
      ),
    );
  }

  // One quick button. The current speed is teal.
  Widget _preset(double speed) {
    final selected = speed == _speed;
    return TapBounce(
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: selected ? AppColors.primary : AppColors.card,
          foregroundColor:
              selected ? AppColors.background : AppColors.textPrimary,
          minimumSize: const Size(0, 44),
          padding: EdgeInsets.zero,
        ),
        onPressed: () => _apply(speed),
        child: Text('$speed'),
      ),
    );
  }
}