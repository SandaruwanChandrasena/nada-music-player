import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/player_bloc.dart';

// The speeds the user can pick.
const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

// 1.0 -> "1x", 1.25 -> "1.25x".
String _label(double speed) =>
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
            _label(speed),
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

// The sheet: six speeds, two in a row. The current one is teal.
class _SpeedSheet extends StatelessWidget {
  const _SpeedSheet({required this.bloc});

  final PlayerBloc bloc;

  @override
  Widget build(BuildContext context) {
    final current = bloc.state.speed;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Playback speed',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                _label(current),
                style: const TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _speeds.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _choice(context, _speeds[i], current)),
                  const SizedBox(width: 10),
                  Expanded(child: _choice(context, _speeds[i + 1], current)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // One speed button. Tap it to use the speed and close the sheet.
  Widget _choice(BuildContext context, double speed, double current) {
    final selected = speed == current;
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: selected ? AppColors.primary : AppColors.card,
        foregroundColor:
            selected ? AppColors.background : AppColors.textPrimary,
        minimumSize: const Size.fromHeight(48),
      ),
      onPressed: () {
        bloc.add(PlayerSpeedChanged(speed));
        Navigator.of(context).pop();
      },
      child: Text(_label(speed)),
    );
  }
}