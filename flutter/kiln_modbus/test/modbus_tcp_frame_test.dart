// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiln_modbus/kiln_modbus.dart';

void main() {
  group('ModbusTcpFrame', () {
    test('builds an FC04 read request with a correct MBAP header', () {
      // Read 2 input registers from PDU offset 0 on unit 1.
      final frame = ModbusTcpFrame.build(
        transactionId: 0x1234,
        unitId: 1,
        pdu: Uint8List.fromList([0x04, 0x00, 0x00, 0x00, 0x02]),
      );
      expect(
        ModbusProtocol.toHex(frame),
        '12 34 00 00 00 06 01 04 00 00 00 02',
      );

      final header = ModbusTcpFrame.parseMbap(frame)!;
      expect(header.transactionId, 0x1234);
      expect(header.protocolId, 0);
      expect(header.length, 6);
      expect(header.unitId, 1);
    });

    test('decodes register values from a read response', () {
      // Response: 2 registers, 812 (0x032C) and 900 (0x0384).
      final rx = Uint8List.fromList([
        0,
        1,
        0,
        0,
        0,
        7,
        1,
        0x04,
        4,
        0x03,
        0x2C,
        0x03,
        0x84,
      ]);
      expect(ModbusTcpFrame.decodeRegisterValues(rx, 0x04), [812, 900]);
      expect(ModbusTcpFrame.exceptionCode(rx), isNull);
    });

    test('reports an exception response', () {
      final rx = Uint8List.fromList([0, 1, 0, 0, 0, 3, 1, 0x84, 0x02]);
      expect(ModbusTcpFrame.exceptionCode(rx), 2);
      expect(
        ModbusExceptionDecode.labelForExceptionCode(2),
        contains('Illegal Data Address'),
      );
    });
  });

  group('ModbusAddressing', () {
    test('maps manual register numbers to PDU offsets', () {
      expect(ModbusAddressing.inputOffset(30003), 2);
      expect(ModbusAddressing.selecToPdu(40010), 10);
      expect(ModbusAddressing.selecToPdu(400704), 704);
    });
  });

  group('ModbusRtuFrame', () {
    test('round-trips a read response through tryPopFrame', () {
      final rx = ModbusRtuFrame.build(
        unitId: 1,
        pdu: Uint8List.fromList([0x03, 2, 0x03, 0x2C]),
      );
      final buffer = <int>[...rx];
      final popped = ModbusRtuFrame.tryPopFrame(buffer, expectedUnitId: 1);
      expect(popped, isNotNull);
      expect(buffer, isEmpty);
      expect(ModbusRtuFrame.decodeRegisterValues(popped!, 0x03), [812]);
    });

    test('drops a frame with a bad CRC', () {
      final rx = ModbusRtuFrame.build(
        unitId: 1,
        pdu: Uint8List.fromList([0x03, 2, 0x03, 0x2C]),
      );
      rx[rx.length - 1] ^= 0xFF;
      expect(ModbusRtuFrame.tryPopFrame(<int>[...rx]), isNull);
    });
  });
}
