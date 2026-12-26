# Monza GP: what the 8035 program writes to the sound latch

26 November 2026. A reading of the program ROMs, made to help settle which
CPU-board line drives which sound-board pad (SOUND_COMPARE_1.md, "Sound input
pads"; SOUND_COMPARE_2.md, "Pad drivers on Monza"). The schematic does not
show that wiring. **This is evidence from the program, not a reading of a
drawing.** It says what the CPU puts on each latch bit and when. It does not
say which pad each bit reaches. Nothing in the netlists is changed by it.

Source: the four 2708s `12.6a`, `13.7a`, `14.8a`, `15.9a` of the `monzagp`
set, read as program memory
000–3FF, 400–7FF, 800–BFF and C00–FFF. No ROM data is in this repository.
The disassembler was written for this check (the Intel MCS-48 instruction
set). Addresses below are program addresses.

## Which files are the program, and the order

- `12.6a` starts with the reset and interrupt vectors (000 jumps to 005, 003
  jumps to 3FF), then clears the 64 bytes of RAM.
- The order of the other three was tested. Following the code from the
  vectors gives 0 invalid opcodes with 7a, 8a, 9a, and 2 to 7 invalid
  opcodes with each of the five other orders. The bank-1 code (800–FFF) is
  entered through `SEL MB1` from `12.6a`.
- **This supports reading CPU_IO U1 (ROM A6, A7 drawn to no driver) as a
  drafting slip.** The program's lookup tables only make sense with A6 and
  A7 on LATCH-ADR Q6 and Q7. For example, the speed table at 253–25A is
  then a clean 3-bit pattern. DISPLAY_TRACE D9 already
  pointed the same way. This is still not a reading of the board.

## How the CPU uses its ports (as the program uses them)

The program keeps a copy of port 1 in RAM 3D and selects one device at a
time:

| Port 1 | Routine | Use in the program | CPU_IO says |
|---|---|---|---|
| FE (P10 low) | 014 | screen RAM | video side |
| F7 (P13 low) | 025 | write: LATCH-A2; read: connector A1 | the same |
| EF (P14 low) | 029 | DIP switches and coin latches | the same |
| BF (P16 low) | 031 | the display board's score digits (nibbles at 80, 88, 84, …) | P16 goes to connector A 24 |
| 7F (P17 low) | in the interrupt | the logic boards: 14 register writes and one read (address 38) each frame | P17 goes to connector A 22 |

`MOVD` to or from P4 (no 8243 is fitted) is used only to pulse PROG, which
clears the coin latches (067).

## The sound latch

The frame interrupt (3FF; /INT is the DP8350's vertical sync) ends with the
routine at 1FF–29C. It builds two bytes from game state and writes them one
after the other with P13 low: the first at address 00, the second at address
FF.

**The program expects two 8-bit registers here, told apart by the address.**
The CPU-board drawing has one 74LS374 (LATCH-A2), clocked by /WR OR P13,
with no address decode. If that were the whole circuit, the first byte
would stay on the latch for about two instruction cycles, a few µs, every
frame. The first byte carries the car's speed, a level that must hold, so
that reading makes no sense. Two registers also give 16 lines, which fits
the sound board's 15 or more input pads (SOUND_COMPARE_1 counted more pads
than LATCH-A2's 8 bits). Where the second register and its decode are is
**not established**: it is not on the CPU sheet as traced. Either the
drawing or trace misses it, or it sits on another board (connector A
carries the address bus and /WR, but not P13).

### Scan check: the drawing has one register (11 December 2026)

The CPU-board pages were checked again for a second sound register or an
address decode. **Result: none is drawn. The two-register question stays
unresolved.**

- LATCH-A2, crop p9 (600,900,1700,1450) at zoom 4.5: one 74LS374. /OE
  (pin 1) goes to the ground symbol. CLK (11) comes from OR-A2 11. OR-A2 has
  two inputs only: 12 from the /WR row (dot) and 13 from the P13 line (dot
  on the BUF-A1 /G2 wire). No address line, no decoder output and no other
  gate reaches the latch or its clock.
- The whole sheet, pages 6 to 9 at zoom 1: the only 74LS374s are LATCH-ADR
  (p8), LATCH-V (p7 = p8) and LATCH-A2 (p9). No 74LS273, 74LS373, 74LS174,
  74LS175 or 74LS75 is drawn. The two decoders are DEC-ROM (74LS42, program
  ROMs, p9) and DEC-V (74LS138, video side, p6, selected through P12).
  Neither has an output drawn towards connector A2.
- Connector A2, crop p9 (940,1060,1560,1380): 14 pads. They carry the eight
  latch outputs, four supplies, GND and BF. A second register's outputs
  would need more pads than the connector has.
- The sound board (all seven sheets) has no latch of any type: its chips are 7400, 7402,
  7404, 7406, 7407, 7416, 7427, 7432, 74123, 74132, 74145, 74161, 74393,
  74S188 and 74S288.

So, as drawn, the second byte overwrites the first a few microseconds after
it is written, and the first byte never holds. The candidates are a
drafting omission on the CPU sheet, a register on a board or harness that
the manual does not draw, or a program feature that this hardware ignores.
The scan cannot choose between them. The netlist stays as drawn (one
latch).

One pattern in the data, recorded as an observation and **not** as a
reading: every write that comes first in a pair has bit 0 = 0, and every
write that comes second has bit 0 = 1. This holds for the frame pair (00,
then FF), the power-up pair (FE, then FF) and the `OUTL BUS` pair (1C, then
FF). So, as drawn, Q0 (A2 pad 1) gives a low pulse of a few microseconds
every frame. An undrawn latch could use that pulse to hold the first byte.
This is a candidate that a real board would settle, and nothing uses it.

### Bits, first byte (address 00)

| Bit | Value | Condition (from the code) | What the condition is | Confidence |
|---|---|---|---|---|
| 7, 6, 5 | speed level, 0–7, **bit order reversed**: bit 7 = level bit 0, bit 5 = level bit 2 | RAM 3E bits 5–7, through the table at 253 | Car speed: the same byte sets distance points (score += 10 × (level + 1) each frame, 324). It rises while the pedal is held, to level 3 in low gear (7F) and to 7 in high gear (FF), and falls when the pedal is released (CB2–D00) | clear |
| 4 | low while RAM 20 bit 4 is set | 20E | a timed sequence started at 527 (sets counters 2F, 2E and 34) and ended at 51B; not named | clear code, meaning unknown |
| 3 | low while RAM 30 bit 4 is set | 218 | set by collision code B (583); cleared when the counter in RAM 26 runs out (3CE–3F1) | clear code, meaning unknown |
| 2 | low when the speed level is 6 or 7 | 21E | top speed, reachable only in high gear | clear |
| 1, 0 | always 0 | | | clear |

### Bits, second byte (address FF)

| Bit | Value | Condition (from the code) | What the condition is | Confidence |
|---|---|---|---|---|
| 7, 5 | always 0 | | | clear |
| 6 | low while RAM 30 bit 3 is set | 236 | set by collision codes 8, 9, A (56F) and on one path at 380; while it is set the car loses speed, 2 a pass (E05). This fits "off the road" or a slip zone | clear code; meaning probable |
| 4 | low in **high gear** (RAM 20 bit 2) | 240 | gear state from connector A1, bits 0 and 7 (CB2–CD5): bit 0 high clears the gear and pedal flags; with bit 7 high the car is in low gear; with bit 7 low after low gear, it is in high gear | clear |
| 3 | low while RAM 20 bit 3 is set | 248 | set each time the score's top digit changes (34D–37F); cleared at B4F | clear code; meaning possible (a score milestone) |
| 2, 0 | always 1 | | | clear |
| 1 | low while **crashed** (RAM 30 bit 2 or bit 6) | 22B | set by collision codes 0, 1, 2, 4, 7 (1AD → 55A). Bit 6 is chosen when RAM 20 bit 0 is set, bit 2 otherwise. Either way the speed drops to 0 (D0D–D78) | clear code; "crash" probable |

**Collision codes.** They are the low four bits of the byte read from the
logic boards at address 38 in the interrupt (stored at RAM 21), inverted.
On the Video & Test board, VT-74367-2 puts the four test latches
VT-7474-1/-2 on DB0–DB3, clocked through VT-74S287. What each latch catches
depends on that PROM's wiring and contents, which this check does not read.
So "code B" and the others are **not named** here.

### Other writes to the latch

- Power-up (5A5): FE, then FF, both at address 00.
- When RAM 30 bit 0 is set (the interrupt path 447 → 2F2 → 302): `OUTL BUS`
  writes 1C, then FF, with P13 low. `OUTL BUS` pulses /WR, so this also
  clocks the latch. Which register it reaches depends on the address
  decode, which is not known.

## What this means for the pads (inference only)

Candidates. They are not readings, and nothing is applied:

- The 3-bit speed plus the "level 6–7" bit is four lines from the first
  byte. The sound board's 4-line input S-ACCE A–D (D-3 pads E, 5, F, 6) is
  the obvious place for them. But a DAC weight for "level ≥ 6" would be
  odd, so the fourth line is open.
- High gear (second byte, bit 4) fits SHIFT (D-4 pad 10; D-3's SHIFTA).
- Crash (second byte, bit 1) fits the explosion trigger (D-4 EX_CP, pad 14).
- The slow-down flag (second byte, bit 6) fits SLIP ZONE (D-1 pad J) or NON
  ROAD & POOL SLIP (D-4 pad 9).
- /COIN IN, /GAME, HI SCORE, MUTE, /RESCUE CP and F-SOUND have no clear
  counterpart yet. Some may be the bits that never change (0 or 1 always),
  or they may come from elsewhere.

## Not checked

- The program was read, not run. Each condition was followed by hand
  through the code. RAM flags were named from where they are set and read,
  not seen working.
- About 1,600 of 4,096 bytes were followed from the vectors automatically.
  The rest, reached through `JMPP` tables and the bank switch, was read
  where needed. A write to the latch from code that was not read cannot be
  ruled out. A search of the whole ROM for the P13 select found only the places listed above.
- Which register (00 or FF) reaches which A2 pin, and which A2 pin reaches
  which sound-board pad, needs the harness or a continuity check on a board.
- The collision latches' meanings need VT-74S287's contents and its address
  wiring.
