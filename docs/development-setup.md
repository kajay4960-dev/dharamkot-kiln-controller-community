# Development setup

## Tools

| Tool | Version used for this release |
|---|---|
| Flutter | 3.44.8 (Dart 3.12.2) |
| PlatformIO Core | 6.2.0 in CI (6.1.19 also used locally), platform espressif32 7.0.1 |
| C++ compiler | any with C++17, for the host simulation test |

## Checks (same as CI)

```bash
for p in kiln_modbus kiln_ui_kit example_app; do
  (cd flutter/$p && flutter pub get && flutter analyze && flutter test)
done
for e in 01_thermocouple_monitor 02_modbus_pv_reader 03_pid_simulation; do
  (cd esp32-examples/$e && pio run)
done
(cd esp32-examples/03_pid_simulation/test_native && \
  c++ -std=c++17 -I../src sim_test.cpp -o sim_test && ./sim_test)
```

## Layout

```
flutter/kiln_modbus      Modbus RTU/TCP frames, CRC, parsing (+ tests)
flutter/kiln_ui_kit      UI building blocks (+ tests)
flutter/example_app      simulated kiln dashboard (+ tests)
esp32-examples/          three PlatformIO projects
docs/                    architecture, hardware, installation, this file
```
