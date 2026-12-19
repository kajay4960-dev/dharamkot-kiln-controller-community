// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
//
// Example 03: PID SIMULATION.
//
// A textbook PID loop controls a MADE-UP kiln (a first-order thermal model)
// entirely in software. No pin is configured as an output and nothing is
// switched. The gains and constants are invented for this model and do NOT
// transfer to a real kiln. See SAFETY.md.
//
// Output on the serial port, one line per simulated minute:
//   minute,setpoint_C,temperature_C,heater_percent
// Paste it into a spreadsheet or the Arduino Serial Plotter.

#include <Arduino.h>
#include "sim.h"

static sim::Kiln kiln;
static const sim::Segment kProfile[] = {
    {100, 600, 0},   // 100 C/h to 600 C
    {120, 1000, 10}, // 120 C/h to 1000 C, hold 10 min
};
static const float kStepMinutes = 1.0f;

void setup() {
  Serial.begin(115200);
  delay(500);
  Serial.println("# PID SIMULATION - no hardware is controlled");
  Serial.println("minute,setpoint_C,temperature_C,heater_percent");
  kiln.start(kProfile, sizeof(kProfile) / sizeof(kProfile[0]));
}

void loop() {
  if (kiln.state() == sim::State::Running) {
    kiln.step(kStepMinutes);
    Serial.printf("%.0f,%.1f,%.1f,%.0f\n", kiln.minute(), kiln.setPoint(),
                  kiln.temperature(), kiln.heater() * 100);
  } else {
    static bool printed = false;
    if (!printed) {
      Serial.println(kiln.state() == sim::State::Complete ? "# complete" : "# fault");
      printed = true;
    }
  }
  delay(50);  // about 20 simulated minutes per real second
}
