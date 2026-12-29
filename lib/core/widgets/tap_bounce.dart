import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/bloc/vibration_cubit.dart';

// Wrap a button or a row with this. It shrinks while pressed and springs back.
// The child still handles the tap itself.
class TapBounce extends StatefulWidget {
  const TapBounce({
    super.key,
    required this.child,
    this.buzz = false,
    this.enabled = true,
    this.scale = 0.88,
  });

  final Widget child;
  // true = a short vibration too (if it is on in Settings).
  final bool buzz;
  // false = no effect, for a grey button.
  final bool enabled;
  // Size while pressed. Use about 0.97 for wide rows.
  final double scale;

  @override
  State<TapBounce> createState() => _TapBounceState();
}

class _TapBounceState extends State<TapBounce> {
  // Where the finger touched. null = not pressed.
  Offset? _start;

  void _release() {
    if (_start != null) setState(() => _start = null);
  }

  @override
  Widget build(BuildContext context) {
    // Animations off: the button does not shrink. The buzz still works.
    final still = MediaQuery.disableAnimationsOf(context);
    // Listener only watches the finger. It does not take the tap away.
    return Listener(
      onPointerDown: (event) {
        if (widget.enabled) setState(() => _start = event.position);
      },
      onPointerMove: (event) {
        // The finger moved: this is a scroll, not a tap.
        final start = _start;
        if (start != null &&
            (event.position - start).distance > kTouchSlop) {
          _release();
        }
      },
      onPointerUp: (_) {
        if (_start != null &&
            widget.buzz &&
            context.read<VibrationCubit>().state) {
          HapticFeedback.lightImpact();
        }
        _release();
      },
      onPointerCancel: (_) => _release(),
      child: AnimatedScale(
        scale: _start == null || still ? 1 : widget.scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}