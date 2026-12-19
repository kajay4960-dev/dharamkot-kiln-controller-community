# Safety

**This repository is educational. It is not a kiln controller.**

Kilns run at over 1,200 C on high-current mains power. A software fault, a
wiring fault or a failed relay can cause fire, burns, electric shock or
destroyed work. Nothing here has been certified, and software tests never
prove that hardware is safe.

## What this repository contains

| Part | What it does | Drives hardware? |
|---|---|---|
| `flutter/kiln_ui_kit` | UI building blocks (theme, motion, breakpoints, readouts, chart) | No |
| `flutter/kiln_modbus` | Modbus RTU/TCP frame building, CRC, parsing | No (bytes only, no transport) |
| `flutter/example_app` | Dashboard on **simulated** data | No |
| `esp32-examples/01_thermocouple_monitor` | Reads a thermocouple and prints it | Read only |
| `esp32-examples/02_modbus_pv_reader` | Reads PV/SV from a PID controller (FC03/FC04) | Read only, never writes |
| `esp32-examples/03_pid_simulation` | PID loop against a **simulated** kiln | No GPIO output at all |

## What is deliberately NOT included

- Production ESP32 firmware (firing engine, contactor control, network
  failsafe, resume after power loss, over-the-air updates).
- Any code that switches a contactor, relay, SSR, heater or gas valve.
- Any code that writes to a temperature controller (RUN/STOP, set point,
  profile start).
- Gas or LPG burner automation of any kind. The original project has none.
- Safety interlocks. Real interlocks must be **hardware**: a thermal cutout,
  an independent over-temperature limit controller, a door switch and a
  correctly rated contactor, fitted by a qualified electrician.

## If you build on this

1. Keep a hardware over-temperature limit that works with the software off.
2. Never let a network message be the only thing that turns heat off.
3. Treat the PID simulation as a learning tool. Its gains do not transfer to
   a real kiln.
4. Follow your local electrical code. Use a qualified electrician for mains
   wiring.
5. Never leave a firing unattended because "the software will stop it".

The software is provided "AS IS", without warranty of any kind (see
sections 7 and 8 of the Apache License 2.0 in `LICENSE`).
