import 'package:flutter/rendering.dart' show ScrollCacheExtent, ScrollDirection;
import 'package:material_ui/material_ui.dart';

// Lists use this so a row is built only when it comes on screen.
// Then we can see its small pop.
const popCacheExtent = ScrollCacheExtent.pixels(0);

// A list row that comes up with a small bump while you scroll down.
// No bump when the screen opens, or when you scroll up.
class ScrollPop extends StatefulWidget {
  const ScrollPop({super.key, required this.child});

  final Widget child;

  @override
  State<ScrollPop> createState() => _ScrollPopState();
}

class _ScrollPopState extends State<ScrollPop> {
  // Decided once, when the row first appears.
  bool? _pop;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "reverse" = the list is moving up, so the user is going down.
    // Also no bump if the phone has animations turned off.
    _pop ??= Scrollable.maybeOf(context)?.position.userScrollDirection ==
            ScrollDirection.reverse &&
        !MediaQuery.disableAnimationsOf(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_pop != true) return widget.child;
    // value goes from 0 to 1 one time. easeOutBack makes the small bump.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      // child is built only once, so this stays light.
      child: widget.child,
      // The row slides up and grows from 90% to full size.
      builder: (context, value, child) => Transform.translate(
        offset: Offset(0, 36 * (1 - value)),
        child: Transform.scale(scale: 0.9 + 0.1 * value, child: child),
      ),
    );
  }
}