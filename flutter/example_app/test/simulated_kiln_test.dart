// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiln_example_app/main.dart';
import 'package:kiln_example_app/simulated_kiln.dart';

void main() {
  test('PID output is clamped to 0..1', () {
    final pid = Pid(kp: 1, ki: 1, kd: 1);
    expect(pid.update(setPoint: 1000, pv: 0, dtMinutes: 1), 1.0);
    expect(pid.update(setPoint: 0, pv: 1000, dtMinutes: 1), 0.0);
  });

  test('simulated firing tracks the ramp and completes', () {
    final kiln = SimulatedKiln()..start();
    var maxError = 0.0;
    var peak = 0.0;
    while (kiln.state == SimState.running && kiln.minute < 2000) {
      kiln.step(0.5);
      if (kiln.minute > 30) {
        final e = (kiln.setPointC - kiln.temperatureC).abs();
        if (e > maxError) maxError = e;
      }
      if (kiln.temperatureC > peak) peak = kiln.temperatureC;
    }
    expect(kiln.state, SimState.complete);
    expect(maxError, lessThan(15));
    expect(peak, lessThan(1020));
  });

  test('software limit trips FAULT and cuts the simulated heater', () {
    final kiln = SimulatedKiln(profile: const [Segment(600, 1200, 0)])..start();
    while (kiln.state == SimState.running && kiln.minute < 2000) {
      kiln.step(1);
    }
    expect(kiln.state, SimState.fault);
    expect(kiln.heater, 0);
  });

  test('heater is zero after stop', () {
    final kiln = SimulatedKiln()..start();
    kiln.step(5);
    kiln.stop();
    kiln.step(5);
    expect(kiln.heater, 0);
    expect(kiln.state, SimState.idle);
  });

  testWidgets('dashboard shows the simulation banner and starts', (
    tester,
  ) async {
    await tester.pumpWidget(const KilnDemoApp());
    expect(find.textContaining('SIMULATION'), findsOneWidget);
    expect(find.text('IDLE'), findsOneWidget);
    await tester.tap(find.text('Start simulation'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('RUNNING'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(find.text('IDLE'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
