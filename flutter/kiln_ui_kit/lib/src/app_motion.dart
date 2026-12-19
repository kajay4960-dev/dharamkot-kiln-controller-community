// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'package:flutter/widgets.dart';

import 'app_theme_controller.dart';

/// Motion rules shared by every screen:
///
/// 1. Never linear: ease out, a fast start and a soft stop ([curve]).
/// 2. Lists don't drop in all at once: items are [staggerStep] apart ([StaggerIn]).
/// 3. Buttons have a press: scale down a little, then spring back ([pressScale], [springBack]).
/// 4. Keep it short: 200 to 300 ms ([fast], [base], [slow]), never a full second.
/// 5. Menus and sheets open from where you tapped (Flutter's popup menus already anchor at
///    their button; custom ones set `alignment` / `transformOrigin` to the trigger).
///
/// Endless indicators (RUNNING heartbeat, spinners, skeleton shimmer) are not transitions
/// and keep their own period. Reduce Motion always wins.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 300);

  /// Ease out: fast start, soft stop.
  static const Curve curve = Curves.easeOutCubic;

  /// Release of a press: settles back with a small overshoot.
  static const Curve springBack = Curves.easeOutBack;

  /// Same spring, for the reverse direction of a controller that runs 0 -> pressed.
  static const Curve springBackReverse = Curves.easeInBack;

  /// How far a pressed button shrinks.
  static const double pressScale = 0.96;

  /// Press-in is near instant so the tap feels answered; the release is [base].
  static const Duration pressIn = Duration(milliseconds: 90);

  /// Gap between list items as they come in, and the last item that still waits.
  static const Duration staggerStep = Duration(milliseconds: 30);
  static const int staggerMax = 10;

  static Duration staggerDelay(int index) =>
      staggerStep * (index.clamp(0, staggerMax));
}

/// Fades a list item in from 8 px below, [AppMotion.staggerStep] after the one before it.
/// Plays once per item (scrolling back up does not replay it) and not at all under
/// Reduce Motion. Use it in an `itemBuilder`: `StaggerIn(index: i, child: row)`.
class StaggerIn extends StatefulWidget {
  const StaggerIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.base,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: AppMotion.curve,
  );

  @override
  void initState() {
    super.initState();
    // Only items on screen when the list first builds wait their turn; later ones
    // (scrolled into view) come in straight away.
    final first = widget.index <= AppMotion.staggerMax;
    if (!AppThemeController.motionEnabled || !first) {
      _c.value = 1;
      return;
    }
    Future<void>.delayed(AppMotion.staggerDelay(widget.index), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - _t.value)),
          child: child,
        ),
      ),
    );
  }
}
