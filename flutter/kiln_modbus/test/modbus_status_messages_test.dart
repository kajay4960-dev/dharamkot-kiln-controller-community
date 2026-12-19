// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

import 'package:kiln_modbus/src/modbus_status_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('controller not responding message matches user spec', () {
    expect(
      ModbusStatusMessages.controllerNotResponding,
      'TX sent\nRX none\nGateway connected\nController not responding',
    );
    expect(
      ModbusStatusMessages.isControllerNotResponding(
        ModbusStatusMessages.controllerNotResponding,
      ),
      isTrue,
    );
    expect(
      ModbusStatusMessages.isControllerNotResponding(
        ModbusStatusMessages.controllerSilentHardwareHint,
      ),
      isTrue,
    );
  });
}
