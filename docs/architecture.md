# Architecture

## The production system (private, for context only)

The private Dharamkot Kiln Controller Pro runs electric kilns at a pottery
studio. In outline only:

```mermaid
flowchart LR
  TC[Thermocouple] --> PID[Commercial PID controller<br/>does the actual temperature control]
  PID -- RS485 Modbus RTU --> ESP[ESP32-S3 gateway<br/>firing schedule, logging, monitoring]
    ESP -- MQTT --> Cloud[Cloud server]
  Cloud --> App[Phone app and website]
```

Key design choice: **the closed-loop temperature control runs inside a
commercial PID controller**, not on the ESP32. The ESP32 reads it, logs,
and handles schedules. None of the production firmware, server or app code is in this
repository.

## This repository

```mermaid
flowchart TB
  subgraph Flutter
    M[kiln_modbus<br/>frames, CRC, parsing]
    U[kiln_ui_kit<br/>theme, motion, readout, chart]
    A[example_app<br/>simulated kiln]
    U --> A
  end
  subgraph ESP32
    E1[01 thermocouple monitor<br/>read only]
    E2[02 Modbus PV reader<br/>read only]
    E3[03 PID simulation<br/>no outputs]
  end
```

- `kiln_modbus` only turns requests into bytes and bytes into values. It has
  no serial port or socket code, so you choose your own transport.
- `kiln_ui_kit` has no state management or network code.
- `example_app` and `03_pid_simulation` use the same simple thermal model
  and PID loop, one in Dart and one in C++, so you can compare them.

## The simulation model

```
dT/dt = heater * fullPowerRate - loss * (T - ambient)       (per minute)
fullPowerRate = loss * (maxEquilibrium - ambient)
```

With `loss = 0.004 /min`, `ambient = 25 C`, `maxEquilibrium = 1600 C`. The
PID output (0..1) is the heater fraction. The integral term is clamped
(anti-windup) and the derivative acts on the measurement, not the error.
A segment's hold only starts once the temperature is within 10 C of the
target ("guaranteed soak"). These numbers are invented for teaching.
