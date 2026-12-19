# Contributing

Thanks for your interest. This is a small project with one maintainer, so
clear, focused contributions are the easiest to review.

## Good contributions

- Bug fixes in the Flutter packages or ESP32 examples, with a test where possible.
- New **read-only** hardware examples (other thermocouple amplifiers, other
  controllers' PV registers), with wiring notes.
- Improvements to the PID simulation (better thermal model, auto-tune demo),
  as long as it stays a simulation with no GPIO output.
- Documentation: wiring, Modbus troubleshooting, translations.

## Not accepted

- Code that switches heaters, contactors, relays, SSRs or gas valves.
- Code that writes set points or RUN/STOP commands to a real controller.
- Anything that presents itself as a safety interlock. See `SAFETY.md`.
- Credentials, real IP addresses or customer data, even as examples.

## How to contribute

1. Open an issue first for anything larger than a small fix, so we can agree
   on the approach.
2. Fork, create a branch, make the change.
3. Run the checks:

   ```bash
   cd flutter/kiln_modbus && flutter pub get && flutter analyze && flutter test
   cd ../kiln_ui_kit && flutter pub get && flutter analyze && flutter test
   cd ../example_app && flutter pub get && flutter analyze && flutter test
   cd ../../esp32-examples/03_pid_simulation && pio run
   ```

4. Open a pull request using the template. Describe what you tested and on
   which hardware, if any.

## Style

- Dart: `flutter analyze` must be clean; format with `dart format`.
- C++: keep examples short and readable; one concept per example.
- Plain, short comments that explain why, not what.

## Licence of contributions

By submitting a pull request you agree that your contribution is licensed
under the Apache License 2.0, as described in section 5 of `LICENSE`.
Only submit code you wrote or have the right to submit.
