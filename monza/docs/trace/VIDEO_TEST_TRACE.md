# Monza GP — Logic board, Video & Test (sheet 1 of 4) trace

Source: Olympia, **MONZA G.P., "LOGIC BOARD · VIDEO & TEST · SHEET 1 OF 4"**,
drawn 25.VII.80, project "BB". `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 10 and 11**. The sheet is one drawing
scanned in two overlapping halves, left (p10) and right (p11).

**Status: transcription, 6 November 2026, one pass.** Every IC on
the two pages is traced pin by pin, and every pad and connector pin is
listed. Every row has a confidence; rows marked **uncertain** must not be used
as facts. The points that most need a second look are in
[Unresolved](#unresolved): above all **V1**, the third ("blue") row of each
resistor group, which is drawn without a junction dot on the BLU line.

Only the schematic was used, plus datasheet pinouts of the parts. No
emulator, other core, footage or memory of the game was used. Monaco GP's
sheet C was read only for the idea of a colour sheet; the circuit is
different and nothing was taken from it.

### Datasheets used

| Part | Source | Pages |
|---|---|---|
| 2101A | Intel, *2101A/8101A-4 256 × 4 Bit Static RAM*, 1978 Intel Component Data Catalog: <http://bitsavers.trailing-edge.com/components/intel/_dataBooks/1978_Intel_Component_Data_Catalog.pdf> | p. 3-26 (PDF page 58), pin configuration |
| 74S287 | Texas Instruments, *Series 54S/74S Programmable Read-Only Memories*, in *TI Memories for 9900 Microprocessors* (December 1977): <https://bitsavers.trailing-edge.com/components/ti/TMS9900/1977_TI_Memories_for_9900_Microprocessors_197712.pdf> | book p. 3 (PDF page 5), 'S287 pin diagram |
| 74367 | TI, *SN54365A thru SN74LS368A Hex Bus Drivers with 3-State Outputs* (rev. March 1988): <https://www.ti.com/lit/ds/symlink/sn74ls367a.pdf> | p. 1, '367A N package |
| 7474 | TI, *SN5474 … SN74S74 Dual D-type Flip-Flops*, SDLS119: <https://www.ti.com/lit/ds/symlink/sn74ls74a.pdf> | p. 1 |
| 7420 | TI, SDLS079: <https://www.ti.com/lit/ds/symlink/sn74ls20.pdf> | p. 1 |
| 7410 | TI, SDLS035A: <https://www.ti.com/lit/ds/symlink/sn74ls10.pdf> | p. 1 |
| 7407 | TI, SDLS032H: <https://www.ti.com/lit/ds/symlink/sn7407.pdf> | Pin Functions (1A 1, 1Y 2 … 4A 9, 4Y 8) |
| 7404, 7406, 7432 | TI: <https://www.ti.com/lit/ds/symlink/sn7404.pdf>, <https://www.ti.com/lit/ds/symlink/sn7406.pdf>, <https://www.ti.com/lit/ds/symlink/sn7432.pdf> | standard 14-pin layout |

Pinouts that matter below:

- **2101A** (Intel): 1 A3, 2 A2, 3 A1, 4 A0, 5 A5, 6 A6, 7 A7, 8 GND, 9 DI1,
  10 DO1, 11 DI2, 12 DO2, 13 DI3, 14 DO3, 15 DI4, 16 DO4, 17 CE2, 18 OD
  (output disable), 19 /CE1, 20 /WE (R/W), 21 A4, 22 VCC.
- **74S287** (TI; TI letters A…H, A = least significant): 5 A, 6 B, 7 C,
  4 D, 3 E, 2 F, 1 G, 15 H, 12 DO1, 11 DO2, 10 DO3, 9 DO4, 13 /S1, 14 /S2,
  8 GND, 16 VCC.
- **74367** (TI '367A, non-inverting, 3-state): 1 /1G, 2 1A1, 3 1Y1, 4 1A2,
  5 1Y2, 6 1A3, 7 1Y3, 9 1Y4, 10 1A4 (all four on /1G); 12 2A1, 11 2Y1,
  14 2A2, 13 2Y2 (on /2G = 15).
- **7474**: 1 /1CLR, 2 1D, 3 1CLK, 4 /1PRE, 5 1Q, 6 /1Q; 13 /2CLR, 12 2D,
  11 2CLK, 10 /2PRE, 9 2Q, 8 /2Q.
- **7407** (open-collector buffer) and **7406** (open-collector inverter):
  1→2, 3→4, 5→6, 9→8, 11→10, 13→12. **7404**: same layout. **7432**:
  1,2→3; 4,5→6; 9,10→8; 12,13→11. **7420**: 1,2,4,5→6; 9,10,12,13→8.
  **7410**: 1,2,13→12; 3,4,5→6; 9,10,11→8.

## Reading conventions

As in [CPU_IO_TRACE.md](CPU_IO_TRACE.md#reading-conventions):

- **Render:** PyMuPDF, zoom 3, upright: 1785 × 2526 px per page. Crops are
  `p<page> (left, top, right, bottom)` on that render, with the magnification
  used for reading (×n = extra zoom on top of zoom 3).
- **Overlap:** p11 (x, y) ≈ p10 (x − 1615, y), ±10 px, measured on the
  100 µF capacitor, the 470 Ω resistor and the four long verticals at the
  seam. The p10 right margin (x ≳ 1610) and the p11 left margin (x ≲ 175)
  show the same ink.
- **Symbols (legend, p11 (720,1990,1100,2200)):** a circle is
  **CONNETTORE "C"** (connector C), a triangle is **CONNETTORE "A"**
  (connector A), a square is **INTERCONNESSIONE** (interconnection, i.e. a
  pad to another sheet or board). Pads below are written `C25`, `A9`, `[27]`.
- `/NAME` = active low or overbar. A drawn dot is a junction; a crossing
  without a dot is not. A line that ends on another line without a dot (a
  tee) is read as **probable** junction and flagged.
- **No IC designators are printed.** Names follow the convention of
  CPU_IO_TRACE, `<board>-<type>-<n>`, with board `VT` (Video & Test). Which
  sections share a package is not drawn and is not claimed. Supply pins of
  the logic parts are not drawn.
- Confidence: **clear** = legible and followed; **probable** = followed, but
  one step depends on a tee without dot, a long run through a bundle or the
  page seam; **uncertain** = see Unresolved.
- **Labels (Italian, translated):** ROSSO = red; VERDE = green; BLU = blue;
  ROSSO MYCAR = red, player's car; GRIGIO CHIARO = light grey; GRIGIO
  SCURO = dark grey; CELESTE = light (sky) blue; ROSSO SCURO = dark red;
  LUCI = lights; CONNETTORE OUTPUT VIDEO = video output connector;
  CONNETTORE DISPLAY = display connector; RESET TEST = test reset;
  µP = microprocessor; "R̄ µP" = µP read; "C̄S7" = chip select 7;
  MYCAR = player's car; BIT Ø = bit 0; "1/2" = one half (meaning not
  stated); CP DOT = not Italian, meaning not stated on the sheet;
  VIDEO "α" = video, followed by a glyph read as α (U10).

## IC list

| Name | Type (printed) | Page, box | Role (as far as the wiring shows) |
|---|---|---|---|
| VT-7420-1 | 7420, pins 9,10,12,13→8 | p10 (805,325,900,440) | ROSSO collector |
| VT-7420-2 | 7420, 1,2,4,5→6 | p10 (805,660,900,770) | VERDE collector |
| VT-7420-3 | 7420, 1,2,4,5→6 | p10 (805,1110,900,1220) | BLU collector |
| VT-7420-4 | 7420, 9,10,12,13→8 | p10 (1566,1341,1653,1430) | Attribute "all bits high" detector |
| VT-7406-1…3 | 7406, 1→2, 3→4, 5→6 | p10 (1030,380,1090,590) | Drive ROSSO (220 Ω), VERDE (100 Ω), row 3 (100 Ω) |
| VT-7407-1 | 7407, 1→2 | p10 (1030,220,1090,275) | ROSSO MYCAR → ROSSO (100 Ω) |
| VT-7407-2…4 | 7407, 1→2, 3→4, 5→6 | p10 (1030,610,1120,820) | GRIGIO CHIARO drive: 1 kΩ, 470 Ω, 470 Ω |
| VT-7407-5…7 | 7407, 9→8, 11→10, 13→12 | p10 (1520,600,1580,820) | GRIGIO SCURO drive: 3.3 kΩ, 1.5 kΩ, 1.5 kΩ |
| VT-7407-8, -9 | 7407, 11→10, 13→12 | p10 (1240,1180,1380,1260) | ROSSO SCURO → ROSSO (680 Ω); CELESTE → BLU (470 Ω) |
| VT-7407-10…12 | 7407, 3→4, 5→6, 9→8 | p10 (1470,990,1700,1150) | LUCI drive: 3.3 kΩ to each colour |
| VT-7410-1 | 7410, 1,2,13→12 | p10 (840,1430,940,1510) | GRIGIO CHIARO collector |
| VT-7410-2 | 7410, 3,4,5→6 (inputs tied) | p10 (1010,870,1075,1000) | Inverter after VT-7410-1 |
| VT-7432-1 | 7432, 1,2→3 (drawn mirrored) | p10 (805,1305,900,1375) | Attribute grey gate |
| VT-7432-2 | "74 32" box: 4,5→6; 9,10→8; 12,13→11 | p10 (1160,1310,1240,1580) | Attribute bits OR /VIDEO |
| VT-74367-1 | 74367 | p10 (1390,1815,1465,2010) | Attribute RAM outputs → colour gates |
| VT-2101 | 2101 | p10 (735,2050,1310,2130) | 256 × 4 colour-attribute RAM |
| VT-7404-1 | "74 04" box, 1→2, 3→4, 5→6, 9→8 | p11 (944,284,1016,479) | /DB0–/DB3 |
| VT-7404-2 | "74 04" box, same pins | p11 (1242,516,1321,716) | /DB4–/DB7 |
| VT-7404-3 | 7404, 11→10 | p11 (1420,1240,1480,1290) | Inverts CP DOT (C25) |
| VT-7404-4 | 7404, 13→12 | p11 (295,1715,335,1775) | Inverts VIDEO (C44) |
| VT-74367-2 | 74367 | p11 (615,790,945,870) | CPU reads test latches onto DB0–DB5 |
| VT-7432-3 | 7432, 1,2→3 | p11 (1345,877,1430,942) | /RD OR /CS7 → VT-74367-2 enables |
| VT-7432-4 | 7432, 4,5→6 (drawn mirrored) | p11 (1150,1530,1240,1610) | 74S287 address H |
| VT-7432-5 | 7432, 9,10→8 (drawn upright) | p11 (1325,1910,1395,2035) | MYCAR OR [45] |
| VT-74S287 | 74S287 | p11 (540,1420,875,1500) | PROM, clocks the test latches |
| VT-7474-1, -2 | 7474 ×2 | p11 (540,1145,800,1225), (835,1145,1090,1225) | Four test latches (D = 1) |

Resistors and capacitor: values printed (all legible at ×2.5). The
pull-up node **N-PU** is the dot at p10 (1612,405) = p11 (≈0,405): 470 Ω
to +5 (p11 (60,390,140,420)) and 100 µF (+ at the node, − to ground,
p10 (1590,250,1650,350)).

## Pin tables

### Video output connector and pull-ups (p10 (1000,100,1785,620) ×1.4; p10 (1000,330,1785,900) ×2.5)

"CONNETTORE OUTPUT VIDEO", five pins, unnumbered, arrows pointing out:

| Pin (left to right) | Label | Connection | Confidence |
|---|---|---|---|
| 1 | ROSSO | vertical x≈1267 (the **ROSSO line**) | clear |
| 2 | VERDE | vertical x≈1308 (**VERDE line**) | clear |
| 3 | BLU | vertical x≈1347 (**BLU line**) | clear |
| 4 | (none) | ground symbol | clear |
| 5 | SYNC | x≈1425 down to y≈440, right → p11 → C45 (p11 (0,100,520,580) ×1.6) | clear |

| Item | Connection | Confidence |
|---|---|---|
| 1 kΩ, row 1 | ROSSO line (dot at x≈1267, y≈405) → 1 kΩ → N-PU | clear |
| 1 kΩ, row 2 | VERDE line (dot x≈1308, y≈483) → 1 kΩ → N-PU | clear |
| 1 kΩ, row 3 | row-3 line (VT-7406-3, y≈562) → 1 kΩ → N-PU. **No dot on BLU** | uncertain (V1) |
| N-PU | 470 Ω to +5; 100 µF to ground | clear |

### VT-7407-1 — ROSSO MYCAR (p10 (400,180,1100,620) ×1.6)

| Pin | Connection | Confidence |
|---|---|---|
| 1 (A) | pad [18] "ROSSO MYCAR" | clear |
| 2 (Y) | 100 Ω → ROSSO line (dot p10 (1267,287)) | clear |

### VT-7420-1, -2, -3 — colour collectors (p10 (300,100,1200,1000) ×1; p10 (500,550,960,1430) ×1.8)

| Gate | Pin | Connection | Confidence |
|---|---|---|---|
| VT-7420-1 (ROSSO) | 9, 10, 12 | pads [25], [49], [50] ("ROSSO") | clear |
| | 13 | down x≈731 → y≈1031 → right → x≈1057 → down → VT-7432-2 pin 11 | clear (p10 (900,990,1200,1480) ×3) |
| | 8 | VT-7406-1 pin 1 | clear |
| VT-7420-2 (VERDE) | 1, 2, 4 | pads [17], [24], [51] ("VERDE") | clear |
| | 5 | down x≈770 → y≈1070 → right → x≈1020 → down → VT-7432-2 pin 8 | clear |
| | 6 | right, up x≈925 → VT-7406-2 pin 3 | clear |
| VT-7420-3 (BLU) | 1, 2, 4 | pads [19], [26], [52] ("BLU") | clear |
| | 5 | left x≈770 → down y≈1267 → right x≈923 → down y≈1343 → VT-7432-2 pin 6 | clear |
| | 6 | right, up x≈961 → VT-7406-3 pin 5 | probable (long run) |

### VT-7406-1…3 (p10 (950,450,1410,910) ×1.8; p10 (1000,330,1450,620) ×2.5)

| Section | Output (open collector) → | Confidence |
|---|---|---|
| 1→2 | 220 Ω → ROSSO line (dot), then 1 kΩ → N-PU | clear |
| 3→4 | 100 Ω → VERDE line (dot), then 1 kΩ → N-PU | clear |
| 5→6 | 100 Ω → row-3 line, crosses ROSSO, VERDE and **BLU without dots**, then 1 kΩ → N-PU (p10 (1240,520,1380,600) ×5) | uncertain (V1) |

### VT-7410-1, -2 and VT-7407-2…4 — GRIGIO CHIARO (p10 (300,900,1200,1800) ×1; p10 (700,1230,920,1480) ×3; p10 (950,450,1410,910) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| VT-7410-1 1, 2 | pads [16], [22] ("GRIGIO CHIARO") | clear |
| VT-7410-1 13 | x≈769 up → VT-7432-1 pin 3 | clear |
| VT-7410-1 12 | right → x≈1040 → up → VT-7410-2 3, 4, 5 (tied, dot p10 (1037,1000)) | clear |
| VT-7410-2 6 | up → VT-7407-2…4 inputs 1, 3, 5 (tied, dots) | clear |
| VT-7407-2 (1→2) | 1 kΩ → ROSSO line (dot x≈1267, y≈642) | clear |
| VT-7407-3 (3→4) | 470 Ω → VERDE line (dot x≈1308, y≈717) | clear |
| VT-7407-4 (5→6) | 470 Ω → row-3 line (y≈795), crosses BLU **without dot** (p10 (1240,760,1380,830) ×5), → 1.5 kΩ → VT-7407-7 pin 12 | uncertain (V1) |

### VT-7407-5…7 — GRIGIO SCURO (p10 (1370,450,1785,910) ×1.8; p10 (1060,840,1300,1060) ×3)

Drawn pointing left: input on the right.

| Pin | Connection | Confidence |
|---|---|---|
| 9, 11, 13 (A) | tied (dots); node line y≈874 runs left across the colour lines (no dots) to x≈1157 → down → y≈1031 → left → x≈1077 → down → y≈1540 → pad [23] "GRIGIO SCURO" | probable (long run; p10 (900,990,1200,1180) ×3, p10 (600,1420,1100,1870) ×1.7) |
| 8 (Y) | 3.3 kΩ → row-1 line → ROSSO line (dot x≈1267) | clear |
| 10 (Y) | 1.5 kΩ → row-2 line → VERDE line (dot x≈1308) | clear |
| 12 (Y) | 1.5 kΩ → row-3 line (shared with VT-7407-4's 470 Ω only) | uncertain (V1) |

### VT-7407-10…12 — LUCI (p10 (1370,870,1785,1330) ×1.8; p10 (1240,790,1785,930) ×3–3.5; p10 (1390,1100,1560,1290) ×4)

Drawn pointing up: input at the bottom.

| Pin | Connection | Confidence |
|---|---|---|
| 3, 5, 9 (A) | tied (dots p10 (1499,1146), (1578,1146)); x≈1500 down → y≈1773 → left → pad [27] "LUCI" | clear |
| 4 (Y) | 3.3 kΩ → up x≈1500 → y≈896 → left → x≈1290 → up → dot on row 1 (ROSSO) | clear |
| 6 (Y) | 3.3 kΩ → x≈1578 → y≈856 → left → x≈1329 → up → dot on row 2 (VERDE) | clear |
| 8 (Y) | 3.3 kΩ → x≈1654 → y≈834 → left → ends on the BLU line, **tee without dot** (p10 (1320,815,1380,855) ×8) | probable (V2) |

### VT-7407-8, -9 — ROSSO SCURO, CELESTE (p10 (950,870,1410,1330) ×1.8; p10 (1060,1420,1560,1870) ×1.7)

| Pin | Connection | Confidence |
|---|---|---|
| VT-7407-8 11 (A) | x≈1272 down → y≈1697 → left → pad [21] "ROSSO SCURO" | clear |
| VT-7407-8 10 (Y) | 680 Ω → ROSSO line (the 680 Ω sits on the ROSSO vertical itself) | clear |
| VT-7407-9 13 (A) | x≈1349 down → y≈1620 → left → pad [20] "CELESTE" | clear |
| VT-7407-9 12 (Y) | 470 Ω → BLU line (on the BLU vertical itself) | clear |

So the BLU line, as drawn, is reached only by CELESTE (470 Ω) and LUCI
(3.3 kΩ, tee). It has no pull-up and no strong blue drive unless V1 is a
missing dot.

### VT-7432-2 — "74 32" box (p10 (900,1300,1200,1480) ×3; p10 (1180,1230,1450,1480) ×3; p10 (1100,1420,1420,1720) ×2.2)

Outputs are drawn on the left, inputs on the right; the pin numbers fit a
7432 (4,5→6; 9,10→8; 12,13→11).

| Pin | Connection | Confidence |
|---|---|---|
| 12, 9, 5 | tied (dots p10 (1309,1343), (1309,1385)): node **N-VID**, see below | clear |
| 13 | row y≈1539 → right → dot on x≈1546 (VT-7420-4 pin 9) → down → y≈1849 → VT-74367-1 "2" | clear |
| 10 | row y≈1498 → dot on x≈1581 (VT-7420-4 pin 10) → down → VT-74367-1 "7" | clear |
| 4 | row y≈1463 → dot on x≈1615 (VT-7420-4 pins 12 and 13) → down → VT-74367-1 "10" | clear |
| 11 | → VT-7420-1 pin 13 (ROSSO) | clear |
| 8 | → VT-7420-2 pin 5 (VERDE) | clear |
| 6 | → VT-7420-3 pin 5 (BLU) | clear |

**N-VID:** the 12/9/5 node runs (a) up x≈1309 → y≈1266 → left → x≈1115 →
down → y≈1325 → VT-7432-1 pin 1, and (b) right along y≈1343 → x≈1542 → up →
y≈1305 → right, across the seam (p10 (1180,1290,1560,1360) ×3) → p11 y≈1305
→ x≈322 → down → **VT-7404-4 pin 12** (p11 (0,980,520,1460) ×1.6). So
N-VID = NOT VIDEO (C44). Confidence: probable (seam).

### VT-7420-4 and VT-7432-1 — grey from the attribute (p10 (1380,1150,1785,1720) ×2.2; p10 (1150,1110,1450,1290) ×3; p10 (700,1230,920,1480) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| VT-7420-4 9 | VT-74367-1 "2" net (with VT-7432-2 13) | clear |
| VT-7420-4 10 | VT-74367-1 "7" net (with VT-7432-2 10) | clear |
| VT-7420-4 12, 13 | tied; VT-74367-1 "10" net (with VT-7432-2 4) | clear |
| VT-7420-4 8 | up → y≈1264 → left → x≈1425 → up → y≈1147 → left (crosses x≈1269, 1349 without dots) → x≈1002 → down → VT-7432-1 pin 2 | clear |
| VT-7432-1 1 | N-VID | clear |
| VT-7432-1 2 | VT-7420-4 pin 8 | clear |
| VT-7432-1 3 | left → x≈769 → down → VT-7410-1 pin 13 | clear |

### VT-2101 — 256 × 4 static RAM (p10 (640,1980,1500,2200) ×2.2; pads p10 (640,2370,1100,2480) ×3)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 4 | A0 | C36 (labelled "AØ" at the pad) | clear |
| 3 | A1 | C40 | clear |
| 2 | A2 | C35 | clear |
| 1 | A3 | C34 | clear |
| 21 | A4 | C33 | clear |
| 5 | A5 | C20 | clear |
| 6 | A6 | C21 | clear |
| 7 | A7 | C22 (labelled "A7") | clear |
| 19 | /CE1 | left → down → C41 | clear |
| 20 | /WE | left → down → C27 | clear |
| 17 | CE2 | +5 (with 22) | clear |
| 22 | VCC | +5 | clear |
| 18 | OD | ground (with 8): outputs always enabled | clear |
| 8 | GND | ground | clear |
| 10 | DO1 | up → right → VT-74367-1 "4" | clear |
| 12 | DO2 | → VT-74367-1 "5" | clear |
| 14 | DO3 | → VT-74367-1 "12" | clear |
| 16 | DO4 | → VT-74367-1 "13" | clear |
| 9 | DI1 | down → right y≈2203 → p10 x≈1729 up → p11 x≈106, y≈580 → VT-7404-1 pin 2 (/DB0) | probable (seam) |
| 11 | DI2 | y≈2225 → x≈1764 → p11 x≈146, y≈621 → VT-7404-1 pin 4 (/DB1) | probable |
| 13 | DI3 | y≈2244 → p11 x≈181 → y≈663 → VT-7404-1 pin 6 (/DB2) | probable |
| 15 | DI4 | y≈2263 → p11 x≈219 → y≈701 → VT-7404-1 pin 8 (/DB3) | probable |

The DI loops: p11 (0,540,520,1020) ×1.6, p11 (0,1860,520,2340) ×1.6,
p11 (480,540,1000,1020) ×1.6 (they cross DB0–DB7 without dots). The four
lines are nested and keep their order.

**Second reading, 14 December 2026** (p10 (600,1950,1560,2500) ×2; p7
(1050,600,1785,1100) ×2; p8 (1100,400,1360,1550) ×2; p8 (1150,1100,1480,1750)
×2). Checked because the program never takes P11 low, so as drawn the
2101 is never written.
- 19 (/CE1) ← C41 and 20 (/WE) ← C27, as above; 18 and 8 to the ground
  triangle, 17 and 22 to "+". No other line reaches the chip.
- CPU board: MUX-ROW (74LS157) 2, 5, 11 (1A, 2A, 3A) and 15 (/G) are dotted
  together to a ground triangle. 3 (1B), 6 (2B) and 10 (3B) go right to the
  three port-1 verticals; the same verticals have dots on the OR gates as
  the netlist has them. On p8 the 8035's 27, 28 and 29 run left and up as
  three nested lines in pin order, turning left at p8 y≈627, 645 and 661.
  They arrive on p7 at y≈617, 635 and 650 in the same order, so 2B is P11.
- So the 2101 is enabled (/CE1 low) in display slots (S = T74B low selects
  the grounded A input) and, in CPU slots, only when P11 is low. All of
  this agrees with the netlist. The program (the only one dumped; both ROM
  sets share it) never drives P11 low: every OUTL/ANL/ORL P1 was checked.
  As drawn, the colour RAM keeps its power-up contents.

### VT-74367-1 (p10 (1060,1830,1560,2280) ×1.7; p10 (1050,1980,1500,2200) ×2.2)

**The pin numbers drawn do not fit the 74367 pinout** (V3). As drawn:

| Drawn pin | Datasheet name | Connection | Pairing as drawn (same row) | Confidence |
|---|---|---|---|---|
| "4" (left) | 1A2 | 2101 DO1 | → "2" | clear as drawn |
| "5" (left) | 1Y2 | 2101 DO2 | → "7" | clear as drawn |
| "12" (left) | 2A1 | 2101 DO3 | → "10" | clear as drawn |
| "13" (left) | 2Y2 | 2101 DO4 | → "15" | clear as drawn |
| "2" (right) | 1A1 | → x≈1546: VT-7432-2 13, VT-7420-4 9 | | clear |
| "7" (right) | 1Y3 | → x≈1581: VT-7432-2 10, VT-7420-4 10 | | clear |
| "10" (right) | 1A4 | → x≈1615: VT-7432-2 4, VT-7420-4 12/13 | | clear |
| "15" (right) | /2G | → x≈1655 → down → pad [55] (arrow out) | | clear |
| "9" (bottom) | 1Y4 | → C31 (arrow in) | the only control-like pin | clear as drawn |

Read as a buffer, it passes DO1 → ROSSO gate, DO2 → VERDE gate, DO3 → BLU
gate and DO4 → [55], enabled by C31. The datasheet numbering would need
inputs on 2, 4, 6, 10 / 12, 14 and enables on 1 / 15; the drawing matches
neither. The row pairing is the drawing's, not the datasheet's.

### VT-7404-1, VT-7404-2 — inverted data bus (p11 (480,100,1000,580) ×1.6; p11 (960,100,1480,580) ×1.6; p11 (1200,400,1785,720) ×1.6; p11 (1300,420,1560,720) ×3.5)

| Pin | Connection | Confidence |
|---|---|---|
| VT-7404-1 1, 3, 5, 9 | DB0, DB1, DB2, DB3 (dots on the A9, A10, A11, A18 lines) | clear |
| VT-7404-1 2 | display pin 9; [27]; down x≈1085 → y≈577 → left → 2101 DI1 | clear (DI path probable) |
| VT-7404-1 4 | display pin 10; [28]; x≈1105 → y≈618 → 2101 DI2 | clear / probable |
| VT-7404-1 6 | display pin 11; [29]; x≈1122 → y≈659 → 2101 DI3 | clear / probable |
| VT-7404-1 8 | display pin 12; [30]; x≈1143 → y≈696 → 2101 DI4 | clear / probable |
| VT-7404-2 1, 3 | DB4, DB5 (dots p11 (799,562), (837,599)) | clear |
| VT-7404-2 5, 9 | DB6, DB7 (the bus lines end in corners here) | clear |
| VT-7404-2 2 | x≈1397 up → dot on [31] row → display pin 13 | clear |
| VT-7404-2 4 | x≈1434 up → dot on [32] row → on up → display pin 14 | clear |
| VT-7404-2 6 | x≈1474 up → dot on [33] row → on up → display pin 15 | clear |
| VT-7404-2 8 | dot x≈1374 → up → display pin 16; right → x≈1513 → up → [34] | clear |

### VT-74367-2 — CPU read buffer (p11 (480,540,1000,1020) ×1.6; p11 (900,760,1150,880) ×3)

Pin numbers fit the datasheet.

| Pin | Connection | Confidence |
|---|---|---|
| 1 /1G, 15 /2G | tied (dot); → VT-7432-3 pin 3 | clear |
| 2 (1A1) → 3 (1Y1) | VT-7474-1 pin 5 (1Q) → DB0 | clear |
| 4 (1A2) → 5 (1Y2) | VT-7474-1 pin 9 (2Q) → DB1 | clear |
| 6 (1A3) → 7 (1Y3) | VT-7474-2 pin 5 (1Q) → DB2 | clear |
| 12 (2A1) → 11 (2Y1) | VT-7474-2 pin 9 (2Q) → DB3 | clear |
| 14 (2A2) → 13 (2Y2) | pad [54] (arrow in) → DB4 | clear |
| 10 (1A4) → 9 (1Y4) | 10 has a short stub to the right and **no destination**; 9 → DB5 | clear as drawn (V8) |

### VT-7432-3 (p11 (1250,830,1785,1000) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 1 | "R̄ µP" ← A25 (/RD); also up x≈1530 to a display-connector pin (dot) | clear |
| 2 | "C̄S7" ← [46] | clear |
| 3 | VT-74367-2 1, 15 | clear |

### VT-7474-1, VT-7474-2 — test latches (p11 (480,980,1000,1460) ×1.6; p11 (960,980,1480,1460) ×1.6; p11 (1250,1000,1785,1200) ×2)

| Pin | VT-7474-1 | VT-7474-2 | Confidence |
|---|---|---|---|
| 1, 13 (/CLR) | tied, on the RESET TEST line | tied (dots), RESET TEST ← [35] | clear |
| 2, 12 (D) | tied, on the D line | tied (dots), 1 kΩ to +5 | clear |
| 3 (1CLK) | VT-74S287 12 (DO1) | VT-74S287 10 (DO3) | clear |
| 11 (2CLK) | VT-74S287 11 (DO2) | VT-74S287 9 (DO4) | clear |
| 5 (1Q) | VT-74367-2 2 | VT-74367-2 6 | clear |
| 9 (2Q) | VT-74367-2 4 | VT-74367-2 12 | clear |
| 4, 10 (/PRE), 6, 8 (/Q) | not drawn | not drawn | clear |

### VT-74S287 (p11 (480,1420,1000,1900) ×1.6; p11 (960,1420,1480,1900) ×1.6; pads p11 (1440,1420,1785,1900) ×1.6)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5 | A | y≈1693 → [39] "BIT Ø" | clear |
| 6 | B | y≈1656 → x≈1279 → up → dot on VT-7432-4 pin 4 net = VT-7432-5 8 (MYCAR OR [45]) | clear |
| 7 | C | y≈1731 → [40] | clear |
| 4 | D | y≈1771 → [41] | clear |
| 3 | E | y≈1811 → [42] | clear |
| 2 | F | y≈1850 → [43] | clear |
| 1 | G | y≈1889 → [49] (labelled "1/2") | clear |
| 15 | H | y≈1576 → VT-7432-4 pin 6 | clear |
| 12, 11 | DO1, DO2 | VT-7474-1 3, 11 | clear |
| 10, 9 | DO3, DO4 | VT-7474-2 3, 11 | clear |
| 13 | /S1 | → dot x≈1386 → VT-7404-3 pin 10; → [36] "CP DOT" | clear |
| 14 | /S2 | ground | clear |

The rows to [39]…[49] cross the VT-7432-5 output riser (x≈1358) without
dots.

### VT-7404-3, VT-7432-4, VT-7432-5 (p11 (1350,1220,1785,1520) ×2; p11 (950,1780,1785,2250) ×1.2)

| Pin | Connection | Confidence |
|---|---|---|
| VT-7404-3 11 | "CP DOT" ← C25 (arrow in) | clear |
| VT-7404-3 10 | down → dot on the 74S287 13 line → [36] "CP DOT" (arrow out) | clear |
| VT-7432-4 4 | dot x≈1279: 74S287 6 (B) and VT-7432-5 8 | clear |
| VT-7432-4 5 | ← [38] | clear |
| VT-7432-4 6 | 74S287 15 (H) | clear |
| VT-7432-5 10 | "MYCAR" ← [37] | clear |
| VT-7432-5 9 | ← [45] | clear |
| VT-7432-5 8 | up x≈1358 → VT-7432-4 4 | clear |

### VT-7404-4 — VIDEO (p11 (240,1640,460,1800) ×3; p11 (240,2280,460,2470) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 13 | ← C44 "VIDEO α" (arrow in) | clear |
| 12 | up x≈322 → y≈1305 → left → p10 → N-VID | probable (seam) |

### CONNETTORE DISPLAY (p11 (1150,160,1785,330) ×1.6; p11 (1300,170,1730,300) ×4; p11 (1470,170,1730,300) ×4)

Pins are not numbered; counted **from the left, starting at 1**.

| Pin | Signal | Confidence |
|---|---|---|
| 1–8 | DB0–DB7: an unlabelled bracket with an arrow, fed by the dashed line drawn across DB0–DB7 at p11 y≈266 (bus shorthand) | probable (order not drawn) |
| 9–12 | /DB0, /DB1, /DB2, /DB3 (VT-7404-1 2, 4, 6, 8) | clear |
| 13–16 | /DB4, /DB5, /DB6, /DB7 (VT-7404-2 2, 4, 6, 8) | clear |
| 17–24 | connector A pads **8, 7, 6, 5, 4, 3, 2, 1** (printed under the pins, triangle below) = A0, A1, A2, A3, A4, A5, "A6", "A7" | clear |
| 25 | A24 = P16 | clear |
| 26 | A27 = /WR | clear |
| 27 | down x≈1530 → dot on VT-7432-3 pin 1 = A25 (/RD) | clear |
| 28–31 | ground (tied, ground symbol) | clear |
| 32, 33 | +5 (tied) | clear |
| 34, 35 | +12 (tied) | clear |

Connector A pad meanings are from CPU_IO_TRACE's [off-sheet tables](CPU_IO_TRACE.md#off-sheet-signals).
Pads A2 and A1 are the "A6"/"A7" nets of CPU_IO U1.

## Off-sheet signals

"In"/"out" are as seen from this sheet; the arrows on the pads agree where
drawn.

### Connector C (circles)

| Pad | Label | Use here | Dir | CPU_IO_TRACE says | Confidence |
|---|---|---|---|---|---|
| C20 | — | 2101 A5 | in | VA6 = SD | clear; agrees |
| C21 | — | 2101 A6 | in | VA5 = SD | clear; agrees |
| C22 | "A7" | 2101 A7 | in | VA4 = SD | clear; agrees |
| C33 | — | 2101 A4 | in | VA7 = SD | clear; agrees |
| C34 | — | 2101 A3 | in | VA8 = SD | clear; agrees |
| C35 | — | 2101 A2 | in | VA9 = SD | clear; agrees |
| C36 | "AØ" | 2101 A0 | in | SD (RAM-C1 14, DEC-V B) | clear; agrees |
| C40 | — | 2101 A1 | in | SD (RAM-C1 13, DEC-V A) | clear; agrees |
| C41 | — | 2101 /CE1 | in | MUX-ROW 2Y only; not SHIFT-V's clock (CPU_IO corrected 2026-11-06) | clear here; use fits a select (V11 settled) |
| C27 | — | 2101 /WE | in | not followed | clear; new |
| C31 | — | VT-74367-1 "9" (enable as drawn) | in | **VA0** (MUX-VA 1Y) | **conflict** (V4) |
| C25 | CP DOT | VT-7404-3 11 | in | **VA1** (MUX-VA 2Y) | **conflict** (V4) |
| C44 | VIDEO α | VT-7404-4 13 | in | AND3-a 6, text video | clear; agrees |
| C45 | SYNC | video connector SYNC pin | in | AND3-b 8: Line Rate Clock AND Vertical Sync (CPU_IO corrected 2026-11-06) | clear; agrees |

So the 2101 is addressed by all eight screen-data bits SD0–SD7, the
character code from RAM-C1/C2. C-pad order onto the 2101's A0–A7 is
C36, C40, C35, C34, C33, C20, C21, C22.

### Connector A (triangles)

| Pad | Label | Use here | Dir | CPU_IO | Confidence |
|---|---|---|---|---|---|
| A9, A10, A11, A18, A17, A16, A15, A14 | µP, DBØ … DB7 | DB0–DB7: VT-7404-1/-2 inputs, VT-74367-2 outputs, display pins 1–8 | bidir | DB0–DB7 | clear; agrees |
| A25 | R̄ µP | VT-7432-3 1; display pin 27 | in | /RD | clear; agrees |
| A8…A1 | — | display pins 17–24 | in (passed through) | A0–A5, "A6", "A7" | clear; agrees |
| A24 | — | display pin 25 | in | P16 | clear; agrees |
| A27 | — | display pin 26 | in | /WR | clear; agrees |

### Interconnections (squares)

| Pad | Label | Use here | Dir | Confidence |
|---|---|---|---|---|
| [18] | ROSSO MYCAR | VT-7407-1 1 | in | clear |
| [25], [49], [50] | ROSSO | VT-7420-1 9, 10, 12 | in | clear |
| [17], [24], [51] | VERDE | VT-7420-2 1, 2, 4 | in | clear |
| [19], [26], [52] | BLU | VT-7420-3 1, 2, 4 | in | clear |
| [16], [22] | GRIGIO CHIARO | VT-7410-1 1, 2 | in | clear |
| [23] | GRIGIO SCURO | VT-7407-5…7 inputs | in | probable |
| [20] | CELESTE | VT-7407-9 13 | in | clear |
| [21] | ROSSO SCURO | VT-7407-8 11 | in | clear |
| [27] | LUCI | VT-7407-10…12 inputs | in | clear; **number also used on p11** (V5) |
| [55] | — | VT-74367-1 "15" (2101 DO4 path) | out | clear |
| [27]–[30] | — | /DB0–/DB3 (VT-7404-1) | out | clear; [27] duplicated (V5) |
| [31]–[34] | — | /DB4–/DB7 (VT-7404-2) | out | clear |
| [54] | — | VT-74367-2 14 → DB4 | in | clear |
| [46] | C̄S7 | VT-7432-3 2 | in | clear |
| [35] | RESET TEST | VT-7474-1/-2 /CLR | in | clear |
| [36] | CP DOT | inverted C25 (VT-7404-3 10), also 74S287 /S1 | out | clear (label V6) |
| [37] | MYCAR | VT-7432-5 10 | in | clear |
| [45] | — | VT-7432-5 9 | in | clear |
| [38] | — | VT-7432-4 5 | in | clear |
| [39] | BIT Ø | 74S287 A | in | clear |
| [40], [41], [42], [43] | — | 74S287 C, D, E, F | in | clear |
| [49] | 1/2 | 74S287 G | in | clear; **number also used on p10** (V5) |

Video output connector (ROSSO, VERDE, BLU, ground, SYNC) and CONNETTORE
DISPLAY are listed above.

## What the wiring settles

1. **Colour output.** Three colour lines run to the video connector. ROSSO
   and VERDE each have a 1 kΩ pull-up to N-PU (+5 through 470 Ω, 100 µF to
   ground). Every source on the sheet pulls a line **down** through an
   open-collector 7406 or 7407 and a resistor. Nothing on this sheet drives
   a line up. The monitor's input polarity is not on this sheet (V7).
2. **Every named input is active low.** ROSSO MYCAR, GRIGIO SCURO, CELESTE,
   ROSSO SCURO and LUCI go through non-inverting 7407s. ROSSO, VERDE, BLU
   and GRIGIO CHIARO go through a NAND (7420 or 7410), then an inverting
   7406, or an extra 7410 and a 7407. So any one input of a group held low
   activates its pull-down.
3. **Drive table** (resistor in series with the open collector, to each
   colour line; "row 3" read as BLU, see V1):

   | Input (pad) | ROSSO | VERDE | BLU |
   |---|---|---|---|
   | ROSSO MYCAR ([18]) | 100 Ω | — | — |
   | ROSSO ([25], [49], [50], attribute R) | 220 Ω | — | — |
   | VERDE ([17], [24], [51], attribute G) | — | 100 Ω | — |
   | BLU ([19], [26], [52], attribute B) | — | — | 100 Ω (row 3, V1) |
   | GRIGIO CHIARO ([16], [22], attribute 000) | 1 kΩ | 470 Ω | 470 Ω (row 3, V1) |
   | GRIGIO SCURO ([23]) | 3.3 kΩ | 1.5 kΩ | 1.5 kΩ (row 3, V1) |
   | CELESTE ([20]) | — | — | 470 Ω |
   | ROSSO SCURO ([21]) | 680 Ω | — | — |
   | LUCI ([27]) | 3.3 kΩ | 3.3 kΩ | 3.3 kΩ (tee, V2) |

   With a 1 kΩ pull-up and no load, a single pull-down R gives about
   5 V × R / (R + 1 kΩ): 100 Ω ≈ 0.45 V, 220 Ω ≈ 0.9 V, 470 Ω ≈ 1.6 V,
   680 Ω ≈ 2.0 V, 1 kΩ ≈ 2.5 V, 1.5 kΩ ≈ 3.0 V, 3.3 kΩ ≈ 3.8 V, none ≈ 5 V.
   These are illustrations only: the monitor's input impedance, the
   470 Ω drop and the open-collector saturation are not on the sheet.
   The names fit **lower voltage = more of that colour**: the "dark"
   inputs (GRIGIO SCURO, ROSSO SCURO, CELESTE) use larger resistors than the
   full colours and the light grey. That is an inference from the labels,
   not a reading (V7).
4. **No priority logic.** The inputs are not gated against each other on
   this sheet. When several are active, their pull-downs are in parallel on
   each line, so the lowest resistance dominates each gun and different guns
   add. For example, ROSSO MYCAR (100 Ω) with ROSSO SCURO (680 Ω) gives
   about the ROSSO MYCAR level; ROSSO with VERDE drives both guns. Any
   priority between objects has to be made on the sheets that drive these
   pads.
5. **Colour-attribute RAM.** The 2101 (256 × 4) is addressed by the eight
   screen-data bits on connector C (the character code), selected by C41,
   and written by C27 with **inverted** data: DI1–DI4 = /DB0–/DB3. Its
   outputs are always enabled (OD grounded). DO1–DO3 reach the ROSSO, VERDE
   and BLU collectors through VT-74367-1 (enabled by C31 as drawn, V3, V4)
   and VT-7432-2. DO4 leaves on [55]. The CPU cannot read the 2101 on this
   sheet.
   - VT-7432-2 ORs each bit with N-VID = NOT VIDEO (C44). While VIDEO is
     low, N-VID is high and the attribute has no effect. While VIDEO is
     high, a low DOk activates its colour.
   - VT-7420-4 goes low when DO1 = DO2 = DO3 = 1. VT-7432-1 ORs it with
     N-VID, and VT-7410-1 pin 13 then activates GRIGIO CHIARO.
   - Since DOk = NOT DBk at the write, the attribute table with VIDEO high
     is (bits written on DB2, DB1, DB0):

     | DB2 DB1 DB0 | Drives |
     |---|---|
     | 0 0 0 | GRIGIO CHIARO (R 1 kΩ, G 470 Ω, B 470 Ω) |
     | 0 0 1 | ROSSO (220 Ω) |
     | 0 1 0 | VERDE (100 Ω) |
     | 0 1 1 | ROSSO + VERDE |
     | 1 0 0 | BLU (100 Ω, V1) |
     | 1 0 1 | ROSSO + BLU |
     | 1 1 0 | VERDE + BLU |
     | 1 1 1 | ROSSO + VERDE + BLU |

     This holds only if VT-74367-1 passes DO1 → "2", DO2 → "7", DO3 → "10"
     as the rows are drawn (V3). DB3 goes to [55], not to a colour.
   - The attribute shares the collectors with the pads, so it adds to
     whatever the other sheets drive; it does not override them.
6. **Test latches.** The 74S287 is enabled by /S1 = NOT CP DOT (C25) and
   addressed by BIT Ø, MYCAR OR [45], [40]–[43], [49] and
   (MYCAR OR [45]) OR [38]. Each of its four outputs clocks a 7474 whose D
   is tied high, so a rising PROM output sets that latch. RESET TEST ([35])
   clears all four. The CPU reads them on DB0–DB3 through VT-74367-2 when
   /RD (A25) and /CS7 ([46]) are both low, with [54] on DB4 and DB5 open
   (V8). What the PROM decodes is in its contents, which are not in this
   repository and are not assumed here.
7. **Display connector.** It carries DB0–DB7, all eight data lines inverted
   (/DB0–/DB7, which also leave on [27]–[34]), CPU A0–A7 from connector A,
   P16, /WR, /RD, ground, +5 and +12. The inverters are not latched: the
   display board sees the live bus.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| V1 | **Row 3 of both resistor groups has no dot on the BLU line.** The VT-7406-3 row (100 Ω, 1 kΩ pull-up) and the VT-7407-4 / VT-7407-7 row (470 Ω, 1.5 kΩ) cross ROSSO, VERDE and BLU with no dot, at ×5. Rows 1 and 2 have dots on ROSSO and VERDE. As drawn, BLU has no pull-up and the BLU collector, light grey and dark grey never reach it. By the pattern it is almost certainly two missing dots, but that is not a reading. | p10 (1240,520,1380,600) ×5; p10 (1240,760,1380,830) ×5; p10 (1000,330,1785,900) ×2.5 | A board, or another copy of the sheet |
| V2 | LUCI's third 3.3 kΩ (VT-7407-12) reaches BLU by a tee without a dot. Read as joined. | p10 (1320,815,1380,855) ×8 | Board check |
| V3 | **VT-74367-1 pin numbers do not fit the 74367** (left 4, 5, 12, 13; right 2, 7, 10, 15; bottom 9). Inputs and outputs fall on wrong-function pins, 15 (/2G) is drawn as an output to [55], and 9 (1Y4) is the only pin left for an enable (C31). Pairing above is by drawn row. | p10 (1060,1830,1560,2280) ×1.7 | Board check of which 2101 DO reaches which gate; whether the part is really a '367 |
| V4 | **Connector C conflicts with CPU_IO_TRACE:** here C31 is the VT-74367-1 enable and C25 is "CP DOT" (inverted to the 74S287). CPU_IO has C31 = VA0 and C25 = VA1 (both probable). VA0/VA1 carry line-counter bits during display, so either the pad numbers on one sheet are misread or misdrawn, or the signals are what they are. Pad numbers here are clear at ×3. | p10 (1050,2340,1785,2480) ×2; p11 (1350,1220,1785,1520) ×2; CPU_IO C1 group p6 (1040,2250,1360,2390) | Re-read C25 and C31 on p6; board continuity |
| V5 | Two interconnection numbers are used twice: **[27]** is LUCI (in, p10) and /DB0 (out, p11); **[49]** is a ROSSO input (p10) and 74S287 G "1/2" (in, p11). All four are clear at ×4–5. | p10 (560,1750,700,1820) ×4; p11 (1640,240,1760,320) ×5; p10 (560,320,700,440) ×4; p11 (1640,1840,1740,1920) ×5 | The other three logic sheets' pad lists |
| V6 | [36] is labelled "CP DOT" though it carries the **inverted** C25 "CP DOT"; no overbar is visible on either label. | p11 (1350,1220,1785,1520) ×2 | Other sheets' use of [36] |
| V7 | The monitor input polarity, termination and levels are not on this sheet, so "low = colour" is inferred from the labels only. | — | Monitor or harness documentation; a board |
| V8 | VT-74367-2 pin 10 (1A4) has a short stub and no destination, so DB5 reads an open TTL input (normally high). | p11 (900,760,1150,880) ×3 | Board check |
| V9 | The display-connector DB0–DB7 pins are drawn as a bus bracket; the bit order on the 8 pins is not drawn. | p11 (1150,160,1785,330) ×1.6 | Display board sheet (pp. 18–19) |
| V10 | The glyph after "VIDEO" at C44 is read as "α"; it may be a different mark. | p11 (240,2280,460,2470) ×3 | — (label only) |
| V11 | C41 is the 2101 /CE1 here, a select line. CPU_IO traces C41 to MUX-ROW 2Y and SHIFT-V's clock (its U14). This sheet's use supports U14's doubt that the net is a dot clock; it doesn't settle it. **Settled 2026-11-06:** on CPU_IO, SHIFT-V's clock is Q4-A 16; the MUX-ROW 2Y line to C41 crosses it without a dot. C41 is MUX-ROW 2Y only, which fits a select here. | p10 (640,1980,1100,2480) | — |

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **CELESTE is right as drawn.** When the blue road starts (109.6 s) the whole
  picture turns blue within a frame: white sand, cyan grass. So [20] covers the
  scenery too, not only the road.
- **V2, LUCI to BLU: evidence against the join (video only).** Read as joined,
  the headlight cone would be cyan. In the recording it is green.
- **V7:** lower voltage = more colour fits all the scenes compared. The fading
  after a scene change is the monitor (its inputs behave as AC coupled), not
  this board.
- **VT-2101 contents.** The program never writes it, yet the recording shows
  one steady colour per group of characters. That is not what a RAM holds at
  power-up, so there is a ROM in its place or a write path not found. Values
  that fit (DO4..DO1 as a hex digit, 0 = colour on; video only):

  | Codes | Value | Seen as |
  |---|---|---|
  | 00–20 | C | title logo: yellow on black |
  | 22, 23 | 4 | corner icons: yellow |
  | 40–5F | 5 | letters: green |
  | 60–69 | 2 | digits: violet |
  | 6A–6F, 7D, 7E | 6 | bridge sign border: red over the road |
  | 70–7C | E | bridge sign panel: red on black |
  | 80–91 | E | extra-car icons: red on black |
  | others | 7 | light grey |

- **[55] BLU VIDEO (DO4) also seems to blank the road.** The road is hidden
  behind the logo, the sign's panel and the extra-car icons. No drawn gate does
  that; one more input on BLANK would (video only).

## Not checked

- Supply pins of the TTL parts (not drawn) and package grouping of the
  sections (no designators). Unused sections (7410 9,10,11→8; 7432 12,13→11
  on p11; 7406 9…13) are not drawn.
- The p10/p11 seam was matched by position and line order, ±10 px. The
  long-run rows (GRIGIO SCURO node, N-VID, 2101 DI) cross many lines; each
  crossing was checked at ×3 for a dot, but not every crossing at ×5.
- The order of the 8 DB pins at the display connector (V9).
- Whether [55], [27]–[34], [36] and the 74S287 inputs connect as expected
  on sheets 2–4 (pp. 12–17) and the display board (pp. 18–19).
- 74S287 contents and which MAME PROM file is this part: not assigned.
- No comparison with Monaco GP: this colour circuit has no Monaco
  counterpart (Monaco's sheet C uses a 74147 priority encoder; this sheet
  has no encoder).

## Notes for the other Monza traces

- **Sheets 2–4 (Road, My Car, Other Car)** should send active-low colour
  requests on [16]–[27] and [49]–[52], and the test-PROM inputs on [37]
  MYCAR, [45], [38], [39] BIT Ø, [40]–[43], [49] "1/2". Check each pad
  number against V5.
- **Priority is not made here.** If two objects should not mix, the
  sheet that drives these pads must gate them.
- [27]–[34] carry /DB0–/DB7 (inverted CPU data, unlatched) to the other
  sheets; [36] carries inverted CP DOT; [55] carries the 2101's fourth bit.
- **/CS7 ([46])** and **RESET TEST ([35])** come from elsewhere: CPU_IO's
  selects are P10–P12 strobes on connector C, and no "CS7" appears there.
  Whoever traces the decoder that makes /CS7 should match it here.
- **Display board (pp. 18–19)**: see the CONNETTORE DISPLAY table; it gets
  the live data bus both ways up, A0–A7, P16, /WR, /RD and +5/+12.
- **CPU_IO**: C25 and C31 (V4) need a re-read on p6/p7. C41 (V11) was
  re-read on 2026-11-06.
