# Monza GP — Display board trace

Source: Olympia, **MONZA G.P., "DISPLAY BOARD — SHEET 1 OF 1"**, drawn
25.VII.80, project "BB" (handwritten). `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 18 and 19**. The sheet is one
drawing scanned in two overlapping halves, left (p18) and right (p19).

**Status: transcription, 6 November 2026, one pass.** Every IC on
the two pages is traced pin by pin, with the battery, the power-fail circuit,
the two oscillators, the two transistor drivers and the handwritten notes.
Every row has a confidence. Rows marked **uncertain** must not be used as
facts. The points that most need a second look are in
[Unresolved](#unresolved): above all a net with two gate outputs on it (D1)
and a data line with no junction dot (D2).

Only the schematic was used, plus datasheet pinouts (below). No emulator,
other core, footage, gameplay description or memory of the game was used.
Pro Monaco's `pro/docs/trace/SHEET_I_TRACE.md` was
read only to compare the idea of the battery backup, after the reading was
done.

### Datasheets used

| Part | Source | What was checked |
|---|---|---|
| 5101 | Intel, *5101 Family 256 × 4 Bit Static CMOS RAM*, 1978 Intel Component Data Catalog, book pp. 3-153 to 3-156 (PDF pages 185–188): <http://bitsavers.trailing-edge.com/components/intel/_dataBooks/1978_Intel_Component_Data_Catalog.pdf> | Pin configuration (p. 3-153): 1 A3, 2 A2, 3 A1, 4 A0, 5 A5, 6 A6, 7 A7, 8 GND, 9 DI1, 10 DO1, 11 DI2, 12 DO2, 13 DI3, 14 DO3, 15 DI4, 16 DO4, **17 CE2, 18 OD, 19 /CE1**, 20 R/W, 21 A4, 22 VCC. Truth table: CE2 low or /CE1 high = not selected; OD high = outputs off; "minimum standby current … when CE2 is at a low level"; 5101L retains data down to VCC = 2.0 V with CE2 ≤ 0.2 V (p. 3-154). The text also names the 2101A as a pin-compatible N-channel part |
| 7447A | Texas Instruments, *SN5446A…SN74LS49 BCD-to-Seven-Segment Decoders/Drivers*, SDLS111 (1974, rev. 1988): <https://www.ti.com/lit/ds/symlink/sn7447a.pdf> | p. 1: 1 B, 2 C, 3 /LT, 4 /BI//RBO, 5 /RBI, 6 D, 7 A, 8 GND, 9 e, 10 d, 11 c, 12 b, 13 a, 14 g, 15 f, 16 VCC. p. 2: open-collector, active-low outputs, 40 mA, 15 V; the logic symbol gates /RBI with "CT=0", so /RBI blanks only a zero |
| 7445 | TI, *SN5445, SN7445 BCD-to-Decimal Decoders/Drivers*, SDLS110 (1972, rev. 1988): <https://www.ti.com/lit/ds/symlink/sn7445.pdf> | p. 1: outputs 0–6 = pins 1–7, 7 = 9, 8 = 10, 9 = 11; A 15, B 14, C 13, D 12; GND 8, VCC 16. Open collector, 30 V, 80 mA; outputs off for inputs 10–15 |
| 74175 | TI, *SN54174…SN74S175 Hex/Quadruple D-Type Flip-Flops with Clear*, SDLS068A (1972, rev. 2001): <https://www.ti.com/lit/ds/symlink/sn74ls175.pdf> | p. 1: 1 /CLR, 2 1Q, 3 /1Q, 4 1D, 5 2D, 6 /2Q, 7 2Q, 8 GND, 9 CLK, 10 3Q, 11 /3Q, 12 3D, 13 4D, 14 /4Q, 15 4Q, 16 VCC. Positive-edge triggered |
| 74LS367 | TI, *SN54365A…SN74LS368A Hex Bus Drivers with 3-State Outputs* (1983, rev. 1988): <https://www.ti.com/lit/ds/symlink/sn74ls367a.pdf> | p. 1: 1 /1G; 1A1–1A4 = 2, 4, 6, 10 → 1Y1–1Y4 = 3, 5, 7, 9; 15 /2G; 2A1 12 → 2Y1 11; 2A2 14 → 2Y2 13 |
| 74LS157, 74LS161, 74LS42, 74LS04, 74LS08, 74LS14, 74LS20, 74LS32, 7474, 7486 | standard pinouts, not re-fetched | |
| TIP115 | type number only (a PNP Darlington); no datasheet fetched | |

Every drawn pin number agrees with these pinouts except where a row says
otherwise. The 5101 is drawn with the 5101's pin numbers; the 2101A has the
same pinout, so the drawing cannot tell the two apart. The battery circuit only
makes sense with the CMOS 5101.

## Reading conventions

- **Render:** PyMuPDF, zoom 3, upright: each page is 1785 × 2526 px. Every
  crop is `p<page> (left, top, right, bottom)` in pixels of that render, with
  the magnification used for reading. To repeat a crop:
  `fitz.open(pdf)[page-1].get_pixmap(matrix=fitz.Matrix(3*m,3*m), clip=fitz.Rect(l/3, t/3, r/3, b/3))`.
- **Overlap between halves** (image correlation at six heights; the scans are
  slightly rotated, ±5 px): p18 (x, y) = p19 (x′, y − 5) with
  x′ = x − 1585 + 0.028·(y − 450) for y ≥ 450. So p19 x 0–200 repeats p18
  x 1585–1785. Wires that cross the seam were followed on a stitched image
  built with this relation and matched by row order.
- **Pin numbers** are written beside the wire they belong to, above it on
  horizontal pins (checked on the 74LS367 and 5101).
- **IC numbers are printed** on this sheet for most packages (1–19). Gates
  with no number are named here by type and section, for example
  `32-a (1,2→3)`. One package of each type is enough for all its drawn
  sections (four 74LS32 sections, four 74LS08, two 74LS20, four 74LS14),
  but the sheet does not say they share a package.
- Ground is an open triangle, as on the CPU sheet; "+5" and "+12" are
  labelled open circles. A drawn dot is a junction; a crossing is not.
- Italian labels: **PILA** = battery (a primary, non-rechargeable cell);
  **CATODI** = cathodes; **ANODI** = anodes; **TAGLIATO** = cut.
- Confidence: **clear** = legible and followed; **probable** = followed, but
  one step depends on a crowded bundle or the seam; **uncertain** = see
  Unresolved.
- Line following: the wires were followed with a small script on the
  stitched image (threshold 175 of 255), which reports corners, crossings and
  dots. Lines are about 2 px wide and dots about 10 px. A dot fills 0.45–0.7 of
  a 13 × 13 window, and a plain crossing 0.25–0.4. Every dot used below was
  also looked at on a zoomed crop.

## Net names used here

| Net | Definition (as drawn) |
|---|---|
| A0–A7 | The eight address pads, top to bottom (p18 (500,440,560,650)) |
| D0–D7 (in) | Upper data pads, arrow "→" (p18 (500,1280,570,1450)) |
| D0–D7 (out) | Lower data pads, arrow "←" (p18 (480,1780,560,1990)) |
| /R, /CS6, /W | Three single pads, labelled with overbars (p18 (500,2110,620,2350)) |
| RDS | 32-a out 3 = /R OR /CS6 (low = CPU reads this board) |
| WRS | 32-b out 6 = /W OR /CS6 (low = CPU writes this board) |
| ACC | 08-c out 3 = RDS AND WRS (low during either access) |
| WEN | IC17 first half: /Q (pin 6); low after a write with D4 = 1 |
| S | 32-c out 11 = ACC OR WEN; select of both 74LS157s (low = CPU address) |
| RW | 32-d out 8 = WRS OR WEN → 5101 R/W |
| PWROK | 74LS14 pin 6, the +12 V power-good signal |
| OSC | 74LS14 pin 2, the scan oscillator |
| M | 08-d out 11 = IC14 QC AND QD |
| K | 74LS04 section 11→10 output = NOT M |
| STB | 20-a out 6 = NAND(OSC, M) → 74LS42 D |
| BLANK | the net of 74LS42 pin 1, 08-b out 6, IC10 CLK and the four 7447 pin 5s (see D1) |
| MATCHn | 20-b out 8 |
| BLINK | 74LS14 pin 8 (slow oscillator) |
| /DO1–/DO4 | IC16 outputs 2, 4, 6, 8 = inverted 5101 DO1–DO4 |

## IC list

| IC | Type (printed) | Page, box | Role |
|---|---|---|---|
| 0 (as printed; see D7) | 5101 | p18 (760,1265,995,1422) | 256 × 4 RAM, battery-backed |
| 18 | 74LS157 | p18 (995,440,1075,715) | RAM address A4–A7: CPU A0–A3 or scan counters |
| 19 | 74LS157 | p18 (995,754,1072,1029) | RAM address A0–A3: CPU A4–A7 or scan/ground |
| 16 | 74LS04 | p18 (757,1654,980,1733) | Inverts DO1–DO4 |
| 13 | 74LS367 | p18 (645,1772,720,2046) | CPU read buffer |
| 17 (first half) | 7474 | p18 (989,2046,1067,2202) | Write-enable latch |
| 17 (second half) | 7474 | p19 (216,2196,300,2316) | Blink divider |
| 9 | 74LS42 | p18 (1495,590,1575,835) | Latch strobes |
| 14 | 74LS161 | p19 (100,473,336,557) | Scan counter, low |
| 15 | 74LS161 | p19 (525,465,755,546) | Scan counter, high (position) |
| 12 | 7445 | p19 (605,733,903,817) | Position decoder, outputs off-board |
| 1, 2, 3, 4 | 74175 | p18 (1492,992,1572,1187), (1492,1226,1572,1422), (1492,1460,1572,1655), (1492,1698,1568,1894) | Digit latches |
| 10 | 74175 | p18 (1490,1932,1568,2128) | Compare latch |
| 5, 6, 7, 8 | 7447 | p19 (112,985,189,1181), (120,1220,193,1418), (122,1455,202,1653), (128,1692,208,1888) | Segment drivers |
| 11 | 7486 | p19 (136,1930,220,2120) | Compares IC10 with IC15 |
| — | 74LS32 ×4 sections | p18 (554,2124,654,2350); (858,1958,925,2055); (1115,2115,1176,2202) | Strobes and select |
| — | 74LS08 ×4 sections | p18 (1122,1275,1197,1335); (1185,1625,1260,1685); (741,2176,837,2237); p19 (227,630,291,707) | |
| — | 74LS20 ×2 sections | p18 (1600,767,1697,854); p18 (1306,2160,1414,2288) | |
| — | 74LS04 section 11→10 | p18 (1520,929,1576,975) | Number not printed; may be IC16's fifth section |
| — | 74LS14 ×4 sections | p18 (1219,461,1462,549) (1→2); p19 (900,180,1360,640) (3→4, 5→6); p19 (470,2150,780,2320) (9→8) | Oscillators, power-good |
| — | TIP115 | p19 (1060,790,1450,1230) | Anode driver |
| — | "BC" PNP transistor | p19 (500,1150,950,1460) | Cathode driver |

## Pin tables

### 5101 (p18 (760,1265,995,1422); crops p18 (560,880,1100,1650) ×1.2, p18 (760,1260,1050,1400) ×3)

| Pin | Datasheet | Connection as drawn | Confidence |
|---|---|---|---|
| 4 | A0 | IC19 pin 12 (4Y) | clear |
| 3 | A1 | IC19 pin 9 (3Y) | clear |
| 2 | A2 | IC19 pin 7 (2Y) | clear |
| 1 | A3 | IC19 pin 4 (1Y) | clear |
| 21 | A4 | IC18 pin 12 (4Y) | clear |
| 5 | A5 | IC18 pin 9 (3Y) | clear |
| 6 | A6 | IC18 pin 7 (2Y) | clear |
| 7 | A7 | IC18 pin 4 (1Y) | clear |
| 9, 11, 13, 15 | DI1–DI4 | D0, D1, D2, D3 (in) | clear |
| 10, 12, 14, 16 | DO1–DO4 | IC16 pins 1, 3, 5, 9 | clear |
| 8 | GND | ground | clear |
| 18 | OD | ground: outputs always enabled | clear |
| 17 | CE2 | PWROK (74LS14 pin 6), and IC17 pin 1 (/CLR) | clear (route crosses the seam: probable) |
| 19 | /CE1 | 08-a out 8 (= S AND K). Handwritten note: cut (see Notes) | clear |
| 20 | R/W | RW (32-d out 8) | clear |
| 22 | VCC | battery-backed rail: node after the 100 Ω, with 10 µF to ground | clear |

The address order (p18 (760,1050,1260,1280) ×2, p18 (1060,590,1260,900) ×2.5):
the eight outputs of IC18/IC19 reach the 5101 as nested wires. IC19's
outputs 12, 9, 7, 4 go to pins 4, 3, 2, 1, and IC18's 12, 9, 7, 4 to pins 21,
5, 6, 7. So **CPU A0 reaches RAM A7, A1 → A6, … A7 → A0**: the order is
reversed. For the CPU this does not matter; it matters for which CPU address
the scan reads (see the behaviour summary).

### Battery and RAM supply (p18 (600,890,800,1650); crop p18 (600,1000,760,1200) ×4)

| Item | Reading | Confidence |
|---|---|---|
| Battery | Symbol of two cells, labelled **"PILA 4.5V"**. Upper terminal → ground triangle. Lower terminal → diode (anode at the battery) → node VB | clear |
| Polarity | The plates are drawn alike (long, thick, long on each cell), so the symbol does not show the polarity. The wiring needs the lower terminal positive | uncertain (inferred from wiring) |
| +5 V | "+5" → diode (anode at +5) → node VB | clear |
| Node VB | → 100 Ω → node VR | clear |
| Node VR | 10 µF (+ at VR) to ground; → 5101 pin 22 | clear |
| Charging | None: both diodes point into VB, so the battery is never charged | clear |
| Diode types, battery type | not printed | clear |

### IC18 — 74LS157 (p18 (995,440,1075,715); crops p18 (700,280,1250,720) ×1.8, p18 (500,450,1000,800) ×2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 1 | S | S (shared with IC19 1) | clear |
| 15 | /G | ground | clear |
| 2 | 1A | A0 | clear |
| 3 | 1B | IC15 pin 12 (QC), via the top row and the dot at p19 (≈680,641) | probable (seam) |
| 4 | 1Y | 5101 A7 (7) | clear |
| 5 | 2A | A1 | clear |
| 6 | 2B | IC15 pin 13 (QB), dot at p19 (≈642,621) | probable (seam) |
| 7 | 2Y | 5101 A6 (6) | clear |
| 11 | 3A | A2 | clear |
| 10 | 3B | IC14 pin 13 (QB), via dot p18 (1647,680) | clear |
| 9 | 3Y | 5101 A5 (5) | clear |
| 14 | 4A | A3 | clear |
| 13 | 4B | IC14 pin 14 (QA), via dot p18 (1610,640) | clear |
| 12 | 4Y | 5101 A4 (21) | clear |

### IC19 — 74LS157 (p18 (995,754,1072,1029); crop p18 (500,780,1000,1150) ×2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 1 | S | S: dot, up to IC18 1, down to 08-a 10 (dot p18 (1070,1382)) and 32-c 11 | clear |
| 15 | /G | ground | clear |
| 2 | 1A | A4 | clear |
| 3, 6, 10 | 1B, 2B, 3B | tied with dots, to a ground triangle | clear |
| 4 | 1Y | 5101 A3 (1) | clear |
| 5 | 2A | A5 | clear |
| 7 | 2Y | 5101 A2 (2) | clear |
| 11 | 3A | A6 | clear |
| 9 | 3Y | 5101 A1 (3) | clear |
| 14 | 4A | A7 | clear |
| 13 | 4B | IC15 pin 11 (QD), via the top row (p18 y≈326) and the dot at p19 (≈718,660) | probable (seam) |
| 12 | 4Y | 5101 A0 (4) | clear |

### IC16 — 74LS04 (p18 (757,1654,980,1733); crop p18 (480,1250,1300,1800) ×1.15)

| Pin | Connection | Confidence |
|---|---|---|
| 1 → 2 | 5101 DO1 (10) → /DO1: IC13 2, dot p18 (797,1809); IC4 13 (row p18 y≈1812) | clear |
| 3 → 4 | DO2 (12) → /DO2: IC13 4 (dot p18 (814,1830)); the 74175 pin-12 bus (dot p18 (1356,1832)) | clear |
| 5 → 6 | DO3 (14) → /DO3: IC13 6; the 74175 pin-5 bus (dot p18 (1375,1852)) | clear |
| 9 → 8 | DO4 (16) → /DO4: IC13 10; the 74175 pin-4 bus (dot p18 (1391,1873)) | clear |

### 74LS04 section 11→10 (p18 (1520,929,1576,975); crop p18 (1380,600,1720,1000) ×2.4)

| Pin | Connection | Confidence |
|---|---|---|
| 11 | M (08-d 11), dot p18 (1685,954), also 20-a 5 | clear |
| 10 | K: up to the dot p18 (1494,876) on the row that runs right to IC15 2 and down to 08-a 9, 08-b 4 and IC13 12 | clear |

### IC13 — 74LS367 (p18 (645,1772,720,2046); crops p18 (480,1780,720,2010) ×3, p18 (640,1840,800,1960) ×4)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 1, 15 | /1G, /2G | both RDS (dots p18 (680,2083) and (680,2163)) | clear |
| 2 → 3 | 1A1 → 1Y1 | /DO1 → D0 (out) | clear |
| 4 → 5 | 1A2 → 1Y2 | /DO2 → D1 (out) | clear |
| 6 → 7 | 1A3 → 1Y3 | /DO3 → D2 (out) | clear |
| 10 → 9 | 1A4 → 1Y4 | /DO4 → D3 (out) | clear |
| 12 → 11 | 2A1 → 2Y1 | K (row p18 y≈1891 → x≈1142 → up) → D4 (out) | clear |
| 14 → 13 | 2A2 → 2Y2 | 14: short stub, unconnected → D5 (out) | clear |
| — | — | D6 (out): a wire to the package edge below 13, **with no pin number** (D6). D7 (out): no wire | clear as drawn |

### 74LS32 and 74LS08 sections, IC17 first half (p18 (480,1750,1300,2350) ×1.15; p18 (800,1900,1130,2300) ×2.4; p18 (980,1250,1330,1700) ×2)

| Gate | Inputs | Output → | Confidence |
|---|---|---|---|
| 32-a (1,2→3) | 1 /R; 2 /CS6 | RDS → IC13 1 and 15, 08-c 1 | clear |
| 32-b (4,5→6) | 4 /CS6 (dot on the pin-2 line); 5 /W | WRS → 08-c 2, IC17 3 (dot p18 (1027,2322)), 32-d 9 | clear |
| 08-c (1,2→3) | 1 RDS; 2 WRS | ACC → 32-c 12 | clear |
| 32-c (12,13→11) | 12 ACC; 13 WEN (dot p18 (911,2124)) | S → up p18 x≈891, along y≈1931, up x≈1070 to IC19 1 / IC18 1, and 08-a 10 | clear |
| 32-d (9,10→8) | 9 WRS; 10 WEN | RW → up x≈1145 / 1108, along y≈1460 → 5101 20 | clear |
| 08-a (9,10→8) | 9 K (dot p18 (1280,1287)); 10 S | 5101 19 (/CE1) | clear |
| 08-b (4,5→6) | 4 K (dot p18 (1146,1637)); 5 MATCHn (via x≈1297, down to 20-b 8) | BLANK (dot p18 (1300,1656)) | clear |

| IC17 first half | Datasheet | Connection | Confidence |
|---|---|---|---|
| 2 | D | D4 (in) (row p18 y≈1380 → x≈720 → y≈1612 → x≈1027) | clear |
| 3 | CLK | WRS | clear |
| 1 | /CLR | PWROK (dot p18 (1127,1499)) | clear |
| 6 | /Q | WEN → 32-c 13, 32-d 10 | clear |
| 4, 5 | /PR, Q | not drawn | clear |

### IC14, IC15 — 74LS161; 08-d; oscillator (p19 (0,300,700,700) ×1.4; p18 (1200,280,1785,720) ×1.6)

| Item | Connection | Confidence |
|---|---|---|
| 74LS14 1 → 2 | Schmitt oscillator: 1 kΩ from 2 to 1, 1 nF from 1 to ground. No frequency printed | clear |
| OSC | → row p18 y≈446 → IC14 2 (dot at p19 (≈140,440)), 20-a 1, 2, 4 (via x≈1959 and row p18 y≈913) | clear |
| IC14 2 (CLK) | OSC | clear |
| IC14 14 (QA) | 74LS42 15 (A), IC18 13 (dot p18 (1610,640)) | clear |
| IC14 13 (QB) | 74LS42 14 (B), IC18 10 (dot p18 (1647,680)) | clear |
| IC14 12 (QC), 11 (QD) | 08-d 12, 13 | clear |
| IC14 1, 3–7, 9, 10, 15 | not drawn (/CLR, data, ENP, ENT, /LOAD, RCO) | clear |
| 08-d out 11 (M) | → x≈1759 (p18) → 74LS04 11 and 20-a 5 (dot p18 (1685,954)) | clear |
| IC15 2 (CLK) | K (from the dot p18 (1494,876), along y≈876, up x≈1997, along y≈436) | probable (seam) |
| IC15 13 (QB) | 7445 15 (A); dot → IC18 6; on down to 7486 2 | probable (seam) |
| IC15 12 (QC) | 7445 14 (B); dot → IC18 3; on down to 7486 5 | probable (seam) |
| IC15 11 (QD) | 7445 13 (C); dot → IC19 13; on down to 7486 10 | probable (seam) |
| IC15 15 (RCO) | → right, up, along p18 y≈390, down x≈2073 (stitched) → 74LS42 13 (C) | probable (seam) |
| IC15 14 (QA) | **not drawn** | clear |
| IC15 1, 3–7, 9, 10 | not drawn | clear |

Crossings checked at ×5: the OSC row crosses the QA and QB verticals with no
dot (p18 (1560,410,1785,480)); the K row crosses the four 20-a input legs with
no dot (p18 (1580,850,1700,900) ×6).

### IC9 — 74LS42; 20-a (p18 (1380,600,1720,1000) ×2.4)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 15 | A | IC14 QA | clear |
| 14 | B | IC14 QB | clear |
| 13 | C | IC15 RCO | probable (seam) |
| 12 | D | STB (20-a 6) | clear |
| 5 | Y4 | IC1 9 (CLK), via x≈1457 | clear |
| 6 | Y5 | IC2 9, via x≈1437 | clear |
| 7 | Y6 | IC3 9, via x≈1417 | clear |
| 9 | Y7 | → x≈1323, y≈1618, x≈1455 → IC4 9 | clear |
| 1 | Y0 | → x≈1303 → BLANK (see D1) | clear as drawn |
| 2–4, 10, 11 | Y1–Y3, Y8, Y9 | not drawn | clear |
| 20-a 1, 2, 4 | | OSC (dots on the tie line) | clear |
| 20-a 5 | | M | clear |
| 20-a 6 | | STB → 74LS42 12 | clear |

### Digit latches IC1–IC4, compare latch IC10 — 74175 (p18 (1150,950,1850,1500) ×1.35; p18 (1150,1680,1785,2330) ×1.25; p18 (1240,1780,1420,1900) ×4)

All five have /CLR (1) not drawn. The D inputs are four vertical buses:

| 74175 pin | Bus (p18 x) | Source | Taps (dots) | Confidence |
|---|---|---|---|---|
| 4 (1D) | 1392 | /DO4 (dot p18 (1391,1873)) | IC1, IC2, IC3, IC4, IC10 | clear |
| 5 (2D) | 1375 | /DO3 (dot (1375,1852)) | all five | clear |
| 12 (3D) | 1356 | /DO2 (dot (1356,1832)) | all five | clear |
| 13 (4D) | 1336 | **none drawn**: /DO1's row (y≈1812) crosses this bus with no dot and ends at IC4 13 (D2) | IC1, IC2, IC3, IC10 on the bus; IC4 13 on /DO1's row | uncertain |

| IC | CLK (9) | Q1 (2) | Q2 (7) | Q3 (10) | Q4 (15) | Confidence |
|---|---|---|---|---|---|---|
| IC1 | Y4 | IC5 6 (D) | IC5 2 (C) | IC5 1 (B) | IC5 7 (A) | clear |
| IC2 | Y5 | IC6 6 | IC6 2 | IC6 1 | IC6 7 | clear |
| IC3 | Y6 | IC7 6 | IC7 2 | IC7 1 | IC7 7 | clear |
| IC4 | Y7 | IC8 6 | IC8 2 | IC8 1 | IC8 7 | clear |
| IC10 | BLANK (via x≈1435, y≈1970) | not drawn | IC11 1 | IC11 4 | IC11 9 | clear |

/Q outputs (3, 6, 11, 14) are not drawn on any of them. So each 7447 gets
D = /DO4, C = /DO3, B = /DO2, A = /DO1: the **complement** of the RAM nibble
(D3 … D0 as the CPU wrote it).

### IC5–IC8 — 7447 (p19 (80,960,480,1200) ×2.2; p19 (0,1150,500,1900))

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 6, 2, 1, 7 | D, C, B, A | Q1, Q2, Q3, Q4 of IC1 (IC5), IC2 (IC6), IC3 (IC7), IC4 (IC8) | clear |
| 5 | /RBI | BLANK, one vertical (p18 x≈1645) with dots at IC6, IC7; IC5 by a corner at the top, IC8 by a corner at the bottom | clear |
| 3, 4 | /LT, /BI//RBO | not drawn | clear |
| 13, 12, 11, 10, 9, 15, 14 | a, b, c, d, e, f, g | each → arrow to the right, off the sheet. On IC5 only, the arrows are labelled a, b, c, d, "a" (sic, at pin 9), f, g | clear; IC5's pin-9 label uncertain (D8) |

### IC11 — 7486; 20-b; IC17 second half; slow oscillator (p18 (1150,1680,1785,2330) ×1.25; p19 (158,1925,338,2015) ×4; p19 (470,2150,780,2320))

| Item | Connection | Confidence |
|---|---|---|
| 7486 1, 2 → 3 | IC10 Q2; IC15 QB → 20-b 9 | clear |
| 7486 4, 5 → 6 | IC10 Q3; IC15 QC → 20-b 10 | clear |
| 7486 9, 10 → 8 | IC10 Q4; IC15 QD → 20-b 12 | clear |
| 7486 12, 13 → 11 | not drawn | clear |
| 20-b 13 | IC17 8 (/Q2), dot | clear |
| 20-b 8 | MATCHn → x≈1297 → 08-b 5 | clear |
| IC17 12 (D2) | tied to 8 (/Q2): toggles | clear |
| IC17 11 (CLK2) | BLINK (74LS14 8) | clear |
| IC17 9, 10, 13 | Q2, /PR2, /CLR2 not drawn | clear |
| 74LS14 9 → 8 | drawn right to left. 1 kΩ from 8 to 9; "470µF 16V" (+ at 9) from 9 to ground. A Schmitt RC oscillator; no frequency printed | clear |

### IC12 — 7445 (p19 (450,280,1000,900) ×1.5)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 15 | A | IC15 QB | clear |
| 14 | B | IC15 QC | clear |
| 13 | C | IC15 QD | clear |
| 12 | D | ground | clear |
| 1–7 | outputs 0–6 | each an arrow down, off the sheet, unlabelled | clear |
| 9, 10, 11 | outputs 7–9 | not drawn | clear |

### Drivers (p19 (500,750,1450,1500); p19 (780,800,940,1020) ×4; p19 (740,1310,840,1420) ×6)

| Item | Reading | Confidence |
|---|---|---|
| TIP115 | E → +12, with "+ 1000µF" from E to ground. 470 Ω from B to E. B ← 470 Ω ← a wire that **starts in empty space** just below IC12 pin 7's arrow, in line with it (gap of about 40 px; D4). C → arrow down, **"ANODI"** (anodes) | clear as drawn |
| "BC" transistor | Drawn PNP: the arrow is on the upper lead, pointing in. Upper lead (emitter) → 100 Ω → arrow up, **"CATODI"** (cathodes). Lower lead (collector) → ground. Base ← 2.2 kΩ to +12, and a wire that **starts in empty space** just right of IC6 pin 14's arrow (g), in line with it (D4). The type number is only "BC" | clear as drawn |

### Power-good circuit (p19 (900,180,1360,640) ×1)

| Item | Reading | Confidence |
|---|---|---|
| Divider | +12 → 2.2 kΩ → node N → 1 kΩ → ground | clear |
| Capacitor | 10 µF, + at N, other side to ground | clear |
| Diode | across the 2.2 kΩ: anode at N, cathode at +12. When +12 falls, N follows it down through the diode | clear |
| Buffer | N → 74LS14 3 → 4 → 5 → 6 = PWROK (two inversions: PWROK high while +12 is up) | clear |
| PWROK loads | 5101 17 (CE2), IC17 1 (/CLR); route: p19 row y≈418 left, p18 x≈1665 down to y≈579, x≈1261 down to y≈1499, along to the 5101 | probable (seam) |

## Off-sheet signals

The pads have **no connector name and no pad numbers** on this sheet. "In"
and "out" are as seen from this board; the arrows drawn beside the D groups
are used. The CPU-board column matches by name against the off-sheet table of
`CPU_IO_TRACE.md` (connector A) and is **not** a traced connection.

| Signal (pad) | Dir | Goes to on this sheet | Likely CPU-board source (CPU_IO_TRACE) | Confidence |
|---|---|---|---|---|
| A0–A5 | in | IC18/IC19 A inputs | connector A pads 8, 7, 6, 5, 4, 3 (LATCH-ADR Q0–Q5) | clear (pads); match by name |
| A6, A7 | in | IC19 11, 14 | connector A pads 2, 1 ("A6"/"A7"): CPU_IO's U1 net, drawn with no driver | clear (pads); see D9 |
| D0–D3 (in) | in | 5101 DI1–DI4 | DB0–DB3 (pads A9, A10, A11, A18) | clear; match by name |
| D4 (in) | in | IC17 2 (D) | DB4 (A17) | clear |
| D5–D7 (in) | — | pads only, no wire | | clear |
| D0–D5 (out) | out | IC13 3, 5, 7, 9, 11, 13 | DB0–DB5 | clear |
| D6 (out) | ? | wire to IC13's edge, no pin (D6) | DB6 | uncertain |
| D7 (out) | — | no wire | | clear |
| /R | in | 32-a 1 | /RD (A25) | clear; match by name |
| /W | in | 32-b 5 | /WR (A27) | clear; match by name |
| /CS6 | in | 32-a 2, 32-b 4 | **No "CS6" on the CPU sheet.** Port bits P15, P16, P17 leave on A26, A24, A22; P16 fits the name but nothing shows it (D5) | uncertain |
| a–g (IC5) and IC6–IC8 segment outputs | out | 28 open-collector outputs, arrows to the right | display (not on any traced sheet) | clear |
| IC12 outputs 0–6 | out | 7 arrows | display | clear |
| ANODI | out | TIP115 collector | display | clear |
| CATODI | out (sink) | PNP emitter via 100 Ω | display | clear |
| +5, +12, ground | in | rails | | clear |
| PILA 4.5 V | — | on the sheet; whether it sits on the board or off it is not shown | | uncertain |

Not on this sheet: ALE, /PSEN, A8–A11. The board decodes nothing: /CS6
alone selects it, and all 256 RAM addresses come from A0–A7.

## Behaviour summary (only as far as the wiring settles it)

**What the CPU writes.** A write is /W low with /CS6 low (WRS low).

- D0–D3 go to the 5101 data inputs at RAM address A0–A7 (bit-reversed: CPU A0 is
  RAM A7).
- D4 is clocked into IC17's first half at the end of every /CS6 write
  (rising edge of WRS).
  - D4 = 1 sets WEN low. After that, CPU accesses switch the 74LS157s to the
    CPU address (S = ACC OR WEN) and the 5101 writes (RW = WRS OR WEN).
  - D4 = 0 sets WEN high. Then S stays high (scan address) and RW stays high:
    **writes are locked out.**
  - The latch takes D4 at the end of the same write that it gates. So one
    write with D4 = 1 unlocks, data writes must keep D4 = 1, and the RAM is
    written only from the second write on.
- PWROK low clears the latch (WEN high). **After every power-up the RAM is
  write-protected until the CPU unlocks it.**

**What the CPU reads.** /R and /CS6 low enable IC13:

- D0–D3 carry /DO1–/DO4, the **complement** of the stored nibble, from the
  CPU's address if WEN is low and from the scan address if it is high.
- D4 carries K, the scan phase.
- D5 is an input left open (14 is a stub), so it reads as a floating LS input.

/CE1 is S AND K. During a CPU access S is low, so the RAM is selected. During
the scan it is selected only while K is low.

**How the digits are scanned.**

- OSC (74LS14, 1 kΩ / 1 nF; no frequency printed) clocks IC14.
- M = QC·QD of IC14 is high for counts 12–15, and K is its inverse.
- IC15 is clocked by K's rising edge, so it advances once every 16 OSC cycles.
- The scan address on the RAM is:

  | RAM pin | Scan source |
  |---|---|
  | A0 | IC15 QD |
  | A1–A3 | 0 |
  | A4 | IC14 QA |
  | A5 | IC14 QB |
  | A6 | IC15 QB |
  | A7 | IC15 QC |

  In CPU terms: A7 = QD15, A0 = QC15, A1 = QB15, A2 = QB14, A3 = QA14, A4–A6 = 0.
- The 74LS42 is enabled (D = STB low) while OSC is high and IC14 is at 12–15.
  Its C input is IC15's RCO. So:
  - Y4–Y7 pulse only while IC15 is at 15, at IC14 = 12, 13, 14, 15. They load IC1, IC2,
    IC3, IC4 on the rising edge at the end of the pulse.
  - At IC15 = 15, QB = QC = QD = 1. So the four digit latches load from CPU
    addresses **0x83 (IC1), 0x8B (IC2), 0x87 (IC3), 0x8F (IC4)**, read
    through the reversal above.
- These four latches drive IC5–IC8 **statically**: four digits, refreshed once per
  IC15 cycle. Each digit shows the complement of the nibble the CPU wrote.
- The segment outputs leave the board; nothing on the sheet multiplexes them.
- **IC12 (7445)** decodes IC15 QB–QD into positions 0–7. Positions 0–6 leave the
  board as seven open-collector outputs, and position 7 is not drawn. What
  they select on the display is not on this sheet.
- **Compare and blink.**
  - IC10 latches /DO2–/DO4 on BLANK's rising edge. IC11 compares
    its Q2–Q4 with IC15 QB, QC, QD.
  - 20-b goes low when all three XORs are high (each stored /DO bit differs
    from the counter bit, that is DO3 = QB, DO2 = QC, DO1 = QD) **and** IC17's
    /Q2 is high.
  - IC17's second half toggles on the slow 1 kΩ / 470 µF oscillator, so this
    is a blink.
  - 08-b ANDs MATCHn with K into BLANK, which goes to the four 7447 /RBI
    inputs.
  - Per TI's logic symbol, /RBI blanks a digit only when it is zero.
- **When BLANK is driven is not settled**, because 74LS42 Y0 drives the same net
  (D1). So the exact timing of IC10 and of the blanking is open (D3).

**What survives power-off.** Only the 5101's contents (256 × 4 bits, of which
the scan shows at least the four nibbles above).

- While powered, the RAM runs from +5 through a diode and 100 Ω.
- Without +5, the 4.5 V "PILA" feeds it through the other diode.
- The battery is never charged (a primary cell, as "pila" means).
- The counters, the digit latches, IC10, the write latch and the display do
  not survive.

**How it is protected while power fails.**

- PWROK is derived from +12, not +5: a 2.2 kΩ / 1 kΩ divider (about 3.75 V
  at N), a 10 µF capacitor, and a diode that discharges N as soon as +12
  drops. Two Schmitt inverters follow.
- PWROK drives the 5101's **CE2**. The Intel datasheet makes CE2 low the
  deselect and data-retention condition (CE2 ≤ 0.2 V for the 5101L), whatever
  the other inputs do.
- The same signal clears the write latch.
- At power-up CE2 stays low until N charges through the divider. The time
  constant is about 0.7 kΩ × 10 µF, roughly 7 ms (an estimate from the
  printed values, not a measurement), and the writes stay locked after that.
- Whether +12 falls before +5 does is a property of the supply, not of this
  sheet.

## Handwritten notes (recorded as written, marked as notes)

| Note | Where | As written | Reading | Confidence |
|---|---|---|---|---|
| N1 | p19 (1150,1260,1700,1800) ×1.6; p19 (1150,1290,1450,1420) ×4 | A sketch of a 22-pin package labelled "5101" (11 dots on each long side). "+5 ?" (with a question mark) → a capacitor "10µF 16V" (drawn as a box; polarity not marked) → a node. From the node, one wire goes to the 4th dot from the left on the top row, labelled "19". A diode goes from the node (cathode) to the 5th dot (anode). "13K" (could be "15K") is drawn as a resistor from pin 19 diagonally to the bottom-row dot labelled "8" | Pin 19 = /CE1, pin 8 = GND per Intel. If the top row reads 22, 21, 20, 19, 18 from the left, the diode goes to pin 18 (OD); the sketch does not say | sketch clear; diode's pin, resistor value and capacitor polarity uncertain |
| N2 | p19 (1150,1600,1700,1800) | **"IL 19 TAGLIATO DALL 8 DEL 7408"** (the 7 of 7408 is malformed) | "Pin 19 cut from pin 8 of the 7408": /CE1 disconnected from 08-a's output, which drives it in the drawing | clear |
| N3 | p19 (1000,1700,1700,2180) ×1.2 | A grid of pencil boxes numbered 15, 12, 14, 1, 5 / 10, 11, 9, 2, 6 / 13, 16, (blank), 3, 7 / 18, 19, 17, 4, 8, and four more unnumbered boxes below | Looks like a placement sketch of the ICs by number. It is not part of the circuit | clear (reading); meaning probable |

N1 with N2 would leave /CE1 tied to ground through 13 kΩ (always selected
when CE2 is high). That removes the K and S gating of /CE1. It is recorded
here, not applied in the tables.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| D1 | **Two gate outputs on one net.** 74LS42 pin 1 (Y0) runs left along p18 y≈797 to x≈1303 and down. 08-b's output 6 joins the same vertical with a drawn dot at p18 (1300,1656). The vertical also has a dot at (1300,1598) to IC10's CLK, and runs on to the 7447 pin-5 bus at (1645,1678). Both are totem-pole outputs. Either a link is missing from the drawing or one of the two connections is a slip | p18 (1130,1560,1360,1720) ×3.5; p18 (1230,760,1520,1620) | Continuity on a board: 74LS42 pin 1, 74LS08 pin 6, 74175 (IC10) pin 9, 7447 pin 5 |
| D2 | **74175 4D bus has no drawn source.** The bus at p18 x≈1336 (IC1, IC2, IC3, IC10 pin 13) has no dot on /DO1's row (y≈1812). That row runs on to IC4 pin 13 alone. The other three buses have dots. Most likely a missing dot at p18 (1336,1812) | p18 (1240,1780,1420,1900) ×4 | Board continuity IC16 pin 2 → 74175 pin 13 of IC1/IC2/IC3/IC10 |
| D3 | Timing of IC10 and of BLANK. IC10's clock and IC15's clock both rise when K rises (end of IC14 = 15), so IC10 may latch the new or the old position's data. Also D1 | | D1, then a timing check on a board |
| D4 | The TIP115 base wire and the PNP base wire both start in empty space, in line with an arrow: IC12 pin 7 (output 6) and IC6 pin 14 (g). They may continue those outputs (a drafting gap) or be fed from off the sheet | p19 (780,800,940,1020) ×4; p18/p19 seam at y≈1365 | Board continuity; the display board's sheet, if one exists |
| D5 | /CS6 has no match on the CPU sheet. P16 (connector A24) fits the name only | | The cabinet wiring or the CPU board's connector A pad list against this board's connector |
| D6 | D6 (out) wire reaches IC13 with no pin number; the 74LS367 has only six buffers | p18 (600,1880,740,1960) ×5 | Board |
| D7 | The 5101's IC number reads "0". Every other package is 1–19, and the placement sketch (N3) has one blank box | p18 (760,1260,1050,1400) ×3 | Board silkscreen |
| D8 | IC5 pin 9 is labelled "a"; the datasheet has e. The other labels match | p19 (80,960,480,1200) ×2.2 | none needed for function (pin 9 is e) |
| D9 | The display uses A6 and A7 as RAM address bits (IC19 11, 14). CPU_IO_TRACE U1 has connector A pads 2/1 carrying a net with no driver. If U1 were as drawn, CPU A6/A7 would never reach this board, and the CPU could not reach the scan addresses 0x83–0x8F (A7 = 1). This board supports reading U1 as a drafting slip, but does not prove it | | U1's board check |
| D10 | Battery polarity is not shown by the symbol (both cells drawn alike); taken from the wiring | p18 (600,1000,760,1200) ×4 | Board |
| D11 | 7447 /RBI only blanks a zero. If the designer meant blanking of any digit, /BI (pin 4) would be the pin; the drawing says 5 | p19 (0,1150,500,1900) | Board |

## Comparison with Pro Monaco GP (idea only)

Read from `pro/docs/trace/SHEET_I_TRACE.md` after this trace was done:

| | Pro sheet I | Monza display board |
|---|---|---|
| RAM | four 5101s, one per score decade | one 5101 |
| Battery | Ni-Cd ("Ni-CA 3.6V"), charged through D9 and R62 | "PILA 4.5V", diode-OR'd with +5, never charged |
| Power-fail | one RC/diode node from Vcc on all four selects | +12 divider, RC and diode, two Schmitt inverters → CE2 |
| Write protection | power-up sequencing of the write decoder | a CPU-set write-enable latch, cleared at power-fail |

A side note for Pro's trace: it lists Intel's 5101 as "/CE1 17, CE2 19" and
calls the drawing's bubble on 19 a disagreement. The Intel 1978 catalog page
read here (p. 3-153) has **17 = CE2, 19 = /CE1**, which agrees with that
drawing. Nothing in this file depends on Pro's reading.

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **The data inputs D0–D4 carry the inverted bus (strong).** The Video & Test
  sheet's display connector has both DB0–DB7 (pins 1–8) and /DB0–/DB7 (pins
  9–16), and this sheet has two data groups. With the inverted bus on the
  inputs, the program's scores, time and high scores come out right. So the
  "DB0–DB3" and "DB4" matches in the off-sheet table should read /DB0–/DB4.

## Not checked

- The display itself (LED digits, how the 28 segment outputs, the seven 7445
  outputs, ANODI and CATODI are wired). None of it is on these pages.
- Oscillator frequencies; the 74LS14 thresholds; the diode and transistor types.
- Supply pins of every IC (not drawn).
- Which physical connector the pads belong to, and their pad numbers.
- No comparison with Monaco GP: Monaco's board has no equivalent.
- The manual's text on the ranking display and record reset (pages 2–5) was
  not read for this trace.
