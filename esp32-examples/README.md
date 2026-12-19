# ESP32 examples

Three small, separate PlatformIO projects for a generic ESP32-S3 dev board.
None of them switches anything. Read `../SAFETY.md` first.

| Example | What it shows | Extra hardware |
|---|---|---|
| `01_thermocouple_monitor` | Reading a K-type thermocouple via a MAX31855, decoding faults | MAX31855 breakout + K thermocouple |
| `02_modbus_pv_reader` | Reading PV and SV from a PID controller over RS485 Modbus RTU (read only) | RS485 transceiver, a controller with Modbus |
| `03_pid_simulation` | A PID loop controlling a simulated kiln, output as CSV | None |

Build and flash (PlatformIO CLI):

```bash
cd 01_thermocouple_monitor
pio run                 # build
pio run -t upload       # flash
pio device monitor      # watch the serial output
```

`03_pid_simulation` also has a host test that needs only a C++17 compiler:

```bash
cd 03_pid_simulation/test_native
c++ -std=c++17 -I../src sim_test.cpp -o sim_test && ./sim_test
```

Pins and Modbus register numbers in the sketches are examples. Check your
board's pinout and your controller's Modbus manual.
