// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiln_ui_kit/kiln_ui_kit.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('TemperatureReadout.format shows -- for missing data', () {
    expect(TemperatureReadout.format(null), '--');
    expect(TemperatureReadout.format(1222.6), '1223');
  });

  testWidgets('TemperatureReadout shows value and set point', (tester) async {
    await tester.pumpWidget(
      _host(const TemperatureReadout(temperatureC: 812, setPointC: 900)),
    );
    expect(find.textContaining('812'), findsOneWidget);
    expect(find.text('Set point 900 \u00B0C'), findsOneWidget);
  });

  testWidgets('StatusChip always shows the state word', (tester) async {
    await tester.pumpWidget(_host(const StatusChip(state: 'fault')));
    expect(find.text('FAULT'), findsOneWidget);
  });

  testWidgets('FiringCurveChart paints with and without data', (tester) async {
    await tester.pumpWidget(_host(const FiringCurveChart(measured: [])));
    await tester.pumpWidget(
      _host(
        const FiringCurveChart(
          measured: [CurvePoint(0, 25), CurvePoint(30, 120)],
          planned: [CurvePoint(0, 25), CurvePoint(120, 600)],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('FiringCurvePainter.range rounds to tidy steps', () {
    final r = FiringCurvePainter.range(
      const [CurvePoint(75, 950)],
      const [CurvePoint(10, 20)],
    );
    expect(r.maxMinute, 120);
    expect(r.maxTemp, 1000);
  });

  test('KilnHeartbeat intensity stays in 0..1', () {
    for (var ms = 0; ms < 5000; ms += 50) {
      final v = KilnHeartbeat.intensityAt(Duration(milliseconds: ms));
      expect(v, inInclusiveRange(0, 1));
    }
  });
}
