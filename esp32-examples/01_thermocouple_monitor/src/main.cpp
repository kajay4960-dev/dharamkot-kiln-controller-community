// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
//
// Example 01: read a K-type thermocouple through a MAX31855 amplifier and
// print the temperature once a second. READ ONLY: this sketch drives no
// relay, SSR or contactor. See SAFETY.md.
//
// Wiring (change the pins below to suit your board):
//   MAX31855 VCC -> 3V3, GND -> GND
//   MAX31855 SO  -> MISO_PIN
//   MAX31855 SCK -> SCK_PIN
//   MAX31855 CS  -> CS_PIN

#include <Arduino.h>
#include <SPI.h>

static const int SCK_PIN = 12;
static const int MISO_PIN = 13;
static const int CS_PIN = 10;

struct Reading {
  bool ok;
  float hotC;        // thermocouple (kiln) temperature
  float coldC;       // amplifier chip (cold junction) temperature
  const char* fault; // why ok is false
};

// The MAX31855 sends one 32-bit frame (datasheet, "Memory Map").
// Bits 31..18: thermocouple temperature, signed, 0.25 C per bit.
// Bit 16: any fault. Bits 15..4: internal temperature, 0.0625 C per bit.
// Bits 2..0: short to VCC, short to GND, open circuit.
Reading decodeMax31855(uint32_t v) {
  Reading r{true, NAN, NAN, nullptr};
  if (v & 0x00010000) {
    r.ok = false;
    if (v & 0x1) r.fault = "thermocouple open (not connected?)";
    else if (v & 0x2) r.fault = "thermocouple shorted to GND";
    else if (v & 0x4) r.fault = "thermocouple shorted to VCC";
    else r.fault = "unknown fault";
    return r;
  }
  int32_t hot = (int32_t)v >> 18;                 // sign-extends 14 bits
  int32_t cold = ((int32_t)(v << 16)) >> 20;      // sign-extends 12 bits
  r.hotC = hot * 0.25f;
  r.coldC = cold * 0.0625f;
  return r;
}

uint32_t readFrame() {
  SPI.beginTransaction(SPISettings(1000000, MSBFIRST, SPI_MODE0));
  digitalWrite(CS_PIN, LOW);
  delayMicroseconds(1);
  uint32_t v = 0;
  for (int i = 0; i < 4; i++) v = (v << 8) | SPI.transfer(0x00);
  digitalWrite(CS_PIN, HIGH);
  SPI.endTransaction();
  return v;
}

void setup() {
  Serial.begin(115200);
  pinMode(CS_PIN, OUTPUT);
  digitalWrite(CS_PIN, HIGH);
  SPI.begin(SCK_PIN, MISO_PIN, -1, CS_PIN);
  Serial.println("Thermocouple monitor (read only)");
}

void loop() {
  const uint32_t raw = readFrame();
  const Reading r = decodeMax31855(raw);
  if (raw == 0 || raw == 0xFFFFFFFF) {
    Serial.println("No data from MAX31855: check wiring and power");
  } else if (!r.ok) {
    Serial.printf("FAULT: %s\n", r.fault);
  } else {
    Serial.printf("Kiln %.2f C   board %.2f C\n", r.hotC, r.coldC);
  }
  delay(1000);
}
