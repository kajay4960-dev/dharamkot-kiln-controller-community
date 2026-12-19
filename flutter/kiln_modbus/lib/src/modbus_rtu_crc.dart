// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

/// Modbus RTU CRC-16 (polynomial 0xA001).
class ModbusRtuCrc {
  ModbusRtuCrc._();

  static int compute(List<int> data) {
    var crc = 0xFFFF;
    for (final byte in data) {
      crc ^= byte;
      for (var i = 0; i < 8; i++) {
        if ((crc & 0x0001) != 0) {
          crc = (crc >> 1) ^ 0xA001;
        } else {
          crc >>= 1;
        }
      }
    }
    return crc & 0xFFFF;
  }

  static bool verify(Uint8List frame) {
    if (frame.length < 4) return false;
    final payload = frame.sublist(0, frame.length - 2);
    final expected = compute(payload);
    final actual = frame[frame.length - 2] | (frame[frame.length - 1] << 8);
    return expected == actual;
  }
}
