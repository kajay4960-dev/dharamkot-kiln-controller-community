// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'modbus_protocol.dart';
import 'modbus_rtu_crc.dart';

/// Modbus RTU ADU builder/parser (unit ID + PDU + CRC).
class ModbusRtuFrame {
  ModbusRtuFrame._();

  static Uint8List build({required int unitId, required Uint8List pdu}) {
    final body = Uint8List(1 + pdu.length);
    body[0] = unitId;
    body.setRange(1, 1 + pdu.length, pdu);
    final crc = ModbusRtuCrc.compute(body);
    final frame = Uint8List(body.length + 2);
    frame.setRange(0, body.length, body);
    frame[body.length] = crc & 0xFF;
    frame[body.length + 1] = (crc >> 8) & 0xFF;
    return frame;
  }

  /// Minimum RTU response length for a given function code.
  static int minFrameLength(int functionCode, {bool isException = false}) {
    if (isException) return 5; // unit + fc|0x80 + ex + crc
    return switch (functionCode) {
      0x01 || 0x02 => 6,
      0x03 || 0x04 => 7,
      0x05 || 0x06 => 8,
      0x10 => 8,
      _ => 5,
    };
  }

  /// Pops one complete RTU frame when enough bytes are buffered.
  static Uint8List? tryPopFrame(List<int> buffer, {int? expectedUnitId}) {
    if (buffer.length < 5) return null;
    final unitId = buffer[0];
    if (expectedUnitId != null && unitId != expectedUnitId) {
      buffer.removeAt(0);
      return null;
    }
    final fc = buffer[1];
    final isException = (fc & ModbusProtocol.exceptionBit) != 0;
    final len = isException ? 5 : _responseLength(buffer, fc & 0x7F);
    if (len < 5 || buffer.length < len) return null;
    final baseFc = fc & 0x7F;
    if (!isException && (baseFc == 0x03 || baseFc == 0x04)) {
      if (!_couldBeReadResponse(buffer, len)) {
        buffer.removeAt(0);
        return null;
      }
    }
    final frame = Uint8List.fromList(buffer.sublist(0, len));
    if (!ModbusRtuCrc.verify(frame)) {
      buffer.removeAt(0);
      return null;
    }
    buffer.removeRange(0, len);
    return frame;
  }

  static int _responseLength(List<int> buffer, int baseFc) {
    if (buffer.length < 3) return 5;
    return switch (baseFc) {
      0x01 || 0x02 || 0x03 || 0x04 => 3 + buffer[2] + 2,
      0x05 || 0x06 || 0x0F || 0x10 => 8,
      _ => 5,
    };
  }

  /// FC03/04 responses carry an even byte count; 8-byte ADUs are read requests/echoes.
  static bool _couldBeReadResponse(List<int> buffer, int len) {
    if (len == 8) return false;
    if (len < 7) return false;
    final byteCount = buffer[2];
    return byteCount >= 2 &&
        byteCount <= 250 &&
        byteCount.isEven &&
        len == 3 + byteCount + 2;
  }

  static int? exceptionCode(Uint8List frame) {
    if (frame.length < 5) return null;
    if ((frame[1] & ModbusProtocol.exceptionBit) == 0) return null;
    return frame[2];
  }

  static List<int> decodeRegisterValues(Uint8List frame, int expectedFc) {
    if (frame.length < 5) return [];
    final fc = frame[1];
    if ((fc & 0x80) != 0 || fc != expectedFc) return [];
    final dataLen = frame[2];
    final values = <int>[];
    for (var i = 0; i < dataLen; i += 2) {
      final idx = 3 + i;
      if (idx + 1 >= frame.length - 2) break;
      values.add((frame[idx] << 8) | frame[idx + 1]);
    }
    return values;
  }

  static List<bool> decodeCoilValues(Uint8List frame, int expectedFc) {
    if (frame.length < 5) return [];
    final fc = frame[1];
    if ((fc & 0x80) != 0 || fc != expectedFc) return [];
    final byteCount = frame[2];
    final bits = <bool>[];
    for (var i = 0; i < byteCount * 8; i++) {
      final byteIndex = i ~/ 8;
      final bitIndex = i % 8;
      if (3 + byteIndex >= frame.length - 2) break;
      bits.add(((frame[3 + byteIndex] >> bitIndex) & 1) == 1);
    }
    return bits;
  }
}
