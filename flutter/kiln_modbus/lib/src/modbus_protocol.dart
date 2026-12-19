// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'dart:typed_data';

import 'fc06_echo.dart';

/// Modbus protocol constants and frame helpers.
class ModbusProtocol {
  ModbusProtocol._();

  static const int functionReadCoils = 0x01;
  static const int functionReadDiscreteInputs = 0x02;
  static const int functionReadHoldingRegisters = 0x03;
  static const int functionReadInputRegisters = 0x04;
  static const int functionWriteSingleCoil = 0x05;
  static const int functionWriteSingleRegister = 0x06;
  static const int functionWriteMultipleCoils = 0x0F;
  static const int functionWriteMultipleRegisters = 0x10;

  static String functionLabel(int code) => switch (code) {
    functionReadCoils => 'FC01',
    functionReadDiscreteInputs => 'FC02',
    functionReadHoldingRegisters => 'FC03',
    functionReadInputRegisters => 'FC04',
    functionWriteSingleCoil => 'FC05',
    functionWriteSingleRegister => 'FC06',
    functionWriteMultipleCoils => 'FC15',
    functionWriteMultipleRegisters => 'FC16',
    _ => 'FC${code.toRadixString(16).padLeft(2, '0').toUpperCase()}',
  };

  static const int exceptionBit = 0x80;
  static const int mbapHeaderLength = 7;
  static const int minResponseLength = 9;

  static String toHex(Uint8List data) => data
      .map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
      .join(' ');
}

/// Result of a single Modbus transaction.
class ModbusResponse {
  const ModbusResponse({
    required this.functionCode,
    required this.raw,
    this.values = const [],
    this.coilValues = const [],
    this.exceptionCode,
    this.responseTimeMs = 0,
    this.txHex,
    this.rxHex,
    this.fc06Echo,
  });

  final int functionCode;
  final Uint8List raw;
  final List<int> values;
  final List<bool> coilValues;
  final int? exceptionCode;
  final int responseTimeMs;
  final String? txHex;
  final String? rxHex;
  final Fc06Echo? fc06Echo;

  bool get isException => exceptionCode != null;

  bool get isSuccess => !isException;
}

/// Thrown when a Modbus request fails at the transport or protocol layer.
class ModbusException implements Exception {
  ModbusException(this.message, {this.exceptionCode, this.rawResponse});

  final String message;
  final int? exceptionCode;
  final Uint8List? rawResponse;

  @override
  String toString() {
    if (exceptionCode != null) {
      return 'ModbusException($message, code=$exceptionCode)';
    }
    return 'ModbusException($message)';
  }
}
