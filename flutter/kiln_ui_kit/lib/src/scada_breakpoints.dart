// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Shared layout breakpoints — mobile values are the source of truth;
/// desktop only expands spacing and column count.
abstract final class ScadaBreakpoints {
  /// Large phones (Pro Max / Plus / Ultra) — 2-column settings grids.
  static const double largePhone = 390;
  static const double compact = 600;
  static const double medium = 900;
  static const double expanded = 1200;
  static const double wide = 1440;

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isCompact(BuildContext context) => widthOf(context) < compact;

  static bool isMedium(BuildContext context) =>
      widthOf(context) >= compact && widthOf(context) < medium;

  static bool isExpanded(BuildContext context) => widthOf(context) >= medium;

  static bool isWideDesktop(BuildContext context) =>
      widthOf(context) >= expanded;

  static bool isUltraWide(BuildContext context) => widthOf(context) >= wide;

  /// Pointer-first surfaces (web + desktop targets).
  static bool get prefersPointer =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux;

  /// Column count for grids — identical on phone, expands only on wide screens.
  static int columnsFor(
    BuildContext context, {
    int phone = 1,
    int tablet = 2,
    int desktop = 3,
    int wide = 3,
  }) {
    final w = widthOf(context);
    if (w < compact) return phone;
    if (w < medium) return tablet;
    if (w < expanded) return desktop;
    return wide;
  }

  static int clampedColumns(
    BuildContext context, {
    required int itemCount,
    int max = 4,
  }) {
    final cols = columnsFor(
      context,
      phone: 1,
      tablet: 2,
      desktop: 3,
      wide: max,
    );
    return cols.clamp(1, itemCount);
  }
}
