# Monza GP — Logic board, My Car (sheet 3 of 4) trace

Source: Olympia, **MONZA G.P., "LOGIC BOARD · MYCAR · SHEET 3 OF 4"**,
drawn 25.VII.80, project "BB". `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 14 and 15**. The sheet is one
drawing scanned in two overlapping halves: page 14 is the left half (counters,
steering, CPU latches, ROM-address logic) and page 15 the right half (the three
2708s, pixel latch and multiplexer, 74S287 colour PROM, 74LS85 comparators,
headlights).

**Status: first transcription, 6 November 2026, one pass.** Every IC has a
pin table. Most nets were followed with a wire-following script on the
zoom-3 render (it walks orthogonal wires, passes crossings and reports drawn
dots by blob size) and then checked on magnified crops. Rows marked
**uncertain** or **not traced** must not be used as facts. The items that most
need a second look are in [Unresolved](#unresolved).

Only the schematic was used, plus datasheet pinouts. No emulator, other core,
footage or memory of the game was used. Monaco's sheet G
(`docs/SHEET_G_LOGIC.md`) was read only to compare the idea of the headlight
circuit, after the wiring was read.

### Datasheets used

| Part | Source | Pages |
|---|---|---|
| 2708 | National Semiconductor, *MM2708, MM2708-1 8192-Bit (1024 × 8) UV Erasable PROMs*, in the 1980 National Memory Data Book: <https://archive.org/download/1980NationalMemoryDataBook/1980_National_Memory_Data_Book.pdf> | book p. 5-7 (PDF page 238): 1 A7, 2 A6, 3 A5, 4 A4, 5 A3, 6 A2, 7 A1, 8 A0, 9–11 O1–O3, 12 VSS, 13–17 O4–O8, 18 PROGRAM (VSS in read), 19 VDD +12 V, 20 /CS/WE, 21 VBB −5 V, 22 A9, 23 A8, 24 VCC |
| 74S287 | National Semiconductor, *DM54S287/DM74S287 1024-Bit (256 × 4) TRI-STATE PROM*, same data book | p. 6-5 (PDF page 308): 1 A6, 2 A5, 3 A4, 4 A3, 5 A0, 6 A1, 7 A2, 8 GND, 9 O4, 10 O3, 11 O2, 12 O1, 13 /E1, 14 /E2, 15 A7, 16 VCC. Outputs enabled only when /E1 and /E2 are both low |
| 74LS85 | Texas Instruments, *SN5485 … SN74S85 4-Bit Magnitude Comparators*, SDLS123 (March 1974, rev. March 1988): <https://www.ti.com/lit/ds/symlink/sn74ls85.pdf> | p. 1: 1 B3, 2 A<B in, 3 A=B in, 4 A>B in, 5 A>B out, 6 A=B out, 7 A<B out, 8 GND, 9 B0, 10 A0, 11 B1, 12 A1, 13 A2, 14 B2, 15 A3, 16 VCC |
| 74161, 74193, 74374, 74153, 74157, 74139, 74LS42, 7474, 74107, 7400/04/08/10/11/27/32/86 | standard TTL pinouts (TI data) | |

## Reading conventions

- **Render:** PyMuPDF, zoom 3, upright, 1785 × 2526 px per page. Crops are
  `p<page> (left, top, right, bottom)` on that render, with the magnification
  used for reading (×2 = rendered at zoom 6). To repeat:
  `fitz.open(pdf)[page-1].get_pixmap(matrix=fitz.Matrix(3*m,3*m), clip=fitz.Rect(l/3,t/3,r/3,b/3))`.
- **Overlap between the halves**, measured on wire positions:
  p15 x = p14 x − 1625; p15 y = p14 y + 3…5 at the top and + 5…6 at the
  bottom (the scans are slightly rotated). A wire leaving one half was matched
  to the other by its row order, checked at both ends.
- **Pads.** Following the legend used in `VIDEO_TEST_TRACE.md`: a numbered
  **square** is an interconnection pad, written `[n]`; a **triangle** is
  connector A, written `A<n>`; a **numbered circle with no box** is written
  `C<n>` *provisionally*: this sheet prints no legend, and several of these
  numbers clash with connector C as CPU_IO_TRACE reads it (see U9). Small
  numbers printed beside a square or triangle (for example "42" beside [47],
  "34/35/36" beside A5/A4/A3) are recorded as printed; their meaning is not
  known.
- **No IC designators are printed.** ICs are named `MC-<type>-<n>` (MC = My
  Car, this sheet), as CPU_IO_TRACE's conventions ask. Gate sections are
  numbered per type; the drawing does not say which sections share a
  package.
- `/NAME` = overbar or active low. A drawn dot is a junction; a crossing
  without a dot is not. On this scan a drawn dot measures 7–9 px across at
  zoom 3, a crossing 2–3 px.
- Confidence: **clear** = legible and followed; **probable** = followed, but
  one step depends on a seam, a faint stretch or a crowded bundle;
  **uncertain** = see Unresolved; **not traced** = not attempted.
- Italian labels kept, with translations: SYN Q = sync (probably vertical,
  not stated); ENDRIGA = *fine riga*, end of line; CP DOT = dot clock;
  VOLANTE = steering wheel; W̄ µP = microprocessor write; CP RUOTE = wheels
  clock; MYCAR = my car (player car); C̄S MYCAR = my-car select; GRIGIO
  CHIARO = light grey; VERDE = green; ROSSO = red; BLU = blue; BLU VIDEO =
  blue video; BLANK (English); LUCI = lights; "ON 1 = BUIO" = on, 1 = dark;
  "1 = ACCENDE FARI" = 1 turns on the headlights.

## IC list

| Name | Type (printed) | Page, box | Role (as far as the wiring shows) |
|---|---|---|---|
| MC-161-1 | 161 | p14 (595,278,863,356) | Line counter, low nibble |
| MC-161-2 | 161 | p14 (941,278,1212,354) | Line counter, high nibble |
| MC-42-1 | 74 42 | p14 (1326,198,1403,473) | Decodes MC-161-2 QB–QD; output 4 → [56] |
| MC-153-1 | 74 153 | p14 (634,865,710,1219) | Chooses the count pulses for MC-193: steering or CPU |
| MC-193-1, MC-193-2 | 74 193 | p14 (980,903,1057,1139), (980,1178,1057,1414) | 8-bit up/down register: car position on the line axis |
| MC-161-3, MC-161-4 | 74 161 | p14 (1250,903,1328,1138), (1251,1179,1328,1414) | Per-line counter loaded from MC-193: car row counter, ROM address |
| MC-139-1 | 74 139 (pins 1–7) | p14 (1595,1179,1673,1376) = p15 (−30,1189,48,1386) | Decodes MC-161-4 QA, /QB |
| MC-374-1 | 74 374 | p14 (594,1453,672,1807) | CPU latch: car position on the dot axis |
| MC-161-5, MC-161-6 | 74 161 | p14 (864,1454,941,1690), (864,1728,940,1964) | Dot counter loaded from MC-374-1 |
| MC-374-2 | 74 374 | p14 (594,2042,670,2317) | CPU control latch |
| MC-7486-1…3 | 7486 sections 1,2→3; 9,10→8; 4,5→6 | p14 (1420,1400,1600,1680) | Tests on MC-161-4 QB–QD |
| MC-7410-1 | 7410 3,4,5→6 | p14 (1190,1570,1290,1640) | Makes SEL (MC-157 select) |
| MC-7408-1 | 7408 4,5→6 | p14 (870,2050,940,2130) | Q2 AND Q3 of MC-374-2 |
| MC-7408-2 | 7408 1,2→3 | p14 (1130,2130,1210,2200) | Q2 AND Q3 of MC-374-2 |
| MC-7427-1 | 7427 1,2,13→12 | p14 (1310,2050,1410,2120) | ROM A5 logic |
| MC-7408-3 | 7408 9,10→8 | p14 (1320,2160,1400,2230) | ROM A5 logic (CP RUOTE) |
| MC-7427-2 | 7427 3,4,5→6 | p14 (1500,2010,1600,2080) | ROM A6 logic |
| MC-7427-3 | 7427 9,10,11→8 | p14 (1500,2120,1600,2190) | Drives ROM A5 |
| MC-7408-4 | 7408 12,13→11 | p14 (1620,2010,1700,2080) = p15 (0,2020,80,2090) | Drives ROM A6 |
| MC-7404-1 | 7404 1→2 | p14 (1500,1235,1570,1275) | Inverts MC-161-4 QB |
| MC-7404-2 | 7404 11→10 | p14 (1740,2170,1785,2220) = p15 (125,2175,185,2225) | Inverts MC-7427-2 |
| ROM-A, ROM-B, ROM-C | 2708 | p15 (292,468,558,588), (593,461,855,580), (893,454,1149,574) | Car graphics ROMs (left to right) |
| MC-42-2 | 74 42 | p15 (1380,213,1459,448) | CPU write decoder (A3–A5) |
| MC-157 | "74 57" (74157 pinout) | p15 (145,902,381,980) | ROM A7–A9 multiplexer; 4th section makes /SEL |
| MC-7404-4 | 7404 3→4 | p15 (845,905,905,955) | Byte-load clock = NOT dot-counter QB |
| MC-374-3 | 74 374 | p15 (1115,689,1193,963) | ROM data latch |
| MC-153-2 | 74 153 | p15 (1388,683,1469,957) | Pixel multiplexer, 2 bits per pixel |
| MC-7474-1 | 7474 (pins 2,3,5) | p15 (457,1014,530,1172) | Remembers "ROM-C selected" per byte |
| MC-7474-2 | 7474 (pins 9,11,12) | p15 (1397,1196,1476,1235) | Enables MC-153-2 per byte |
| MC-7400-1 | 7400 12,13→11 | p15 (295,1145,380,1210) | MC-139-1 Y0 NAND Y3 |
| MC-7408-5 | 7408 4,5→6 | p15 (300,1255,375,1330) | MC-139-1 Y1 AND Y2 = /CS MYCAR |
| MC-139-2 | 74 139 (pins 10–15) | p15 (460,1253,533,1449) | ROM chip selects |
| MC-7411-1 | 7411 1,2,13→12 | p15 (650,1375,730,1440) | ROM-C chip select |
| MC-7410-5 | 7410 1,2,13→12 | p15 (255,1575,335,1640) | Line-counter test → MC-7474-2 D |
| MC-7404-3 | 7404 5→6 | p15 (425,1590,470,1660) | Inverts MC-7408-6 |
| MC-7408-6 | 7408 12,13→11 (drawn pointing left) | p15 (495,1570,565,1635) | SEL AND N608 |
| MC-287 | 74 287 | p15 (1399,1272,1477,1548) | Car colour PROM |
| MC-85-1, MC-85-2 | 74 85 | p15 (912,1558,1056,1635), (1094,1553,1247,1632) | 8-bit compare: dot counter (A) with latched ROM byte (B) |
| MC-7432 | 7432 12,13→11 | p15 (1373,1732,1432,1832) | Car pixel non-zero |
| MC-7410-6 | 7410 9,10,11→8 | p15 (1559,1745,1641,1805) | BLANK |
| MC-7400-2 | 7400 9,10→8 | p15 (941,1886,1014,1936) | Makes N608 |
| MC-7411-3 | 7411 9,10,11→8 | p15 (1186,1905,1223,1977) | BLANK input from [48] |
| MC-42-3 | 74 42 | p15 (544,1958,732,2035) | Decodes dot counter bits (MC-161-6 QB–QD) |
| MC-7404-5 | 7404 9→8 | p15 (354,2054,404,2096) | Inverts MC-42-3 Y0 |
| MC-7411-2 | 7411 3,4,5→6 | p15 (514,2121,582,2185) | MC-42-3 Y1·Y2·Y3 |
| MC-7400-3 | 7400 1,2→3 | p15 (362,2165,442,2227) | Dot window |
| MC-7408-8 | 7408 1,2→3 | p15 (842,2196,892,2258) | Window AND ACCENDE FARI |
| MC-7410-4 | 7410 9,10,11→8 (inputs tied) | p15 (900,2068,941,2173) | Inverter, J → K |
| MC-107 | 74 107 (pins 5,6,8–11) | p15 (993,2105,1066,2211) | Headlight flip-flop |
| MC-7410-2, MC-7410-3 | 7410 1,2,13→12; 3,4,5→6 | p15 (1182,2068,1259,2127), (1182,2186,1259,2250) | Headlight beam edges |
| MC-7408-7 | 7408 9,10→8 | p15 (1300,2105,1373,2182) | LUCI |
| MC-7400-4 | 7400 4,5→6 | p15 (1538,2018,1591,2109) | LUCI NAND BUIO → [53] |

## What the wiring settles

1. **Line counter (MC-161-1/-2).** Clocked by ENDRIGA [2], loaded by SYN Q
   [1]. MC-161-2 loads 0000; MC-161-1's data pins are drawn as open stubs
   (U1). Its eight outputs leave on [57]–[64]; MC-42-1 decodes QB–QD of the
   high nibble and sends output 4 to [56]. Nothing else on the sheet uses
   them.
2. **Car position on the line axis (MC-193, MC-161-3/-4).** MC-193-1/-2 form
   an 8-bit up/down register (/CO → UP, /BO → DOWN of the upper one; CLR
   grounded). Its /LOAD is a CPU write strobe (MC-42-2 Y4); its data inputs
   are not drawn except 193-2 pin 9 (D) = ground (U2). It counts:
   - DOWN pulses from MC-153-1 1Y and UP pulses from 2Y.
   - MC-153-1 chooses, per pair: C0 and C2 = CPU strobes MC-42-2 Y0 (down)
     and Y1 (up); C1 = steering, C40 "VOLANTE" (down) and C41 (up); C3 =
     +5 (no pulse). Select A = W̄ µP [47], B = MC-374-2 Q0.
   - So during a CPU write (W̄ µP low) the CPU can step the register; at all
     other times the steering inputs step it, unless MC-374-2 Q0 = 1 locks
     the steering out.
   - MC-161-3/-4 load this value on SYN Q and count ENDRIGA, one step per
     line. So they count lines from the car's position. **They are not
     drawn cascaded** (U3).
3. **Car position on the dot axis (MC-374-1, MC-161-5/-6).** The CPU writes
   D0–D7 ([7]–[14]) into MC-374-1 with strobe MC-42-2 Y2. MC-161-5/-6 load it
   on ENDRIGA (every line) and count CP DOT [3]. Also not drawn cascaded
   (U3).
4. **CPU decoder (MC-42-2).** Inputs A3, A4, A5 from connector A pads 5, 4
   and 3, as CPU_IO_TRACE has them (pad 5 = A3, pad 4 = A4, pad 3 = A5), and
   D = [15].
   Outputs: Y0 → 193 down, Y1 → 193 up, Y2 → MC-374-1 clock, Y3 → MC-374-2
   clock, Y4 → MC-193 /LOAD, Y5 → [59], Y6 → [58]. [15] must be low for any
   output; it is not identified (U4).
5. **Graphics ROMs.** Three 2708s share address and data.
   - A0–A3 = MC-161-3 QA–QD; A4 = MC-161-4 QA.
   - A5 = MC-7427-3 output; A6 = MC-7408-4 output (logic of MC-374-2 Q1–Q3,
     SEL, CP RUOTE C43; see the gate tables).
   - A7, A8, A9 = MC-157 1Y, 2Y, 3Y: with SEL low, the A inputs (1A =
     MC-161-4 QB; 2A, 3A not traced); with SEL high, the B inputs (dot
     counter bits: MC-161-6 QA, MC-161-5 QC, MC-161-5 QD, probable).
   - Chip selects (pin 20, as in the datasheet: no 20/21 swap on this sheet):
     ROM-A ← MC-139-2 2Y0, ROM-B ← 2Y1, ROM-C ← MC-7411-1 = AND(2Y2, N608,
     SEL). MC-139-2: 2A = MC-374-2 Q3, 2B = Q4, /2G = MC-7408-5 = AND(MC-139-1
     Y1, Y2), which is also C̄S MYCAR [45].
   - ROM-C alone has its supply pins drawn: 19 → +12, 21 → −5, 18 → ground.
6. **Pixel path.** Data O1–O8 → MC-374-3 D0–D7 (ROM pins 9,10,11,13–17 →
   374 pins 3,4,7,8,13,14,17,18). MC-374-3, MC-7474-1 and MC-7474-2 are all
   clocked by MC-7404-4 = NOT (MC-161-5 QB): a new byte every four dots.
   MC-153-2 picks two bits per pixel from the byte with select A = MC-161-5
   QA, B = MC-161-5 QB: 1Y from Q3, Q2, Q1, Q0 and 2Y from Q7, Q6, Q5, Q4
   (C0…C3). Both its enables are MC-7474-2 Q, whose D is MC-7410-5's
   output. 1Y and 2Y have 1 kΩ pull-ups and a "220" capacitor between them
   (unit not printed).
7. **Colour (MC-287).** Address A0 = 1Y, A1 = 2Y, A2 = MC-374-2 Q6, A3 = Q7,
   A4 = MC-161-4 QD, A5 = MC-374-2 Q4, A6 = Q5, A7 = MC-7474-1 Q (the
   previous byte came from ROM-C). /E1 = ground; /E2 = C47 "BLU VIDEO". The
   outputs have 1 kΩ pull-ups (4 × 1K): O1 → [16] GRIGIO CHIARO, O2 → [17]
   VERDE, O3 → [18] ROSSO, O4 → [19] BLU. A disabled PROM leaves all four
   high, which the video sheet reads as "no colour" (its inputs are active
   low).
8. **Comparators (MC-85-1/-2).** A0–A7 = dot counter (MC-161-5 QA–QD,
   MC-161-6 QA–QD); B0–B7 = MC-374-3 Q0–Q7, the latched ROM byte. MC-85-1's
   cascade outputs feed MC-85-2's cascade inputs; MC-85-1's cascade inputs
   are not drawn (U5). Only MC-85-2's A>B (5) and A<B (7) are used, both in
   the headlight circuit. Neither leaves the sheet.
9. **Headlights ("ACCENDE FARI").**
   - Window W = MC-7408-8 = AND(MC-7400-3, [6] "1 = ACCENDE FARI").
     MC-7400-3 = NAND(MC-7411-2, MC-42-3 Y4) and MC-7411-2 = AND(Y1, Y2,
     Y3), with MC-42-3 decoding MC-161-6 QB, QC, QD. So W is high when
     ACCENDE FARI is 1 and the top three dot-counter bits are 1, 2, 3 or 4.
   - MC-7410-2 = NAND(85 A>B, W, MC-107 /Q); MC-7410-3 = NAND(W, MC-107 Q,
     85 A<B). Each output has 1 µF to ground (MC-7410-3 directly,
     MC-7410-2 through the LUCI node).
   - LUCI = MC-7408-7 = AND(MC-7410-2, MC-7410-3), 1 µF to ground, out on
     [27] "LUCI". [53] = MC-7400-4 = NAND(LUCI, [5] "ON 1 = BUIO"), also to
     MC-7410-6 (BLANK).
   - MC-107 (second half): J = MC-7411-2 output (also MC-7400-3 input 1),
     K = NOT J (MC-7410-4), so it copies J on its clock. Clock = MC-157 4Y
     (probable), /CLR = MC-161-5 QB (probable, U6).
   - As drawn: in the window, with the flip-flop in one state LUCI goes low
     where the dot count exceeds the ROM byte, and in the other state where
     it is below it. This matches Monaco sheet G's idea of a headlight edge
     from a PROM column compared with the pixel counter (PR-125 and two
     7485s), but how ROM-C's bytes reach the comparator at the right time
     is not settled (U7).
10. **BLANK [4]** = MC-7410-6 = NAND(MC-7432 [car pixel non-zero, 1Y OR
    2Y], [53] node, MC-7411-3 [9, 10 not traced; 11 = [48]]).

### How the player car is positioned and compared (short)

- Line axis: an 8-bit up/down register (two 74193s), stepped by the steering
  pulses (C40/C41) or by two CPU write strobes, loaded by a third strobe. Two
  74161s load it at SYN Q and count lines (ENDRIGA); their outputs address the
  2708s (A0–A4) and, through MC-139-1, open the car's band of lines (C̄S
  MYCAR [45], ROM selects).
- Dot axis: the CPU writes an 8-bit position into a 74374; two 74161s load
  it at every ENDRIGA and count CP DOT. Their two low bits pick the pixel
  inside each ROM byte; QB clocks a new byte every four dots.
- The 74LS85s do **not** compare the car with the raster in the sense of a
  position window. They compare the dot counter with the byte latched from
  the ROMs, and the result is used only for the headlight beam (LUCI). The
  car's own window comes from the counter decodes (MC-139-1, MC-42-3) and
  from the ROM selects.

## Pin tables

### MC-161-1, MC-161-2 — line counter (crops p14 (450,150,1250,700) ×1.4, p14 (1150,120,1785,720) ×1.4)

| Pin | MC-161-1 | MC-161-2 | Confidence |
|---|---|---|---|
| 2 CLK | ENDRIGA [2] (dot p14 (636,237)) | same line (dot p14 (978,237)); the line goes on right and down x≈1250, x≈1210 to MC-161-3/-4 CLK, and x≈825 to MC-161-5/-6 /LOAD | clear |
| 9 /LOAD | SYN Q [1] (dot p14 (636,390)) | same; dot p14 (902,390) → down to MC-161-3/-4 /LOAD | clear |
| 3, 4, 5, 6 data | drawn as open stubs up to y≈198, no destination | tied, to ground | clear as drawn (U1) |
| 7 ENP | short stub to x≈581, no destination | not drawn | clear as drawn (U1) |
| 10 ENT | not drawn | ← MC-161-1 15 (RCO) | clear |
| 15 RCO | → MC-161-2 10 | not drawn | clear |
| 1 /CLR | not drawn | not drawn | clear |
| 14 QA | [57] | [61] | clear |
| 13 QB | [58] | [62]; MC-42-1 15 (dot p14 (1097,392)) | clear |
| 12 QC | [59] | [63]; MC-42-1 14 (dot (1136,412)) | clear |
| 11 QD | [60] | [64]; MC-42-1 13 (dot (1174,433)) | clear |

### MC-42-1 — 74LS42 (p14 (1150,120,1785,720) ×1.4)

| Pin | Connection | Confidence |
|---|---|---|
| 15 A, 14 B, 13 C | MC-161-2 QB, QC, QD | clear |
| 12 D | ground | clear |
| 5 (output 4) | right, down x≈1518, left along y≈588, down x≈866…558 → [56] (arrow toward the pad) | clear |
| other outputs | not drawn | clear |

### MC-153-1 — steering / CPU pulse selector (p14 (300,650,1000,1350) ×1.4)

| Pin | Function | Connection | Confidence |
|---|---|---|---|
| 1 /1G, 15 /2G | enables | tied, to ground | clear |
| 6 1C0, 4 1C2 | | tied (dot p14 (558,906)); up x≈558 → y≈768 → right → up x≈1615 → p15 y≈224 → MC-42-2 1 (Y0) | clear (seam probable) |
| 5 1C1 | | C40 "VOLANTE" (arrow in) | clear |
| 3 1C3, 13 2C3 | | tied, to "+" (+5) | clear |
| 10 2C0, 12 2C2 | | tied (dot (557,1062)); up x≈538 → y≈729 → right → up x≈1596 → p15 y≈203 → MC-42-2 2 (Y1) | clear (seam probable) |
| 11 2C1 | | C41 (arrow in; the "VOLANTE" label is printed once, above C40) | clear |
| 14 A | select | W̄ µP [47] (small "42" printed beside the pad) | clear |
| 2 B | select | down x≈786 → MC-374-2 2 (Q0) | clear |
| 7 1Y | | → MC-193-1 4 (DOWN) | clear |
| 9 2Y | | → MC-193-1 5 (UP) | clear |

Two further unboxed circles below C41 are each drawn to a ground symbol (one
of them an unusual comb-shaped symbol, perhaps chassis ground), with no other
connection (p14 (380,1080,500,1240) ×1.4).

### MC-193-1, MC-193-2 — up/down register (p14 (850,850,1520,1500) ×1.5)

| Pin | MC-193-1 | MC-193-2 | Confidence |
|---|---|---|---|
| 5 UP | ← MC-153-1 9 | ← MC-193-1 12 (/CO) | clear |
| 4 DOWN | ← MC-153-1 7 | ← MC-193-1 13 (/BO) | clear |
| 11 /LOAD | tied with 193-2 11 (dot p14 (902,1060)); up x≈865 → y≈609 → right → up x≈1537 → p15 y≈142 → MC-42-2 5 (Y4) | same | clear (seam probable) |
| 14 CLR | tied, to ground | | clear |
| 15 A, 1 B, 10 D | not drawn | not drawn | clear as drawn (U2) |
| 9 C | not drawn | ground | clear |
| 3 QA, 2 QB, 6 QC, 7 QD | → MC-161-3 3, 4, 5, 6 | → MC-161-4 3, 4, 5, 6 | clear |
| 12 /CO, 13 /BO | → 193-2 UP, DOWN | not drawn | clear |

### MC-161-3, MC-161-4 — car line counter (p14 (850,850,1520,1500) ×1.5; p14 (1330,1180,1700,1470) ×2.4)

| Pin | MC-161-3 | MC-161-4 | Confidence |
|---|---|---|---|
| 3–6 data | MC-193-1 QA–QD | MC-193-2 QA–QD | clear |
| 2 CLK | ENDRIGA (x≈1210, dot p14 (1210,1099)) | ENDRIGA (dot (1210,1374)) | clear |
| 9 /LOAD | SYN Q (x≈1365) | SYN Q | clear |
| 7 ENP | short open stub up to y≈866 | not drawn | clear as drawn (U3) |
| 10 ENT, 1 /CLR, 15 RCO | not drawn | not drawn | clear as drawn (U3) |
| 14 QA | right, up x≈1634 → p15 y≈242 → ROM A0 (pin 8) of all three | → MC-139-1 2 (1A); dot p14 (1405,1217) → up x≈1407 → right, up x≈1711 → p15 y≈319 → ROM A4 (pin 4) | clear |
| 13 QB | up x≈1653 → ROM A1 (7) | → MC-7404-1 1 → 2 → MC-139-1 3 (1B); dot (1461,1256): up x≈1461 → y≈1043 → p15 y≈1049 → MC-157 2 (1A), and down → MC-7486-1 2 | clear / probable (157 path) |
| 12 QC | up x≈1673 → ROM A2 (6) | dots (1383,1293) up (not followed) and (1425,1297) → MC-7486-1 1; on → x≈1519 → MC-7486-2 9 | clear; the upward branch not traced |
| 11 QD | up x≈1692 → ROM A3 (5) | → x≈1560 → dot p14 (1581,1415) → MC-7486-2 10; → p15 y≈1460 → MC-287 3 (A4) | clear / probable (287) |

### MC-139-1 — 74139 first half (p14 (1330,1180,1700,1470) ×2.4; p15 (0,1150,200,1400) ×1.5)

| Pin | Connection | Confidence |
|---|---|---|
| 2 1A | MC-161-4 QA | clear |
| 3 1B | MC-7404-1 2 (= NOT MC-161-4 QB) | clear |
| 1 /1G | down x≈1634 → right y≈1413 → p15 y≈1418 → right to about p15 (438,1413), destination not settled | uncertain (U8) |
| 4 1Y0 | → p15 y≈1223 → MC-7400-1 13 | probable (seam) |
| 5 1Y1 | → p15 y≈1254 → MC-7408-5 4 | probable |
| 6 1Y2 | → p15 y≈1297 → MC-7408-5 5 | probable |
| 7 1Y3 | → p15 y≈1340 → MC-7400-1 12 | probable |

### MC-374-1 — dot-axis position latch (p14 (300,1300,1050,2000) ×1.3; p14 (560,1250,900,1480) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /OE | ground | clear |
| 11 CLK | up → y≈1315 → right → up x≈826 → y≈687 → right → up x≈1577 → p15 y≈184 → MC-42-2 3 (Y2) | clear (seam probable) |
| 3, 4, 7, 8, 13, 14, 17, 18 | D0–D7 = [7]–[14] in order (dots on each pad line) | clear |
| 2, 5, 6, 9 | → MC-161-5 3, 4, 5, 6 | clear |
| 12, 15, 16, 19 | → MC-161-6 3, 4, 5, 6 | clear |

### MC-161-5, MC-161-6 — dot counter (p14 (300,1300,1050,2000) ×1.3)

| Pin | MC-161-5 | MC-161-6 | Confidence |
|---|---|---|---|
| 3–6 data | MC-374-1 Q0–Q3 | MC-374-1 Q4–Q7 | clear |
| 2 CLK (drawn on the right) | CP DOT [3] (x≈978) | CP DOT (dot p14 (978,1924)) | clear |
| 9 /LOAD (drawn on the left) | ENDRIGA (x≈825, tee (825,1650)) | ENDRIGA (tee (825,1923)) | clear |
| 7, 10, 1, 15 | not drawn | not drawn | clear as drawn (U3) |
| 14 QA | → p15 y≈1696: MC-85-1 10 (A0); dot p15 (802,1675) → MC-153-2 14 (A) | → p15 y≈1812: MC-85-2 10 (A0); dot p15 (179,1809) → MC-157 3 (1B) | probable (seam; 157 by wire order) |
| 13 QB | → p15 y≈1717: MC-85-1 12 (A1, dot (965,1694)); dot (820,1697) → MC-7404-4 3 and → MC-153-2 2 (B); → x≈1036 down → MC-107 9 (/CLR) | → p15 y≈1832: MC-85-2 12; dot (691,1816) → MC-42-3 15 (A) | probable |
| 12 QC | → p15 y≈1773: MC-85-1 13 (A2); dot (201,1768) → MC-157 6 (2B) | → p15 y≈1852: MC-85-2 13; dot (653,1835) → MC-42-3 14 (B) | probable |
| 11 QD | → p15 y≈1793: MC-85-1 15 (A3); dot (221,1788) → MC-157 10 (3B) | → p15 y≈1871: MC-85-2 15; dot (617,1855) → MC-42-3 13 (C) | probable |

### MC-374-2 — CPU control latch (p14 (380,1950,1000,2340) ×1.6; p14 (1060,1990,1330,2260) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /OE | ground | clear |
| 11 CLK | up → y≈1961 → right → up x≈803 → y≈1335 → right → up x≈844 → y≈647 → right → up x≈1557 → p15 y≈164 → MC-42-2 4 (Y3) | clear (seam probable) |
| 3, 4, 7, 8, 13, 14, 17, 18 | D0–D7 (the same verticals as MC-374-1) | clear |
| 2 Q0 | up x≈786 → MC-153-1 2 (B) | clear |
| 5 Q1 | → x≈1074 … left of MC-7408-2 → MC-7427-1 1 | probable |
| 6 Q2 | dot p14 (882,2180) → MC-7408-1 4; dot (1094,2140) → MC-7408-2 1; up x≈1094 → y≈2002 → right → MC-7427-2 3 | clear |
| 9 Q3 | dot (919,2198) → MC-7408-1 5; dot (1133,2199) → MC-7408-2 2; down, right, up x≈1247 → y≈1966 → p15 y≈1971 → MC-139-2 14 (2A) | clear / probable (seam) |
| 12 Q4 | up x≈1074 → y≈1944 → p15 y≈1950 → MC-287 2 (A5); dot p15 (428,1489) → MC-139-2 13 (2B) | probable |
| 15 Q5 | up x≈1057 → y≈1926 → p15 y≈1932 → MC-7400-2 9; dot p15 (843,1911) → MC-287 1 (A6) | probable |
| 16 Q6 | up x≈1019 → y≈1886 → p15 y≈1892 → MC-287 7 (A2) | probable (a gap near p15 x≈500–545) |
| 19 Q7 | up x≈1035 → y≈1904 → p15 y≈1910 → x≈860 up → MC-287 4 (A3) | probable |

### MC-7486-1…3, MC-7404-1 (p14 (1100,1380,1785,1700) ×1.6; p14 (1480,1320,1660,1480) ×4)

| Gate | Inputs | Output | Confidence |
|---|---|---|---|
| MC-7486-1 (1,2→3) | 1 MC-161-4 QC; 2 MC-161-4 QB | 3 → MC-7486-3 4 | clear |
| MC-7486-3 (4,5→6) | 4 MC-7486-1 3; 5 "+" (+5): an inverter | 6 → right y≈1611 → p15 y≈1616 → MC-7410-5 2 | clear / probable (p15) |
| MC-7486-2 (9,10→8) | 9 MC-161-4 QC; 10 MC-161-4 QD | 8 → dot p14 (1594,1571) → right y≈1571 → p15 y≈1576 → x≈159 → MC-7410-5 1; and down → MC-7410-1 4 | clear / probable (p15) |
| MC-7404-1 (1→2) | 1 MC-161-4 QB | 2 → MC-139-1 3 | clear |

### MC-7410-1 — SEL (p14 (1150,1480,1420,1720) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 3 | left along y≈1513, down x≈1095, right y≈1728, down x≈1443 (crosses every row to y≈2239 without a dot; p14 (1400,1700,1520,1980) ×3) → right → p15 y≈2245 → dot p15 (328,2239) = MC-7400-3 3 (dot window) | probable |
| 4 | MC-7486-2 8 | clear |
| 5 | down x≈1289 → y≈2025 → left → MC-7408-1 6 (Q2 AND Q3) | clear |
| 6 | **SEL**: down x≈1174 → right y≈1750 → dot p14 (1611,1751) → MC-7408-4 12; → p15 y≈1757 → x≈648 up: tee p15 (647,1583) MC-7408-6 13, tee (624,1428) MC-7411-1 13, → up x≈616 → MC-157 1 (S) | clear (p14), probable (p15) |

### MC-7408-1…4, MC-7427-1…3, MC-7404-2 — ROM A5, A6 (p14 (840,1980,1320,2300) ×2; p14 (1060,1990,1330,2260) ×3; p14 (1420,1960,1785,2260) ×2.6; p15 (0,1960,260,2260) ×2.6)

| Gate | Inputs | Output | Confidence |
|---|---|---|---|
| MC-7408-1 (4,5→6) | MC-374-2 Q2, Q3 | → MC-7410-1 5 | clear |
| MC-7408-2 (1,2→3) | MC-374-2 Q2, Q3 | dot p14 (1286,2159) → MC-7427-1 2 and 13; → MC-7408-3 9 | clear |
| MC-7427-1 (1,2,13→12) | 1 MC-374-2 Q1; 2, 13 MC-7408-2 3 | → MC-7427-3 9 | clear |
| MC-7408-3 (9,10→8) | 9 MC-7408-2 3; 10 C43 "CP RUOTE" (the number reads "43", possibly "A3") | → MC-7427-3 11 | clear (label uncertain) |
| MC-7427-2 (3,4,5→6) | 3 MC-374-2 Q2; 4, 5 tied, = S1729 (vertical x≈1480 from p14 y≈1729 = p15 y≈1735 = MC-7404-3 6) | → MC-7404-2 11 | clear / probable (S1729 source) |
| MC-7427-3 (9,10,11→8) | 9 MC-7427-1 12; 10 S1729; 11 MC-7408-3 8 | → right, up x≈1727 → y≈336 → p15 y≈339 → ROM A5 (pin 3) | clear |
| MC-7404-2 (11→10) | MC-7427-2 6 | → p15 x≈208 → y≈2108 → p14 y≈2106 → MC-7408-4 13 | probable |
| MC-7408-4 (12,13→11) | 12 SEL (x≈1612); 13 MC-7404-2 10 | → up x≈1743 → y≈355 → p15 y≈358 → ROM A6 (pin 2) | clear / probable |

So ROM A5 = NOR(NOR(Q1, Q2·Q3), S1729, Q2·Q3·CP RUOTE) and ROM A6 = SEL ·
(Q2 OR S1729), with Q = MC-374-2.

### ROM-A, ROM-B, ROM-C — 2708 (p15 (0,100,700,480) ×1.6; p15 (600,100,1450,480) ×1.3; p15 (400,560,1160,900) ×1.4)

| Pin | Datasheet | Connection (all three alike unless stated) | Confidence |
|---|---|---|---|
| 8, 7, 6, 5 | A0–A3 | MC-161-3 QA–QD (bus rows p15 y≈242–301, dots at each ROM) | clear |
| 4 | A4 | MC-161-4 QA (row y≈319) | clear |
| 3 | A5 | MC-7427-3 8 (row y≈339) | clear |
| 2 | A6 | MC-7408-4 11 (row y≈358) | clear |
| 1 | A7 | MC-157 4 (1Y) (row y≈378) | clear |
| 23 | A8 | MC-157 7 (2Y) (row y≈389) | probable |
| 22 | A9 | MC-157 9 (3Y) (row y≈409) | probable |
| 9, 10, 11, 13–17 | O1–O8 | bussed (dots); → MC-374-3 3, 4, 7, 8, 13, 14, 17, 18 | clear |
| 20 | /CS/WE | ROM-A: down x≈565 → MC-139-2 12 (2Y0); ROM-B: x≈580 → MC-139-2 11 (2Y1); ROM-C: x≈600 → dot p15 (602,1190) (→ MC-7474-1 2) → y≈1325 → x≈757 → MC-7411-1 12 | clear / probable (ROM-C long run) |
| 19, 21, 18 | VDD, VBB, PROGRAM | ROM-C only: +12, −5, ground; not drawn on ROM-A/-B | clear |
| 12, 24 | VSS, VCC | not drawn | clear |

Pin 20 carries the select on all three, as the datasheet has it. The 20/21
swap of the CPU board's program ROMs (CPU_IO U2) is **not** repeated here.

### MC-42-2 — CPU write decoder (p15 (835,0,1785,700) ×1; p15 (600,100,1450,480) ×1.3)

| Pin | Connection | Confidence |
|---|---|---|
| 15 A | A5 (triangle) "A3", small "34" beside it | clear |
| 14 B | A4 "A4", "35" | clear |
| 13 C | A3 "A5", "36" | clear |
| 12 D | [15] | clear |
| 1 Y0 | left, up x≈1261 → y≈196 → left → p14 y≈221 → MC-153-1 4, 6 | clear |
| 2 Y1 | x≈1243 → y≈179 → p14 y≈200 → MC-153-1 10, 12 | clear |
| 3 Y2 | x≈1221 → y≈160 → p14 y≈180 → MC-374-1 11 | clear |
| 4 Y3 | x≈1203 → y≈139 → p14 y≈160 → MC-374-2 11 | clear |
| 5 Y4 | x≈1180 → y≈121 → p14 y≈139 → MC-193-1/-2 11 | clear |
| 6 Y5 | down x≈1304 → right → [59] (arrow out) | clear |
| 7 Y6 | down x≈1342 → right → [58] (arrow out) | clear |

### MC-157 — "74 57" (74157 pinout) (p15 (0,560,560,1000) ×1.8; p15 (250,600,1050,1300) ×1.3)

| Pin | Connection | Confidence |
|---|---|---|
| 1 S | SEL (MC-7410-1 6) | probable |
| 15 /G | ground | clear |
| 2 1A | down, left y≈1049 → p14 y≈1043 → x≈1461 → MC-161-4 QB | probable |
| 5 2A, 11 3A | down (not followed) | not traced |
| 3 1B, 6 2B, 10 3B | MC-161-6 QA, MC-161-5 QC, MC-161-5 QD (verticals x≈172–221, dots p15 (179,1809), (201,1768), (221,1788)) | probable (order by wire position; 3B followed) |
| 4 1Y | ROM A7 | clear |
| 7 2Y, 9 3Y | ROM A8, A9 | probable |
| 13 4B | ground (tied to 15) | clear |
| 14 4A | not drawn (floats high) | clear as drawn |
| 12 4Y | up y≈861 → x≈416 → y≈979 → x≈881 → down to y≈1713 → x≈1055 → y≈2042 → x≈792 → y≈2330 → MC-107 10 (CLK) | probable (long run, U6) |

### MC-374-3 — ROM data latch (p15 (800,650,1785,1300) ×1.1)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /OE | ground | clear |
| 11 CLK | MC-7404-4 4; the same net (dot p15 (1007,1043), row y≈1040) → MC-7474-1 3, MC-7474-2 11 | clear / probable |
| D inputs | ROM O1–O8 | clear |
| 2 Q0 | MC-153-2 3 (1C3); dot p15 (1229,725) → MC-85-1 9 (B0) | clear |
| 5 Q1 | MC-153-2 4 (1C2); → MC-85-1 11 (B1) | clear |
| 6 Q2 | MC-153-2 5 (1C1); → MC-85-1 14 (B2) | clear |
| 9 Q3 | MC-153-2 6 (1C0); → MC-85-1 1 (B3) | clear |
| 12 Q4 | MC-153-2 13 (2C3); → MC-85-2 9 (B0) | clear |
| 15 Q5 | MC-153-2 12 (2C2); → MC-85-2 11 | clear |
| 16 Q6 | MC-153-2 11 (2C1); → MC-85-2 14 | clear |
| 19 Q7 | MC-153-2 10 (2C0); → MC-85-2 1 | clear |

### MC-7404-4 (3→4)

| Pin | Connection | Confidence |
|---|---|---|
| 3 | left, down x≈808 → dot p15 (820,1697) = MC-161-5 QB | clear |
| 4 | MC-374-3 11, MC-7474-1 3, MC-7474-2 11 | clear |

### MC-153-2 — pixel multiplexer (p15 (1380,650,1785,1060) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| 6, 5, 4, 3 (1C0–1C3) | MC-374-3 Q3, Q2, Q1, Q0 | clear |
| 10, 11, 12, 13 (2C0–2C3) | MC-374-3 Q7, Q6, Q5, Q4 | clear |
| 14 A | right, down x≈1622 → y≈1131 → left → x≈795 down → MC-161-5 QA (dot p15 (802,1675)) | probable |
| 2 B | right, down x≈1602 → y≈1151 → left → x≈811 down → MC-161-5 QB (dot (820,1697)) | probable |
| 1 /1G, 15 /2G | tied (dot) → down x≈1582 → y≈1113 → left → MC-7474-2 9 (Q) | clear |
| 7 1Y | node x≈1505: 1 kΩ to +5; "220" to the 2Y node; MYCAR [37] (dot p15 (1510,995)); MC-287 5 (A0, dot (1513,1309)); down → MC-7432 12 | clear |
| 9 2Y | node x≈1543: 1 kΩ to +5; MC-287 6 (A1, dot (1551,1347)); → MC-7432 13 | clear |

### MC-7474-1, MC-7474-2 (p15 (380,1000,640,1330) ×2.6; p15 (1300,1030,1785,1400) ×1.7; p15 (860,1040,960,1180) ×5)

| Pin | MC-7474-1 | MC-7474-2 | Confidence |
|---|---|---|---|
| D (2 / 12) | ROM-C /CS net (dot p15 (602,1190)) | up, left y≈1058 → corner p15 (905,1069) → down x≈905 (crossing y≈1126–1166 without dots) → y≈1516 → left → x≈724 → MC-7410-5 12 | clear / probable |
| CLK (3 / 11) | MC-7404-4 4 | MC-7404-4 4 (up x≈1530, left y≈1034) | clear |
| Q (5 / 9) | right y≈1128 → x≈1045 → down → MC-287 15 (A7) | MC-153-2 1, 15 | probable / clear |
| others | /PR, /CLR, /Q not drawn | not drawn | clear |

The two halves may be one package; the drawing does not say.

### MC-7400-1, MC-7408-5, MC-139-2, MC-7411-1 — ROM selects (p15 (380,1130,800,1480) ×2; p15 (230,1130,460,1320) ×3; p15 (540,1160,780,1460) ×3; p15 (540,1320,700,1480) ×4)

| Gate / pin | Connection | Confidence |
|---|---|---|
| MC-7400-1 12, 13 | MC-139-1 Y3, Y0 | probable |
| MC-7400-1 11 | right, down x≈641 → y≈1345 → x≈588 down → y≈1662 → x≈746 down → y≈1952 → MC-7400-2 10 | probable |
| MC-7408-5 4, 5 | MC-139-1 Y1, Y2 | probable |
| MC-7408-5 6 | dot p15 (424,1292) → MC-139-2 15; up y≈1235 → right → x≈683 → y≈1305 → x≈1242 up → y≈1118 → x≈1393 up → y≈1076 → C̄S MYCAR [45] | probable |
| MC-139-2 15 /2G | MC-7408-5 6 | clear |
| MC-139-2 14 2A | MC-374-2 Q3 (p15 y≈1971 riser x≈408) | probable |
| MC-139-2 13 2B | MC-374-2 Q4 (dot p15 (428,1489)) | probable |
| MC-139-2 12, 11, 10 | ROM-A /CS, ROM-B /CS, MC-7411-1 1 | clear |
| MC-139-2 9 (2Y3) | not drawn | clear |
| MC-7411-1 1 | MC-139-2 10 | clear |
| MC-7411-1 2 | down x≈606 → dot p15 (608,1623) = N608 | clear |
| MC-7411-1 13 | SEL (dot p15 (625,1428)) | clear |
| MC-7411-1 12 | ROM-C /CS (and MC-7474-1 D) | clear |

### MC-7410-5, MC-7404-3, MC-7408-6, MC-7400-2 (p15 (150,1440,700,1800) ×1.9; p15 (470,1540,780,1700) ×3; p15 (680,1860,960,1990) ×3)

| Gate / pin | Connection | Confidence |
|---|---|---|
| MC-7410-5 1 | MC-7486-2 8 (p15 x≈159) | probable |
| MC-7410-5 2 | MC-7486-3 6 (p15 y≈1616) | probable |
| MC-7410-5 13 | left, down (not followed) | not traced |
| MC-7410-5 12 | dot p15 (389,1548) (a riser on x≈389 runs up through the shaded margin, not followed); right y≈1548 → x≈724 → MC-7474-2 12 | probable |
| MC-7408-6 13 | SEL (dot p15 (647,1583)) | clear |
| MC-7408-6 12 | N608 (dot p15 (608,1623)) | clear |
| MC-7408-6 11 | → MC-7404-3 5 | clear |
| MC-7404-3 6 | S1729: right, down x≈502 → left y≈1723 → p14 y≈1729 → x≈1480 → MC-7427-2 4, 5, MC-7427-3 10 | probable |
| MC-7400-2 9 | MC-374-2 Q5 (p15 y≈1910–1932) | probable |
| MC-7400-2 10 | MC-7400-1 11 | probable |
| MC-7400-2 8 | **N608**: right, down x≈1080 → y≈1971 → x≈843 up → y≈1932 → x≈729 up → y≈1619 → left → dot p15 (608,1623) | probable |

### MC-287 — colour PROM (p15 (880,1280,1500,1660) ×1.7; p15 (1300,1030,1785,1400) ×1.7; p15 (1470,1260,1785,1560) ×2.2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5 | A0 | MC-153-2 1Y | clear |
| 6 | A1 | MC-153-2 2Y | clear |
| 7 | A2 | MC-374-2 Q6 | probable |
| 4 | A3 | MC-374-2 Q7 | probable |
| 3 | A4 | MC-161-4 QD | probable |
| 2 | A5 | MC-374-2 Q4 | probable |
| 1 | A6 | MC-374-2 Q5 | probable |
| 15 | A7 | MC-7474-1 Q | probable |
| 13 | /E1 | ground | probable |
| 14 | /E2 | C47 "BLU VIDEO" (arrow in) | probable |
| 12 | O1 | 1 kΩ to +5; [16] "GRIGIO CHIARO" | clear |
| 11 | O2 | 1 kΩ; [17] "VERDE" | clear |
| 10 | O3 | 1 kΩ; [18] "ROSSO"; the node also runs left and down (not followed) | clear |
| 9 | O4 | 1 kΩ; [19] "BLU" | probable |

Second reading, 15 December 2026: pins 10 and 9 re-read at ×3 (p15 (1380,1240,1785,1560)).
Pin 10 runs to the ROSSO node and [18]; pin 9 runs down past it. The drawing is
clear. The core build still exchanges them (scripts/sync_gen.py PINSWAP): with
63s140.4 as drawn the car is red, while the recording's car is blue with white;
exchanged it is blue, cyan and light grey. The same exchange on OC-6300-2 turns
the other cars from blue/white to red and yellow, as recorded, so it is read as
one slip in the 287 symbol's numbering on both sheets, or a dump with O3/O4
swapped. Board check.

**Corrected 16 December 2026:** the player's car in the recording is red, so the
drawing is right and the exchange is not needed. See "Evidence from the MAME
driver" below.

### MC-85-1, MC-85-2 — comparators (p15 (880,1280,1500,1660) ×1.7; p15 (880,950,1500,1300) ×1.7; p15 (880,1000,1300,1120) ×2.4)

| Pin | MC-85-1 | MC-85-2 | Confidence |
|---|---|---|---|
| 9 B0, 11 B1, 14 B2, 1 B3 | MC-374-3 Q0, Q1, Q2, Q3 | MC-374-3 Q4, Q5, Q6, Q7 | clear (followed at threshold 205 for MC-85-2) |
| 10 A0, 12 A1, 13 A2, 15 A3 | MC-161-5 QA, QB, QC, QD | MC-161-6 QA, QB, QC, QD | probable (seam) |
| 2, 3, 4 (cascade in) | not drawn | ← MC-85-1 7, 6, 5 | clear as drawn (U5) |
| 5 A>B | → MC-85-2 4 | right, down x≈1305 → y≈2021 → MC-7410-2 1 | clear / probable |
| 6 A=B | → MC-85-2 3 | not drawn | clear |
| 7 A<B | → MC-85-2 2 | right, down x≈1286 → y≈1705 → x≈1095 down → MC-7410-3 5 | probable |

### MC-7432, MC-7410-6 (BLANK), MC-7411-3 (p15 (1180,1640,1785,1960) ×1.6)

| Gate / pin | Connection | Confidence |
|---|---|---|
| MC-7432 12, 13 | MC-153-2 1Y, 2Y | probable |
| MC-7432 11 | → MC-7410-6 9 | clear |
| MC-7410-6 10 | [53] node (MC-7400-4 6), riser x≈1505 | probable |
| MC-7410-6 11 | MC-7411-3 8 | probable |
| MC-7410-6 8 | BLANK [4] (arrow out) | clear |
| MC-7411-3 11 | [48] (arrow in) | probable |
| MC-7411-3 9, 10 | up (not followed) | not traced |

### MC-42-3, MC-7404-5, MC-7411-2, MC-7400-3, MC-7408-8 — dot window (p15 (290,1930,900,2300) ×1.7)

| Gate / pin | Connection | Confidence |
|---|---|---|
| MC-42-3 15, 14, 13 | MC-161-6 QB, QC, QD | probable |
| MC-42-3 12 | ground (sideways triangle) | clear |
| MC-42-3 1 (Y0) | → MC-7404-5 9 | clear |
| MC-42-3 2, 3, 4 (Y1–Y3) | → MC-7411-2 3, 4, 5 | clear |
| MC-42-3 5 (Y4) | → MC-7400-3 2 | clear |
| MC-7404-5 8 | left (not followed) | not traced |
| MC-7411-2 6 | dot → MC-7400-3 1; up y≈2000 left (not followed); down, right → x≈772 → MC-7410-4 9, 10, 11 and MC-107 8 (J) | clear / probable |
| MC-7400-3 3 | dot p15 (328,2239): left → p14 y≈2240 → x≈1443 → MC-7410-1 3; right → MC-7408-8 1 | probable |
| MC-7408-8 2 | down x≈812 → y≈2347 → right → [6] "1 = ACCENDE FARI" (arrow in) | probable |
| MC-7408-8 3 | → dot p15 (1145,2201) → MC-7410-3 4 and MC-7410-2 2 | clear |

### MC-107, MC-7410-2…4, MC-7408-7, MC-7400-4 — headlights (p15 (850,1860,1350,2280) ×1.9; p15 (820,2120,1300,2320) ×2.2; p15 (1300,1860,1785,2280) ×1.9)

| Gate / pin | Connection | Confidence |
|---|---|---|
| MC-107 8 (2J) | MC-7411-2 6 | probable |
| MC-107 11 (2K) | MC-7410-4 8 | clear |
| MC-107 10 (2CLK) | MC-157 4Y (long run) | probable (U6) |
| MC-107 9 (/2CLR) | up x≈1036 → MC-161-5 QB | probable (U6) |
| MC-107 5 (2Q) | → MC-7410-3 3 | clear |
| MC-107 6 (/2Q) | → MC-7410-2 13 | clear |
| MC-7410-4 9, 10, 11 | tied (dots) = J net | clear |
| MC-7410-2 1 | MC-85-2 5 (A>B) | probable |
| MC-7410-2 2 | W (MC-7408-8 3) | clear |
| MC-7410-2 12 | → MC-7408-7 9 | clear |
| MC-7410-3 4 | W | clear |
| MC-7410-3 5 | MC-85-2 7 (A<B) | probable |
| MC-7410-3 6 | dot → 1 µF to ground; → MC-7408-7 10 | clear |
| MC-7408-7 8 | LUCI node: 1 µF to ground; [27] "LUCI" (arrow out); MC-7400-4 4 | clear |
| MC-7400-4 5 | [5] "ON / 1 = BUIO" (no arrowhead seen; nothing on the sheet drives it) | clear |
| MC-7400-4 6 | dot → [53] (arrow out); up x≈1505 → MC-7410-6 10 | clear |

## Off-sheet signals

"In" and "out" are as seen from this sheet; arrows on the pads were used
where drawn. "Other side" is what the other traces say about the same pad.

| Pad | Label | On this sheet | Dir | Other side | Confidence |
|---|---|---|---|---|---|
| [1] | SYN Q | MC-161-1/-2/-3/-4 /LOAD | in | not in CPU_IO or VIDEO_TEST | clear |
| [2] | ENDRIGA | MC-161-1/-2/-3/-4 CLK, MC-161-5/-6 /LOAD | in | not found | clear |
| [3] | CP DOT | MC-161-5/-6 CLK | in (nothing here drives it; the pad's arrow glyph is the same as [56]'s) | VIDEO_TEST sends "CP DOT" (inverted C25) out on **[36]**, not [3] | clear here; mismatch noted (U9) |
| [4] | BLANK | MC-7410-6 8 | out | not found | clear |
| [5] | ON, 1 = BUIO | MC-7400-4 5 | in | not found | clear |
| [6] | 1 = ACCENDE FARI | MC-7408-8 2 | in | not found | probable |
| [7]–[14] | D0–D7 | MC-374-1, MC-374-2 D | in | CPU data, but CPU_IO's connector A has DB0–7 on pads 9, 10, 11, 18, 17, 16, 15, 14: these [n] are interconnection pads, routed elsewhere | clear |
| [15] | — | MC-42-2 12 (D, enable) | in | not identified (U4) | clear |
| [16] | GRIGIO CHIARO | MC-287 O1 | out | VIDEO_TEST [16] GRIGIO CHIARO, in, active low | clear; agrees |
| [17] | VERDE | MC-287 O2 | out | VIDEO_TEST [17] VERDE | clear; agrees |
| [18] | ROSSO | MC-287 O3 | out | VIDEO_TEST [18] "ROSSO MYCAR" (100 Ω to red) | clear; agrees |
| [19] | BLU | MC-287 O4 | out | VIDEO_TEST [19] BLU | probable; agrees |
| [27] | LUCI | MC-7408-7 8 | out | VIDEO_TEST [27] LUCI, in (3.3 kΩ on each gun when low) | clear; **confirms** that LUCI comes from the headlight circuit |
| [37] | MYCAR | MC-153-2 1Y | out | VIDEO_TEST [37] MYCAR → its 74S287 test PROM | clear; agrees |
| [45] | C̄S MYCAR | MC-7408-5 6 | out | VIDEO_TEST [45] → OR with MYCAR | probable; agrees |
| [47] | W̄ µP (small "42" beside it) | MC-153-1 14 | in | CPU_IO has /WR on A27; [47] is an interconnection pad | clear |
| [48] | — | MC-7411-3 11 | in | not found | probable |
| [53] | — | MC-7400-4 6 | out | not found | clear |
| [56] | — | MC-42-1 5 | out | not found | clear |
| [57]–[60] | — | MC-161-1 QA–QD | out | not found | clear |
| [61]–[64] | — | MC-161-2 QA–QD | out | not found | clear |
| [58], [59] (p15) | — | MC-42-2 Y6, Y5 | out | **the same numbers as MC-161-1 QB, QC on p14** (U10) | clear as drawn |
| A5 (triangle) "A3" | small "34" | MC-42-2 15 | in | CPU_IO connector A pad 5 = A3 | clear; agrees |
| A4 "A4" | "35" | MC-42-2 14 | in | pad 4 = A4 | clear; agrees |
| A3 "A5" | "36" | MC-42-2 13 | in | pad 3 = A5 | clear; agrees |
| C40 | VOLANTE | MC-153-1 5 | in | CPU_IO: C40 = screen-data bit (RAM-C1 13, DEC-V A). **Conflict** if the circle is connector C (U9) | clear here |
| C41 | (VOLANTE) | MC-153-1 11 | in | CPU_IO: C41 = SHIFT-V clock / MUX-ROW 2Y (U14); VIDEO_TEST: C41 = 2101 /CE1. **A third use** (U9) | clear here |
| C43 (or A3) | CP RUOTE | MC-7408-3 10 | in | CPU_IO: C43 = OR-d 6, the P10 strobe (and "43" is also in its supply group) | label uncertain (U9) |
| C47 | BLU VIDEO | MC-287 14 (/E2) | in | not listed in CPU_IO or VIDEO_TEST | probable |
| two unnumbered circles | — | each to a ground symbol | — | — | clear |

Supplies drawn: +5 (pull-ups, MC-153-1 3/13, MC-7486-3 5), +12 and −5 on
ROM-C. C25, C31 do not appear on this sheet.

## Behaviour summary (only as far as the wiring settles it)

- The CPU writes, through MC-42-2 (A3–A5 and [15]): two position steps of
  the line-axis register (down, up), its load, the dot-axis position latch,
  a control latch (MC-374-2), and two outputs [58], [59] to other sheets.
- The steering steps the line-axis register directly, between CPU writes,
  unless MC-374-2 Q0 is set.
- Each line, the dot counter reloads the CPU's position and counts dots; each
  frame, the car row counter reloads the steering register and counts lines.
- The ROMs are addressed by the row counter (A0–A4) and by control logic from
  MC-374-2, SEL and CP RUOTE (A5–A9). Each byte holds four 2-bit pixels; the
  pixel code plus six more bits (control latch, row bit, "ROM-C byte" flag)
  address the colour PROM, whose four outputs drive the video sheet's
  active-low colour inputs.
- **Overlap and collision:** no collision latch is on this sheet. The signals
  that leave it and that another sheet could use for overlap are MYCAR [37]
  (pixel bit 1Y), C̄S MYCAR [45] (car band select), BLANK [4] and the colour
  lines. VIDEO_TEST_TRACE feeds MYCAR OR [45] into its 74S287 test PROM and
  latches, which is where a collision would be detected.
- Headlights: LUCI [27] goes low inside a dot window, gated by ACCENDE FARI,
  on one side of a comparison between the dot count and the latched ROM byte;
  BUIO [5] and LUCI make [53], which also blanks.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| U1 | MC-161-1's data pins 3–6 and ENP (7) are drawn as open stubs. If they float high, the line counter loads 0x0F on SYN Q. | p14 (450,150,1250,700) ×1.4 | Board check |
| U2 | MC-193's data inputs are not drawn except 193-2 pin 9 = ground (open arrowhead). Pin 9 is D, not C (74193: A 15, B 1, C 10, D 9), so with the rest floating high /LOAD sets 0x7F, not 0xBF as first written (second reading 15 December 2026). The core build loads 0xFF instead, which starts the car mid-road as in the recording (sync_gen PINEXPR). | p14 (850,850,1520,1500) ×1.5 | Board check |
| U3 | **Neither counter pair is drawn cascaded.** MC-161-3/-4 and MC-161-5/-6 have no RCO → ENT link; ENP/ENT are open (161-3 ENP a stub). Read as drawn, each nibble counts on every clock, which would not make an 8-bit count. MC-161-1/-2 are cascaded, so the omission looks like a drafting gap. | p14 (850,850,1520,1500) ×1.5; p14 (300,1300,1050,2000) ×1.3 | Board continuity of RCO → ENT on both pairs |
| U4 | [15], MC-42-2's D input, is not identified. It must be low for any CPU write here, so it is probably a board-select strobe. | p15 (1300,180,1785,560) | The other logic sheets' pad lists; the backplane |
| U5 | MC-85-1's cascade inputs (2, 3, 4) are not drawn; the datasheet wants A=B high and the others low on the least significant stage. Floating high, an equal byte gives A=B only. | p15 (880,1280,1500,1660) ×1.7 | Board check |
| U6 | MC-107's clock is traced to MC-157 4Y (= NOT SEL, since 4A floats and 4B is grounded) over a long run, and its /CLR to MC-161-5 QB. A clear at dot rate is unusual. | p15 (850,1860,1350,2280) ×1.9; p15 (640,820,960,1000) ×3 | Re-follow both runs; board check |
| U7 | How the headlight shape reaches the comparators: the 85s compare the dot counter with whatever byte is latched, from any ROM. Whether ROM-C holds beam edges, and how MC-7474-1 (ROM-C flag) and SEL time it, is not settled by the wiring. | p15 (880,950,1500,1660) | ROM-C contents (dump), or board observation |
| U8 | MC-139-1 /1G (pin 1) runs to p15 y≈1418 and fades near p15 (438,1413); its source is not found. | p14 (1580,1360,1785,1430); p15 (0,1380,480,1440) ×3 | Re-read at higher magnification |
| U9 | **Pad numbering.** If unboxed numbered circles are connector C (VIDEO_TEST's legend), C40/C41 VOLANTE and C43 CP RUOTE clash with CPU_IO's C40 (screen data) and C41 (SHIFT-V clock / MUX-ROW 2Y), and C41 also with VIDEO_TEST's 2101 /CE1. Small numbers beside pads ("42" at [47], "34/35/36" at A5/A4/A3) are unexplained. CP DOT is received on [3] here but sent on [36] by VIDEO_TEST. | p14 (300,650,1000,1350) ×1.4; p14 (1200,2150,1785,2526) ×1.5; p15 (1300,180,1785,560) | The backplane / connector drawings on pp. 33–35; the other two logic sheets |
| U10 | [58] and [59] are used twice: MC-161-1 QB, QC on p14 and MC-42-2 Y6, Y5 on p15. Both clear. | p14 (340,450,450,600) ×2; p15 (1650,450,1785,560) ×2 | Other sheets' pad lists |
| U11 | MC-157's 2A (5) and 3A (11) are not followed; the B-input order (1B, 2B, 3B = 161-6 QA, 161-5 QC, 161-5 QD) is by wire position only, and is an odd bit order. | p15 (100,980,400,1820) | Follow the verticals x≈172–221 and the 2A/3A runs |
| U12 | The 1 µF capacitors on MC-7410-3 6 and on LUCI would slow any dot-rate edge to milliseconds; LUCI would then be a slow level, not a beam shape. Value "1µF" is clear on both. | p15 (1100,2120,1550,2300) ×1.9 | Board check of the capacitors |
| U13 | "CP RUOTE" pad number reads "43" on one render and "A3" on another. | p14 (1250,2350,1400,2420) ×3 | Higher-resolution scan |

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **MC-287 pins 10 and 9 are right as drawn** (O3 → ROSSO, O4 → BLU). With
  63s140.4 my car is red, and the player's car in the recording is red. The
  blue car in the 15 December note is another car.
- **MC-42-1 output 4 → [56] has a user: OC-7427-2 13 on the Other Car sheet
  (strong).** That makes OC FLAG low on line counts 90–9F, which puts the truck
  in its lane. The Road sheet's [56] (ROAD-42 output 5) is a different signal
  with the same number; `sheet_mc.net` already calls this one [56'].
- **MC-42-1 outputs 2 and 6 (pins 3 and 7, not drawn) may be pads [70]–[72]**
  (video only). They cover counts 40–5F and C0–DF, the bands outside the
  road's edges where the other cars turn back.
- **U7 settled by contents:** 6.4f holds the headlight edges (two lamps, a
  widening wedge, a round end) and belongs in ROM-C. 8.1f holds four car
  pictures and belongs in ROM-A.
- **Timing:** MC-107 and MC-7474-1/-2 are clocked by the counter edge that also
  changes their inputs, so they take the values from before the edge, like the
  byte latch MC-374-3. Otherwise the car loses its last four pixels and a dark
  line crosses the headlight cone. No wiring change.

## Not checked

- MC-7410-5 13, MC-7411-3 9/10, MC-7404-5 8, the upward branch of MC-161-4
  QC (dot p14 (1383,1293)), the x≈389 riser from MC-7410-5 12 and the left
  branch of the [18] ROSSO node.
- MC-157 2A and 3A.
- Which 7400/7404/7408/7410/7411/7427 sections share a package.
- ROM file names and CRCs (MAME's list) are not assigned to ROM-A/B/C or to
  MC-287; the sheet prints no socket labels.
- No comparison with stonedDiscord's redraw (it covers Monaco, not Monza).
