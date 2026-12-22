import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/sleep_timer_cubit.dart';

// Opens the sleep timer sheet from the bottom of the screen.
Future<void> showSleepTimerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // Lets the sheet move up when the keyboard opens.
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    builder: (_) => const _SleepTimerSheet(),
  );
}

// Quick buttons, a roller (tap the middle number to type), Start, and
// "Music will stop at ..." while a timer is running.
class _SleepTimerSheet extends StatefulWidget {
  const _SleepTimerSheet();

  @override
  State<_SleepTimerSheet> createState() => _SleepTimerSheetState();
}

class _SleepTimerSheetState extends State<_SleepTimerSheet> {
  static const int _maxMinutes = 180;
  static const double _itemHeight = 40;
  static const double _rollerHeight = _itemHeight * 5;
  static const List<int> _quickTimes = [15, 30, 45, 60];

  int _minutes = 25; // the number picked on the roller or typed
  bool _isTyping = false;
  late FixedExtentScrollController _roller;
  final TextEditingController _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    // If a timer is running, start the roller at the time left.
    final timer = context.read<SleepTimerCubit>().state;
    if (timer.isActive) {
      final left = (timer.remaining.inSeconds / 60).ceil();
      _minutes = left.clamp(1, _maxMinutes).toInt();
    }
    // Item 0 is "1 min", so the index is minutes - 1.
    _roller = FixedExtentScrollController(initialItem: _minutes - 1);
  }

  @override
  void dispose() {
    _roller.dispose();
    _text.dispose();
    super.dispose();
  }

  // Middle number tapped: show a text box and the number keyboard.
  void _startTyping() {
    _text.text = '$_minutes';
    // Select all, so typing replaces the old number.
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
    setState(() => _isTyping = true);
  }

  // Back to the roller, showing the current number.
  void _stopTyping() {
    if (!_isTyping) return;
    _roller.dispose();
    _roller = FixedExtentScrollController(initialItem: _minutes - 1);
    setState(() => _isTyping = false);
  }

  void _onTyped(String value) {
    final number = int.tryParse(value);
    if (number == null) return; // empty box: keep the old number
    _minutes = number.clamp(1, _maxMinutes).toInt();
  }

  void _onRollerTap(TapUpDetails details) {
    // How many rows above or below the middle was the tap?
    final rows =
        ((details.localPosition.dy - _rollerHeight / 2) / _itemHeight).round();
    if (rows == 0) {
      _startTyping();
      return;
    }
    final item = (_minutes - 1 + rows).clamp(0, _maxMinutes - 1).toInt();
    _roller.animateToItem(
      item,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _start() {
    _stopTyping();
    context.read<SleepTimerCubit>().start(Duration(minutes: _minutes));
  }

  // A quick button: move the roller there and start at once.
  void _startQuick(int minutes) {
    if (_isTyping) {
      _minutes = minutes;
      _stopTyping();
    } else {
      _roller.jumpToItem(minutes - 1);
      setState(() => _minutes = minutes);
    }
    context.read<SleepTimerCubit>().start(Duration(minutes: minutes));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        // Space for the keyboard.
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Sleep timer',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final time in _quickTimes)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _QuickButton(
                      minutes: time,
                      isPicked: time == _minutes,
                      onTap: () => _startQuick(time),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _rollerHeight,
            child: _isTyping ? _buildTextBox() : _buildRoller(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _start, child: const Text('Start')),
          // Only this part changes while the timer counts down.
          BlocBuilder<SleepTimerCubit, SleepTimerState>(
            builder: (context, timer) {
              final endsAt = timer.endsAt;
              if (endsAt == null) return const SizedBox.shrink();
              // Like "4:30 PM", or "16:30" if the phone uses 24 hours.
              final stopTime =
                  MaterialLocalizations.of(context).formatTimeOfDay(
                TimeOfDay.fromDateTime(endsAt),
                alwaysUse24HourFormat:
                    MediaQuery.alwaysUse24HourFormatOf(context),
              );
              return Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    'Music will stop at $stopTime',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () => context.read<SleepTimerCubit>().cancel(),
                    child: const Text('Turn off'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // The scroll wheel, with a teal box around the middle number.
  Widget _buildRoller() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 160,
          height: _itemHeight,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: _onRollerTap,
          child: ListWheelScrollView.useDelegate(
            controller: _roller,
            itemExtent: _itemHeight,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) =>
                setState(() => _minutes = index + 1),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: _maxMinutes,
              builder: (context, index) {
                final isMiddle = index + 1 == _minutes;
                return Center(
                  child: Text(
                    isMiddle ? '${index + 1} min' : '${index + 1}',
                    style: TextStyle(
                      fontSize: isMiddle ? 20 : 16,
                      color: isMiddle ? AppColors.glow : AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Shown after tapping the middle number.
  Widget _buildTextBox() {
    return Center(
      child: SizedBox(
        width: 160,
        child: TextField(
          controller: _text,
          autofocus: true,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          // Numbers only, up to 3 digits.
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          style: const TextStyle(fontSize: 24, color: AppColors.glow),
          decoration: const InputDecoration(
            suffixText: 'min',
            helperText: '1 to 180',
          ),
          onChanged: _onTyped,
          onSubmitted: (_) => _stopTyping(),
        ),
      ),
    );
  }
}

// One of the 15 / 30 / 45 / 60 buttons. Teal when its number is picked.
class _QuickButton extends StatelessWidget {
  const _QuickButton({
    required this.minutes,
    required this.isPicked,
    required this.onTap,
  });

  final int minutes;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPicked ? AppColors.primary : AppColors.card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            '$minutes',
            textAlign: TextAlign.center,
            style: TextStyle(
              // Text on teal is dark.
              color: isPicked ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}