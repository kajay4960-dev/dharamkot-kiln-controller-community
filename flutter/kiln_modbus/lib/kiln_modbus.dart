// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

/// Modbus RTU/TCP frame helpers. This library only builds and parses bytes;
/// it never opens a port or socket. See SAFETY.md before writing to a real
/// controller.
library;

export 'src/fc06_echo.dart';
export 'src/modbus_addressing.dart';
export 'src/modbus_exception_decode.dart';
export 'src/modbus_log_format.dart';
export 'src/modbus_protocol.dart';
export 'src/modbus_request_log.dart';
export 'src/modbus_retry.dart';
export 'src/modbus_rtu_crc.dart';
export 'src/modbus_rtu_frame.dart';
export 'src/modbus_status_messages.dart';
export 'src/modbus_tcp_frame.dart';
