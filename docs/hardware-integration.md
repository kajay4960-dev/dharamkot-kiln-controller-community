# Hardware integration notes

These notes cover **reading** temperatures. Switching heat is out of scope
for this repository (see `SAFETY.md`).

## Thermocouples

- Kilns usually use type K (to about 1,260 C) or type S/R for higher
  temperatures. Type K wire ages at high temperature, so readings drift.
- Use thermocouple extension wire of the same type all the way to the
  amplifier. Copper wire in between causes errors.
- A MAX31855 (example 01) reports open circuit and shorts. Always treat a
  fault as "no reading", never as 0 C.

## RS485 and Modbus RTU

- Two wires, A and B, plus a shared ground. If nothing answers, swap A and B.
- Put a 120 ohm terminator at each end of longer cables.
- Every device on the bus needs the same baud rate, parity and stop bits.
  Check your controller's manual: 9600 baud is common, and both 8N1 and
  8E1 are in use. Example 02 starts with 8N1.
- Each device has a slave ID (1 to 247).

## Register numbers

On the wire, Modbus has no "30001" or "40001". A request carries a function
code (04 = read input registers, 03 = read holding registers) and a
zero-based **PDU offset** (0 to 65535). Manuals add a prefix and their own
starting point, and they do not all agree.

**Standard (Modicon) numbering**, used by many manuals: the first register
is 1, so you subtract the base.

| Manual | Function | PDU offset |
|---|---|---|
| 30001 | 04 | 0 |
| 30003 | 04 | 2 |
| 40001 | 03 | 0 |
| 40010 | 03 | 9 |

**Selec-style holding numbering**: some controller manuals (Selec is one)
give the wire address directly after the `4` prefix, so the PDU offset is
the number minus 40000. The library was written against such a manual,
whose hex listed 40192 as `0x00C0` (192), as recorded in
`modbus_addressing.dart`. Some also have a 6-digit `400xxx` bank whose
offset is the number minus 400000. Always check your own manual.

### What `kiln_modbus` does today

| Function | Conversion | Example |
|---|---|---|
| `ModbusAddressing.inputOffset` | number - 30001 (standard) | 30003 -> 2 |
| `ModbusAddressing.selecToPdu`, `holdingOffset`, `fc06HoldingOffset` | number - 40000, or - 400000 for `400xxx` (Selec-style) | 40001 -> **1**, 40010 -> 10 |
| `ModbusAddressing.coilOffset` | number - 1 | 1 -> 0 |

So for **holding registers** the library follows the Selec style: 40001
becomes offset 1, not 0. If your manual uses standard numbering, either pass
`register - 1`, or skip the helper and put the offset from the manual's own
hex example straight into the request.

How to tell which one your controller uses: find a register in the manual
that is also shown in hex, or read a known value (such as the set point)
at both offsets and see which one matches. A read that returns exception 02
(illegal data address) or the wrong value is usually an off-by-one between
these two conventions.

## Common problems

| Symptom | Likely cause |
|---|---|
| Timeout, nothing received | Wiring, A/B swapped, wrong slave ID, wrong baud |
| CRC errors | Wrong parity or stop bits, noise, missing ground |
| Exception 02 | Register address off by one or not supported |
| Value looks 10x too big | Value is in 0.1 C steps: divide by 10 |
