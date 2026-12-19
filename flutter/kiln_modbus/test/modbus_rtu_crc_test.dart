// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'package:kiln_modbus/src/modbus_rtu_crc.dart';
import 'package:kiln_modbus/src/modbus_rtu_frame.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ModbusRtuCrc', () {
    test('CRC-16/MODBUS check value', () {
      // Standard catalogue check: CRC of ASCII "123456789" is 0x4B37.
      expect(ModbusRtuCrc.compute('123456789'.codeUnits), 0x4B37);
    });

    test('read request frame gets CRC low byte first', () {
      // Unit 1, FC03, start 0, quantity 10 -> CRC 0xCDC5, sent as C5 CD.
      final frame = ModbusRtuFrame.build(
        unitId: 1,
        pdu: Uint8List.fromList([0x03, 0x00, 0x00, 0x00, 0x0A]),
      );
      expect(frame.sublist(6), [0xC5, 0xCD]);
      expect(ModbusRtuCrc.verify(frame), isTrue);
    });
  });
}
