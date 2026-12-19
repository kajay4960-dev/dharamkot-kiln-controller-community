// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

/// Severity for Modbus debug log colour coding.
enum ModbusLogSeverity { success, warning, error, info }

/// Wire transport for a Modbus debug log entry.
enum ModbusTransport { tcp, rtu }

/// One completed Modbus request (READ or WRITE) with TX and RX paired.
class ModbusRequestLog {
  const ModbusRequestLog({
    required this.id,
    required this.timestamp,
    required this.severity,
    required this.operation,
    this.transport,
    this.transactionId,
    this.unitId,
    this.functionCode,
    this.register,
    this.registerPdu,
    this.value,
    this.rxRegisterPdu,
    this.rxValue,
    this.txHex,
    this.rxHex,
    this.responseTimeMs,
    this.exceptionCode,
    this.message,
    this.connectionStatus,
    this.frameMatch,
  });

  final String id;
  final DateTime timestamp;
  final ModbusLogSeverity severity;
  final String operation;
  final ModbusTransport? transport;
  final int? transactionId;
  final int? unitId;
  final int? functionCode;
  final int? register;
  final int? registerPdu;
  final int? value;
  final int? rxRegisterPdu;
  final int? rxValue;
  final String? txHex;
  final String? rxHex;
  final int? responseTimeMs;
  final int? exceptionCode;
  final String? message;
  final String? connectionStatus;
  final bool? frameMatch;

  ModbusRequestLog copyWith({ModbusTransport? transport}) {
    return ModbusRequestLog(
      id: id,
      timestamp: timestamp,
      severity: severity,
      operation: operation,
      transport: transport ?? this.transport,
      transactionId: transactionId,
      unitId: unitId,
      functionCode: functionCode,
      register: register,
      registerPdu: registerPdu,
      value: value,
      rxRegisterPdu: rxRegisterPdu,
      rxValue: rxValue,
      txHex: txHex,
      rxHex: rxHex,
      responseTimeMs: responseTimeMs,
      exceptionCode: exceptionCode,
      message: message,
      connectionStatus: connectionStatus,
      frameMatch: frameMatch,
    );
  }

  bool get isRead => operation == 'READ';
  bool get isWrite =>
      operation == 'WRITE' ||
      operation == 'WRITE_CONFIRMED' ||
      operation == 'WRITE_TX' ||
      operation == 'WRITE_ECHO';
  bool get isWriteFail =>
      operation == 'WRITE_VERIFY_FAIL' || operation == 'WRITE_FAIL';
}
