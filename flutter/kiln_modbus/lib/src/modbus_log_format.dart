// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'modbus_request_log.dart';
import 'modbus_rtu_crc.dart';

/// Transport-aware formatting for Modbus debug output — TCP has no CRC.
class ModbusLogFormat {
  ModbusLogFormat._();

  static bool isTcp(ModbusRequestLog entry) {
    if (entry.transport == ModbusTransport.tcp) return true;
    if (entry.transport == ModbusTransport.rtu) return false;
    if (entry.transactionId != null) return true;
    if (entry.txHex != null && _looksLikeTcpMbap(entry.txHex!)) return true;
    if (entry.rxHex != null && _looksLikeTcpMbap(entry.rxHex!)) return true;
    return false;
  }

  static String transportLabel(ModbusRequestLog entry) =>
      isTcp(entry) ? 'Modbus TCP' : 'Modbus RTU';

  static String readWriteStatus(ModbusRequestLog entry) {
    if (entry.exceptionCode != null) {
      return 'FAIL (exception ${entry.exceptionCode})';
    }
    return switch (entry.severity) {
      ModbusLogSeverity.success => entry.isWrite ? 'WRITE OK' : 'READ OK',
      ModbusLogSeverity.warning => 'WARNING',
      ModbusLogSeverity.error => entry.isWriteFail ? 'WRITE FAIL' : 'FAIL',
      ModbusLogSeverity.info => entry.operation,
    };
  }

  /// CRC label for debug panel — N/A for TCP, computed for RTU.
  static String? crcLabel(ModbusRequestLog entry) {
    if (isTcp(entry)) return 'N/A (Modbus TCP)';
    final hex = entry.rxHex;
    if (hex == null) return null;
    return _rtuCrcStatus(hex) ?? 'N/A';
  }

  static bool _looksLikeTcpMbap(String hex) {
    final bytes = _parseHex(hex);
    if (bytes == null || bytes.length < 6) return false;
    return bytes[2] == 0 && bytes[3] == 0;
  }

  static String? _rtuCrcStatus(String hex) {
    final bytes = _parseHex(hex);
    if (bytes == null || bytes.length < 4) return null;
    final frame = Uint8List.fromList(bytes);
    final ok = ModbusRtuCrc.verify(frame);
    final computed = ModbusRtuCrc.compute(frame.sublist(0, frame.length - 2));
    return ok
        ? 'OK (0x${computed.toRadixString(16).padLeft(4, '0').toUpperCase()})'
        : 'FAIL (computed 0x${computed.toRadixString(16).padLeft(4, '0').toUpperCase()})';
  }

  static List<int>? _parseHex(String hex) {
    try {
      return hex
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty)
          .map((p) => int.parse(p, radix: 16))
          .toList();
    } catch (_) {
      return null;
    }
  }
}
