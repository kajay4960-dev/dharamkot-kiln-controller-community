// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0
//
// Example 02: read the process value (PV) and set value (SV) from a PID
// temperature controller over RS485 Modbus RTU.
//
// READ ONLY. This sketch only sends function code 03 or 04 (read). It has no
// code that writes registers, so it cannot start, stop or change a
// controller. Keep it that way: see SAFETY.md.
//
// Wiring: ESP32 TX/RX -> RS485 transceiver (e.g. MAX3485 or an
// auto-direction module) -> controller A/B. Share GND. If your transceiver
// needs a direction pin, set DE_RE_PIN; otherwise leave it at -1.
//
// The register numbers below are EXAMPLES. Look up PV and SV in YOUR
// controller's Modbus manual; they differ between makes and models.

#include <Arduino.h>

static const int RX_PIN = 18;
static const int TX_PIN = 17;
static const int DE_RE_PIN = -1;
static const uint32_t BAUD = 9600;
static const uint32_t SERIAL_CFG = SERIAL_8N1;  // many controllers use 8E1

static const uint8_t SLAVE_ID = 1;
static const uint8_t FUNCTION = 0x04;   // 0x04 input registers, 0x03 holding
static const uint16_t PV_PDU = 0;       // example: manual 30001 -> PDU 0
static const uint16_t SV_PDU = 1;       // example: manual 30002 -> PDU 1
static const float SCALE = 0.1f;        // example: value is in 0.1 C steps

HardwareSerial& bus = Serial1;

uint16_t crc16(const uint8_t* data, size_t len) {
  uint16_t crc = 0xFFFF;
  for (size_t i = 0; i < len; i++) {
    crc ^= data[i];
    for (int b = 0; b < 8; b++) crc = (crc & 1) ? (crc >> 1) ^ 0xA001 : crc >> 1;
  }
  return crc;
}

// Reads `count` registers starting at `pdu`. Returns false on timeout,
// CRC error or Modbus exception (printed).
bool readRegisters(uint16_t pdu, uint16_t count, uint16_t* out) {
  if (FUNCTION != 0x03 && FUNCTION != 0x04) return false;  // reads only
  uint8_t req[8] = {SLAVE_ID, FUNCTION, uint8_t(pdu >> 8), uint8_t(pdu),
                    uint8_t(count >> 8), uint8_t(count), 0, 0};
  const uint16_t c = crc16(req, 6);
  req[6] = c & 0xFF;
  req[7] = c >> 8;

  while (bus.available()) bus.read();  // drop stale bytes
  if (DE_RE_PIN >= 0) digitalWrite(DE_RE_PIN, HIGH);
  bus.write(req, sizeof(req));
  bus.flush();
  if (DE_RE_PIN >= 0) digitalWrite(DE_RE_PIN, LOW);

  const size_t expected = 5 + 2 * count;
  uint8_t rx[64];
  size_t n = 0;
  const uint32_t start = millis();
  while (millis() - start < 300 && n < expected && n < sizeof(rx)) {
    if (bus.available()) rx[n++] = bus.read();
  }
  if (n >= 5 && rx[1] == (FUNCTION | 0x80)) {
    Serial.printf("Modbus exception %u\n", rx[2]);
    return false;
  }
  if (n < expected) {
    Serial.printf("Timeout: got %u of %u bytes (check wiring, baud, parity, slave id)\n",
                  (unsigned)n, (unsigned)expected);
    return false;
  }
  const uint16_t got = rx[n - 2] | (rx[n - 1] << 8);
  if (got != crc16(rx, n - 2) || rx[0] != SLAVE_ID || rx[2] != 2 * count) {
    Serial.println("Bad response (CRC or framing)");
    return false;
  }
  for (uint16_t i = 0; i < count; i++) out[i] = (rx[3 + 2 * i] << 8) | rx[4 + 2 * i];
  return true;
}

void setup() {
  Serial.begin(115200);
  if (DE_RE_PIN >= 0) {
    pinMode(DE_RE_PIN, OUTPUT);
    digitalWrite(DE_RE_PIN, LOW);
  }
  bus.begin(BAUD, SERIAL_CFG, RX_PIN, TX_PIN);
  Serial.println("Modbus PV reader (read only)");
}

void loop() {
  uint16_t pv = 0, sv = 0;
  if (readRegisters(PV_PDU, 1, &pv) && readRegisters(SV_PDU, 1, &sv)) {
    Serial.printf("PV %.1f C   SV %.1f C   (raw %u / %u)\n",
                  (int16_t)pv * SCALE, (int16_t)sv * SCALE, pv, sv);
  }
  delay(1000);
}
