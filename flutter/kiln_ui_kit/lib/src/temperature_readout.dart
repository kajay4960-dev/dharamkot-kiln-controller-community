// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';

import 'kiln_feature_colors.dart';

/// Large kiln temperature with its set point underneath.
///
/// Shows "--" when [temperatureC] is null (sensor missing or no data yet),
/// never a stale or made-up number.
class TemperatureReadout extends StatelessWidget {
  const TemperatureReadout({
    super.key,
    required this.temperatureC,
    this.setPointC,
    this.label = 'Kiln temperature',
  });

  final double? temperatureC;
  final double? setPointC;
  final String label;

  static String format(double? c) => c == null ? '--' : '${c.round()}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = format(temperatureC);
    return Semantics(
      label: temperatureC == null
          ? '$label unavailable'
          : '$label $value degrees Celsius',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: KilnFeatureColors.temperature,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(text: ' \u00B0C', style: theme.textTheme.titleLarge),
              ],
            ),
          ),
          if (setPointC != null)
            Text(
              'Set point ${format(setPointC)} \u00B0C',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: KilnFeatureColors.target,
              ),
            ),
        ],
      ),
    );
  }
}
