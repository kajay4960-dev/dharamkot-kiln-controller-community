// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
// Origin: Dharamkot Kiln Controller Pro (reviewed copy, see NOTICE).

/// User-facing Modbus transport status text (gateway vs controller).
class ModbusStatusMessages {
  ModbusStatusMessages._();

  /// TX delivered on an open TCP socket but no Modbus ADU was received in time.
  static const String controllerNotResponding =
      'TX sent\nRX none\nGateway connected\nController not responding';

  /// Short checklist to show once the RS-485 link is known to be silent.
  static const String controllerSilentHardwareHint =
      'Controller not responding (gateway up, no RS-485 RX). '
      'Check: controller power · RS485 A/B polarity · shared GND · '
      'baud/parity match (typically 9600 8E1) · slave ID 1 · '
      'gateway serial bridge to controller.';

  static bool isControllerNotResponding(String? message) {
    if (message == null) return false;
    return message.contains('Controller not responding') ||
        message.contains('controller silent') ||
        message.contains('no RS-485 RX');
  }
}
