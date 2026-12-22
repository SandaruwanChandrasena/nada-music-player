import 'dart:async';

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
        // No timer: a round icon.
        if (endsAt == null) {
          return IconButton(
            tooltip: 'Sleep timer',
            icon: const Icon(Icons.bedtime_outlined),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.card,
              foregroundColor: AppColors.glow,
              fixedSize: const Size(52, 52),
            ),
            onPressed: () => _openSheet(context),
          );
        }
        // Timer on: a longer button with the stop time.
        return FilledButton.icon(
          onPressed: () => _openSheet(context),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.glow,
            minimumSize: const Size(52, 52),
          ),
          icon: const Icon(Icons.bedtime_rounded),
          label: Text('Stops ${_clockText(context, endsAt)}'),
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
      showDragHandle: true,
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

// The sheet: the set time (if any), three wheels, time left and the button.
// No timer: the wheels show the phone's time. Timer on: they show the set time.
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

  // true after the user moves a wheel.
  bool _scrolled = false;
  // Refreshes the sheet every second, so "Stops in ..." stays right.
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    // Start at the set time, or at the phone's time now.
    _pick(context.read<SleepTimerCubit>().state.endsAt ?? DateTime.now());

    _hourWheel = FixedExtentScrollController(initialItem: _hourIndex);
    _minuteWheel = FixedExtentScrollController(initialItem: _minute);
    _periodWheel = FixedExtentScrollController(initialItem: _period);

    _refresh = Timer.periodic(const Duration(seconds: 1), (_) => _onSecond());
  }

  // Remember this clock time as the picked one.
  void _pick(DateTime time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    _hourIndex = hour12 - 1;
    _minute = time.minute;
    _period = time.hour < 12 ? 0 : 1;
  }

  // While the user has not moved a wheel, the wheels follow the phone's clock.
  void _onSecond() {
    if (!mounted) return;
    final isActive = context.read<SleepTimerCubit>().state.isActive;
    final now = DateTime.now();
    if (!isActive && !_scrolled && now.minute != _minute) {
      _pick(now);
      _hourWheel.jumpToItem(_hourIndex);
      _minuteWheel.jumpToItem(_minute);
      _periodWheel.jumpToItem(_period);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _refresh?.cancel();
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

  // "Stops in 25 min" or "Stops in 4 h 9 min".
  String _timeLeftText(DateTime time) {
    final total = (time.difference(DateTime.now()).inSeconds / 60).ceil();
    final hours = total ~/ 60;
    final minutes = total % 60;
    if (hours == 0) return 'Stops in $minutes min';
    return 'Stops in $hours h $minutes min';
  }

  @override
  Widget build(BuildContext context) {
    final endsAt = context.watch<SleepTimerCubit>().state.endsAt;
    final picked = _pickedTime();
    final now = DateTime.now();
    // The wheels show this very minute: there is nothing to set yet.
    final isNow = picked.hour == now.hour && picked.minute == now.minute;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.bedtime_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Sleep timer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Timer on: show the set time and "Turn off".
          if (endsAt != null) ...[
            _buildActiveCard(endsAt),
            const SizedBox(height: 16),
          ],
          const Row(
            children: [
              _WheelName('Hour'),
              _WheelName('Minute'),
              _WheelName('AM / PM'),
            ],
          ),
          const SizedBox(height: 4),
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
                // A finger on a wheel stops it following the phone's clock.
                Listener(
                  onPointerDown: (_) => _scrolled = true,
                  child: Row(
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isNow ? 'Scroll to a later time' : _timeLeftText(picked),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            // null = the button is grey and off.
            onPressed: isNow
                ? null
                : () => Navigator.of(context).pop(_pickedTime()),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(endsAt == null ? 'Set timer' : 'Change time'),
          ),
        ],
      ),
    );
  }

  // The card at the top while a timer is on.
  Widget _buildActiveCard(DateTime endsAt) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Music stops at',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  _clockText(context, endsAt),
                  style: const TextStyle(fontSize: 22, color: AppColors.glow),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
              context.read<SleepTimerCubit>().cancel();
              Navigator.of(context).pop();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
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
// The small name above a wheel.
class _WheelName extends StatelessWidget {
  const _WheelName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
    );
  }
}