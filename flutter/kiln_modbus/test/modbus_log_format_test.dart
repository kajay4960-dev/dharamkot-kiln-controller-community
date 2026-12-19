// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'package:kiln_modbus/src/modbus_request_log.dart';
import 'package:kiln_modbus/src/modbus_log_format.dart';
import 'package:kiln_modbus/src/modbus_rtu_frame.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TCP log shows CRC N/A and does not run RTU CRC', () {
    final log = ModbusRequestLog(
      id: '1',
      timestamp: DateTime(2026, 7, 1, 12, 0, 0),
      severity: ModbusLogSeverity.success,
      operation: 'READ',
      transport: ModbusTransport.tcp,
      transactionId: 42,
      unitId: 1,
      functionCode: 0x04,
      txHex: '00 2A 00 00 00 06 01 04 00 00 00 0C',
      rxHex: '00 2A 00 00 00 1B 01 04 18 00 64',
      responseTimeMs: 85,
    );

    expect(ModbusLogFormat.transportLabel(log), 'Modbus TCP');
    expect(ModbusLogFormat.crcLabel(log), 'N/A (Modbus TCP)');
    expect(ModbusLogFormat.readWriteStatus(log), 'READ OK');
  });

  test('RTU log computes CRC from RX frame', () {
    final frame = ModbusRtuFrame.build(
      unitId: 1,
      pdu: Uint8List.fromList([0x04, 0x02, 0x00, 0x64, 0x00, 0x01]),
    );
    final rxHex = frame
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');

    final log = ModbusRequestLog(
      id: '2',
      timestamp: DateTime.now(),
      severity: ModbusLogSeverity.success,
      operation: 'READ',
      transport: ModbusTransport.rtu,
      unitId: 1,
      functionCode: 0x04,
      rxHex: rxHex,
    );

    expect(ModbusLogFormat.transportLabel(log), 'Modbus RTU');
    expect(ModbusLogFormat.crcLabel(log), startsWith('OK'));
  });

  test('infers TCP from MBAP header when transport unset', () {
    final log = ModbusRequestLog(
      id: '3',
      timestamp: DateTime.now(),
      severity: ModbusLogSeverity.success,
      operation: 'READ',
      txHex: '00 01 00 00 00 06 01 04 00 00 00 0C',
    );

    expect(ModbusLogFormat.isTcp(log), isTrue);
    expect(ModbusLogFormat.crcLabel(log), 'N/A (Modbus TCP)');
  });
}
