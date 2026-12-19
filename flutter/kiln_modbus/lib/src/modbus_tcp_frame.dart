// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'modbus_addressing.dart';

/// Modbus TCP ADU (MBAP + PDU) builder/parser aligned with Modbus Poll wire format.
class ModbusTcpFrame {
  ModbusTcpFrame._();

  static const int protocolId = 0;

  /// MBAP length field covers Unit ID (1) + PDU; Modbus PDU max is 253 bytes.
  static const int minMbapLength = 1;
  static const int maxMbapLength = 254;
  static const int minFrameLength = 7;

  /// Builds MBAP header + PDU. Length field = Unit ID (1) + PDU bytes.
  static Uint8List build({
    required int transactionId,
    required int unitId,
    required Uint8List pdu,
  }) {
    final lengthField = 1 + pdu.length;
    final frame = Uint8List(7 + pdu.length);
    frame[0] = (transactionId >> 8) & 0xFF;
    frame[1] = transactionId & 0xFF;
    frame[2] = 0;
    frame[3] = 0;
    frame[4] = (lengthField >> 8) & 0xFF;
    frame[5] = lengthField & 0xFF;
    frame[6] = unitId & 0xFF;
    frame.setRange(7, 7 + pdu.length, pdu);
    return frame;
  }

  static MbapHeader? parseMbap(Uint8List frame) {
    if (frame.length < 7) return null;
    return MbapHeader(
      transactionId: (frame[0] << 8) | frame[1],
      protocolId: (frame[2] << 8) | frame[3],
      length: (frame[4] << 8) | frame[5],
      unitId: frame[6],
    );
  }

  /// Returns total ADU byte count when [buffer] starts with a valid MBAP header
  /// and holds the full frame; otherwise `null` (partial or invalid header).
  static int? validatedFrameLength(List<int> buffer) {
    if (buffer.length < minFrameLength) return null;
    final protocol = (buffer[2] << 8) | buffer[3];
    if (protocol != protocolId) return null;
    final lengthField = (buffer[4] << 8) | buffer[5];
    if (lengthField < minMbapLength || lengthField > maxMbapLength) {
      return null;
    }
    final frameLength = 6 + lengthField;
    if (buffer.length < frameLength) return null;
    return frameLength;
  }

  /// First complete ADU in [buffer] without consuming bytes (for timeout snapshots).
  static Uint8List? peekFirstCompleteFrame(List<int> buffer) {
    final frameLength = validatedFrameLength(buffer);
    if (frameLength == null) return null;
    return Uint8List.fromList(buffer.sublist(0, frameLength));
  }

  /// Pops one complete ADU when [buffer] holds a validated MBAP frame.
  static Uint8List? tryPopFrame(List<int> buffer) {
    final frameLength = validatedFrameLength(buffer);
    if (frameLength == null) return null;
    final frame = Uint8List.fromList(buffer.sublist(0, frameLength));
    buffer.removeRange(0, frameLength);
    return frame;
  }

  static String formatTx({
    required Uint8List frame,
    int? selecRegister,
    int? pduRegister,
    int? writeValue,
  }) {
    final mbap = parseMbap(frame);
    final buf = StringBuffer('TX parsed:\n');
    if (mbap != null) {
      buf
        ..writeln('Transaction ID: ${mbap.transactionId}')
        ..writeln('Protocol ID: ${mbap.protocolId}')
        ..writeln('Length: ${mbap.length} (UnitID + PDU)')
        ..writeln('Unit ID: ${mbap.unitId}');
    }
    if (frame.length > 7) {
      final fc = frame[7];
      buf.writeln(
        'Function: 0x${fc.toRadixString(16).padLeft(2, '0').toUpperCase()}',
      );
      if (frame.length >= 12) {
        final regPdu = (frame[8] << 8) | frame[9];
        final field = (frame[10] << 8) | frame[11];
        buf
          ..writeln(
            'Register (PDU): $regPdu (0x${regPdu.toRadixString(16).padLeft(4, '0').toUpperCase()})',
          )
          ..writeln(fc == 0x06 ? 'Value: $field' : 'Quantity: $field');
      }
    }
    if (selecRegister != null) {
      buf.writeln('Register (manual): $selecRegister');
    }
    if (pduRegister != null) {
      buf.writeln('Register offset: $pduRegister');
    }
    if (writeValue != null) {
      buf.writeln('Write value: $writeValue');
    }
    return buf.toString().trimRight();
  }

  static String formatRx({
    required Uint8List? frame,
    int? responseTimeMs,
    int? timeoutMs,
    String? partialRxHex,
    int? expectedTransactionId,
  }) {
    final buf = StringBuffer('RX parsed:\n');
    if (frame == null) {
      buf.writeln(
        'Complete HEX: TIMEOUT${timeoutMs != null ? ' (${timeoutMs}ms)' : ''}',
      );
      if (partialRxHex != null && partialRxHex.isNotEmpty) {
        buf.writeln('Partial socket bytes: $partialRxHex');
      }
      if (responseTimeMs != null) {
        buf.writeln('Elapsed: ${responseTimeMs}ms');
      }
      return buf.toString().trimRight();
    }

    final mbap = parseMbap(frame);
    if (mbap != null) {
      buf
        ..writeln('Transaction ID: ${mbap.transactionId}')
        ..writeln('Protocol ID: ${mbap.protocolId}')
        ..writeln('Length: ${mbap.length}')
        ..writeln('Unit ID: ${mbap.unitId}');
      if (expectedTransactionId != null &&
          mbap.transactionId != expectedTransactionId) {
        buf.writeln(
          'WARNING: TX ID mismatch (expected $expectedTransactionId)',
        );
      }
    }
    if (frame.length > 7) {
      final fc = frame[7];
      buf.writeln(
        'Function: 0x${fc.toRadixString(16).padLeft(2, '0').toUpperCase()}',
      );
      if ((fc & 0x80) != 0) {
        if (frame.length > 8) {
          buf.writeln('Exception code: ${frame[8]}');
        }
      } else if (fc == 0x03 || fc == 0x04) {
        if (frame.length > 8) {
          buf.writeln('Byte count: ${frame[8]}');
          final values = decodeRegisterValues(frame, fc);
          if (values != null) {
            buf.writeln('Registers: ${values.join(', ')}');
          }
        }
      } else if (fc == 0x06 && frame.length >= 12) {
        final regPdu = (frame[8] << 8) | frame[9];
        final val = (frame[10] << 8) | frame[11];
        buf
          ..writeln('Register (PDU): $regPdu')
          ..writeln('Value: $val')
          ..writeln(
            'Register (manual): '
            '${regPdu + ModbusAddressing.fc06HoldingBase}',
          );
      }
    }
    if (responseTimeMs != null) {
      buf.writeln('Response time: ${responseTimeMs}ms');
    }
    return buf.toString().trimRight();
  }

  static List<int>? decodeRegisterValues(Uint8List frame, int expectedFc) {
    if (frame.length < 9) return null;
    final fc = frame[7];
    if ((fc & 0x80) != 0 || fc != expectedFc) return null;
    final dataLen = frame[8];
    final values = <int>[];
    for (var i = 0; i < dataLen; i += 2) {
      if (9 + i + 1 >= frame.length) break;
      values.add((frame[9 + i] << 8) | frame[9 + i + 1]);
    }
    return values;
  }

  /// Decodes FC01/FC02 coil/discrete bit responses.
  static List<bool>? decodeCoilValues(Uint8List frame, int expectedFc) {
    if (frame.length < 9) return null;
    final fc = frame[7];
    if ((fc & 0x80) != 0 || fc != expectedFc) return null;
    final byteCount = frame[8];
    final bits = <bool>[];
    for (var i = 0; i < byteCount * 8; i++) {
      final byteIndex = i ~/ 8;
      final bitIndex = i % 8;
      if (9 + byteIndex >= frame.length) break;
      bits.add(((frame[9 + byteIndex] >> bitIndex) & 1) == 1);
    }
    return bits;
  }

  static int? exceptionCode(Uint8List frame) {
    if (frame.length < 9) return null;
    if ((frame[7] & 0x80) == 0) return null;
    return frame[8];
  }

  static String? validateResponse(
    Uint8List frame, {
    required int expectedTransactionId,
    required int expectedUnitId,
    int? expectedFunctionCode,
  }) {
    if (frame.length < 8) {
      return 'Response too short (${frame.length} bytes)';
    }
    final mbap = parseMbap(frame);
    if (mbap == null) return 'Invalid MBAP header';
    if (mbap.protocolId != protocolId) {
      return 'Protocol ID ${mbap.protocolId} (expected 0)';
    }
    if (frame.length != 6 + mbap.length) {
      return 'Length ${mbap.length} ≠ frame size ${frame.length - 6}';
    }
    if (mbap.transactionId != expectedTransactionId) {
      return 'Transaction ID ${mbap.transactionId} (expected $expectedTransactionId)';
    }
    if (mbap.unitId != expectedUnitId) {
      return 'Unit ID ${mbap.unitId} (expected $expectedUnitId)';
    }
    final ex = exceptionCode(frame);
    if (ex != null) return null; // valid exception response
    if (expectedFunctionCode != null && frame[7] != expectedFunctionCode) {
      return 'Function ${frame[7]} (expected $expectedFunctionCode)';
    }
    return null;
  }
}

class MbapHeader {
  const MbapHeader({
    required this.transactionId,
    required this.protocolId,
    required this.length,
    required this.unitId,
  });

  final int transactionId;
  final int protocolId;
  final int length;
  final int unitId;
}
