// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

/// User-facing Modbus exception and transport error decoding.
class ModbusExceptionDecode {
  ModbusExceptionDecode._();

  static const Map<int, String> modbusExceptionLabels = {
    1: 'Illegal Function — FC not supported by slave',
    2: 'Illegal Data Address — register/coil out of range',
    3: 'Illegal Data Value — value rejected by slave',
    4: 'Slave Device Failure — PID internal fault',
  };

  static String? labelForExceptionCode(int? code) {
    if (code == null) return null;
    return modbusExceptionLabels[code] ??
        'Unknown Modbus exception $code (0x${code.toRadixString(16).padLeft(2, '0')})';
  }

  static String describe({int? exceptionCode, String? transportMessage}) {
    if (exceptionCode != null) {
      return labelForExceptionCode(exceptionCode) ??
          'Modbus exception $exceptionCode';
    }
    if (transportMessage == null || transportMessage.isEmpty) {
      return 'No Modbus response';
    }
    final lower = transportMessage.toLowerCase();
    if (lower.contains('timeout') || lower.contains('timed out')) {
      return 'Timeout — no RX within configured budget (gateway up, PID silent?)';
    }
    if (lower.contains('crc')) {
      return 'RTU CRC error — baud/parity/stop mismatch or electrical noise';
    }
    if (lower.contains('refused') || lower.contains('errno = 61')) {
      return 'TCP connection refused — check gateway IP/port 502';
    }
    if (lower.contains('socket closed') ||
        lower.contains('not connected') ||
        lower.contains('connection reset')) {
      return 'Transport closed — socket dropped before response';
    }
    return transportMessage;
  }
}
