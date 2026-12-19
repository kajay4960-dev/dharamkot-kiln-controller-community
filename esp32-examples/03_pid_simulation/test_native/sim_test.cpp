// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
//
// Host-side check of the simulation (no ESP32 needed):
//   c++ -std=c++17 -I../src sim_test.cpp -o sim_test && ./sim_test
#include <cassert>
#include <cmath>
#include <cstdio>
#include "sim.h"

int main() {
  const sim::Segment profile[] = {{100, 600, 0}, {120, 1000, 10}};
  sim::Kiln k;
  k.start(profile, 2);
  float maxErr = 0, peak = 0;
  while (k.state() == sim::State::Running && k.minute() < 2000) {
    k.step(0.5f);
    if (k.minute() > 30) maxErr = std::fmax(maxErr, std::fabs(k.setPoint() - k.temperature()));
    peak = std::fmax(peak, k.temperature());
  }
  assert(k.state() == sim::State::Complete);
  assert(maxErr < 15);
  assert(peak < 1020);

  const sim::Segment hot[] = {{600, 1200, 0}};
  k.start(hot, 1);
  while (k.state() == sim::State::Running && k.minute() < 2000) k.step(1);
  assert(k.state() == sim::State::Fault);
  assert(k.heater() == 0);

  std::printf("sim ok: max tracking error %.1f C, peak %.1f C\n", maxErr, peak);
  return 0;
}
