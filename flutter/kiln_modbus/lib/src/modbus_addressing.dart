// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

/// Converts manual-style register numbers (Modicon 3xxxx/4xxxx) to Modbus PDU offsets.
///
/// Manual addresses follow the common convention (used e.g. in Selec manuals):
/// - Input registers: 30001+
/// - Holding registers: 40001+
/// - Coils: 1+
class ModbusAddressing {
  ModbusAddressing._();

  static const int inputRegisterBase = 30001;
  static const int holdingRegisterBase = 40001;

  /// Manual wire base (40192 -> PDU 0x00C0).
  static const int holdingPduBase = 40000;

  /// Extended FLOAT variable bank base (Selec 6-digit "400xxx" registers).
  /// The manual's hex proves the offset: 400704 → 0x2C0 = 704 (i.e. −400000),
  /// NOT −40000. Anything at/above this value is a FLOAT-bank holding register.
  static const int floatHoldingPduBase = 400000;
  static const int fc06HoldingBase = holdingPduBase;
  static const int coilBase = 1;

  static int inputOffset(int registerNumber) =>
      registerNumber - inputRegisterBase;

  /// Selec holding register → wire PDU for FC03, FC06, and FC16.
  ///
  /// Handles both the standard 40xxx bank (offset = reg − 40000) and the
  /// extended FLOAT 400xxx bank (offset = reg − 400000).
  static int selecToPdu(int selecRegister) =>
      selecRegister >= floatHoldingPduBase
      ? selecRegister - floatHoldingPduBase
      : selecRegister - holdingPduBase;

  static int holdingOffset(int registerNumber) => selecToPdu(registerNumber);

  static int fc06HoldingOffset(int registerNumber) =>
      selecToPdu(registerNumber);

  static int coilOffset(int coilNumber) => coilNumber - coilBase;
}
