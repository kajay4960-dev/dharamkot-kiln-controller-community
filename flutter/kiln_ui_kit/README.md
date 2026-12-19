# kiln_ui_kit

Small Flutter building blocks for kiln dashboards:

- `TemperatureReadout`: large temperature with set point; shows `--` when
  there is no reading.
- `StatusChip`: firing state word with colour and a shared heartbeat glow
  while RUNNING.
- `FiringCurveChart`: planned vs measured temperature over time, no chart
  library needed.
- `KilnFeatureColors`: light/dark colour pairs for kiln states and values.
- `KilnHeartbeat`, `AppMotion`, `StaggerIn`: motion that respects Reduce
  Motion.
- `ScadaBreakpoints`: layout breakpoints.
- `AppThemeController`: follows the device light/dark setting.
