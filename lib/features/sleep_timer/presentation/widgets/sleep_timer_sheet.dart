import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/sleep_timer_cubit.dart';

// "10:30 PM"
String _clockText(BuildContext context, DateTime time) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: false,
  );
}

// The button on Now Playing. It shows the stop time while one is set.
class SleepTimerButton extends StatelessWidget {
  const SleepTimerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SleepTimerCubit, SleepTimerState>(
      builder: (context, timer) {
        final endsAt = timer.endsAt;
        return OutlinedButton.icon(
          onPressed: () => _openSheet(context),
          icon: const Icon(Icons.bedtime_outlined),
          label: Text(
            endsAt == null
                ? 'Sleep timer'
                : 'Stops ${_clockText(context, endsAt)}',
          ),
        );
      },
    );
  }

  // Opens the sheet. After "Set" it closes and a message shows.
  Future<void> _openSheet(BuildContext context) async {
    final cubit = context.read<SleepTimerCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      builder: (_) => const _SleepTimerSheet(),
    );

    // null = the sheet was closed without "Set".
    if (picked == null || !context.mounted) return;
    cubit.startAt(picked);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Music will stop at ${_clockText(context, picked)}'),
      ),
    );
  }
}

// Three scroll wheels: hour, minute, AM / PM.
class _SleepTimerSheet extends StatefulWidget {
  const _SleepTimerSheet();

  @override
  State<_SleepTimerSheet> createState() => _SleepTimerSheetState();
}

class _SleepTimerSheetState extends State<_SleepTimerSheet> {
  static const double _itemHeight = 48;

  late int _hourIndex; // 0 to 11 means 1 to 12
  late int _minute; // 0 to 59
  late int _period; // 0 = AM, 1 = PM

  late final FixedExtentScrollController _hourWheel;
  late final FixedExtentScrollController _minuteWheel;
  late final FixedExtentScrollController _periodWheel;

  @override
  void initState() {
    super.initState();
    // Start at the set time, or 30 minutes from now.
    final start = context.read<SleepTimerCubit>().state.endsAt ??
        DateTime.now().add(const Duration(minutes: 30));
    final hour12 = start.hour % 12 == 0 ? 12 : start.hour % 12;
    _hourIndex = hour12 - 1;
    _minute = start.minute;
    _period = start.hour < 12 ? 0 : 1;

    _hourWheel = FixedExtentScrollController(initialItem: _hourIndex);
    _minuteWheel = FixedExtentScrollController(initialItem: _minute);
    _periodWheel = FixedExtentScrollController(initialItem: _period);
  }

  @override
  void dispose() {
    _hourWheel.dispose();
    _minuteWheel.dispose();
    _periodWheel.dispose();
    super.dispose();
  }

  // The next time the clock shows the picked values, at second 0.
  DateTime _pickedTime() {
    final hour12 = _hourIndex + 1;
    final hour24 = (hour12 % 12) + (_period == 1 ? 12 : 0);
    final now = DateTime.now();
    var time = DateTime(now.year, now.month, now.day, hour24, _minute);
    // Already passed today: use tomorrow.
    if (!time.isAfter(now)) {
      time = DateTime(now.year, now.month, now.day + 1, hour24, _minute);
    }
    return time;
  }

  @override
  Widget build(BuildContext context) {
    final isActive = context.watch<SleepTimerCubit>().state.isActive;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Stop music at',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _itemHeight * 3,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The box behind the picked time.
                Container(
                  height: _itemHeight,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                  ),
                ),
                Row(
                  children: [
                    _wheel(
                      controller: _hourWheel,
                      labels: [for (var h = 1; h <= 12; h++) '$h'],
                      picked: _hourIndex,
                      onPicked: (i) => _hourIndex = i,
                      loops: true,
                    ),
                    _wheel(
                      controller: _minuteWheel,
                      labels: [
                        for (var m = 0; m < 60; m++)
                          m.toString().padLeft(2, '0'),
                      ],
                      picked: _minute,
                      onPicked: (i) => _minute = i,
                      loops: true,
                    ),
                    _wheel(
                      controller: _periodWheel,
                      labels: const ['AM', 'PM'],
                      picked: _period,
                      onPicked: (i) => _period = i,
                      loops: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_pickedTime()),
            child: const Text('Set'),
          ),
          if (isActive)
            TextButton(
              onPressed: () {
                context.read<SleepTimerCubit>().cancel();
                Navigator.of(context).pop();
              },
              child: const Text('Turn off'),
            ),
        ],
      ),
    );
  }

  // One wheel. loops = after the last number comes the first again.
  Widget _wheel({
    required FixedExtentScrollController controller,
    required List<String> labels,
    required int picked,
    required void Function(int) onPicked,
    required bool loops,
  }) {
    final items = [
      for (var i = 0; i < labels.length; i++)
        Center(
          child: Text(
            labels[i],
            style: TextStyle(
              fontSize: i == picked ? 26 : 18,
              color: i == picked ? AppColors.glow : AppColors.textMuted,
            ),
          ),
        ),
    ];

    return Expanded(
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: _itemHeight,
        physics: const FixedExtentScrollPhysics(),
        // % keeps the number inside the list on a looping wheel.
        onSelectedItemChanged: (index) =>
            setState(() => onPicked(index % labels.length)),
        childDelegate: loops
            ? ListWheelChildLoopingListDelegate(children: items)
            : ListWheelChildListDelegate(children: items),
      ),
    );
  }
}