// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'modbus_addressing.dart';

/// Parsed FC06 write-single-register echo from the PID/gateway.
class Fc06Echo {
  const Fc06Echo({
    required this.unitId,
    required this.functionCode,
    required this.registerPdu,
    required this.value,
    required this.selecRegister,
  });

  final int unitId;
  final int functionCode;
  final int registerPdu;
  final int value;
  final int selecRegister;

  /// Extract FC06 echo from a complete Modbus TCP response frame.
  static Fc06Echo? fromFrame(Uint8List frame) {
    if (frame.length < 12) return fromRtu(frame);
    final fc = frame[7];
    if (fc != 0x06) return null;
    final regPdu = (frame[8] << 8) | frame[9];
    final val = (frame[10] << 8) | frame[11];
    return Fc06Echo(
      unitId: frame[6],
      functionCode: fc,
      registerPdu: regPdu,
      value: val,
      selecRegister: regPdu + ModbusAddressing.fc06HoldingBase,
    );
  }

  /// Parse FC06 echo from Modbus RTU frame [unitId][PDU...][CRC].
  static Fc06Echo? fromRtu(Uint8List frame) {
    if (frame.length < 8) return null;
    if (frame[1] != 0x06) return null;
    final regPdu = (frame[2] << 8) | frame[3];
    final val = (frame[4] << 8) | frame[5];
    return Fc06Echo(
      unitId: frame[0],
      functionCode: 0x06,
      registerPdu: regPdu,
      value: val,
      selecRegister: regPdu + ModbusAddressing.fc06HoldingBase,
    );
  }
}
