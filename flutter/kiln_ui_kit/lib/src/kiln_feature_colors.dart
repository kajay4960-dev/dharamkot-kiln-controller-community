// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'package:flutter/cupertino.dart';

import 'app_theme_controller.dart';

/// One colour per meaning across a kiln app: firing states, alerts, actions
/// and data features.
///
/// Rules every screen must follow:
/// * Never reuse a colour for a second meaning. Green = Running only, red =
///   danger only (stop / fault / alarm / destructive action).
/// * Orange ([temperature]) is heat and never appears on an alert.
/// * Colour is never the only signal: every coloured state also shows its
///   word ("Paused", "Offline") and, where there is room, its SF Symbol.
/// * Getters marked "Same colour as ..." are deliberate aliases: the meaning
///   is the same, so the colour is the same. Use the getter that names what
///   you are drawing, so a later change follows the meaning.
///
/// Light values are text-safe on white (>= 4.5:1, except where noted);
/// dark values are bright enough for >= 4.5:1 on #1C1C1E.
class KilnFeatureColors {
  KilnFeatureColors._();

  static Color _pick(int light, int dark) =>
      Color(AppThemeController.isLight ? light : dark);

  // ---------------------------------------------------------------------------
  // Core palette.
  // ---------------------------------------------------------------------------

  /// Firing status "Running" (ramping / heating). Also the Start firing
  /// action via [start]. Not Completed: that is [completed].
  /// Light #248A3D (4.4:1, just under AA for small text), dark #30D158.
  static Color get running => _pick(0xFF248A3D, 0xFF30D158);

  /// Connection "Cloud". Light #0071A4, dark #64D2FF.
  static Color get cloud => _pick(0xFF0071A4, 0xFF64D2FF);

  /// Kiln temperature (actual / PV) and the Actual graph line. Heat only:
  /// never used for warnings. Light #C93400, dark #FF9F0A.
  static Color get temperature => _pick(0xFFC93400, 0xFFFF9F0A);

  /// Target / SV, the Program graph line, the current step and Skip step.
  /// Also [program] and [scheduled]. Light #5856D6, dark #7D7AFF.
  static Color get target => _pick(0xFF5856D6, 0xFF7D7AFF);

  /// Heater output %, SSR on, and the contactor ON ([contactor]): power
  /// going to the elements. Light #A05A00, dark #FFD60A.
  static Color get output => _pick(0xFFA05A00, 0xFFFFD60A);

  /// Rate of rise ("Rising 130°C/h"). Light #0C7C8C, dark #40C8E0.
  static Color get rate => _pick(0xFF0C7C8C, 0xFF40C8E0);

  /// Time left / elapsed, the progress bar, and the Soaking state
  /// ([soaking]). Light #8944AB, dark #DA8FFF.
  static Color get time => _pick(0xFF8944AB, 0xFFDA8FFF);

  /// Sensor / thermocouple health (OK). Light #00857C, dark #66D4CF.
  static Color get sensor => _pick(0xFF00857C, 0xFF66D4CF);

  /// Control mode (Auto / Manual). Light #7F6545, dark #C9A97C.
  static Color get mode => _pick(0xFF7F6545, 0xFFC9A97C);

  /// Links, app tint, selected filters ("All details ›", range picker), and
  /// info notices ([info]). Light #007AFF (4.0:1, under AA for small text), dark #0A84FF.
  static Color get link => _pick(0xFF007AFF, 0xFF0A84FF);

  /// Danger only: Stop firing, fault, error, alarm, emergency stop, and
  /// destructive actions ([destructive]). Light #D70015, dark #FF4245.
  static Color get stop => _pick(0xFFD70015, 0xFFFF4245);

  /// Idle firing state, "None" values, finished steps.
  /// #8E8E93 in both modes (3.3:1 on white: use for icons / large text).
  static Color get idle => const Color(0xFF8E8E93);

  // ---------------------------------------------------------------------------
  // Firing states.
  // ---------------------------------------------------------------------------

  /// Firing finished normally ("Complete", "Done", program OVER). Lime, so it
  /// never reads as [running] green. Light #4A6B00, dark #C2E86A.
  /// Symbol: checkmark.circle.
  static Color get completed => _pick(0xFF4A6B00, 0xFFC2E86A);

  /// Soak / hold segment ("Soaking", controller HOLD/HOLDING). Same colour as
  /// [time] on purpose: a soak is a timed hold. Symbol: timer.
  static Color get soaking => time;

  /// Cooling down after (or between) firings. Navy / ice blue, kept apart from
  /// [cloud] cyan, which sits next to the status chip. Light #2F4F8F,
  /// dark #B5D3F5. Symbol: snowflake or arrow.down.
  static Color get cooling => _pick(0xFF2F4F8F, 0xFFB5D3F5);

  /// Paused by the user (program on hold, can resume). Not an alarm. Gold, away from [warning] pink.
  /// Light #7A6500, dark #D8B850. Symbol: pause.circle.
  static Color get paused => _pick(0xFF7A6500, 0xFFD8B850);

  /// Stopped by the user: a normal end, not a fault, so never red. Warm grey.
  /// Light #74685E, dark #C2B5A8. Symbol: stop.circle.
  static Color get stoppedByUser => _pick(0xFF74685E, 0xFFC2B5A8);

  /// Delayed / scheduled start ("Starts 06:00"). Same colour as [target]: a
  /// program is armed and waiting, like "Ready to fire". Symbol: clock.
  static Color get scheduled => target;

  /// Kiln or controller offline / disconnected / no data / reconnecting.
  /// Slate grey, never red (offline is not a fault); dim stale values too.
  /// Light #56657A, dark #8796AD. Symbol: wifi.slash.
  static Color get offline => _pick(0xFF56657A, 0xFF8796AD);

  // ---------------------------------------------------------------------------
  // Alerts.
  // ---------------------------------------------------------------------------

  /// Warning / attention (recoverable fault, ramp deviation, cloud off,
  /// known issues). Raspberry pink: orange is heat and amber/yellow is heater
  /// output, so warnings get their own hue. Light #B8124F, dark #FF6F9C.
  /// Symbol: exclamationmark.triangle. Critical alarms use [stop].
  static Color get warning => _pick(0xFFB8124F, 0xFFFF6F9C);

  /// Info notices. Same colour as [link], as iOS draws ⓘ in the tint; always
  /// paired with info.circle so it never reads as a plain link.
  static Color get info => link;

  /// Success (saved, verified, update installed, fixed). Same colour as
  /// [completed]: finished OK. Symbol: checkmark.
  static Color get success => completed;

  // ---------------------------------------------------------------------------
  // Actions.
  // ---------------------------------------------------------------------------

  /// Start firing / Resume button. Same colour as [running]: it starts it.
  static Color get start => running;

  /// Delete / remove / reset and other irreversible actions (Apple's
  /// destructive role). Same colour as [stop]: danger. Always text-labelled
  /// and confirmed.
  static Color get destructive => stop;

  // ---------------------------------------------------------------------------
  // Data features (icon tiles, readings).
  // ---------------------------------------------------------------------------

  /// Energy / power meter readings (kW, kWh, voltage, current). Orchid; not
  /// yellow (that is heater output) and not orange (that is heat).
  /// Light #A3168C, dark #F77ACB. Symbol: bolt.
  static Color get energy => _pick(0xFFA3168C, 0xFFF77ACB);

  /// Firing cost (₹ per firing / kWh price). Jade money green, not
  /// [running] green and not brand ember. Light #0F6E5A, dark #4FD1A8.
  static Color get cost => _pick(0xFF0F6E5A, 0xFF4FD1A8);

  /// Main contactor ON. Same colour as [output]: the contactor closes the
  /// heater power path, like SSR on. OFF uses [idle], tripped uses [stop];
  /// always show the words ON / OFF.
  static Color get contactor => output;

  /// Program / profile items (program list curve, step badges, profile
  /// icons). Same colour as [target]: the program is the plan of targets.
  static Color get program => target;

  /// System / admin items: firmware, account / user, device tools, about.
  /// Neutral grey tile like iOS Settings > General. Light #636366,
  /// dark #AEAEB2. Badges on top use [info] (update available),
  /// [success] (up to date) or [stop] (update failed).
  static Color get system => _pick(0xFF636366, 0xFFAEAEB2);

  /// Firmware / update icon tile. Same colour as [system].
  static Color get firmware => system;

  /// Account / user / access icon tile. Same colour as [system].
  static Color get account => system;

  // ---------------------------------------------------------------------------
  // Firing-state mapping.
  // ---------------------------------------------------------------------------

  /// Colour for a firing / run state string (for example a controller's
  /// RUN/HOLD/STOP or an app's own phase names). Case, spaces
  /// and dashes are ignored ("READY TO FIRE" == "ready_to_fire").
  ///
  /// Unknown or empty states fall back to [idle]. Callers that know a hold
  /// is a user pause must pass "PAUSED".
  static Color forState(String? state) {
    final s = (state ?? '').trim().toUpperCase().replaceAll(
      RegExp(r'[\s\-]+'),
      '_',
    );
    return switch (s) {
      'RUNNING' || 'RUN' || 'RAMPING' || 'HEATING' || 'FIRING' => running,
      'SOAKING' || 'SOAK' || 'HOLD' || 'HOLDING' => soaking,
      'COOLING' || 'COOL' || 'COOLDOWN' => cooling,
      'PAUSED' || 'PAUSE' => paused,
      'COMPLETE' || 'COMPLETED' || 'DONE' || 'FINISHED' || 'OVER' => completed,
      'STOPPED' ||
      'STOP' ||
      'CANCELLED' ||
      'CANCELED' ||
      'ABORTED' => stoppedByUser,
      'READY' ||
      'READY_TO_FIRE' ||
      'PROGRAM_SELECTED' ||
      'PROFILE_LOADED' ||
      'SCHEDULED' ||
      'DELAYED' ||
      'DELAYED_START' ||
      'WAITING' => scheduled,
      'OFFLINE' ||
      'KILN_OFFLINE' ||
      'DISCONNECTED' ||
      'NO_DATA' ||
      'CONNECTING' ||
      'RECONNECTING' => offline,
      'FAULT' || 'ERROR' || 'ALARM' || 'EMERGENCY_STOP' || 'E_STOP' => stop,
      'WARNING' || 'WARN' => warning,
      _ => idle,
    };
  }
}
