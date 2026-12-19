// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kiln_ui_kit/kiln_ui_kit.dart';

import 'simulated_kiln.dart';

void main() => runApp(const KilnDemoApp());

class KilnDemoApp extends StatelessWidget {
  const KilnDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiln simulator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFFC93400)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF9F0A),
        brightness: Brightness.dark,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.tick = const Duration(milliseconds: 100),
  });

  /// Real time per simulation step. Each step is [minutesPerTick] kiln minutes.
  final Duration tick;
  static const double minutesPerTick = 1;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final kiln = SimulatedKiln();
  final measured = <CurvePoint>[];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.tick, (_) => _step());
  }

  void _step() {
    if (kiln.state != SimState.running) return;
    setState(() {
      kiln.step(DashboardPage.minutesPerTick);
      measured.add(CurvePoint(kiln.minute, kiln.temperatureC));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _stateWord => switch (kiln.state) {
    SimState.idle => 'IDLE',
    SimState.running => 'RUNNING',
    SimState.complete => 'COMPLETE',
    SimState.fault => 'FAULT',
  };

  @override
  Widget build(BuildContext context) {
    final planned = [
      for (final (m, t) in kiln.plannedCurve()) CurvePoint(m, t),
    ];
    final running = kiln.state == SimState.running;
    final h = (kiln.minute ~/ 60).toString();
    final m = (kiln.minute % 60).round().toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(title: const Text('Kiln simulator')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _SimulationBanner(),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TemperatureReadout(
                  temperatureC: kiln.temperatureC,
                  setPointC: running ? kiln.setPointC : null,
                ),
              ),
              StatusChip(state: _stateWord),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Elapsed $h:$m   Heater ${(kiln.heater * 100).round()}%   '
            'Segment ${kiln.segmentIndex + 1}/${kiln.profile.length}',
          ),
          const SizedBox(height: 16),
          FiringCurveChart(measured: measured, planned: planned),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton(
                onPressed: running
                    ? null
                    : () => setState(() {
                        measured.clear();
                        kiln.start();
                      }),
                child: const Text('Start simulation'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: running ? () => setState(kiln.stop) : null,
                child: const Text('Stop'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimulationBanner extends StatelessWidget {
  const _SimulationBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'SIMULATION. No hardware is connected. One second here is about '
        'ten minutes of kiln time.',
        style: TextStyle(color: scheme.onTertiaryContainer),
      ),
    );
  }
}
