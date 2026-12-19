// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';

import 'kiln_feature_colors.dart';
import 'kiln_heartbeat.dart';

/// Small pill with a firing state word, coloured by [KilnFeatureColors.forState].
///
/// The word is always shown, so state never depends on colour alone.
/// RUNNING gets the shared heartbeat glow.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.state});

  /// e.g. RUNNING, HOLD, IDLE, COMPLETE, FAULT, OFFLINE.
  final String state;

  @override
  Widget build(BuildContext context) {
    final color = KilnFeatureColors.forState(state);
    final radius = BorderRadius.circular(999);
    return KilnHeartbeatGlow(
      active: state.toUpperCase() == 'RUNNING',
      color: color,
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: radius,
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(
            state.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
