# Monza GP — Logic board, Road (sheet 2 of 4) trace

Source: Olympia, **MONZA G.P., "LOGIC BOARD · ROAD — SHEET 2 OF 4"**, drawn
25.VII.80, project "BB". `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 12 and 13** (left and right halves
of one drawing).

**Status: first transcription, 6 November 2026, one pass.** Every IC on the
two pages is in a pin table. Each row has a confidence. Rows marked
**uncertain** or **not traced** must not be used as facts. The open points
are listed under [Unresolved](#unresolved). Read them before building
anything from this sheet.

Sources used: the schematic, the datasheets listed below, and, for names of
signals entering or leaving, the Video & Test sheet (PDF pages 10–11) and
`monza/docs/trace/CPU_IO_TRACE.md` and `VIDEO_TEST_TRACE.md`. No emulator, other core, footage or
recollection of the game was used. Monaco's `docs/SHEET_B_LOGIC.md` and
`docs/SHEET_D_LOGIC.md` were read for the comparison at the end, and for
nothing else.

### Datasheets used

| Part | Source | Used for |
|---|---|---|
| 74191 | Texas Instruments, *SN54/74190, '191, 'LS190, 'LS191 Synchronous Up/Down Counters with Down/Up Mode Control*, SDLS072 (Dec. 1972, rev. Mar. 1988): <https://www.ti.com/lit/ds/symlink/sn74ls191.pdf> | pinout p. 1 (1 B, 2 QB, 3 QA, 4 /CTEN, 5 D/U, 6 QC, 7 QD, 8 GND, 9 D, 10 C, 11 /LOAD, 12 MAX/MIN, 13 /RCO, 14 CLK, 15 A, 16 VCC). The load is asynchronous. D/U low counts up. /CTEN high stops counting. /RCO gives a low pulse, equal to the clock's low time, at overflow or underflow |
| 74161 | Texas Instruments, *SN54/74160–'163, 'LS160A–'LS163A … Synchronous 4-Bit Counters*, SDLS060 (Oct. 1976, rev. Mar. 1988): <https://www.ti.com/lit/ds/symlink/sn74ls161a.pdf> | pinout p. 1 (1 /CLR, 2 CLK, 3 A, 4 B, 5 C, 6 D, 7 ENP, 8 GND, 9 /LOAD, 10 ENT, 11 QD, 12 QC, 13 QB, 14 QA, 15 RCO, 16 VCC). The load is synchronous (on the next clock rise). /CLR is asynchronous on the '161 |
| 74374 | Texas Instruments, *SN54/74LS373, 'LS374, 'S373, 'S374 Octal D-Type Latches and Flip-Flops*, SDLS165B (Oct. 1975, rev. Aug. 2002): <https://www.ti.com/lit/ds/symlink/sn74ls374.pdf> | pinout p. 1 (1 /OC, 2 1Q, 3 1D, 4 2D, 5 2Q, 6 3Q, 7 3D, 8 4D, 9 4Q, 10 GND, 11 CLK, 12 5Q, 13 5D, 14 6D, 15 6Q, 16 7Q, 17 7D, 18 8D, 19 8Q, 20 VCC). Loads on the rising edge of CLK |
| 74S287 | Texas Instruments, *Series 54S/74S Programmable Read-Only Memories*, in *TI Memories for 9900 Microprocessors* (Dec. 1977), book p. 3 (PDF page 5): <https://bitsavers.mirrorservice.org/components/ti/TMS9900/1977_TI_Memories_for_9900_Microprocessors_197712.pdf> | 'S287 = 256 × 4, three-state. Pins: 1 AD G, 2 AD F, 3 AD E, 4 AD D, 5 AD A, 6 AD B, 7 AD C, 8 GND, 9 DO 4, 10 DO 3, 11 DO 2, 12 DO 1, 13 /S1, 14 /S2, 15 AD H, 16 VCC. Below, AD A…H are written A0…A7 and DO 1…4 are written O1…O4 |
| 2708 | Intel catalog, as cited in `CPU_IO_TRACE.md` (1978 Intel Component Data Catalog, p. 4-38) | 8…1 = A0…A7, 23 A8, 22 A9, 9–11 and 13–17 = O1–O8, 20 /CS, 18 PGM, 19 VDD (+12 V), 21 VBB (−5 V), 12 VSS, 24 VCC |
| 74139, 74LS139, 74153, 74174, 7442, 74107, 7404, 7408, 7410, 7432 | standard TTL pinouts, **not fetched for this trace** | the drawn numbers agree with them everywhere they were checked |

## Reading conventions

These follow [CPU_IO_TRACE's conventions](CPU_IO_TRACE.md#conventions-for-later-monza-traces),
plus the following.

- **Render:** PyMuPDF, zoom 3, upright: 1785 × 2526 px per page. Crops are
  `p<page> (left, top, right, bottom)` on that render, with the
  magnification used for reading (×1.4–×5). To repeat one:
  `fitz.open(pdf)[page-1].get_pixmap(matrix=fitz.Matrix(3*m,3*m), clip=fitz.Rect(l/3,t/3,r/3,b/3))`.
- **Overlap between the halves** (template registration, two areas):
  **p12 (x, y) = p13 (x + 1585, y)**, ±2 px. The overlap is p12 x ≥ 1585 =
  p13 x ≤ 200. The scan is slightly rotated, so a long horizontal bus row
  sits up to about 25 px higher at the right of p13 than at the left of p12.
  Rows were matched across the seam by their order in the bundle.
- **p13 has a fold or shading band near x ≈ 345–365.** At the threshold used
  by the line follower it reads as a dark column. Nothing on that column is
  a wire.
- **Connector symbols.** The legend is on the Video & Test sheet, p11
  (1100,1990,1500,2220):
  - ○ = CONNETTORE "C" (connector C), written `C<n>`;
  - △ = CONNETTORE "A" (connector A), written `A<n>`;
  - □ = INTERCONNESSIONE, a link between sheets of this logic board,
    written **`[n]`**, as in `VIDEO_TEST_TRACE.md`.

  The arrowheads drawn on the pad stubs give the direction: an arrow
  pointing toward the pad means the signal leaves the sheet. Small numbers
  are printed beside some pads (for example "16" under [2], "17" under C30,
  "38" beside [20]). Their meaning is not stated. They are copied into the
  off-sheet table as printed.
- **IC names.** No IC numbers are printed. Following CPU_IO's convention,
  parts are named `ROAD-<type>-<n>`, numbered left to right and then top to
  bottom. Gate packages are named by section (for example `ROAD-7432-b`). The
  drawing does not say which sections share a package.
- **Pin numbers** are written beside the wire they belong to. They sit to
  the left of a vertical wire and above a horizontal one, as on the CPU
  sheet. This was checked on the 74191s, 74161s, 74374s, 74174 and 7442
  (crops in the tables).
- **Ground symbol:** an open triangle, drawn pointing in any direction.
- A drawn dot is a junction. A crossing without a dot is not. A tee, where
  a wire ends on another one, is taken as joined, as CPU_IO does.
- **Bus names** (this trace's own, following CPU_IO):
  - `/DB0`–`/DB7`: the inverted CPU data bus that enters on [27]–[34]. On p11
    (560,120,1500,760) ×1.2, A9, A10, A11, A18, A17, A16, A15 and A14 (DB0…DB7)
    each pass through a 7404 section to [27]…[34] in that order. **Probable**:
    the p11 wiring was followed only far enough to name the pads.
  - `v0`–`v7`: ROAD-191-1 QA–QD and ROAD-191-2 QA–QD, the vertical road
    counter.
  - `h0`–`h13`: ROAD-161-1 QA … ROAD-161-4 QB, the horizontal road counter.
  - `TC1`–`TC4`: the tile-code outputs O1–O4 of ROAD-S287-1. `TC1'`–`TC4'`
    and `SEL3'` are the same signals and the ROAD-139 1Y3 select, delayed
    through ROAD-174.
  - `X` = ROAD-7408-a output = v3 AND v4.
- Confidence:
  - **clear**: legible and followed on the scan;
  - **probable**: followed, but one step crosses the seam, a crowded bundle,
    or a gate body the line follower cannot read;
  - **uncertain**: see Unresolved;
  - **not drawn**: the pin has no wire on the sheet.

## IC list

| Name | Printed type | Page, box | Role (as far as the wiring shows) |
|---|---|---|---|
| ROAD-191-1, ROAD-191-2 | 74191 ×2 | p12 (494,520,760,597), (802,519,1077,597) | 8-bit vertical road counter v0–v7. Clocked by CP ENDRIGA, loaded with /DB, counts while BLN VERT is low |
| ROAD-191-3, ROAD-191-4 | 74191 ×2 | p12 (1192,519,1460,597), p12 (1501,521,1784,597) = p13 (0,521,174,599) | 8-bit line counter loaded with /DB. Its carry sets ½V |
| ROAD-7404-a | 7404 section 13→12 | p12 (364,771,418,818) | BLN VERT inverted → [1] |
| ROAD-7408-a | 7408 section 1,2→3 | p12 (654,762,729,826) | X = v3 AND v4 |
| ROAD-S287-1 | 74S287 | p12 (839,872,1067,950) | Tile-code PROM: v5–v7, one undriven input and the map nibble in, TC1–TC4 out |
| ROAD-139 | 74139 (half 1, pins 1–7) | p12 (1189,871,1378,949) | Selects one of the four road ROMs from TC3, TC4 |
| ROAD-374-1 | 74374 | p12 (1613,793,1689,1069) = p13 (0,795,107,1071) | Map latch: ROAD-2708-5 data, clocked by /h4 |
| ROAD-2708-1 … ROAD-2708-4 | 2708 ×4 | p12 (475,1422,799,1540), (879,1422,1189,1540), (1247,1422,1575,1541); p12 (1648,1425,1784,1541) = p13 (81,1423,378,1541) | Road graphics ROMs on one bus |
| ROAD-174 | 74174 | p12 (569,1774,642,1973) | Delays TC1–TC4 and the ROM-4 select by one 4-dot group |
| ROAD-7404-b | 7404 section 1→2 | p13 (294,531,350,575) | Inverts ROAD-191-4 /RCO |
| ROAD-107 | 74107 (half 1) | p13 (439,509,505,581) | ½V flag |
| ROAD-2708-5 | 2708 | p13 (263,788,373,1064) | Map ROM, addressed by h5–h13 and one latched CPU bit |
| ROAD-374-2, ROAD-374-3 | 74374 ×2 | p13 (620,501,1070,580), (1149,497,1606,576) | CPU-written horizontal start value, 16 bits |
| ROAD-161-1 … ROAD-161-4 | 74161 ×4 | p13 (624,698,850,777), (890,695,1107,773), (1148,692,1380,772), (1419,690,1651,769) | 16-bit horizontal road counter h0–h15. Clocked by CP DOT, reloaded by CP ENDRIGA |
| ROAD-7404-c | 7404 section 11→10 | p13 (424,1136,465,1225) | /h4 → ROAD-374-1 CLK |
| ROAD-7404-d | 7404 section 3→4 | p13 (619,1385,674,1435) | /h1 → ROAD-374-4 and ROAD-174 CLK |
| ROAD-374-4 | 74374 | p13 (524,1492,600,1727) | Pixel-byte latch (road ROM data) |
| ROAD-153 | 74153 | p13 (715,1486,788,1723) | Picks a 2-bit pixel from the byte by h0, h1 |
| ROAD-S287-2 | 74S287 | p13 (1119,1480,1190,1874) | Colour PROM |
| ROAD-LS139 | 74LS139 (half 2, pins 9–15) | p13 (321,2126,459,2209) | Decodes TC1', TC2' for road ROM 4 |
| ROAD-42 | 7442 | p13 (1331,1876,1420,2197) | CPU write decoder: the counter loads, the two latches, [35], [56], [57] |
| ROAD-7408-b, -c, -d | 7408 sections 4,5→6; 9,10→8; 12,13→11 | p13 (644,2125,719,2189), (630,2219,702,2283), (977,2114,1038,2192) | Colour-address and colour logic |
| ROAD-7410-a, -b | 7410 sections 13,1,2→12; 3,4,5→6 | p13 (1000,1015,1090,1080), (919,2275,985,2339) | Colour logic |
| ROAD-7432-a … -f | 7432 sections | a 9,10→8 p13 (957,1130,1045,1195); b 1,2→3 (1257,1215,1345,1265); c 4,5→6 (1257,1330,1345,1380); d 2,1→3 (1414,1005,1500,1080); e 9,10→8 (1558,2116,1642,2180); f 4,5→6 (758,2203,847,2267) | Colour outputs (a–d), decoder enable (e), colour address (f) |

ROAD-139 (p12, "74139") and ROAD-LS139 (p13, "74LS139") use opposite
halves. They may be one package, but the sheet does not say so.

## What the wiring settles

1. **CPU writes.** ROAD-42 (7442) decodes four lines:
   - A (15), B (14) and C (13) are drawn as three lines that run right and
     end at p13 x ≈ 1730 with no label (U3);
   - D (12) is ROAD-7432-e, the OR of two unnumbered terminals, which also
     go out on [47] and [46] (U4).

   While D is low, one output goes low according to A–C. The data is
   `/DB0`–`/DB7`, the CPU data bus inverted on p11.

   | 7442 output (pin) | Loads | Kind of load |
   |---|---|---|
   | 0 (1) | ROAD-191-1/2 /LOAD: v0–v7 ← /DB | asynchronous, while low |
   | 1 (2) | ROAD-191-3/4 /LOAD ← /DB, and ROAD-107 /CLR (clears ½V) | asynchronous, while low |
   | 2 (3) | ROAD-374-2 CLK: horizontal start, bits 0–7 | rising edge, at the end of the pulse |
   | 3 (4) | ROAD-374-3 CLK: horizontal start, bits 8–15 (bit 15 also goes to the map ROM's A9 and to ROAD-7410-a) | rising edge |
   | 4 (5) | [35] "RESET TEST" (to p11) | — |
   | 5 (6), 6 (7) | [56], [57] (destinations not on this sheet) | — |
   | 7–9 (9–11) | not drawn | — |

   Which CPU address or port bits feed A–C, and what the two terminals are,
   is **not on this sheet** (U3, U4). So the CPU addresses of these writes
   cannot be given yet.
2. **Vertical.** ROAD-191-1/2 count CP ENDRIGA ([2] = C26, the end-of-line
   clock) while BLN VERT (C30) is low. All four 74191 /CTEN pins are tied to
   C30. ROAD-191-1's D/U is ½V, so it counts up until ½V sets and down after
   that. ROAD-191-2's D/U is not on that net (U1). v0–v4 are the road-ROM
   row (A0–A4). v5–v7 go to the tile-code PROM. v3 AND v4 (`X`) goes to the
   colour logic.
3. **½V.** ROAD-191-3/4 count the same lines, upward (D/U grounded). No Q
   output is used. ROAD-191-4's /RCO, inverted by ROAD-7404-b, clocks
   ROAD-107 with J open (high on TTL) and K grounded, so the first overflow
   after a load sets Q = ½V. The CPU write that loads ROAD-191-3/4 also
   clears ½V. ½V goes out on [44] and drives ROAD-191-1's D/U. So the CPU
   sets, by the value it writes, how many counted lines pass before the
   vertical road counter turns from up to down.
4. **Horizontal.** ROAD-161-1…4 form a 16-bit synchronous counter:
   - clock: CP DOT ([36], re-exported on [3]);
   - load: CP ENDRIGA, synchronous, on every line;
   - ENP: not drawn; ENT: ROAD-161-1's not drawn; RCO→ENT cascade;
   - load value: ROAD-374-2 (low byte) and ROAD-374-3 (high byte).

   So each line starts the horizontal road counter at the 16-bit value the
   CPU last wrote. That value is the horizontal scroll, as far as the
   wiring shows. h14 and h15 (ROAD-161-4 QC, QD) and ROAD-161-4 RCO are not
   drawn.
5. **Map ROM.** ROAD-2708-5 (/CS grounded) is addressed by h5–h13 (A0–A8)
   and by ROAD-374-3 Q8 (A9), which is also the load value of h15. Its byte
   is latched in ROAD-374-1 on the rising edge of /h4, once every 32 dots.
   - Q1–Q4 (map nibble) go to ROAD-S287-1 A4–A7.
   - Q5 and Q6 go out on [5] and [6].
   - Q7 and Q8 are not drawn.
6. **Tile code.** ROAD-S287-1 takes:
   - A0–A2: v5–v7;
   - A3: a net with no driver (U1);
   - A4–A7: the map nibble.

   Its outputs:
   - TC1 and TC2 drive A8 and A9 of all four road ROMs;
   - TC3 and TC4 drive ROAD-139 (1A, 1B), whose 1Y0–1Y3 are the /CS of
     ROAD-2708-1…4.
7. **Road ROMs.** The four 2708s share:
   - A0–A4 = v0–v4;
   - A5–A7 = h2, h3, h4;
   - A8–A9 = TC1, TC2;
   - one data bus.

   So each tile is 32 lines × 8 bytes. ROAD-374-4 latches the byte on the
   rising edge of /h1, at the start of each 4-dot group. ROAD-153 picks one
   2-bit pixel by (h1, h0):
   - 1Y (BIT 0) takes ROM O4, O3, O2, O1 for h = 0, 1, 2, 3;
   - 2Y (bit 1) takes O8, O7, O6, O5.

   So a byte is four 2-bit pixels, and a tile is 32 dots wide.
8. **Pipeline.** ROAD-174 latches TC1–TC4 and the ROM-4 select (139 1Y3)
   on the same /h1 edge as ROAD-374-4. The delayed code (TC1'–TC4') goes:
   - out on [40]–[43];
   - to the colour PROM;
   - to ROAD-LS139, enabled by SEL3'.
9. **Colour.** ROAD-S287-2 is addressed by:
   - A0, A1: the pixel (BIT 0, bit 1);
   - A2–A5: TC4', TC2', TC1', TC3';
   - A6: X AND NOT(LS139 2Y0·2Y1);
   - A7: ground.

   /S1 is grounded. /S2 is on a net with no driver on this sheet ([4], U2).
   The outputs, each with a 1 kΩ pull-up, are:

   | Output | Net |
   |---|---|
   | O1 | BLU ([26]) |
   | O2 | VERDE ([24]) |
   | O3 | ROSSO ([25]) |
   | O4 | into ROAD-7432-b and -c |

   Gates make four more colour lines:

   | Colour line | Pad | Wiring |
   |---|---|---|
   | GRIGIO CHIARO (light grey) | [22] | BIT 0 OR O4, with 1 nF to ground |
   | GRIGIO SCURO (dark grey) | [23] | bit 1 OR O4 |
   | ROSSO SCURO (dark red) | [21] | LS139 2Y3 OR BIT 0 |
   | +CELESTE (light blue) | [20] | ([4] net) OR NAND(ROAD-374-3 Q8, LS139 2Y2·2Y3, X OR LS139 2Y0·2Y1) |

   BIT 0 also goes out on [39].

## Pin tables

### ROAD-191-1, ROAD-191-2 — 74191 (crops p12 (230,130,1000,760) ×1.6, p12 (480,560,820,760) ×3, p12 (820,590,1080,880) ×3.5)

| Pin | ROAD-191-1 | ROAD-191-2 | Confidence |
|---|---|---|---|
| 15 A | [27] row (/DB0), dot | [31] row (/DB4), dot | clear |
| 1 B | [28] (/DB1) | [32] (/DB5) | clear |
| 10 C | [29] (/DB2) | [33] (/DB6) | clear |
| 9 D | [30] (/DB3) | [34] (/DB7) | clear |
| 11 /LOAD | p12 y≈461 row → x≈1112 → down → y≈735 → p13 y≈739 → x≈546 → y≈1017 → x≈869 → down → ROAD-42 pin 1 | tee onto the same y≈461 row (p12 (960,430,1130,530) ×4) | clear on p12; probable on p13 (long run, followed by the line tool and checked at its corners) |
| 14 CLK | CP ENDRIGA ([2] / C26), dot on the x≈457 vertical | ROAD-191-1 pin 13 (/RCO), direct | clear |
| 13 /RCO | → ROAD-191-2 14 | not drawn | clear |
| 4 /CTEN | y≈657 row: all four 74191 pin 4, ROAD-7404-a 13, C30 BLN VERT | same row | clear |
| 5 D/U | → y≈638 → p13 → ROAD-107 Q (½V) and [44] | → down → x≈900 → **ROAD-S287-1 pin 4 (A3) only** | ROAD-191-1: probable (seam); ROAD-191-2: clear as drawn, see U1 |
| 3 QA | v0: road ROM A0 (pin 8) | v4: road ROM A4 (pin 4); ROAD-7408-a 1 | clear |
| 2 QB | v1: road ROM A1 (7) | v5: ROAD-S287-1 A0 (5) | clear |
| 6 QC | v2: road ROM A2 (6) | v6: ROAD-S287-1 A1 (6) | clear |
| 7 QD | v3: road ROM A3 (5); ROAD-7408-a 2 | v7: ROAD-S287-1 A2 (7) | clear |
| 12 MAX/MIN | not drawn | not drawn | clear |

### ROAD-191-3, ROAD-191-4 — 74191 (crops p12 (990,100,1790,660) ×1.4, p13 (0,100,620,660) ×1.6)

| Pin | ROAD-191-3 | ROAD-191-4 | Confidence |
|---|---|---|---|
| 15, 1, 10, 9 (A–D) | /DB0–/DB3 ([27]–[30] rows) | /DB4–/DB7 ([31]–[34] rows) | clear |
| 11 /LOAD | p12 y≈460 row → p13 → dot with ROAD-191-4 11 → ROAD-107 13 → x≈558 → y≈998 → x≈1363 → ROAD-42 pin 2 | same net (dot) | clear (p12), probable (p13 run) |
| 14 CLK | CP ENDRIGA: p12 y≈482 row from the x≈457 vertical | ROAD-191-3 13 | clear |
| 13 /RCO | → ROAD-191-4 14 | → ROAD-7404-b 1 | clear |
| 4 /CTEN | BLN VERT row (dot) | BLN VERT row (dot) | clear |
| 5 D/U | ground (with ROAD-191-4 5) | ground (dot; ground symbol at p12 (1715,740)) | clear |
| 3, 2, 6, 7 (QA–QD) | not drawn | not drawn | clear |
| 12 MAX/MIN | not drawn | not drawn | clear |

### ROAD-7404-a, ROAD-7408-a (crops p12 (200,600,1000,1160) ×1.4, p12 (440,590,1110,1000) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| 7404-a 13 (in) | BLN VERT row (/CTEN net): x≈414 → y≈795/915 loop → dot (762,657) | clear |
| 7404-a 12 (out) | [1] | clear |
| 7408-a 1 | ROAD-191-2 QA (v4), dot | clear |
| 7408-a 2 | ROAD-191-1 QD (v3), dot | clear |
| 7408-a 3 (X) | x≈802 → y≈1384 → x≈1228 → y≈2052 → p13 y≈2057 → dot (732,2037) → ROAD-7432-f 4; x≈941 → ROAD-7408-d 12 | probable (long run) |

### ROAD-S287-1 — 74S287 (crops p12 (820,590,1080,880) ×3.5, p12 (1060,590,1785,1000) ×1.8)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5 | A0 | v5 (ROAD-191-2 QB) | clear |
| 6 | A1 | v6 (QC) | clear |
| 7 | A2 | v7 (QD) | clear |
| 4 | A3 | ROAD-191-2 pin 5 (D/U) only: no driver | clear as drawn (U1) |
| 3 | A4 | ROAD-374-1 Q1 (2) | clear |
| 2 | A5 | ROAD-374-1 Q2 (5) | clear |
| 1 | A6 | ROAD-374-1 Q3 (6) | clear |
| 15 | A7 | ROAD-374-1 Q4 (9) | clear |
| 13, 14 | /S1, /S2 | tied, dot, to ground | clear |
| 12 | O1 (TC1) | road ROM A8 (pin 23) row p12 y≈1306; ROAD-174 14 | clear |
| 11 | O2 (TC2) | road ROM A9 (pin 22) row y≈1327; ROAD-174 13 | clear |
| 10 | O3 (TC3) | ROAD-139 2 (1A); ROAD-174 11 | clear |
| 9 | O4 (TC4) | ROAD-139 3 (1B); ROAD-174 6 | clear |

### ROAD-139 — 74139, first half (crop p12 (1060,590,1785,1000) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| 1 1/G | ground (arrow to an open triangle) | clear |
| 2 1A | TC3 | clear |
| 3 1B | TC4 | clear |
| 4 1Y0 | ROAD-2708-1 pin 20 | clear |
| 5 1Y1 | ROAD-2708-2 pin 20 | clear |
| 6 1Y2 | ROAD-2708-3 pin 20 | clear |
| 7 1Y3 (SEL3) | p12 y≈1129 → p13 → ROAD-2708-4 pin 20; ROAD-174 4 | probable (seam) |

### ROAD-374-1 — 74374, map latch (crops p12 (1060,590,1785,1000) ×1.8, p13 (0,760,620,1300) ×1.7)

| Pin | Connection | Confidence |
|---|---|---|
| 3, 4, 7, 8, 13, 14, 17, 18 (D1–D8) | ROAD-2708-5 O1–O8 (9, 10, 11, 13, 14, 15, 16, 17), straight across | clear |
| 1 /OC | ground | clear |
| 11 CLK | → right → down → ROAD-7404-c 10 (/h4) | clear |
| 2, 5, 6, 9 (Q1–Q4) | ROAD-S287-1 A4, A5, A6, A7 | clear |
| 12 (Q5) | p12 y≈993 → [5] | clear |
| 15 (Q6) | p12 y≈1030 → [6] | clear |
| 16, 19 (Q7, Q8) | not drawn | clear |

### ROAD-2708-1 … ROAD-2708-4 — road ROMs (crops p12 (200,1100,1000,1660) ×1.4, p12 (990,1100,1790,1660) ×1.4, p13 (0,1100,620,1660) ×1.6)

All four are bussed alike, except pin 20.

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 8, 7, 6, 5 | A0–A3 | v0–v3 (ROAD-191-1 QA–QD) | clear |
| 4 | A4 | v4 (ROAD-191-2 QA) | clear |
| 3 | A5 | h2 (ROAD-161-1 QC), row p12 y≈1248 / p13 y≈1250 | probable (seam) |
| 2 | A6 | h3 (ROAD-161-1 QD), row y≈1267 | probable (seam) |
| 1 | A7 | h4 (ROAD-161-2 QA), row y≈1288; the same row feeds ROAD-7404-c 11 | probable (seam) |
| 23 | A8 | TC1 | clear |
| 22 | A9 | TC2 | clear |
| 20 | /CS | 2708-1 ← 139 1Y0; 2708-2 ← 1Y1; 2708-3 ← 1Y2; 2708-4 ← 1Y3 | clear (2708-4 probable) |
| 9, 10, 11, 13, 14, 15, 16, 17 | O1–O8 | road data bus, rows p12 y≈1581, 1601, 1620, 1638, 1659, 1680, 1699, 1718 → p13 → ROAD-374-4 D1–D8 | clear on p12; row order kept across the seam (probable) |
| 19, 21, 18 | VDD, VBB, PGM | drawn on ROAD-2708-1 only: 19 → +12, 21 → −5, 18 → ground. These agree with the datasheet. Not drawn on 2708-2…4 | clear |
| 12, 24 | VSS, VCC | not drawn | clear |

The program-ROM 20/21 swap on the CPU sheet (CPU_IO U2) does **not** occur
here.

### ROAD-174 — 74174 (crop p12 (500,1720,900,2000) ×2.5)

| D pin | Input | Q pin | Output | Confidence |
|---|---|---|---|---|
| 3 (1D) | short stub, open | 2 (1Q) | short stub, open | clear |
| 4 (2D) | SEL3 (139 1Y3) | 5 (2Q) = SEL3' | p12 y≈1757 → p13 y≈1761 → ROAD-LS139 15 (2/G) | clear / probable (seam) |
| 6 (3D) | TC4 | 7 (3Q) = TC4' | y≈1895 → p13 y≈1898 → ROAD-S287-2 A2 (7); [40] | probable (seam) |
| 11 (4D) | TC3 | 10 (4Q) = TC3' | y≈1974 → p13 y≈1977 → ROAD-S287-2 A5 (2); [43] | probable |
| 13 (5D) | TC2 | 12 (5Q) = TC2' | y≈1935 → p13 y≈1939 → ROAD-S287-2 A3 (4); ROAD-LS139 13 (2B); [41] | probable |
| 14 (6D) | TC1 | 15 (6Q) = TC1' | y≈1955 → p13 y≈1959 → ROAD-S287-2 A4 (3); ROAD-LS139 14 (2A); [42] | probable |

| Pin | Connection | Confidence |
|---|---|---|
| 9 CLK | up → p12 y≈1738 → p13 y≈1741 → ROAD-7404-d 4 (/h1), with ROAD-374-4 11 | probable |
| 1 /CLR | not drawn | clear |

### ROAD-7404-b, ROAD-107 — ½V flag (crop p13 (0,100,620,660) ×1.6; overlay p13 (0,124,608,758))

| Pin | Connection | Confidence |
|---|---|---|
| 7404-b 1 | ROAD-191-4 13 (/RCO) | clear |
| 7404-b 2 | ROAD-107 12 (CLK) | clear |
| 107 13 (/CLR) | ROAD-191-3/4 /LOAD net (dot) | clear |
| 107 4 (K) | ground | clear |
| 107 1 (J) | not drawn | clear |
| 107 3 (Q) = ½V | dot → [44] "½V" (arrow out); and y≈688 → x≈331 → y≈641 → p12 y≈638 → ROAD-191-1 5 | clear (p13), probable (seam) |
| 107 2 (/Q) | not drawn | clear |

### ROAD-374-2, ROAD-374-3 — horizontal start latches (crops p13 (600,100,1220,660) ×1.6, p13 (1180,100,1785,660) ×1.6, p13 (590,560,1130,800) ×2.2, p13 (1120,560,1700,800) ×2.2)

| Pin | ROAD-374-2 | ROAD-374-3 | Confidence |
|---|---|---|---|
| 3, 4, 7, 8 (D1–D4) | /DB0–/DB3 rows | /DB0–/DB3 rows | clear |
| 13, 14, 17, 18 (D5–D8) | /DB4–/DB7 rows | /DB4–/DB7 rows | clear |
| 1 /OC | ground | ground | clear |
| 11 CLK | up → p13 y≈266 → right → x≈1724 → down → ROAD-42 pin 3 | up → y≈510 → x≈1708 → down → ROAD-42 pin 4 | probable (long runs, both ends checked) |
| 2, 5, 6, 9 (Q1–Q4) | ROAD-161-1 A, B, C, D | ROAD-161-3 A, B, C, D | clear |
| 12, 15, 16, 19 (Q5–Q8) | ROAD-161-2 A, B, C, D | ROAD-161-4 A, B, C, D; **Q8 also** → dot (1573,633) → x≈407 → ROAD-2708-5 22 (A9) and ROAD-7410-a 13 | clear; the Q8 branch probable |

### ROAD-161-1 … ROAD-161-4 — horizontal counter (crops p13 (590,560,1130,800) ×2.2, p13 (1120,560,1700,800) ×2.2, p13 (1150,760,1320,960) ×3)

| Pin | 161-1 | 161-2 | 161-3 | 161-4 | Confidence |
|---|---|---|---|---|---|
| 3–6 (A–D) | 374-2 Q1–Q4 | 374-2 Q5–Q8 | 374-3 Q1–Q4 | 374-3 Q5–Q8 | clear |
| 2 CLK | from the left: y≈741 → x≈583 → y≈624 row | y≈811 row | y≈811 row (dot) | y≈811 row (dot) | probable |
| 9 /LOAD | p13 y≈661 row, dot | same | same | same (corner) | clear |
| 15 RCO | → 161-2 10 | → 161-3 10 | → 161-4 10 | not drawn | clear |
| 10 ENT | not drawn | 161-1 15 | 161-2 15 | 161-3 15 | clear |
| 7 ENP, 1 /CLR | not drawn | not drawn | not drawn | not drawn | clear |
| 14 QA | h0: ROAD-153 14 (A) | h4: road ROM A7 row; ROAD-7404-c 11 | h8: ROAD-2708-5 A3 (5) | h12: ROAD-2708-5 A7 (1) | probable |
| 13 QB | h1: ROAD-153 2 (B); ROAD-7404-d 3 | h5: 2708-5 A0 (8) | h9: A4 (4) | h13: A8 (23) | probable |
| 12 QC | h2: road ROM A5 | h6: 2708-5 A1 (7) | h10: A5 (3) | not drawn | probable |
| 11 QD | h3: road ROM A6 | h7: 2708-5 A2 (6) | h11: A6 (2) | not drawn | probable |

The CLK net is CP DOT. [36] runs down x≈1107 to a dot (1112,624) on the
y≈624 row. That row reaches ROAD-161-1 2 and, through the x≈1682 vertical,
the y≈811 row to the other three, and [3] (arrow out). The /LOAD row y≈661
comes from p12 y≈716, the CP ENDRIGA net ([2] / C26). "Probable" on the Q
rows: each was followed by the line tool from pin to pin. Only ROAD-161-3's
bottom pins were checked by eye at ×3.

### ROAD-2708-5 — map ROM (crops p13 (0,760,620,1300) ×1.7, p13 (300,380,1000,1100) ×1.4)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 8, 7, 6 | A0–A2 | h5, h6, h7 | probable |
| 5, 4, 3, 2 | A3–A6 | h8, h9, h10, h11 | probable |
| 1, 23 | A7, A8 | h12, h13 | probable |
| 22 | A9 | dot (407,1005) on the ROAD-374-3 Q8 net | probable |
| 9–11, 13–17 | O1–O8 | ROAD-374-1 D1–D8 | clear |
| bottom pin, **number not printed** | (/CS, pin 20, by position) | ground | clear as drawn (U6) |
| 18, 19, 21, 12, 24 | | not drawn | clear |

### ROAD-7404-c, ROAD-7404-d (crops p13 (0,760,620,1300) ×1.7, p13 (360,1360,820,1760) ×2.2)

| Pin | Connection | Confidence |
|---|---|---|
| 7404-c 11 | dot on the h4 row (p13 y≈1289, from ROAD-161-2 QA) | clear |
| 7404-c 10 | ROAD-374-1 11 | clear |
| 7404-d 3 | h1: dot on the x≈712 vertical from ROAD-161-1 QB; also ROAD-153 2 | clear |
| 7404-d 4 | ROAD-374-4 11; left along y≈1417 → x≈410 → ROAD-174 9 | clear / probable |

### ROAD-374-4, ROAD-153 (crop p13 (360,1360,820,1760) ×2.2)

| Pin | Connection | Confidence |
|---|---|---|
| 374-4 3, 4, 7, 8, 13, 14, 17, 18 (D1–D8) | road data bus O1–O8, in row order | probable (row order across the seam) |
| 374-4 1 /OC | ground | clear |
| 374-4 11 CLK | ROAD-7404-d 4 | clear |
| 374-4 2, 5, 6, 9 (Q1–Q4) | ROAD-153 3, 4, 5, 6 (1C3, 1C2, 1C1, 1C0) | clear |
| 374-4 12, 15, 16, 19 (Q5–Q8) | ROAD-153 13, 12, 11, 10 (2C3, 2C2, 2C1, 2C0) | clear |
| 153 14 (A) | h0 | probable |
| 153 2 (B) | h1 | clear |
| 153 1, 15 (1/G, 2/G) | tied, ground | clear |
| 153 7 (1Y) = BIT 0 | ROAD-S287-2 5 (A0); dot → x≈828 → ROAD-7432-a 10; dot → x≈778 → 1 kΩ pull-up node → ROAD-7432-b 1 → [39] "BIT Ø" | clear (overlay p13 (726,866,1785,1939)) |
| 153 9 (2Y) = bit 1 | ROAD-S287-2 6 (A1); dot → up → other 1 kΩ pull-up → ROAD-7432-c 4 | clear |

### ROAD-S287-2 — colour PROM (crops p13 (640,1440,1240,1900) ×1.7, p13 (1300,1300,1785,1880) ×1.6)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5 | A0 | BIT 0 | clear |
| 6 | A1 | bit 1 | clear |
| 7 | A2 | TC4' | probable |
| 4 | A3 | TC2' | probable |
| 3 | A4 | TC1' | probable |
| 2 | A5 | TC3' | probable |
| 1 | A6 | ROAD-7408-d 11 | probable |
| 15 | A7 | ground | clear |
| 13 | /S1 | ground | clear |
| 14 | /S2 | dot (1157,2073) on the p13 y≈2095 row → p12 y≈2087 → **[4]** (arrow out); also x≈1232 → x≈1381 → ROAD-7432-d 1 | clear as drawn (U2) |
| 12 | O1 | BLU, [26] (1 kΩ to +5) | clear |
| 11 | O2 | VERDE, [24] (1 kΩ) | clear |
| 10 | O3 | ROSSO, [25] (1 kΩ) | clear |
| 9 | O4 | 1 kΩ to +5 (the fourth of "4 × 1K"); ROAD-7432-c 5 and ROAD-7432-b 2 (tied, dot) | clear |

### Colour and decoder gates (crops p13 (700,950,1500,1480) ×1.4, p13 (800,980,1100,1100) ×4, p13 (1180,1180,1350,1420) ×3, p13 (280,1900,1150,2380) ×1.8, p13 (1450,1850,1785,2400) ×2.5)

| Gate | Inputs | Output | Confidence |
|---|---|---|---|
| ROAD-7432-b (1,2→3) | 1 BIT 0; 2 S287-2 O4 | 3 → GRIGIO CHIARO, [22]; 1 nF to ground | clear |
| ROAD-7432-c (4,5→6) | 4 bit 1; 5 S287-2 O4 | 6 → GRIGIO SCURO, [23] | clear |
| ROAD-7432-a (9,10→8) | 9 LS139 9 (2Y3), via x≈489 → y≈1770 → x≈443 → y≈1339 → x≈650 → y≈1141; 10 BIT 0 | 8 → ROSSO SCURO, [21] | probable (long run) |
| ROAD-7410-a (13,1,2→12) | 13 ROAD-374-3 Q8 net (y≈1029 → x≈407); 1 ROAD-7408-b 6 (x≈856); 2 ROAD-7432-f 6 (x≈838) | 12 → ROAD-7432-d 2 | probable |
| ROAD-7432-d (2,1→3) | 2 ROAD-7410-a 12; 1 the [4] / S287-2 /S2 net | 3 → +CELESTE, [20] | probable |
| ROAD-7408-b (4,5→6) | 4 LS139 9 (2Y3), dot; 5 LS139 10 (2Y2) | 6 → ROAD-7410-a 1 | clear |
| ROAD-7408-c (9,10→8) | 9 LS139 12 (2Y0); 10 LS139 11 (2Y1) | 8 → ROAD-7432-f 5; ROAD-7410-b 3, 4, 5 | clear |
| ROAD-7432-f (4,5→6) | 4 X (dot (732,2037)); 5 ROAD-7408-c 8 | 6 → ROAD-7410-a 2 | clear |
| ROAD-7410-b (3,4,5→6) | 3, 4, 5 tied: ROAD-7408-c 8 | 6 → ROAD-7408-d 13 | clear |
| ROAD-7408-d (12,13→11) | 12 X (x≈941); 13 ROAD-7410-b 6 | 11 → up → ROAD-S287-2 1 (A6) | probable |
| ROAD-7432-e (9,10→8) | 9 unnumbered terminal (upper), also → [47]; 10 unnumbered terminal (lower), also → [46] | 8 → ROAD-42 12 (D); [15] "b + C̄S̄7" | clear as drawn (U4) |

### ROAD-LS139 — 74LS139, second half (crop p13 (280,1900,1150,2380) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| 15 2/G | SEL3' (ROAD-174 5) | probable (seam) |
| 14 2A | TC1' | probable |
| 13 2B | TC2' | probable |
| 12 2Y0 | ROAD-7408-c 9 | clear |
| 11 2Y1 | ROAD-7408-c 10 | clear |
| 10 2Y2 | ROAD-7408-b 5 | clear |
| 9 2Y3 | ROAD-7408-b 4; ROAD-7432-a 9 | clear / probable |

### ROAD-42 — 7442 (crops p13 (1180,1850,1440,2230) ×2.2, p13 (1450,1850,1785,2400) ×2.5, p13 (1180,1600,1785,2160) ×1.6)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 15, 14, 13 | A, B, C | each drawn right to x≈1730 and ending with no label, pad or arrow | clear as drawn (U3) |
| 12 | D | ROAD-7432-e 8 | clear |
| 1 | 0 | ROAD-191-1/2 /LOAD | probable |
| 2 | 1 | ROAD-191-3/4 /LOAD, ROAD-107 /CLR | probable |
| 3 | 2 | ROAD-374-2 11 | probable |
| 4 | 3 | ROAD-374-3 11 | probable |
| 5 | 4 | [35] "RESET TEST" | clear |
| 6 | 5 | [56] | clear |
| 7 | 6 | [57] | clear |
| 9, 10, 11 | 7, 8, 9 | not drawn | clear |

## Off-sheet signals

"In" and "out" are as seen from this sheet. "Other end" names what was found
on another sheet. Only p10–11 (Video & Test) and the CPU trace were
consulted, and p10–11 only at the named pads.

### Connector A (triangles)

| Pad | Small no. printed | Signal here | CPU_IO's A table | Confidence |
|---|---|---|---|---|
| A29 | 1 | ground (tied to A30) | GND | clear |
| A30 | 2 | ground | GND | clear |
| A23 | 3 | +5 V (tied to A31; 100 µF to ground) | +5 V | clear |
| A31 | 4 | +5 V | +5 V | clear |
| A34 | 5 | +12 V (capacitor to ground) | +12 V | clear |
| A35 | 6 | −5 V (100 µF to ground) | −5 V | clear |

No CPU bus line from connector A is drawn on this sheet. The CPU data
reaches it only as `/DB` through [27]–[34].

### Connector C (circles)

| Pad | Small no. | Label | Signal here | Dir | CPU_IO's C table | Confidence |
|---|---|---|---|---|---|---|
| C26 | — | (tied to [2] "CP ENDRIGA") | the end-of-line clock: ROAD-191-1/3 CLK, ROAD-161 /LOAD | in | **C26 = VA2** (MUX-VA 9, character-generator address, "probable") | clear here; **conflict** (U7) |
| C30 | 17 | "BLN VERT" (blanking verticale, vertical blanking) | /CTEN of all four 74191s; ROAD-7404-a 13 | in | **C30 = VA3** ("probable") | clear here; **conflict** (U7) |

### Interconnections (squares, `[n]`)

Checked against `VIDEO_TEST_TRACE.md`. "p10/p11"
in the last column means that trace's reading of the pad.

| Pad | Small no. | Label (translation) | Dir | Net on this sheet | Other end | Confidence |
|---|---|---|---|---|---|---|
| [1] | — | — | out | /BLN VERT (ROAD-7404-a 12) | not looked for | clear |
| [2] | 16 | CP ENDRIGA ("CP END RIGA": clock pulse, end of line) | in | tied to C26 (dot) | — | clear |
| [3] | — | — | out | CP DOT (re-exported) | not looked for | probable |
| [4] | — | — | **out as drawn** | S287-2 /S2, ROAD-7432-d 1; **no driver here** | not looked for | clear as drawn (U2) |
| [5] | — | — | out | ROAD-374-1 Q5 (map bit 5) | not looked for | clear |
| [6] | — | — | out | ROAD-374-1 Q6 (map bit 6) | not looked for | clear |
| [7]–[14] | — | — | out | /DB0–/DB7 in order (dots on the [27]–[34] rows) | not looked for | probable (row order across p13) |
| [15] | — | "b + C̄S̄7" (first character unclear, possibly W) | out | ROAD-7432-e 8 = ROAD-42 D | not looked for | clear (label uncertain) |
| [20] | 38 | +CELESTE (light blue) | out | ROAD-7432-d 3 | p10 "CELESTE" [20] (input there) | clear |
| [21] | 37 | ROSSO SCURO (dark red) | out | ROAD-7432-a 8 | p10 [21] | clear |
| [22] | 36 | GRIGIO CHIARO (light grey) | out | ROAD-7432-b 3 | p10 [22] | clear |
| [23] | 35 | GRIGIO SCURO (dark grey) | out | ROAD-7432-c 6 | p10 [23] | clear |
| [24] | 34 | VERDE (green) | out | S287-2 O2 | p10 [24] (VERDE, one of three) | clear |
| [25] | 33 | ROSSO (red) | out | S287-2 O3 | p10 [25] (ROSSO) | clear |
| [26] | 32 | BLU (blue) | out | S287-2 O1 | p10 [26] (BLU) | clear |
| [27]–[34] | — | — | in | /DB0–/DB7 | p11: DB0–DB7 from A9, A10, A11, A18, A17, A16, A15, A14 through two 7404s, also to the display connector | probable |
| [35] | — | RESET TEST | out | ROAD-42 output 4 | p11 [35] "RESET TEST" (input there) | clear |
| [36] | — | (p11: "CP DOT") | in | CLK of ROAD-161-1…4 | p11 [36] "CP DOT" (out there). The video trace says it is **C25 CP DOT inverted** (VT-7404-3), so the 74161s count on the falling edge of C25 | clear |
| [39] | — | BIT Ø | out | BIT 0 (ROAD-153 1Y) | p11 [39] "BIT Ø" → test 74S287 A | clear |
| [40] | — | — | out | TC4' | p11 [40] → test 74S287 C | probable |
| [41] | — | — | out | TC2' | p11 [41] → test 74S287 D | probable |
| [42] | — | — | out | TC1' | p11 [42] → test 74S287 E | probable |
| [43] | — | — | out | TC3' | p11 [43] → test 74S287 F | probable |
| [44] | 19 | ½V | out | ROAD-107 Q | **There is no [44] on p11.** p11's "1/2" input (test 74S287 G) is numbered **[49]** (p11 (1560,1820,1785,1940) ×5, clear). [49] is also a ROSSO input on p10 (video V5) | clear here; **number conflict** (U11) |
| [46] | — | — | out | lower unnumbered terminal (ROAD-7432-e 10) | p11 [46] "C̄S7" → VT-7432-3 2, ORed there with /RD (A25) | clear here (U4) |
| [47] | — | — | out | upper unnumbered terminal (ROAD-7432-e 9) | not looked for | clear here (U4) |
| [56], [57] | — | — | out | ROAD-42 outputs 5, 6 | not looked for | clear |

Unnumbered items:
- **Two open-circle terminals** at p13 (1715,2110,1740,2140), feeding
  ROAD-7432-e. They have no number or label (U4).
- **Three lines from ROAD-42 A, B, C** end at p13 x ≈ 1730 (U3).

What the video trace expects that this sheet does **not** provide:
- The video sheet takes active-low colour requests on [16]–[27] and
  [49]–[52]. This sheet drives only [20]–[26]. Its colour lines come from OR
  gates and pulled-up PROM outputs, which fits active low. Not on this
  sheet: [16], [17], [19], [27] (LUCI), [49]–[52], and the test inputs
  [37] MYCAR, [38] and [45].
- This sheet does not use [55] (colour-RAM bit 4) or [54].
- **Priority between objects:** nothing on this sheet arbitrates against
  another object. No input from the My Car or Other Car sheets reaches the
  colour logic. The only gating is the undriven /S2 / [4] net (U2), which
  is where such a gate would plug in if [4] comes from another sheet.
- C25, C31 and C41 are not on this sheet.

Signals found here that are **not in CPU_IO's off-sheet tables**:
- CP ENDRIGA and BLN VERT (on C26 and C30, which CPU_IO gives to VA2 and
  VA3);
- C̄S̄7 ([46]): CPU_IO has no signal of that name, and the CPU sheet's P1x
  selects leave on C16 and C43, not as a "CS7";
- CP DOT: it comes from p11 here, so it is not a CPU-sheet pad on this
  sheet.

## Behaviour, as far as the wiring settles it

- **Two counters scan a tiled road picture.** The vertical counter v
  (ROAD-191-1/2) counts lines. The horizontal counter h (ROAD-161-1…4)
  counts dots. Road ROM address = v0–v4 (row in a tile), h2–h4 (byte in
  the row), and a 2-bit tile number plus a 2-bit ROM select. Each byte holds
  four 2-bit pixels, picked by h0, h1. Tiles are 32 lines by 32 dots.
- **Scrolling.**
  - *Horizontal:* every line, CP ENDRIGA reloads h with the 16-bit value
    the CPU wrote into ROAD-374-2/3. The picture's horizontal position is
    therefore set by the CPU, line by line if the CPU rewrites the latches
    during the frame. CPU_IO shows /INT on the Line Rate Clock, so that
    is possible, but this sheet does not show it is done.
  - *Vertical:* the CPU loads v (ROAD-191-1/2) directly. v then counts the
    lines while BLN VERT is low.
  - *½V:* a second CPU-loaded count (ROAD-191-3/4) sets ½V when it
    overflows. ½V reverses ROAD-191-1's direction (up, then down) and is
    sent to p11 on [44].
  - What the CPU writes when, and so how the road moves, is in the program,
    not on the sheet.
- **Track map.** h5–h13 (512 tile columns) and one CPU bit (374-3 Q8)
  address the map ROM ROAD-2708-5. Its low nibble, combined in ROAD-S287-1
  with v5–v7 (tile row), gives a 4-bit tile code. That code selects one of
  16 tiles in the four road ROMs. Map bits 5 and 6 leave on [5] and [6].
- **Colour.** The 2-bit pixel and the tile code (delayed to match the
  pixel) address ROAD-S287-2, which drives BLU, VERDE and ROSSO directly.
  Its fourth output, the pixel bits, the tile decode of road ROM 4 and X
  (v3·v4) make GRIGIO CHIARO, GRIGIO SCURO, ROSSO SCURO and +CELESTE
  through gates. The tile code and BIT 0 also go to p11 ([39]–[43]).
- **Timing details** (datasheet functions, not simulated):
  - ROAD-374-4 and ROAD-174 load on /h1 rising (h1, h0 going from 1,1 to
    0,0). ROAD-153 then reads them with the current h0, h1, so the pixel
    stream lags the counter by one 4-dot group.
  - ROAD-374-1 loads on /h4 rising, at each 32-dot boundary. It latches the
    map byte addressed by the h value just before the boundary. Whether
    this lag is meant, or is offset by the load value, is not settled.
  - The 74191 loads are asynchronous: v and the ½V counter take /DB for as
    long as the 7442 output is low.

### Comparison with Monaco GP (idea only)

Monaco's sheets B and D also address road PROMs with five vertical bits and
MH2–MH4, and pick a pixel from each nibble by MH0 and MH1 with 74153s
(`docs/SHEET_D_LOGIC.md`). Monza keeps that idea: v0–v4, h2–h4 and a 74153
on h0, h1. Everything else differs:
- the road data are 2708 EPROMs with a tile map (2708-5 and S287-1), not
  per-picture PROMs;
- Monaco's MH counter reloads a fixed value and shifts once a frame
  (`docs/SHEET_B_LOGIC.md`), where Monza's h reloads a CPU-written 16-bit
  value every line;
- the vertical counter is loaded by the CPU, with an up/down turn at ½V.

No Monaco circuit carries over.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| U1 | **ROAD-191-2 D/U (pin 5) and ROAD-S287-1 A3 (pin 4) are wired only to each other.** No driver is on the net. ROAD-191-1's D/U is ½V, so as drawn the low and high nibbles of v could count in different directions. A likely intent is that both D/U pins and S287-1 A3 are ½V, but **this is not drawn**. | p12 (820,590,1080,880) ×3.5 | Board continuity: 74191 pin 5 (both) to 74107 pin 3 and to 74S287 pin 4 |
| U2 | **ROAD-S287-2 /S2 (pin 14), ROAD-7432-d input 1 and [4] form a net with no driver.** [4]'s arrow points toward the pad (out). If [4] is really an input from another sheet, it gates the colour PROM and +CELESTE. Otherwise /S2 floats high and the PROM's outputs stay off (the pull-ups would then read all 1s). | p13 (1100,1850,1250,2110) ×2; p12 (240,2050,500,2130) ×3 | The sheet that drives [4] (search p14–p19 for [4]); board check |
| U3 | **ROAD-42 inputs A, B, C (15, 14, 13) are three lines that end at p13 x≈1730**, with no pad, label or arrow. So the CPU address of each write (counter loads, latches, [35], [56], [57]) cannot be given. | p13 (1420,1850,1785,2060) ×2.5; whole right margin p13 (1560,150,1785,2450) | Board check; or another sheet drawing the same three lines (the CPU sheet's connector A carries A0–A7 and P15–P17) |
| U4 | **Two unnumbered open-circle terminals** feed ROAD-7432-e (D input of ROAD-42) and go out on [47] and [46]. On p11, [46] is labelled C̄S̄7, and the label under [15] reads "b + C̄S̄7". So D is probably "(something) OR /CS7". The first character may be W (/WR). Neither signal is named on this sheet, and no "/CS7" exists on the CPU sheet. | p13 (1450,1850,1785,2460) ×2.5; p13 (1480,2300,1785,2460) ×4 | Find the drivers of [46] and [47] on the other sheets |
| U5 | ROAD-174 1D/1Q (pins 3, 2) are short stubs with no connection. They are harmless, but they are noted. | p12 (500,1720,900,2000) ×2.5 | — |
| U6 | ROAD-2708-5's bottom pin carries no number and is drawn to ground. By position it is /CS (pin 20), so the map ROM is always selected. Its supply pins (18, 19, 21) are not drawn. Nor are those of ROAD-2708-2…4. | p13 (0,760,620,1300) ×1.7 | Board check |
| U7 | **Connector C pad numbers disagree with CPU_IO.** Here C26 is CP ENDRIGA, the end-of-line clock, tied to [2]. C30 is BLN VERT. CPU_IO's C1 group gives C26 = VA2 and C30 = VA3, both "probable", read from faint wires. A line clock and a vertical blanking would fit DP8350 outputs that CPU_IO left untraced (pins 2 Vertical Blanking and 13 Line Rate Clock). That suggests CPU_IO's C1 pad assignment needs a second look. But nothing here proves which reading is wrong. | here p12 (120,150,480,300) ×3, p13 (180,120,1000,260) ×2; CPU p6 (1000,2200,1785,2420) ×1.2 | Re-read CPU_IO's connector C1 group pad by pad; board continuity C26/C30 |
| U8 | The small numbers printed beside some pads are not explained by the sheet: 16 ([2]), 17 (C30), 19 ([44]), 38–32 ([20]–[26]), and 1–6 (A29, A30, A23, A31, A34, A35). They could be pin numbers of a physical connector or of a cable. | as in the off-sheet table | The Video & Test and other logic sheets, or the board |
| U9 | The h4 timing of ROAD-374-1, and the one-group lag of the pixel path against the tile-code path, are read from datasheet functions only. They were not simulated. | — | Simulation of this netlist |
| U10 | /DB bit order: [27]–[34] = /DB0–/DB7, read on p11 by following each 7404 output to its pad. **This now agrees with `VIDEO_TEST_TRACE.md`** (VT-7404-1/-2 → [27]–[34]); the row is kept for the record. | p11 (560,120,1500,760) ×1.2, p11 (1100,100,1785,1300) | The Video & Test trace |
| U11 | **½V pad number.** This sheet sends ½V out on [44] ("½V", p13 (520,120,720,230) ×5, clear). On the video sheet the 74S287 G input labelled "1/2" is [49] (clear), and no [44] appears there. Either one number is misdrawn, or these are different signals with similar labels. | as given | The other logic sheets' pad lists; board continuity |

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **+CELESTE ([20]) is right as drawn:** it covers the scenery as well as the
  road, as the recording shows at 109.6 s.
- **U2, [4]:** the driver takes it from the My Car sheet's BLANK (MC-7410-6 8 →
  [4]), and the picture is right with it.
- **[56] is two signals.** This sheet's [56] (ROAD-42 output 5) is a strobe. The
  Other Car sheet's [56] at OC-7427-2 13 is MC-42-1 output 4.
- **ROAD-S287-1 contents, not wiring:** bytes 08–0D of 74s287.2 read 0E 0C 0E 0D
  0F 0E and draw brick blocks beside the rough road, which the recording does
  not have. The other half of the same map code has 06 08 06 08 06 02. A bad
  dump or a bad chip is suspected (video only). Set 2 gives no second dump: its
  6300.2 is the same data as 6300.6.

## Not checked

- p10–11 beyond the named pads; cross-checked against `VIDEO_TEST_TRACE.md` only for the pads listed.
- The other logic sheets (p14–17) for [1], [3]–[6], [7]–[14], [47], [56] and [57],
  and for any driver of [4].
- ROM names and CRCs: no position-to-file mapping was attempted. MAME's list
  would be needed, together with a socket check, and the sheet prints no
  socket labels.
- Whether ROAD-139 and ROAD-LS139 are one package.
- Power pins of the TTL parts (not drawn) and the decoupling beyond the
  supply triangles.
- No simulation was run. No HDL exists yet.

## Short report

**Established (clear or probable on the scan):**
- Every IC on p12–13 is in a pin table.
- The vertical counter ROAD-191-1/2:
  - is clocked by CP ENDRIGA (C26 / [2]) and gated by BLN VERT (C30);
  - is loaded with the inverted CPU data bus by ROAD-42 output 0;
  - addresses the road ROMs (v0–v4) and the tile PROM (v5–v7).
- The ½V flag comes from a second loaded line counter, ROAD-191-3/4, and
  ROAD-107. It turns ROAD-191-1 from counting up to counting down.
- The 16-bit horizontal counter ROAD-161-1…4:
  - is clocked by CP DOT ([36]);
  - reloads every line from ROAD-374-2/3;
  - those latches are loaded by ROAD-42 outputs 2 and 3.
- The map ROM, map latch, tile-code PROM, 4-of-4 road-ROM select, pixel
  latch and 74153 pixel mux, the 74174 delay, the colour PROM and its gates
  are all traced, with seven colour lines out ([20]–[26]).
- **Which write loads which latch:**
  - ROAD-374-2 ← 7442 output 2;
  - ROAD-374-3 ← 7442 output 3;
  - ROAD-374-1 and ROAD-374-4 are not CPU-written. Their clocks are /h4
    and /h1.

**Still uncertain:**
- The address bits behind the 7442 (U3) and its enable terminals (U4).
- Two undriven nets (U1: ROAD-191-2 D/U with S287-1 A3; U2: colour-PROM /S2
  with [4]).
- The C26/C30 conflict with CPU_IO (U7).
- The ½V pad number: [44] here, [49] on the video sheet (U11).
- The meaning of the small pad numbers (U8).
- Timing lags, not simulated (U9).

**Not checked:** the far ends on other logic sheets, ROM-file mapping, and
any simulation.
