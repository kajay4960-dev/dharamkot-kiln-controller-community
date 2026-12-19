# Dharamkot Kiln Controller - Community Edition

[![CI](https://github.com/kajay4960-dev/dharamkot-kiln-controller-community/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/kajay4960-dev/dharamkot-kiln-controller-community/actions/workflows/ci.yml)

Open-source, educational building blocks for kiln monitoring software:
Flutter UI components, a Modbus RTU/TCP library, a simulated kiln dashboard,
and small ESP32 examples for reading temperatures and learning PID control.

> **Safety first.** This repository is **not** a kiln controller. Nothing
> here switches heaters or writes to a real temperature controller.
> Read [SAFETY.md](SAFETY.md) before connecting anything to real hardware.

## Background

This edition comes from a private system that runs the electric kilns at a
pottery studio in Dharamkot, Himachal Pradesh, India. That system uses
commercial PID controllers for temperature control, an ESP32-S3 for
firing schedules and logging, a cloud server, phone apps and a website. The parts that are useful to
others and safe to share are published here. The production firmware, cloud
server and business software stay private. See [NOTICE](NOTICE).

## Objectives

- Give potters and makers a clear starting point for **monitoring** a kiln.
- Show how Modbus RTU/TCP works at the byte level, with tests.
- Teach PID control on a **simulated** kiln, where mistakes cost nothing.
- Keep a hard line between learning code and safety systems.

## What's inside

| Path | What it is | Tests |
|---|---|---|
| [`flutter/kiln_modbus`](flutter/kiln_modbus) | Modbus RTU/TCP frame building, CRC-16, parsing, error text | 12 unit tests |
| [`flutter/kiln_ui_kit`](flutter/kiln_ui_kit) | Temperature readout, status chip, firing curve chart, colours, motion | 6 tests |
| [`flutter/example_app`](flutter/example_app) | Kiln dashboard on a simulated kiln (web) | 5 tests |
| [`esp32-examples/01_thermocouple_monitor`](esp32-examples/01_thermocouple_monitor) | MAX31855 thermocouple reading with fault decoding | builds |
| [`esp32-examples/02_modbus_pv_reader`](esp32-examples/02_modbus_pv_reader) | Read PV/SV from a PID controller over RS485 (read only) | builds |
| [`esp32-examples/03_pid_simulation`](esp32-examples/03_pid_simulation) | PID loop on a simulated kiln, CSV output | builds + host test |
| [`docs/`](docs) | Architecture, hardware notes, installation, development setup | |

## Quick start

Run the simulated dashboard (needs [Flutter](https://docs.flutter.dev/get-started/install)):

```bash
cd flutter/example_app
flutter pub get
flutter run -d chrome
```

Try the PID simulation without any board:

```bash
cd esp32-examples/03_pid_simulation/test_native
c++ -std=c++17 -I../src sim_test.cpp -o sim_test && ./sim_test
```

More in [docs/installation.md](docs/installation.md) and
[docs/development-setup.md](docs/development-setup.md).

## Not included, on purpose

- Production ESP32 firmware, contactor and relay control, failsafes, OTA.
- Code that writes set points or RUN/STOP commands to a controller.
- Cloud server, accounts, billing, inventory and other studio software.
- Any credentials or details of real installations.

## Project status

Version 0.1.0, first public release. One maintainer. The ESP32 examples
were compiled but have not yet been run on hardware for this edition;
reports from people who try them are welcome.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
Security or safety problems: [SECURITY.md](SECURITY.md).

## Licence

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
Copyright 2026 Sunil, Dharamkot Studio.
