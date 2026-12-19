// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

/// SIMULATION ONLY. A made-up kiln and a textbook PID loop for learning.
///
/// Nothing here talks to hardware, and the gains and thermal constants are
/// invented. They do not transfer to a real kiln. See SAFETY.md.
library;

import 'dart:math' as math;

/// One firing segment: ramp at [rateCPerHour] to [targetC], then hold.
class Segment {
  const Segment(this.rateCPerHour, this.targetC, this.holdMinutes);
  final double rateCPerHour;
  final double targetC;
  final double holdMinutes;
}

/// Example bisque-style profile (illustrative numbers only).
const demoProfile = [Segment(100, 600, 0), Segment(120, 1000, 10)];

/// Textbook PID with output clamped to 0..1, integral anti-windup and
/// derivative on measurement (no kick when the set point steps).
class Pid {
  Pid({required this.kp, required this.ki, required this.kd});

  final double kp, ki, kd;
  double _integral = 0;
  double? _lastPv;

  void reset() {
    _integral = 0;
    _lastPv = null;
  }

  /// Returns heater demand 0..1. [dtMinutes] is the step length.
  double update({
    required double setPoint,
    required double pv,
    required double dtMinutes,
  }) {
    final error = setPoint - pv;
    final derivative = _lastPv == null ? 0.0 : -(pv - _lastPv!) / dtMinutes;
    _lastPv = pv;
    _integral = (_integral + ki * error * dtMinutes).clamp(0.0, 1.0);
    return (kp * error + _integral + kd * derivative).clamp(0.0, 1.0);
  }
}

/// First-order thermal model: heat in from the element, heat lost to the
/// room in proportion to the temperature difference.
class ThermalModel {
  ThermalModel({
    this.ambientC = 25,
    this.lossPerMinute = 0.004,
    this.maxEquilibriumC = 1600,
  }) : temperatureC = ambientC;

  final double ambientC;
  final double lossPerMinute;
  final double maxEquilibriumC;
  double temperatureC;

  double get _fullPowerRate => lossPerMinute * (maxEquilibriumC - ambientC);

  void step(double heater, double dtMinutes) {
    final dT =
        heater * _fullPowerRate - lossPerMinute * (temperatureC - ambientC);
    temperatureC += dT * dtMinutes;
  }
}

enum SimState { idle, running, complete, fault }

/// Runs [profile] on a [ThermalModel] with a [Pid]. Call [step] on a timer.
class SimulatedKiln {
  SimulatedKiln({this.profile = demoProfile, this.softwareLimitC = 1050})
    : model = ThermalModel(),
      pid = Pid(kp: 0.06, ki: 0.002, kd: 0.1);

  final List<Segment> profile;

  /// Demo software limit. A real kiln needs an independent HARDWARE limit;
  /// software alone is never enough.
  final double softwareLimitC;

  /// The hold starts once the temperature is within this band of the target.
  static const double soakBandC = 10;

  final ThermalModel model;
  final Pid pid;

  SimState state = SimState.idle;
  double minute = 0;
  double setPointC = 25;
  double heater = 0;
  int segmentIndex = 0;
  double _held = 0;

  double get temperatureC => model.temperatureC;

  void start() {
    if (state == SimState.running) return;
    model.temperatureC = model.ambientC;
    pid.reset();
    minute = 0;
    setPointC = model.ambientC;
    segmentIndex = 0;
    _held = 0;
    state = SimState.running;
  }

  void stop() {
    heater = 0;
    if (state == SimState.running) state = SimState.idle;
  }

  /// Advances the simulation by [dtMinutes] of kiln time.
  void step(double dtMinutes) {
    if (state != SimState.running) {
      heater = 0;
      model.step(0, dtMinutes);
      minute += dtMinutes;
      return;
    }
    final seg = profile[segmentIndex];
    if (setPointC < seg.targetC) {
      setPointC = math.min(
        seg.targetC,
        setPointC + seg.rateCPerHour / 60 * dtMinutes,
      );
    } else if (model.temperatureC >= seg.targetC - soakBandC) {
      // Guaranteed soak: the hold only counts once the kiln is near target.
      _held += dtMinutes;
      if (_held >= seg.holdMinutes) {
        _held = 0;
        segmentIndex++;
        if (segmentIndex >= profile.length) {
          state = SimState.complete;
          heater = 0;
          return;
        }
      }
    }
    heater = pid.update(
      setPoint: setPointC,
      pv: model.temperatureC,
      dtMinutes: dtMinutes,
    );
    model.step(heater, dtMinutes);
    minute += dtMinutes;
    if (model.temperatureC > softwareLimitC) {
      state = SimState.fault;
      heater = 0;
    }
  }

  /// Planned set-point curve for the chart, as (minute, temperature) pairs.
  List<(double, double)> plannedCurve() {
    var t = 0.0;
    var temp = model.ambientC;
    final out = [(t, temp)];
    for (final s in profile) {
      t += (s.targetC - temp).abs() / s.rateCPerHour * 60;
      temp = s.targetC;
      out.add((t, temp));
      if (s.holdMinutes > 0) {
        t += s.holdMinutes;
        out.add((t, temp));
      }
    }
    return out;
  }
}
