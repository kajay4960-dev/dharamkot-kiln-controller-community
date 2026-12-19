# kiln_modbus

Modbus RTU and TCP helpers in pure Dart (Flutter package):

- `ModbusRtuFrame` / `ModbusTcpFrame`: build requests, pop complete frames
  from a byte buffer, decode registers and coils, detect exceptions.
- `ModbusRtuCrc`: CRC-16 (poly 0xA001) compute and verify.
- `ModbusAddressing`: manual register numbers (30001/40001 style) to wire
  offsets.
- `ModbusExceptionDecode`, `ModbusStatusMessages`: plain-language errors.
- `ModbusRetry`: retry with backoff.
- `ModbusLogFormat`, `ModbusRequestLog`: readable TX/RX logs.

It does not open serial ports or sockets. The frame builders can encode any
function code, including writes: if you write to a real kiln controller,
you are responsible for its safety (see `SAFETY.md`).

```dart
final req = ModbusRtuFrame.build(
  unitId: 1,
  pdu: Uint8List.fromList([0x04, 0x00, 0x02, 0x00, 0x01]), // read 30003
);
```
