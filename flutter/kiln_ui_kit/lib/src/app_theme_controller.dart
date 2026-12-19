// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global appearance state.
///
/// Theme is fully automatic — the device/system appearance
/// (`prefers-color-scheme` equivalent on native: `PlatformDispatcher.
/// platformBrightness`) is the single source of truth. There is no manual
/// toggle and nothing is persisted; [resolvedBrightness] is updated only by
/// [updateFromPlatformBrightness], called once at startup and again every
/// time `didChangePlatformBrightness` fires (call it from your app's
/// `WidgetsBindingObserver`). Widgets read [isLight] / [pick] to resolve
/// colours, and [appearanceListenable] rebuilds the app on a change.
class AppThemeController {
  AppThemeController._();

  static final AppThemeController instance = AppThemeController._();

  static const String _animationsKey = 'app_animations_enabled_v1';

  /// Always [ThemeMode.system] — kept only so existing call sites that read
  /// `mode` still compile; the actual switch happens via [resolvedBrightness].
  final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(
    ThemeMode.system,
  );

  final ValueNotifier<bool> animationsEnabled = ValueNotifier<bool>(true);

  /// The single source of truth for light vs. dark — mirrors the device's
  /// current system appearance. Never set directly from UI.
  final ValueNotifier<Brightness> resolvedBrightness =
      ValueNotifier<Brightness>(
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
      );

  static bool get isLight =>
      instance.resolvedBrightness.value == Brightness.light;

  /// Resolve a value pair by current device appearance.
  static T pick<T>(T light, T dark) => isLight ? light : dark;

  /// Whether Material and glass motion effects are enabled.
  ///
  /// Apple HIG (Motion / Accessibility): motion must never be forced on people
  /// who turned on **Reduce Motion**, so the system flag always wins over the
  /// in-app animations preference.
  static bool get motionEnabled =>
      instance.animationsEnabled.value && !systemReduceMotion;

  /// iOS/Android "Reduce Motion" (`disableAnimations`) accessibility flag.
  static bool get systemReduceMotion => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  /// iOS "Increase Contrast" / Android high-contrast text.
  static bool get systemHighContrast => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .highContrast;

  static const Duration motionDuration = Duration(milliseconds: 250);

  static Duration get animDuration =>
      motionEnabled ? motionDuration : Duration.zero;

  /// Combined listenable for [MaterialApp] rebuilds.
  Listenable get appearanceListenable =>
      Listenable.merge([mode, resolvedBrightness, animationsEnabled]);

  /// Device appearance changed (initial read, or a live OS change while the
  /// app is open). No-ops if unchanged so listeners don't rebuild for free.
  void updateFromPlatformBrightness(Brightness brightness) {
    if (resolvedBrightness.value == brightness) return;
    resolvedBrightness.value = brightness;
  }

  /// Load persisted preferences. Call before the first frame paints.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      animationsEnabled.value = prefs.getBool(_animationsKey) ?? true;
    } catch (_) {
      // Keep defaults if prefs are unavailable.
    }

    updateFromPlatformBrightness(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
  }

  Future<void> setAnimationsEnabled(bool enabled) async {
    if (animationsEnabled.value == enabled) return;
    animationsEnabled.value = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_animationsKey, enabled);
    } catch (_) {}
  }
}
