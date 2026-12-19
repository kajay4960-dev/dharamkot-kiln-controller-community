// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
//
// SIMULATION ONLY: PID controller + first-order kiln thermal model.
// Plain C++ with no Arduino calls, so it also builds and runs on a PC.
#pragma once

#include <algorithm>
#include <cstddef>

namespace sim {

inline float clamp01(float v) { return v < 0 ? 0 : (v > 1 ? 1 : v); }

struct Segment {
  float rateCPerHour;
  float targetC;
  float holdMinutes;
};

// Textbook PID: output clamped 0..1, integral anti-windup, derivative on
// measurement so a set-point step does not cause a kick.
class Pid {
 public:
  Pid(float kp, float ki, float kd) : kp_(kp), ki_(ki), kd_(kd) {}
  void reset() { integral_ = 0; hasLast_ = false; }
  float update(float setPoint, float pv, float dtMinutes) {
    const float error = setPoint - pv;
    const float derivative = hasLast_ ? -(pv - lastPv_) / dtMinutes : 0.0f;
    lastPv_ = pv;
    hasLast_ = true;
    integral_ = clamp01(integral_ + ki_ * error * dtMinutes);
    return clamp01(kp_ * error + integral_ + kd_ * derivative);
  }

 private:
  float kp_, ki_, kd_;
  float integral_ = 0;
  float lastPv_ = 0;
  bool hasLast_ = false;
};

// dT/dt = heater * fullPowerRate - loss * (T - ambient), per minute.
struct ThermalModel {
  float ambientC = 25;
  float lossPerMinute = 0.004f;
  float maxEquilibriumC = 1600;
  float temperatureC = 25;
  void step(float heater, float dtMinutes) {
    const float fullPowerRate = lossPerMinute * (maxEquilibriumC - ambientC);
    temperatureC += (heater * fullPowerRate - lossPerMinute * (temperatureC - ambientC)) * dtMinutes;
  }
};

enum class State { Idle, Running, Complete, Fault };

class Kiln {
 public:
  // Demo software limit. A real kiln needs an independent HARDWARE limit.
  static constexpr float kSoftwareLimitC = 1050;
  static constexpr float kSoakBandC = 10;

  void start(const Segment* profile, size_t count) {
    profile_ = profile;
    count_ = count;
    model_.temperatureC = model_.ambientC;
    pid_.reset();
    setPoint_ = model_.ambientC;
    minute_ = 0;
    index_ = 0;
    held_ = 0;
    heater_ = 0;
    state_ = count ? State::Running : State::Complete;
  }

  void step(float dt) {
    if (state_ != State::Running) { heater_ = 0; return; }
    const Segment& s = profile_[index_];
    if (setPoint_ < s.targetC) {
      setPoint_ = std::min(s.targetC, setPoint_ + s.rateCPerHour / 60.0f * dt);
    } else if (model_.temperatureC >= s.targetC - kSoakBandC &&
               (held_ += dt) >= s.holdMinutes) {
      // Guaranteed soak: the hold only counts once the kiln is near target.
      held_ = 0;
      if (++index_ >= count_) { state_ = State::Complete; heater_ = 0; return; }
    }
    heater_ = pid_.update(setPoint_, model_.temperatureC, dt);
    model_.step(heater_, dt);
    minute_ += dt;
    if (model_.temperatureC > kSoftwareLimitC) { state_ = State::Fault; heater_ = 0; }
  }

  State state() const { return state_; }
  float minute() const { return minute_; }
  float setPoint() const { return setPoint_; }
  float temperature() const { return model_.temperatureC; }
  float heater() const { return heater_; }

 private:
  const Segment* profile_ = nullptr;
  size_t count_ = 0, index_ = 0;
  float setPoint_ = 25, minute_ = 0, held_ = 0, heater_ = 0;
  State state_ = State::Idle;
  ThermalModel model_;
  Pid pid_{0.06f, 0.002f, 0.1f};
};

}  // namespace sim
