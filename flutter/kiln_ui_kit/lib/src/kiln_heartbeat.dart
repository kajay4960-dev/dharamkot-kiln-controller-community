// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'app_theme_controller.dart';

/// The ONE shared RUNNING heartbeat for every kiln dashboard surface.
///
/// Every heartbeat on screen — header RUNNING pill, KILN TEMP hero, zone
/// cards, program status card, STOP control — reads the same [clock], so
/// they swell and settle together instead of drifting as separate
/// animations.
///
/// Gating is the caller's job and must come from the dashboard's single
/// phase source: RUNNING/HOLD only.
/// COMPLETE, STOPPED, IDLE, OFFLINE and FAULT never pass `active: true`.
///
/// Cost: the heartbeat is a state signal that only exists
/// while a firing is RUNNING, and its ticker idles for the rest window of
/// every cycle ([period] − [beat]) — no frames are scheduled between beats.
abstract final class KilnHeartbeat {
  /// One full cycle — calm, ~25 beats per minute.
  static const Duration period = Duration(milliseconds: 2400);

  /// The visible swell; the remainder of [period] is a still rest.
  static const Duration beat = Duration(milliseconds: 1100);

  /// Shared clock; value is the beat intensity in 0..1.
  static final KilnHeartbeatClock clock = KilnHeartbeatClock._();

  /// Intensity at [elapsed] into a cycle: a soft sine² swell, 0 at rest.
  static double intensityAt(Duration elapsed) {
    final cycleUs = period.inMicroseconds;
    final t = elapsed.inMicroseconds % cycleUs;
    final beatUs = beat.inMicroseconds;
    if (t >= beatUs) return 0;
    final s = math.sin(math.pi * t / beatUs);
    return s * s;
  }

  /// Whether heartbeat motion is allowed here. Reduced motion (OS setting)
  /// or the in-app Animations toggle turn the beat into a static accent.
  static bool motionAllowed(BuildContext context) =>
      AppThemeController.motionEnabled &&
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  /// Fixed glow level used when RUNNING but motion is disallowed.
  static const double staticLevel = 0.55;
}

/// Lazily-ticking shared animation behind [KilnHeartbeat.clock].
///
/// Runs only while something listens (a visible RUNNING surface), so the
/// moment the last surface stops being RUNNING the ticker and rest timer are
/// torn down. Within a cycle the ticker runs for [KilnHeartbeat.beat] only;
/// a timer restarts it after the rest.
class KilnHeartbeatClock extends Animation<double>
    with
        AnimationLazyListenerMixin,
        AnimationLocalListenersMixin,
        AnimationLocalStatusListenersMixin {
  KilnHeartbeatClock._();

  Ticker? _ticker;
  Timer? _restTimer;
  double _value = 0;

  @override
  double get value => _value;

  @override
  AnimationStatus get status => AnimationStatus.forward;

  /// True while any surface is subscribed and the beat cycle is live.
  bool get isBeating => _ticker != null;

  @override
  void didStartListening() => _startBeat();

  @override
  void didStopListening() {
    _restTimer?.cancel();
    _restTimer = null;
    _ticker?.dispose();
    _ticker = null;
    _value = 0;
  }

  void _startBeat() {
    _restTimer = null;
    final ticker = _ticker ??= Ticker(_onTick, debugLabel: 'KilnHeartbeat');
    ticker
      ..stop()
      ..start();
  }

  void _onTick(Duration elapsed) {
    if (elapsed >= KilnHeartbeat.beat) {
      _ticker?.stop();
      _set(0);
      _restTimer = Timer(KilnHeartbeat.period - KilnHeartbeat.beat, _startBeat);
      return;
    }
    _set(KilnHeartbeat.intensityAt(elapsed));
  }

  void _set(double v) {
    if (v == _value) return;
    _value = v;
    notifyListeners();
  }
}

/// Wraps a card/pill/button with the shared RUNNING heartbeat glow.
///
/// A soft halo behind [child] and a thin edge ring above it fade with
/// [KilnHeartbeat.clock]. Only opacity animates (cheap compositing); the
/// decorations themselves are painted once. The widget tree keeps the same
/// shape whether or not [active], so toggling RUNNING never remounts
/// [child] or resets its state.
class KilnHeartbeatGlow extends StatelessWidget {
  const KilnHeartbeatGlow({
    super.key,
    required this.active,
    required this.color,
    required this.borderRadius,
    required this.child,
    this.haloBlur = 18,
  });

  /// RUNNING only — see [KilnHeartbeat].
  final bool active;
  final Color color;
  final BorderRadius borderRadius;
  final double haloBlur;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget layer(Widget decoration) {
      if (!active) return const SizedBox.shrink();
      return IgnorePointer(
        child: KilnHeartbeat.motionAllowed(context)
            ? FadeTransition(opacity: KilnHeartbeat.clock, child: decoration)
            : Opacity(opacity: KilnHeartbeat.staticLevel, child: decoration),
      );
    }

    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: layer(
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.34),
                    blurRadius: haloBlur,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
        Positioned.fill(
          child: layer(
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(
                  color: color.withValues(alpha: 0.55),
                  width: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
