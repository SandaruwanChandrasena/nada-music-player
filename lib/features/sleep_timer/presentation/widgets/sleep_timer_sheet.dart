import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/tap_bounce.dart';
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
      // The sheet draws its own background and handle.
      backgroundColor: Colors.transparent,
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

// The sheet: three equal boxes (hour, minute, AM / PM), quick times
// and the button. No timer: the boxes show the phone's time.
// Timer on: they show the set time.
class _SleepTimerSheet extends StatefulWidget {
  const _SleepTimerSheet();

  @override
  State<_SleepTimerSheet> createState() => _SleepTimerSheetState();
}

class _SleepTimerSheetState extends State<_SleepTimerSheet> {
  static const double _itemHeight = 60;
  static const double _boxHeight = _itemHeight * 3;

  late int _hourIndex; // 0 to 11 means 1 to 12
  late int _minute; // 0 to 59
  late int _period; // 0 = AM, 1 = PM

  late final FixedExtentScrollController _hourWheel;
  late final FixedExtentScrollController _minuteWheel;

  // true after the user picks a time.
  bool _touched = false;
  // Refreshes the sheet every second, so "Stops in ..." stays right.
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    // Start at the set time, or at the phone's time now.
    _pick(context.read<SleepTimerCubit>().state.endsAt ?? DateTime.now());

    _hourWheel = FixedExtentScrollController(initialItem: _hourIndex);
    _minuteWheel = FixedExtentScrollController(initialItem: _minute);

    _refresh = Timer.periodic(const Duration(seconds: 1), (_) => _onSecond());
  }

  // Remember this clock time as the picked one.
  void _pick(DateTime time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    _hourIndex = hour12 - 1;
    _minute = time.minute;
    _period = time.hour < 12 ? 0 : 1;
  }

  // Pick this time and turn the wheels to it.
  void _showTime(DateTime time) {
    _pick(time);
    // Read both first: moving a wheel changes these values.
    final hourIndex = _hourIndex;
    final minute = _minute;
    _hourWheel.jumpToItem(hourIndex);
    _minuteWheel.jumpToItem(minute);
  }

  // Until the user picks a time, the wheels follow the phone's clock.
  void _onSecond() {
    if (!mounted) return;
    final isActive = context.read<SleepTimerCubit>().state.isActive;
    final now = DateTime.now();
    if (!isActive && !_touched && now.minute != _minute) _showTime(now);
    setState(() {});
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _hourWheel.dispose();
    _minuteWheel.dispose();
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

  // The next 4 half hours, like 10:30, 11:00, 11:30, 12:00.
  List<DateTime> _quickTimes() {
    final now = DateTime.now();
    final first = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute < 30 ? 30 : 60,
    );
    return [
      for (var i = 0; i < 4; i++) first.add(Duration(minutes: 30 * i)),
    ];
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
    // The boxes show this very minute: there is nothing to set yet.
    final isNow = picked.hour == now.hour && picked.minute == now.minute;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A2C2B), AppColors.surface],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The small handle: swipe down to close.
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // The moon in a soft teal circle.
            Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bedtime_rounded,
                  color: AppColors.glow,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sleep timer',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (endsAt != null) ...[
              const SizedBox(height: 10),
              _buildOnLabel(endsAt),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                _wheelBox(
                  controller: _hourWheel,
                  labels: [for (var h = 1; h <= 12; h++) '$h'],
                  picked: _hourIndex,
                  onPicked: (i) => _hourIndex = i,
                ),
                const SizedBox(
                  width: 14,
                  child: Text(
                    ':',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, color: AppColors.glow),
                  ),
                ),
                _wheelBox(
                  controller: _minuteWheel,
                  labels: [
                    for (var m = 0; m < 60; m++) m.toString().padLeft(2, '0'),
                  ],
                  picked: _minute,
                  onPicked: (i) => _minute = i,
                ),
                const SizedBox(width: 14),
                _periodBox(),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              isNow ? 'Scroll to a later time' : _timeLeftText(picked),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final (i, time) in _quickTimes().indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _quickChip(time, isPicked: time == picked),
                ],
              ],
            ),
            const SizedBox(height: 24),
            TapBounce(
              enabled: !isNow,
              scale: 0.95,
              child: FilledButton(
                // null = the button is grey and off.
                onPressed: isNow
                    ? null
                    : () => Navigator.of(context).pop(_pickedTime()),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(endsAt == null ? 'Set timer' : 'Change time'),
              ),
            ),
            if (endsAt != null) ...[
              const SizedBox(height: 10),
              TapBounce(
                scale: 0.95,
                child: OutlinedButton(
                  onPressed: () {
                    context.read<SleepTimerCubit>().cancel();
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  child: const Text('Turn off timer'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // "On · 10:45 PM" under the title while a timer is on.
  Widget _buildOnLabel(DateTime endsAt) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bedtime_rounded,
              size: 16,
              color: AppColors.glow,
            ),
            const SizedBox(width: 6),
            Text(
              'On · ${_clockText(context, endsAt)}',
              style: const TextStyle(color: AppColors.glow),
            ),
          ],
        ),
      ),
    );
  }

  // A box with one wheel. After the last number comes the first again.
  Widget _wheelBox({
    required FixedExtentScrollController controller,
    required List<String> labels,
    required int picked,
    required void Function(int) onPicked,
  }) {
    return Expanded(
      child: Container(
        height: _boxHeight,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The soft teal band behind the picked number.
            Container(
              height: _itemHeight,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            // A finger on a wheel stops it following the phone's clock.
            Listener(
              onPointerDown: (_) => _touched = true,
              child: ListWheelScrollView.useDelegate(
                controller: controller,
                itemExtent: _itemHeight,
                physics: const FixedExtentScrollPhysics(),
                // % keeps the number inside the list.
                onSelectedItemChanged: (index) =>
                    setState(() => onPicked(index % labels.length)),
                childDelegate: ListWheelChildLoopingListDelegate(
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Center(
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: i == picked ? 34 : 22,
                            color: i == picked
                                ? AppColors.glow
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The third box: AM on top, PM under it. Tap one.
  Widget _periodBox() {
    return Expanded(
      child: Container(
        height: _boxHeight,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _periodButton('AM', 0),
            const SizedBox(height: 6),
            _periodButton('PM', 1),
          ],
        ),
      ),
    );
  }

  Widget _periodButton(String label, int value) {
    final isPicked = _period == value;
    return Expanded(
      child: TapBounce(
        child: TextButton(
          onPressed: () => setState(() {
            _touched = true;
            _period = value;
          }),
          style: TextButton.styleFrom(
            backgroundColor: isPicked ? AppColors.primary : Colors.transparent,
            foregroundColor:
                isPicked ? AppColors.background : AppColors.textMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  // One quick time. Tap it and the boxes show that time.
  Widget _quickChip(DateTime time, {required bool isPicked}) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return Expanded(
      child: TapBounce(
        child: OutlinedButton(
          onPressed: () {
            _touched = true;
            _showTime(time);
            setState(() {});
          },
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: isPicked
                ? AppColors.primary.withValues(alpha: 0.18)
                : Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(
              color: isPicked ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Text('$hour:$minute'),
        ),
      ),
    );
  }
}