// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:async';

/// Retries an async Modbus read with exponential backoff (200 → 500 → 1000 ms).
///
/// Does not tear down the socket — callers decide whether to disconnect after
/// all attempts fail.
class ModbusRetry {
  ModbusRetry._();

  static const List<Duration> defaultBackoff = [
    Duration(milliseconds: 200),
    Duration(milliseconds: 500),
    Duration(milliseconds: 1000),
  ];

  /// Runs [action] up to `backoff.length + 1` attempts.
  /// Returns the first successful result; rethrows the last error.
  static Future<T> run<T>(
    Future<T> Function(int attempt) action, {
    List<Duration> backoff = defaultBackoff,
    bool Function(Object error)? shouldRetry,
  }) async {
    Object? lastError;
    StackTrace? lastStack;
    final maxAttempts = backoff.length + 1;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        return await action(attempt);
      } catch (e, st) {
        lastError = e;
        lastStack = st;
        final retryable = shouldRetry?.call(e) ?? true;
        if (!retryable || attempt >= backoff.length) break;
        await Future<void>.delayed(backoff[attempt]);
      }
    }
    Error.throwWithStackTrace(lastError!, lastStack ?? StackTrace.current);
  }
}
