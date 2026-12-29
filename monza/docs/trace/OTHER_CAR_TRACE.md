# Monza GP — Logic board, Other Car (sheet 4 of 4) trace

Source: Olympia, **MONZA G.P., "LOGIC BOARD · OTHER CAR — SHEET 4 OF 4"**,
drawn 25.VII.80, project "BB". `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 16 and 17**, one drawing scanned in
two overlapping halves.

**Status: transcription, 6 November 2026, one pass.** Every IC on both pages
has a pin table. Nets were followed with a line follower on the zoom-3 render
(junction dots and crossings measured, see Reading conventions) and every
doubtful step was viewed at ×2–×6. Rows marked **uncertain** must not be used
as facts; they are collected in [Unresolved](#unresolved).

Only the schematic was used, with standard datasheet pinouts (below). No
emulator, other core, footage, gameplay description or memory of the game was
used. Monaco GP's sheet H is compared at the end, as an idea only.

### Datasheets used

| Part | Source | Where |
|---|---|---|
| 74LS191 | Texas Instruments, *SN54/74LS190, 'LS191 Synchronous Up/Down Counters*, SDLS072 (rev. March 1988): <https://www.ti.com/lit/ds/symlink/sn74ls191.pdf> | p. 1 pinout: 1 B, 2 QB, 3 QA, 4 /CTEN, 5 D/U, 6 QC, 7 QD, 9 D, 10 C, 11 /LOAD, 12 MAX/MIN, 13 /RCO, 14 CLK, 15 A. Low on D/U counts up |
| 74LS283 | TI, *SN74LS283 4-Bit Binary Full Adders*, SDLS095A: <https://www.ti.com/lit/ds/symlink/sn74ls283.pdf> | p. 1: 1 Σ2, 2 B2, 3 A2, 4 Σ1, 5 A1, 6 B1, 7 C0, 9 C4, 10 Σ4, 11 B4, 12 A4, 13 Σ3, 14 A3, 15 B3 |
| 74LS257B | TI, SDLS148: <https://www.ti.com/lit/ds/symlink/sn74ls257b.pdf> | p. 1: 1 A/B̄ select (low = A), 2 1A, 3 1B, 4 1Y, 5 2A, 6 2B, 7 2Y, 9 3Y, 10 3B, 11 3A, 12 4Y, 13 4B, 14 4A, 15 /G (high = outputs off) |
| 74LS161A, 'LS153, 'LS157, 'LS173A, 'LS174, 'LS107A, 'LS125A, 'LS42, 'LS14, 'LS374 | TI datasheets of the same names under <https://www.ti.com/lit/ds/symlink/> (`sn74ls161a.pdf`, `sn74ls153.pdf`, `sn74ls157.pdf`, `sn74ls173a.pdf`, `sn74ls174.pdf`, `sn74ls107a.pdf`, `sn74ls125a.pdf`, `sn74ls42.pdf`, `sn74ls14.pdf`, `sn74ls374.pdf`) | p. 1 pinout of each |
| 6300 | Monolithic Memories, *1980 Bipolar LSI Databook*, 2nd ed., "Pin Configurations 53/6300-1, 53/6301-1": <https://bitsavers.mirrorservice.org/components/mmi/_dataBooks/1980_MMI_Bipolar_LSI_Databook_2ed.pdf> | book p. 3-5 (PDF page 22): 256 × 4; 1 A6, 2 A5, 3 A4, 4 A3, 5 A0, 6 A1, 7 A2, 8 GND, 9 O4, 10 O3, 11 O2, 12 O1, 13 /E1, 14 /E2, 15 A7, 16 VCC. The 6300 is the open-collector part (the 6301 is three-state) |
| 2708 | Intel, as cited in [CPU_IO_TRACE.md](CPU_IO_TRACE.md#datasheets-used) | 1–8 A7…A0, 9–11 and 13–17 O1–O8, 18 PGM, 19 VDD, 20 /CS/WE, 21 VBB, 22 A9, 23 A8 |
| 7400, 7404, 7408, 7410, 7420, 7427, 7432, 7474 | standard pinouts | |

## Reading conventions

As in [CPU_IO_TRACE.md](CPU_IO_TRACE.md#reading-conventions) and
[VIDEO_TEST_TRACE.md](VIDEO_TEST_TRACE.md#reading-conventions):

- **Render:** PyMuPDF, zoom 3, upright, 1785 × 2526 px per page. Crops are
  `p<page> (left, top, right, bottom)` on that render, with the extra
  magnification used for reading (×n).
- **Overlap:** p16 (x, y) = p17 (x + 1653…1660, y − 4…7), measured by image
  correlation in five bands down the seam (correlation 0.72–0.80). So p17
  x ≲ 130 repeats p16 x ≳ 1655; the 74374 at the top right of p16, the
  7432 4,5→6 and the 7432 12,13→11 appear on both pages.
- **Symbols.** Squares are interconnection pads ("INTERCONNESSIONE", legend
  on p11), written `[n]`. No circle (connector C) or numbered triangle
  (connector A) appears on this sheet. **Small open arrowheads without a
  number are read as ground**, as on the CPU board (CPU_IO); see U11.
  Labelled open circles are supplies (+5, +12, −5); unlabelled ones are
  noted.
- **Junctions.** A drawn dot is a junction; a crossing without a dot is not.
  The line follower scores the ink in a 5 px disk: dots score 0.7–1.0,
  crossings 0.3–0.5. A line ending on another without a dot (a tee) is read
  as a **probable** junction and flagged.
- **No IC designators are printed.** Names follow the CPU_IO convention
  `<board>-<type>-<n>` with board `OC` (Other Car). Which gate sections share a
  package is not drawn and not claimed. Supply pins of the logic parts are not
  drawn.
- **Labels (Italian, translated):** ROSSO = red; VERDE = green; BLU = blue;
  BLU VIDEO = blue video; CP RUOTE = "CP wheels" (CP is not expanded on the
  sheet; on Sega sheets it is a clock pulse).
- **Confidence:** **clear** = legible and followed; **probable** = followed,
  but one step depends on a tee, a faint segment, a long run through a bundle
  or the page seam; **uncertain** = see Unresolved.
- Pin labels were checked against the datasheets. Where they disagree, both
  are recorded (U2, U5, U6, U7).

## IC list

Boxes are on the zoom-3 render. Every IC crop in the pin tables below is the
box enlarged by 55 px sideways and 50 px up and down, read at ×2.

| Name | Type (printed) | Page, box | Role (as far as the wiring shows) |
|---|---|---|---|
| OC-74374-1 | 74374 | p16 (693,438,954,515) | 8-bit register A, written by [56]; outputs onto the preload bus of OC-74161-1/-2 |
| OC-74173-1 | 74173 | p16 (1031,439,1222,516) | 4-bit register A, written by [57]; outputs onto the preload bus of OC-74161-3 |
| OC-74173-2 | 74173 | p16 (1261,440,1450,517) | 4-bit register B, written by [57] |
| OC-74374-2 | 74374 | p16 (1525,442,1783,518) = p17 (−130…128, 450…525) | 8-bit register B, written by [58] |
| OC-74173-3 | 74173 | p17 (197,451,389,527) | 4-bit control register, written by [59] |
| OC-74161-1…3 | 74161 ×3 | p16 (539,895,726,971), (803,898,990,973), (1066,898,1255,974) | 12-bit counter, clock [3], preloaded from the registers |
| OC-74161-4 | 74161 (drawn rotated) | p16 (455,1886,530,2077) | Divider of [74]: QA → [73] CP RUOTE |
| OC-7442 | 74 42 | p16 (686,1354,764,1585) | Decodes OC-6300-1 O2–O4 and OC-7420-1 |
| OC-6300-1 | 6300 | p16 (839,1359,1141,1433) | 256 × 4 PROM, addressed by the counter's upper 7 bits and the A/B flag |
| OC-74174 | 74174 | p16 (837,1622,1025,1698) | Latches OC-6300-1 and two flags |
| OC-2708 | 2708 | p16 (1407,1361,1746,1475) | 1K × 8 EPROM (graphics, as far as the wiring shows) |
| OC-74374-3 | 74374 | p16 (1404,1626,1706,1702) | Latches the 2708 byte |
| OC-74153-1 | 74153 | p16 (1405,1818,1668,1895) | Picks 2 of the 8 latched bits by counter bits 0–1 |
| OC-6300-2 | 6300 | p16 (834,1814,1138,1889) | 256 × 4 PROM, colour out ([49]–[52]) |
| OC-74153-2 | 74153 | p17 (229,1354,498,1444) | Builds 2708 A4, A5 |
| OC-7474-1 | 74 74 (pins 8, 9, 12 + one unlabelled) | p17 (309,908,388,1059) | A/B flag, clocked by [2] (U5) |
| OC-74283-1 | 74283 (left, high nibble) | p17 (838,948,1090,1025) | Adder; sum only tested for 1111 |
| OC-74283-2 | 74283 (right, low nibble) | p17 (1164,950,1431,1026) | Adder; sum → 2708 A0–A3 |
| OC-74257-1, -2 | 74257 ×2 | p17 (650,1368,835,1445), (907,1369,1074,1446) | Pick a vertical counter pair onto the adder A inputs |
| OC-74125-1, -2 | 74125 ×2 | p17 (1164,1371,1355,1448), (1393,1372,1580,1449) | Alternative source for the adder A inputs |
| OC-74191-1…5 | 74191 ×5 | p17 (497,1710,684,1785), (721,1711,907,1786), (978,1711,1162,1788), (1199,1710,1391,1789), (1468,1714,1651,1790) | Free-running up/down counters |
| OC-74107 | 74107 | p17 (644,2015,864,2091) | Direction flip-flops for OC-74191-1…4 |
| OC-74157 | 74157 | p17 (644,2167,866,2243) | Forms the 74107's J and K |
| OC-7474-2 | 74 74 (pins 2, 3, 5, 6) | p17 (1502,2018,1614,2093) | Direction toggle for OC-74191-5 |
| OC-74LS14-1 | 74LS14 9→8 | p16 (1377,2133,1427,2180) | RC oscillator: 1 kΩ trimmer + 470 Ω, 100 µF → [54] |
| OC-74LS14-2…4 | 74LS14 1→2, 3→4, 5→6 | p17 (330,1725,390,1770), (330,1875,390,1920), (330,2035,390,2080) | RC oscillators: 1 kΩ with 20 µF, 10 µF, 10 µF |
| OC-7400-1 | 7400, 1,2→3 | p16 (1497,813,1580,873) | |
| OC-7400-2 | 7400, 9,10→8 | p16 (580,1283,640,1370) | |
| OC-7400-3 | 7400, 4,5→6 | p17 (547,647,607,720) | |
| OC-7404-1 | 7404, 1→2 | p16 (555,1153,599,1203) | |
| OC-7404-2 | 7404, 5→6 (drawn pointing left) | p16 (1133,1527,1183,1567) | |
| OC-7404-3 | 7404, 11→10 | p17 (563,370,603,417) | |
| OC-7404-4 | 7404, 9→8 | p17 (710,1115,757,1160) | |
| OC-7408-1 | 7408, 9,10→8 (pointing left) | p16 (1350,907,1427,967) | |
| OC-7408-2 | labelled "7408", 12,13→11, **drawn with an output bubble** | p16 (1610,2173,1690,2233) | U3 |
| OC-7408-3 | 7408, 4,5→6 (pointing down) | p17 (207,640,263,713) | |
| OC-7408-4 | 7408, 1,2→3 (pointing left) | p17 (940,2025,1010,2090) | |
| OC-7408-5 | 7408, 4,5→6 (pointing left) | p17 (940,2135,1010,2200) | |
| OC-7410-1 | 7410, 1,2,13→12 | p16 (450,1400,533,1460) | |
| OC-7410-2 | 7410, 3,4,5→6 | p16 (457,1513,535,1570) | |
| OC-7420-1 | 7420, 1,2,4,5→6 (pointing up) | p17 (900,593,957,677) | |
| OC-7420-2 | 7420, 9,10,12,13→8 (pointing left) | p17 (1120,2015,1195,2120) | |
| OC-7427-1 | 7427, 9,10,11→8 | p16 (1013,1473,1107,1537) | |
| OC-7427-2 | 7427, 1,2,13→12 | p17 (587,483,650,580) | |
| OC-7427-3 | 7427, 3,4,5→6 | p17 (662,643,723,720) | |
| OC-7432-1 | 7432, 4,5→6 | p16 (1690,903,1773,967) = p17 (37,913,110,973) | |
| OC-7432-2 | 7432, 1,2→3 | p16 (987,2107,1050,2193) | |
| OC-7432-3 | 7432, 12,13→11 | p16 (1707,2223,1767,2303) = p17 (52,2228,112,2308) | |
| OC-7432-4 | 7432, 9,10→8 | p17 (680,963,740,1053) | |

Passives: 4 pull-ups from +5 to OC-6300-2 O1–O4 (p16 (680,2025,800,2120), no
values printed); 2 resistors (no values) from OC-6300-2 A0 and A1 to an
**unlabelled** open circle, and 220 pF between A0 and A1 (p16 (1040,2080,1160,2250)
×3, U12); one resistor (no value) from OC-74283-1 A1 to "+" (p17
(1350,1050,1785,1360) ×1.6); 1 kΩ trimmer, 470 Ω and 100 µF on OC-74LS14-1;
1 kΩ and 20 µF / 10 µF / 10 µF on OC-74LS14-2…4.

## Pin tables

"Net" names are this trace's own where the drawing has no label. RCO8 = the
ripple carry of the low 8 counter bits (OC-74161-2 pin 15). FLAG / /FLAG =
OC-7474-1 Q / /Q.

### Registers — OC-74374-1, OC-74374-2 (crops p16 (680,180,1785,760) ×1–2; p16 (1480,180,1785,450) ×2; p16 (680,500,1000,760) ×2; p16 (1500,500,1785,800) ×2; p17 (0,440,480,800) ×2)

| Pin | OC-74374-1 | OC-74374-2 | Confidence |
|---|---|---|---|
| 3, 4, 7, 8, 13, 14, 17, 18 (1D–8D) | [7], [8], [9], [10], [11], [12], [13], [14] (dots on the bus) | same pads (dots on [7]–[10], corners from [11]–[14]) | clear |
| 11 CLK | [56] | [58] | clear |
| 1 /OE | → row p16 y≈554 → x≈1713 → dot on row y≈785 → p17 row y≈791: **/FLAG** (OC-7474-1 /Q), OC-7432-1 4 | → p17 (160,557) → row y≈561: **FLAG** (OC-7474-1 Q), OC-7408-3 4, OC-7400-1 1 | probable (seam) |
| 2, 5, 6, 9 (1Q–4Q) | rows p16 y≈592, 611, 630, 648 → OC-74161-1 3, 4, 5, 6 (A–D) | same rows (corners) | clear |
| 12, 15, 16, 19 (5Q–8Q) | rows y≈667, 686, 704, 722 → OC-74161-2 3, 4, 5, 6 | same rows | clear |

So the two 8-bit registers share one bus to the low 8 preload inputs, and
FLAG picks which one drives it.

### Registers — OC-74173-1, -2, -3 (crops p16 (1000,380,1130,500) ×4; p16 (1350,380,1480,460) ×5; p16 (1040,700,1360,820) ×3; p17 (0,180,420,560) ×2)

| Pin | OC-74173-1 | OC-74173-2 | OC-74173-3 | Confidence |
|---|---|---|---|---|
| 14, 13, 12, 11 (1D–4D) | [7], [8], [9], [10] | [11], [12], [13], [14] | [7], [8], [9], [10] | clear |
| 7 CLK | [57] | [57] (crosses the ground bar without a dot) | [59] | clear |
| 15 CLR, 9 /G1, 10 /G2 | tied, ground | tied, ground | tied, ground | clear |
| 1 M | → row p16 y≈577 → p17 (139,587) → OC-7432-1 6 | → (1489,481) → (1603,767) → dot (1601,849) on OC-7400-1 3, OC-7408-1 9 | tied to 2, ground | probable (route) |
| 2 N | ground (shared with -2) | ground | ground | clear |
| 3 (1Q) | row p16 y≈743: OC-74161-3 3 (A), OC-74173-2 3 **and OC-7408-3 6** (U1) | same row | → OC-7408-3 5 | clear as drawn (U1) |
| 4 (2Q) | row y≈759 → OC-74161-3 4 | same | not drawn | clear |
| 5 (3Q) | row y≈781 → OC-74161-3 5 | same | → p17 row y≈600 → OC-7400-3 5 | clear |
| 6 (4Q) | row y≈799 → OC-74161-3 6 | same | → (351,771) → (764,771) → OC-7427-3 5 | clear / probable |

### Counter — OC-74161-1, -2, -3 (crops p16 (380,780,1300,1130) ×1.5; p16 (1240,760,1785,1130) ×1.6; p16 (820,1080,1300,1380) ×2; p16 (1150,1030,1400,1130) ×3)

| Pin | OC-74161-1 | OC-74161-2 | OC-74161-3 | Confidence |
|---|---|---|---|---|
| 2 CLK | [3] (row y≈821) | [3] | [3] | clear |
| 9 /LOAD | [2] (row y≈1011) | [2] | OC-7408-1 8 | clear |
| 3–6 (A–D) | OC-74374-1/-2 1Q–4Q | OC-74374-1/-2 5Q–8Q | OC-74173-1/-2 1Q–4Q | clear |
| 10 ENT | not drawn | ← OC-74161-1 15 | ← RCO8 (OC-74161-2 15) | clear |
| 15 RCO | → OC-74161-2 10 | **RCO8**: OC-74161-3 10; (1031,863) → row y≈858 → OC-7400-1 2, dot (1449,858) → OC-7432-1 5 | not drawn | clear |
| 14 QA | bit 0: → (1258,1051) → (1256,1952) → OC-74153-1 14 (A) | bit 4: dot (876,1126): row y≈1126 → OC-2708 22 (A9); down → OC-7400-2 10 | bit 8: → row y≈1146 → OC-6300-1 4 (A3) | clear |
| 13 QB | bit 1: → (1278,1072) → down x≈1277 → OC-74153-1 2 (B); dot (1271,1549) → OC-7404-2 5 | bit 5: OC-6300-1 5 (A0); dot (892,1238) → (1291,1245) → (1293,1549) → p17 row y≈1556 → OC-74153-2 3, 4 | bit 9: OC-6300-1 3 (A4) | clear / probable (seam) |
| 12 QC | bit 2: → row y≈1086 → OC-2708 1 (A7) | bit 6: OC-6300-1 6 (A1) | bit 10: OC-6300-1 2 (A5) | clear |
| 11 QD | bit 3: dot (668,1109): OC-7404-1 1; row y≈1107 → OC-2708 23 (A8) | bit 7: OC-6300-1 7 (A2) | bit 11: OC-6300-1 1 (A6) | clear |
| 1 /CLR, 7 ENP | not drawn | not drawn | not drawn (10 ENT drawn) | clear |

### OC-7442 (crop p16 (400,1240,920,1820) ×1.4; p16 (630,1330,800,1600) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 15 A | OC-6300-1 11 (O2), OC-74174 4, OC-7427-1 9 | clear |
| 14 B | OC-6300-1 10 (O3), OC-74174 6, OC-7427-1 10 | clear |
| 13 C | OC-6300-1 9 (O4), OC-74174 11, OC-7427-1 11; dot (815,1544) → (821,1262) → (1368,1262) → row p16 y≈1150 → p17 row y≈1155 → OC-74257-1 1 and -2 1 (select) | clear / probable (seam) |
| top pin, **unlabelled** (12 D by elimination) | → (728,1278) → (1351,1280) → row y≈1073 → p17 row y≈1079 → OC-7420-1 6; dot (1217,1279) → OC-74174 13 | probable (U7) |
| 1, 2 (Y0, Y1) | short stubs | clear |
| 3 (Y2), 4 (Y3) | OC-7410-1 2, 13 | clear |
| 5 (Y4), 6 (Y5), 7 (Y6) | OC-7410-2 3, 4, 5 | clear |
| 9 (Y7) | short stub | clear |

### OC-6300-1 (crop p16 (784,1309,1196,1483) ×2; p16 (820,1080,1300,1380) ×2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5, 6, 7 | A0, A1, A2 | OC-74161-2 QB, QC, QD (bits 5–7) | clear |
| 4, 3, 2, 1 | A3, A4, A5, A6 | OC-74161-3 QA, QB, QC, QD (bits 8–11) | clear |
| 15 | A7 | → (1221,1029) → row y≈1034 → p17 row y≈1040 → **/FLAG** | probable (seam) |
| 14 /E2, 13 /E1 | | ground (arrowheads) | clear |
| 12 O1 | | OC-74174 3 | clear |
| 11 O2, 10 O3, 9 O4 | | see OC-7442 A, B, C | clear |

### OC-74174 (crop p16 (782,1572,1080,1748) ×2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 3, 4, 6, 11 | 1D–4D | OC-6300-1 O1, O2, O3, O4 | clear |
| 13 | 5D | OC-7420-1 6 (with OC-7442 12) | probable |
| 14 | 6D | OC-7400-2 8 (row y≈1772) | probable |
| 9 | CLK | OC-7404-2 6 (dot (1080,1660)); also OC-74374-3 11 | clear |
| 2 | 1Q | OC-6300-2 7 (A2); dot (910,1753) → (1726,1758) → (1721,2102) → OC-7432-3 13 | clear / probable |
| 5, 7 | 2Q, 3Q | OC-6300-2 4 (A3), 3 (A4) | clear |
| drawn "3" | (6Q = 15 by elimination) | OC-6300-2 2 (A5) | probable (U6) |
| 10 | 4Q | OC-6300-2 1 (A6) | clear |
| 12 | 5Q | → (1367,1688) → (1705,1784) → OC-74153-1 1 and 15 (both enables) | clear |
| 1 /CLR | not drawn | | clear |

### OC-2708 (crops p16 (1352,1311,1785,1525) ×2; p16 (1380,1120,1620,1200) ×3; p16 (1560,1080,1785,1360) ×2; p17 (0,1080,240,1360) ×2)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 8 | A0 | row y≈1167 → p17 row y≈1173 → OC-74283-2 4 (Σ1) | probable (seam) |
| 7 | A1 | row y≈1189 → p17 y≈1194 → OC-74283-2 1 (Σ2) | probable |
| 6 | A2 | row y≈1207 → p17 y≈1213 → OC-74283-2 13 (Σ3) | probable |
| 5 | A3 | row y≈1228 → p17 y≈1234 → OC-74283-2 10 (Σ4) | probable |
| 4 | A4 | row y≈1265 → p17 y≈1271 → OC-74153-2 7 (1Y) | probable |
| 3 | A5 | row y≈1284 → p17 y≈1290 → OC-74153-2 9 (2Y) | probable |
| 2 | A6 | row y≈1302 → p17 y≈1308 (faint near x≈400) → dot (464,1308) OC-74153-2 2 (B) → (595,1308) → (602,753) → OC-7427-3 6 | probable (U10) |
| 1 | A7 | OC-74161-1 QC (bit 2) | clear |
| 23 | A8 | OC-74161-1 QD (bit 3) | clear |
| 22 | A9 | OC-74161-2 QA (bit 4) | clear |
| 9–11, 13–17 | O1–O8 | OC-74374-3 3, 4, 7, 8, 13, 14, 17, 18 | clear |
| 18, 20 | PGM, /CS | tied → p17 (120,1290) dot → ground | clear |
| unnumbered left pins | (19 VDD, 21 VBB) | "+12", "−5" open circles | clear |

### OC-74374-3 (crop p16 (1349,1576,1761,1752) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 3, 4, 7, 8, 13, 14, 17, 18 | OC-2708 O1–O8 | clear |
| 11 CLK | OC-7404-2 6 (with OC-74174 9) | clear |
| 1 /OE | ground | clear |
| 2, 5, 6, 9 | OC-74153-1 3, 4, 5, 6 (1C3, 1C2, 1C1, 1C0) | clear |
| 12, 15, 16, 19 | OC-74153-1 13, 12, 11, 10 (2C3, 2C2, 2C1, 2C0) | clear |

### OC-74153-1 (crop p16 (1350,1768,1723,1945) ×2; p16 (1500,1990,1785,2380) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 3–6, 13–10 | OC-74374-3 outputs (above) | clear |
| 14 A, 2 B | OC-74161-1 QA, QB (bits 0, 1) | clear |
| 1 /1G, 15 /2G | OC-74174 12 (5Q) | clear |
| 7 1Y | dot (1552,2049) → OC-6300-2 5 (A0); dots (1551,2199), (1551,2222) → OC-7408-2 inputs; on down to **[38]** | clear (gate pins U3) |
| 9 2Y | dot (1589,2031) → OC-6300-2 6 (A1); on down → OC-7408-2 (top input line) | probable (U3) |

### OC-6300-2 and colour outputs (crops p16 (780,1764,1194,1940) ×2; p16 (780,1880,1250,2380) ×1.6)

| Pin | Datasheet | Connection | Confidence |
|---|---|---|---|
| 5 | A0 | OC-74153-1 1Y; 220 pF to pin 6; resistor to unlabelled circle | clear (U12) |
| 6 | A1 | OC-74153-1 2Y; resistor to unlabelled circle | clear (U12) |
| 7, 4, 3, 2, 1 | A2–A6 | OC-74174 1Q, 2Q, 3Q, 6Q("3"), 4Q | clear |
| 15 | A7 | (1011,1776) → (1175,1777) → down to **[53]** (arrow in) | clear |
| 14 | /E2 | **[55] "BLU VIDEO"** (arrow in) | clear |
| 13 | /E1 | ground | clear |
| 12 | O1 | pull-up; **[49] "ROSSO"** | clear |
| 11 | O2 | pull-up; **[51] "VERDE"** | clear |
| 10 | O3 | pull-up; **[52] "BLU"** | clear |
| 9 | O4 | pull-up; OC-7432-2 1 | clear |

### Gates (crops: p16 (1240,760,1785,1130) ×1.6; p16 (520,1030,900,1300) ×2; p16 (400,1240,920,1820) ×1.4; p16 (1500,1990,1785,2380) ×2; p16 (1530,2160,1640,2245) ×6; p17 (560,300,760,800) ×2; p17 (440,280,1000,800) ×1.6; p17 (0,560,1000,1100) ×1; p17 (190,840,470,1120) ×3; p17 (460,720,760,1080) ×2.2; p17 (880,1940,1340,2260) ×2)

| Gate | Inputs | Output → | Confidence |
|---|---|---|---|
| OC-7400-1 (1,2→3) | 1 FLAG (p16 row y≈823 ← p17 row y≈829 ← x≈504 vertical); 2 RCO8 | 3 → OC-7408-1 9, OC-74173-2 1 (M) | probable (seam) |
| OC-7408-1 (9,10→8) | 9 OC-7400-1 3; 10 [2] (dot (1449,1012)) | 8 → OC-74161-3 9 (/LOAD) | clear |
| OC-7432-1 (4,5→6) | 4 /FLAG (row y≈785/791); 5 RCO8 | 6 → p17 (137,945) → row y≈583 → p16 row y≈577 → OC-74173-1 1 (M) | probable (seam) |
| OC-7404-1 (1→2) | 1 OC-74161-1 QD | 2 → OC-7400-2 9 | clear |
| OC-7400-2 (9,10→8) | 9 OC-7404-1 2; 10 OC-74161-2 QA | 8 → OC-74174 14 | clear |
| OC-7404-2 (5→6) | 5 OC-74161-1 QB | 6 → OC-74174 9, OC-74374-3 11 | clear |
| OC-7427-1 (9,10,11→8) | OC-6300-1 O2, O3, O4 | 8 → (1238,1509) → (1243,1322) → row y≈1320 → x≈1672 → p17 (21,1134) → OC-7432-4 9 | probable (seam) |
| OC-7410-1 (1,2,13→12) | 1 stub (open); 2 OC-7442 Y2; 13 OC-7442 Y3 | 12 → (404,1675) → (740,1985) → p16 (1688,1995) → row y≈2161 → p17 row y≈2167 → (570,1926) → OC-7408-5 4 | probable (U14, long route) |
| OC-7410-2 (3,4,5→6) | OC-7442 Y4, Y5, Y6 | 6 → (757,1967) → row y≈1972 → (1667,2142) → p17 row y≈2147 → (516,1964) → OC-7408-4 1 | probable |
| OC-7432-2 (1,2→3) | 1 OC-6300-2 O4; 2 OC-74LS14-1 8 ([54]) | 3 → **[50] "ROSSO"** | clear |
| OC-74LS14-1 (9→8) | 9 = 100 µF (+, − to ground) and 470 Ω | 8 → 1 kΩ trimmer → 470 Ω → pin 9; **[54]**; OC-7432-2 2 | clear |
| OC-7408-2 ("7408", 12,13→11, drawn as NAND) | three lines at the input side: OC-74153-1 2Y, and 1Y twice | 11 → OC-7432-3 12 | **uncertain** (U3) |
| OC-7432-3 (12,13→11) | 12 OC-7408-2 11; 13 OC-74174 1Q | 11 → **[48]** | clear (arrow U4) |
| OC-7408-3 (4,5→6) | 4 FLAG (dot (182,561)); 5 OC-74173-3 1Q | 6 → p17 row y≈752 → p16 row y≈743 → OC-74161-3 3 (U1) | probable (U1) |
| OC-7404-3 (11→10) | 11 ← [61] and OC-74283-1 6 (row y≈525) | 10 → OC-7427-2 1 | probable (U9) |
| OC-7427-2 (1,2,13→12) | 1 OC-7404-3 10; 2 ground; 13 **[56]** (the p17 copy of the pad) | 12 → OC-7400-3 4 | clear |
| OC-7400-3 (4,5→6) | 4 OC-7427-2 12; 5 OC-74173-3 3Q | 6 → dot (576,947) OC-7474-1 12 (D); → (579,1291) → (1378,1293) → (1427,1598) → (1427,2033) → OC-7420-2 9 | clear / probable |
| OC-7427-3 (3,4,5→6) | 3 FLAG (row y≈793, dot (639,790)); 4 ground; 5 OC-74173-3 4Q | 6 → (690,751) → (602,753) → OC-74153-2 2 (B), OC-2708 2 (A6) | probable |
| OC-7432-4 (9,10→8) | 9 OC-7427-1 8; 10 /FLAG (dot (425,984) → (634,982) → (638,947)) | 8 → (702,1079) → (617,1081): dot → OC-7404-4 9; → (616,1481) → (871,1481) → OC-74257-1/-2 15 (/G) | clear / probable |
| OC-7404-4 (9→8) | 9 OC-7432-4 8 | 8 → (908,1099) → (1128,1101) → row y≈1485 → OC-74125-1 1, 4, 10, 13 and OC-74125-2 1, 10, 13 | clear |
| OC-7420-1 (1,2,4,5→6) | OC-74283-1 4, 1, 13, 10 (Σ1–Σ4) | 6 → (926,568) → (806,569) → (798,813) → (177,815) → (171,1079) → p16 row y≈1073 → OC-7442 12, OC-74174 13 | probable (seam) |
| OC-7420-2 (9,10,12,13→8) | 9 OC-7400-3 6; 10 **[72]**; 12 **[71]**; 13 **[70]** | 8 → dot → OC-7408-4 2, OC-7408-5 5 | clear |
| OC-7408-4 (1,2→3) | 1 OC-7410-2 6; 2 OC-7420-2 8 | 3 → (275,…) → OC-74157 2 and 6 | probable |
| OC-7408-5 (4,5→6) | 4 OC-7410-1 12; 5 OC-7420-2 8 | 6 → OC-74157 11 and 13 | probable |
| OC-74LS14-2 (1→2) | 1 = 20 µF (+; − to ground) and 1 kΩ from 2 | 2 → OC-74191-1 14 | clear |
| OC-74LS14-3 (3→4) | 3 = 10 µF and 1 kΩ from 4 | 4 → OC-74191-2 14 | clear |
| OC-74LS14-4 (5→6) | 5 = 10 µF and 1 kΩ from 6 | 6 → (418,1978) → row y≈1945 → OC-74191-5 14 | clear |

### OC-7474-1 (crop p17 (190,840,470,1120) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 12 D | OC-7400-3 6 | clear |
| bottom pin, **unlabelled** (read as 11 CLK) | → (346,1111) → (21,1111) → p16 (1676,1109) → row y≈1011 **[2]** | probable (U5) |
| 9 Q (**FLAG**) | → (273,1090) → (652,1095) → dot (653,792): row y≈793 → dot (503,793) → x≈504 → OC-74374-2 1, OC-7408-3 4, OC-7400-1 1; dot (639,790) OC-7427-3 3; → (1353,796) → (1598,815) → x≈1598 → dot (1596,1583) → OC-74191-5 11 (/LOAD), OC-74125-2 2 (1A) | probable |
| 8 /Q (**/FLAG**) | dot (233,1021) → row y≈1040 → p16 OC-6300-1 15 (A7); (234,867) → dot (274,867) → (272,792) → OC-7432-1 4 and OC-74374-1 1; (425,869) → dot (425,984) → OC-7432-4 10; x≈424 on down (faint) → OC-74153-2 14 (A) | probable (U10) |
| 10 /PR, 13 /CLR | not drawn | clear |

### Adders — OC-74283-1 (high) and OC-74283-2 (low) (crops p17 (783,898,1145,1075) ×2; p17 (1109,900,1486,1076) ×2; p17 (840,640,980,960) ×3; p17 (1350,1050,1785,1360) ×1.6; p17 (1400,540,1785,1000) ×1.6)

| Pin (datasheet) | OC-74283-1 | OC-74283-2 | Confidence |
|---|---|---|---|
| 6 B1 | row y≈529 → (690,525): OC-7404-3 11; **[61]** joins at (999,721) by a tee | **[57]** (row y≈874) | probable (U9) / clear |
| 2 B2 | **[62]** | **[58]** | clear |
| 15 B3 | **[63]** | **[59]** | clear |
| 11 B4 | **[64]** (dot (1619,608) → x≈1619 → (1409,1562) → (1408,1985) → OC-74157 1) | **[60]** | clear |
| 5 A1 | OC-74257-2 4 (1Y); row y≈1176 → (1433,1184) → (1438,1255) → resistor → "+" | OC-74257-1 4 (row y≈1255, weak dot), OC-74125-1 3 | clear / probable (U13) |
| drawn "9" (A2 = 3 per datasheet) | OC-74257-2 7, OC-74125-2 3 (row y≈1158) | OC-74257-1 7, OC-74125-1 6 | clear as drawn (U2) |
| 14 A3 | OC-74257-2 9, OC-74125-2 8 | OC-74257-1 9, OC-74125-1 8 | clear |
| 12 A4 | OC-74257-2 12 (across a gap at y≈1226–1289), OC-74125-2 11 | OC-74257-1 12, OC-74125-1 11 | probable (U13) / clear |
| 7 C0 | ← OC-74283-2 9 (drawn "7") | ground (drawn "7" → arrowhead) | clear |
| 9 C4 (left side) | — | → OC-74283-1 7 | clear |
| 4, 1, 13, 10 Σ1–Σ4 | OC-7420-1 1, 2, 4, 5 | OC-2708 8, 7, 6, 5 (A0–A3) | clear / probable (seam) |

### Multiplexers and buffers — OC-74257-1/-2, OC-74125-1/-2 (crops p17 (595,1318,890,1495) ×2; p17 (852,1319,1129,1496) ×2; p17 (1109,1321,1410,1498) ×2; p17 (1338,1322,1635,1499) ×2; p17 (1080,1440,1500,1520) ×2; p17 (1380,1500,1680,1720) ×2.5)

| Pin | OC-74257-1 | OC-74257-2 | Confidence |
|---|---|---|---|
| 1 S | OC-6300-1 O4 (row y≈1155, dot (670,1328) to -2's pin 1) | same | probable (seam) |
| 15 /G | OC-7432-4 8 | same (tied) | clear |
| 2, 5, 11, 14 (A) | OC-74191-2 QA, QB, QC, QD | OC-74191-4 QA, QB, QC, QD | clear (1A of -1 probable) |
| 3, 6, 10, 13 (B) | OC-74191-1 QA, QB, QC, QD | OC-74191-3 QA, QB, QC, QD | clear (2B of -1 probable) |
| 4, 7, 9, 12 (Y) | OC-74283-2 A1, A2, A3, A4 | OC-74283-1 A1, A2, A3, A4 | probable (U13) / clear |

| Pin | OC-74125-1 | OC-74125-2 | Confidence |
|---|---|---|---|
| enables (1, 4, 10, 13 / 1, 10, 13) | OC-7404-4 8 (row y≈1485) | same | clear |
| 2, 5, 9, 12 (A) | OC-74191-5 QA, QB, QC, QD | 2 (1A): FLAG; 12 (4A): ground; 9 (3A) and 5 (2A) not drawn | clear (U16) |
| 3, 6, 8, 11 (Y) | OC-74283-2 A1, A2, A3, A4 | 3 → OC-74283-1 A2 ("9"); 8 → A3; 11 → A4; 6 not drawn | clear |

### Counters — OC-74191-1…5 (crops p17 (442,1660,739,1835) ×2; p17 (666,1661,962,1836) ×2; p17 (923,1661,1217,1838) ×2; p17 (1144,1660,1446,1839) ×2; p17 (1413,1664,1706,1840) ×2; p17 (300,1650,1000,2400) ×1.2)

| Pin | -1 | -2 | -3 | -4 | -5 | Confidence |
|---|---|---|---|---|---|---|
| 14 CLK | OC-74LS14-2 (20 µF) | OC-74LS14-3 (10 µF) | ← -1 13 (/RCO) | ← -2 13 | OC-74LS14-4 (10 µF) | clear |
| 5 D/U | OC-74107 3 (1Q) | OC-74107 5 (2Q) | OC-74107 3 | OC-74107 5 | OC-7474-2 5 (Q) | clear |
| 4 /CTEN (drawn "4" or "A") | ground | ground | ground | ground | ground | clear |
| 13 /RCO | → -3 CLK | → -4 CLK | not drawn | not drawn | not drawn | clear |
| 12 MAX/MIN | not drawn | not drawn | not drawn | not drawn | → OC-7474-2 3 (CLK) | clear |
| 11 /LOAD | not drawn | not drawn | not drawn | not drawn | FLAG (U17) | probable |
| 3, 2, 6, 7 (QA–QD) | OC-74257-1 B | OC-74257-1 A | OC-74257-2 B | OC-74257-2 A | OC-74125-1 A | clear |
| 15, 1, 10, 9 (data) | not drawn | not drawn | not drawn | not drawn | not drawn | clear |

### Direction logic — OC-74107, OC-74157, OC-7474-2 (crops p17 (589,1965,919,2141) ×2; p17 (589,2117,921,2293) ×2; p17 (1447,1968,1669,2143) ×2; p17 (380,1930,620,2180) ×3; p16 (1560,1940,1785,2250) ×2; p17 (0,1900,330,2250) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| OC-74107 1 (1J), 4 (1K), 8 (2J), 11 (2K) | OC-74157 4, 7, 9, 12 (1Y–4Y) | clear |
| OC-74107 12 (1CLK), 9 (2CLK) | tied (dot (698,2128)) → row y≈2128 → p16 row y≈2122 → **[3]** | probable (seam) |
| OC-74107 3 (1Q) | OC-74191-1 5, OC-74191-3 5 | clear |
| OC-74107 5 (2Q) | OC-74191-2 5, OC-74191-4 5 | clear |
| OC-74107 13, 10 (/CLR) | not drawn | clear |
| OC-74157 2 (1A), 6 (2B) | OC-7408-4 3 | clear |
| OC-74157 11 (3A), 13 (4B) | OC-7408-5 6 | clear |
| OC-74157 3 (1B), 5 (2A), 10 (3B), 14 (4A) | ground | clear |
| OC-74157 1 (S) | [64] (via (1408,1985) → (976,1983) → (905,2004)) | clear |
| OC-74157 15 (/G) | ground | clear |
| OC-7474-2 3 (CLK) | OC-74191-5 12 (MAX/MIN) | clear |
| OC-7474-2 2 (D), 6 (/Q) | tied (toggle) | clear |
| OC-7474-2 5 (Q) | OC-74191-5 5 (D/U) | clear |
| OC-7474-2 1, 4 (/CLR, /PR) | not drawn | clear |

### OC-74153-2 (crop p17 (220,1240,520,1620) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 6 (1C0) | [73] CP RUOTE net (p17 row y≈1576) | probable (seam) |
| 5 (1C1) | OC-74161-4 QB (row y≈1594, dot (289,1517)) | probable |
| 4 (1C2), 3 (1C3) | tied; OC-74161-2 QB (bit 5, row y≈1556) | probable |
| 10 (2C0) | ground | clear |
| 11 (2C1) | +5 | clear |
| 12 (2C2), 13 (2C3) | tied; OC-74161-4 QB | clear |
| 14 A | /FLAG (faint segment) | probable (U10) |
| 2 B | OC-7427-3 6 (with OC-2708 A6) | probable |
| 1, 15 | tied, ground | clear |
| 7 1Y | OC-2708 4 (A4) | probable |
| 9 2Y | OC-2708 3 (A5) | probable |

### OC-74161-4 (crop p16 (380,1700,900,2100) ×1.5)

| Pin | Connection | Confidence |
|---|---|---|
| 2 CLK | **[74]** | clear |
| 14 QA | **[73] "CP RUOTE"**; dot (418,2000) → (423,1849) → (687,1851) → row y≈1735 → (1311,1738) → (1315,1568) → row y≈1570 → p17 row y≈1576 → OC-74153-2 6 | probable (long route, seam) |
| 13 QB | → row y≈1942 → (1200,1948) → (1231,1695) → (1233,1585) → row y≈1586 → p17 row y≈1594 → OC-74153-2 5, 12, 13 | probable |
| all other pins | not drawn (/CLR, /LOAD, ENP, ENT open) | clear |

## Off-sheet signals

All pads are interconnection squares. "Dir" is as seen from this sheet, with
the arrow where one is drawn. The last column matches the other traces:
[CPU_IO_TRACE.md](CPU_IO_TRACE.md#off-sheet-signals) (connectors A, A1, A2, B,
C, F, G — no interconnection squares at all) and
[VIDEO_TEST_TRACE.md](VIDEO_TEST_TRACE.md#interconnections-squares) (sheet 1).

| Pad | Label | Use here | Dir | Elsewhere | Confidence |
|---|---|---|---|---|---|
| [7]–[14] | — | register data D0–D7 (OC-74374-1/-2 1D–8D; OC-74173-1/-3 ← [7]–[10]; OC-74173-2 ← [11]–[14]) | in (arrows) | **Not in CPU_IO or the video trace.** The video sheet sends /DB0–/DB7 on [27]–[34], not these numbers. Source not identified | clear |
| [56] | — | OC-74374-1 CLK; (p17 copy) OC-7427-2 13 | in | not found | clear |
| [57] | — | OC-74173-1/-2 CLK; **also** OC-74283-2 B1 (right edge of p17) | in | not found | clear as drawn (U8) |
| [58] | — | OC-74374-2 CLK; **also** OC-74283-2 B2 | in | not found | U8 |
| [59] | — | OC-74173-3 CLK; **also** OC-74283-2 B3 | in | not found | U8 |
| [60] | — | OC-74283-2 B4 | in (no arrow) | not found | clear |
| [61] | — | OC-74283-1 B1, OC-7404-3 11 | in | not found | probable (U9) |
| [62], [63] | — | OC-74283-1 B2, B3 | in | not found | clear |
| [64] | — | OC-74283-1 B4, OC-74157 S | in | not found | clear |
| [2] | — | OC-74161-1/-2 /LOAD, OC-7408-1 10, OC-7474-1 clock (U5) | in (no arrow) | not found | clear / probable |
| [3] | — | OC-74161-1…3 CLK, OC-74107 CLKs | in (no arrow) | not found; not the video sheet's CP DOT ([36]) by number | clear / probable |
| [70], [71], [72] | — | OC-7420-2 13, 12, 10 | in (arrows) | not found | clear |
| [74] | — | OC-74161-4 CLK | in (no arrow) | not found | clear |
| [73] | CP RUOTE | OC-74161-4 QA (also OC-74153-2 1C0) | out | not found | clear |
| [49] | ROSSO | OC-6300-2 O1 (pulled up) | out | video sheet: [49] is a ROSSO input to VT-7420-1 (and also its 74S287 "1/2" input, V5) | clear; agrees with the p10 use |
| [50] | ROSSO | OC-7432-2 3 | out | video: ROSSO input to VT-7420-1 | clear; agrees |
| [51] | VERDE | OC-6300-2 O2 | out | video: VERDE input to VT-7420-2 | clear; agrees |
| [52] | BLU | OC-6300-2 O3 | out | video: BLU input to VT-7420-3 | clear; agrees |
| [55] | BLU VIDEO | OC-6300-2 14 (/E2) | in | video: [55] out = 2101 DO4 (colour-RAM bit 4) | clear; agrees |
| [53] | — | OC-6300-2 15 (A7) | in | not found | clear |
| [54] | — | OC-74LS14-1 oscillator output | out | video: [54] → VT-74367-2 → **DB4** (CPU read) | clear; agrees |
| [38] | — | OC-74153-1 1Y | out | video: [38] → VT-7432-4 5, 74S287 address H | clear; agrees |
| [48] | — | OC-7432-3 11 | out by wiring, **arrow drawn inward** | not found | U4 |
| +12, −5 | | OC-2708 supply pins | — | | clear |

Not used on this sheet: the video sheet's [16]–[27] colour requests, [36] CP
DOT, [37] MYCAR, [39]–[43], [45]. Connector C pads C25, C31 and C41 (the
CPU_IO / video disagreement) do not appear on this sheet.

## What the wiring settles

Only the wiring and the datasheet functions are used. Where a sentence goes
further it says so.

1. **CPU-written registers.** Five registers take the same 8 data pads
   [7]–[14], each on its own strobe: OC-74374-1 on [56], OC-74173-1 and -2
   together on [57] (low and high nibble), OC-74374-2 on [58], OC-74173-3
   (low nibble) on [59]. Whether [7]–[14] and [56]–[59] come from the CPU is
   not on this sheet or on the other sheets.
2. **One 12-bit counter, four preload sources.** All four registers drive
   one bus into the 12-bit counter OC-74161-1…3 (clock [3]).
   - Low byte: FLAG high enables OC-74374-1 (its /OE is /FLAG); FLAG low
     enables OC-74374-2 (its /OE is FLAG). Loaded while [2] is low.
   - High nibble: OC-74173-1 is enabled when /FLAG OR RCO8 is low (OC-7432-1),
     that is FLAG high and RCO8 low; OC-74173-2 when NAND(FLAG, RCO8) is low
     (OC-7400-1), that is FLAG high and RCO8 high. With FLAG low neither drives:
     bit 8 is then OC-7408-3 = 0 (U1) and bits 9–11 are undriven.
   - The high nibble loads while [2] is low, or while FLAG and RCO8 are both
     high (OC-7408-1). So with FLAG high, when the low byte carries, the top
     nibble reloads from OC-74173-2.
   The drawing does not pair the registers into "car A" and "car B"; that
   pairing is not claimed here.
3. **FLAG.** OC-7474-1 is clocked by [2] (U5) with D = NAND(OC-7427-2,
   OC-74173-3 3Q), where OC-7427-2 = NOR(NOT [61], 0, [56]). So FLAG can
   alternate from one [2] pulse to the next under control of a register bit
   and two pads.
4. **Picture path.** Counter bits 5–11 and /FLAG address OC-6300-1. Its
   nibble, decoded by OC-7442 and two flags, is latched in OC-74174 when
   counter bit 1 falls. OC-2708 is addressed by the low adder sum (A0–A3),
   OC-74153-2 (A4, A5), OC-7427-3 (A6) and counter bits 2–4 (A7–A9); its byte
   is latched with OC-74174. OC-74153-1 picks 2 of those 8 bits by counter
   bits 0–1 and, gated by OC-74174 5Q, addresses OC-6300-2 with five more
   OC-74174 bits and [53]. OC-6300-2, enabled while [55] BLU VIDEO is low,
   pulls [49], [51], [52] low (open collector, pulled up here) and [50]
   through OC-7432-2, whose other input is the free-running OC-74LS14-1
   oscillator. So a set OC-6300-2 O4 (high) holds [50] high; with O4 low,
   [50] follows the oscillator (an inference about the visible effect is
   not made here). The same oscillator is readable on DB4 through the video
   sheet's [54].
5. **Vertical-type compare.** The two adders add an 8-bit value from pads
   [57]–[64] (B) to one of three 8-bit sources (A):
   - OC-74191-1 + -3 or OC-74191-2 + -4 through the 74257s, chosen by
     OC-6300-1 O4 (S), while OC-7432-4 = /FLAG OR NOR(O2, O3, O4) is low;
   - otherwise the 74125s: low nibble = OC-74191-5, high nibble =
     {1 (pull-up), FLAG, 1 (open input, U16), 0}.
   The high sum is only tested for 1111 (OC-7420-1), which feeds OC-7442 D
   and OC-74174 5D; the low sum is OC-2708 A0–A3. This is the structure of a
   16-line window with a 4-bit row index; that reading is an inference from
   the wiring, not a label.
6. **Motion.** None of OC-74191-1…4 has its load inputs drawn: the CPU cannot
   set them on this sheet. They count continuously from three RC
   oscillators (74LS14 with 1 kΩ: 20 µF for pair 1/3, 10 µF for pair 2/4,
   10 µF for OC-74191-5). Pair 1/3 and pair 2/4 are each 8-bit (ripple carry
   into the clock of the upper counter). The direction of pair 1/3 is
   OC-74107 1Q, of pair 2/4 2Q. On each [3] clock, J/K come from OC-74157:
   with [64] low, 1J = OC-7408-4 and 2J = OC-7408-5 (set → count down); with
   [64] high, 1K, 2K (reset → count up). OC-7408-4/-5 are OC-7442 decodes of
   the picture PROM (Y4–Y6 and Y2–Y3, inverted) gated by OC-7420-2 = NAND
   (OC-7400-3, [70], [71], [72]). OC-74191-5 counts up and down between its
   limits (OC-7474-2 toggles D/U on MAX/MIN) and is loaded with its open data
   inputs (all ones) whenever FLAG is low.
7. **Oscillator frequencies are not computed.** The 74LS14 thresholds and
   output currents with 1 kΩ are not settled enough for a number; the 20 µF
   one should run at about half the rate of the 10 µF ones if the parts
   match (an estimate, not a reading). OC-74LS14-1 has a 1 kΩ trimmer.

### Short answers for the issue

- **How many cars: not settled by the wiring.** The sheet has **one** 12-bit
  counter with **two** low-byte registers (chosen by FLAG) and two high-nibble
  registers (both used while FLAG is high), and **two** 8-bit free-running
  counters (pair 1/3 and pair 2/4, chosen by OC-6300-1 O4) plus a 4-bit
  ping-pong counter (OC-74191-5) on the alternative adder path. "Two other
  cars" is a candidate reading of the two counter pairs and two low-byte
  registers, not a reading of a label; the count over a game is set by the
  registers, PROMs and pads.
- **Position.** Along the counter clocked by [3]: start values written by
  the far side of [7]–[14] with strobes [56]–[59], loaded on [2]. Along the
  adder: not written; OC-74191-1…4 run from power-on and are added to
  [57]–[64]. Which of the two is horizontal is not labelled; if [3] is a dot
  clock and [2] a line strobe, the first is horizontal (an assumption).
- **Speed.** Fixed by the RC oscillators (20 µF vs 10 µF), not loadable here.
  Direction changes through OC-74107 under PROM, register and pad control.

## Comparison with Monaco GP sheet H (idea only)

Monaco's sheet H ([SHEET_H_LOGIC.md](https://github.com/pippazzu/Arcade-MonacoGP_MiSTer/blob/main/docs/SHEET_H_LOGIC.md)) has three
position channels of two 74161s, clocked once per line, that load 7, 8 or 9
to move one line a frame, with speed set by one-shots and PR-38/39, and a
16-line window when the high half reaches a value. Monza keeps the **16-line
window idea** (high adder nibble = 1111) but builds motion differently:
74191 up/down counters on free-running RC oscillators instead of per-frame
reloads, a 74107 direction pair instead of a left/right latch, and the
start values of the [3]-clocked counter in written registers. No part or net carries over, so
sheet H's module does not apply.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| U1 | **OC-7408-3 6 drives the bit-8 preload net** together with the three-state 1Q of OC-74173-1 and -2 (row p16 y≈743: corner at x 1069, dot 1144 to OC-74161-3 3, dot 1298, on to p17 → OC-7408-3 6). A totem-pole output on a three-state bus would fight whichever 74173 is enabled. As drawn, both are joined. | p16 (1040,700,1360,820) ×3; p17 (0,440,480,800) ×2 | Board continuity of OC-74161-3 pin 3 |
| U2 | **74283 bottom pin drawn "9" on both adders.** The datasheet has A2 on 3 and C4 on 9; OC-74283-2 already shows 9 as its carry to OC-74283-1 7, so the bottom "9" is read as A2. Then OC-74283-1's C4 is not drawn. The carry labels ("7" in, "9" out) agree with the datasheet. | p17 (783,898,1145,1075) ×2; p17 (1109,900,1486,1076) ×2 | Board check |
| U3 | **OC-7408-2**: labelled 7408, output 11 drawn with a bubble (a NAND symbol). Three lines reach its input side: OC-74153-1 2Y at the top, then two dotted lines from 1Y; the labels 12 and 13 sit between them. Which signals reach pins 12 and 13, and whether the part inverts, is not settled. | p16 (1530,2160,1640,2245) ×6; p16 (1500,1990,1785,2380) ×2 | Board check of the part and its two inputs |
| U4 | **[48]** is wired to OC-7432-3 output 11, but its arrow points into the board, like the input pads [53] and [55]. | p16 (1680,2300,1785,2420) ×4 | Other sheets' use of [48] |
| U5 | **OC-7474-1's bottom pin has no number.** It is fed by [2]. Of the remaining pins of that half (10 /PR, 11 CLK, 13 /CLR), CLK is read by function; /PR and /CLR are not drawn. | p17 (190,840,470,1120) ×3 | Board check |
| U6 | **OC-74174 output drawn "3"** between 7 and 10; pin 3 is 1D (drawn on top) and the free output is 6Q = 15. Read as 15. | p16 (782,1572,1080,1748) ×2 | Board check |
| U7 | **OC-7442 top pin unlabelled**; read as D (12), the only input left. | p16 (630,1330,800,1600) ×2 | Board check |
| U8 | **[57], [58], [59] appear twice**: as register strobes at the top of p16/p17 and as OC-74283-2 B1–B3 at the right edge of p17 ([56] also appears twice, both as inputs to logic). The squares look the same. Either the numbers are duplicated, as the video trace found for [27] and [49] (V5), or the strobes really are adder inputs. | p16 (1180,120,1785,260) ×1; p17 (1400,540,1785,1000) ×1.6 | The board's interconnection list; sheets 2–3 |
| U9 | **[61] reaches OC-74283-1 B1 / OC-7404-3 11 by a tee without a dot** at p17 (999,721). Without it the net has no driver. Read as joined. | p17 (560,300,1060,560) ×1.8; p17 (900,680,1050,760) | Board check |
| U10 | A faint stretch: the /FLAG vertical at p17 x≈424 between y≈1250 and OC-74153-2 14, and the OC-2708 A6 row near x≈400, show at threshold 215 only. Read as continuous. | p17 (370,1180,560,1330) ×4 | Sharper scan or board |
| U11 | **Small numberless open arrowheads are read as ground.** The p11 legend uses a numbered triangle for connector A, but no number is drawn on any arrowhead here, and every use fits ground (enables, 2708 /CS, 100 µF and timing capacitors, carry-in, 74191 /CTEN). | e.g. p16 (1350,380,1480,460) ×5; p17 (0,1900,330,2250) ×2 | — |
| U12 | OC-6300-2 A0 and A1 have a 220 pF capacitor between them and each a resistor (no value) to an **unlabelled** open circle. | p16 (1040,2080,1160,2250) ×3 | Board check |
| U13 | OC-74257-1 4 → OC-74283-2 5 joins by a weak dot (score 0.70) at p17 (1200,1255); OC-74257-2 12 → OC-74283-1 12 crosses a short gap (y≈1226–1289). | p17 (1109,900,1486,1300) ×2 | Board check |
| U14 | OC-7410-1 pin 1 is a bare stub (open TTL input, normally high). | p16 (400,1240,920,1820) ×1.4 | Board check |
| U15 | OC-74161-1 ENP/ENT, OC-74161-2/-3 ENP, all /CLR, and OC-74161-4's control pins are not drawn (open = high in TTL). | — | Board check |
| U16 | OC-74125-2 3A (9) is not drawn, so 3Y drives a constant from an open input. 2A/2Y are unused. | p17 (1338,1322,1635,1499) ×2 | Board check |
| U17 | OC-74191-5 /LOAD is FLAG, but none of its data inputs is drawn. | p17 (1380,1500,1680,1720) ×2.5 | Board check |

## Second reading and core-build choices, 15 December 2026

- **[38] and [48] re-read** at ×3 (p16 (1300,1950,1785,2450)): [38] is the
  OC-74153-1 1Y vertical with its arrow pointing out; [48] is OC-7432-3 11
  with its arrow pointing in (U4 stands). On the video sheet the collision
  PROM's H gate (VT-7432-4 pin 5) clearly takes [38] (p11).
- **Why [38] alone cannot be what the game uses.** OC-2708's address holds no
  slot code (A0–A3 adder, A4–A6 OC-74153-2 / OC-7427-3, A7–A9 counter bits),
  so every 32-dot slot whose line window is open draws the same car. The
  slot's code reaches the picture only through OC-74174 1Q (OC-6300-1 O1) at
  OC-6300-2 A2, and the colour PROM (74s287.7 in the core) is all F (nothing
  drawn) when A2 = 1. In a race the simulation had about eight active slots
  on screen and showed two. Fed from [38], my car set the collision latch
  about 100 times in its first frame, with no car drawn near it, and the
  program showed the crash pictures at once. [48] = O1 OR the OC-7408-2
  see-through test is the sheet's own "visible other car here" signal (the
  road blank uses it). The core build feeds the collision PROM from [48]
  (scripts/sync_gen.py PINEXPR, against the drawing, settled by the game):
  no latch set, and the car races.
- **U8, [57]–[59] at OC-74283-2 B1–B3.** The core build takes them from the
  My Car sheet's line counter bits 0–2 ([57']–[59'] there), not from the
  register strobes. With the strobes (nearly always high) the 16-line window
  opened on scattered pairs of lines; with the line count the cars are whole
  16-line pictures that match OC-2708's contents.

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **OC-6300-2 pins 10 and 9 are right as drawn** (O3 → [52] BLU, O4 →
  OC-7432-2 → [50] ROSSO). With 74s287.7 the other cars are blue, green and
  cyan, as in the recording. The exchange in the core build is not needed.
- **U8, [56] at OC-7427-2 13 (p17) is MC-42-1 output 4 (strong)**, drawn on the
  My Car sheet, not the Road sheet's strobe of the same number. With it FLAG is
  low on line counts 90–9F while OC-74173-3 3Q is set, and the truck appears in
  its lane. With the strobe there is no truck.
- **FLAG changes before the position counter loads.** Clocked by the later
  edge, the truck's band starts one line late and leaves two dotted slivers
  that the recording does not have. This bears on U5 (the unnumbered pin).
- **U1, counter bit 8 (strong for the function, the wiring is open).** While
  FLAG is low the program needs bit 8 = OC-74173-3 1Q. OC-7408-3 as drawn
  (FLAG AND 1Q) gives 0 there. The nets on pins 4–6 need a re-read.
- **U6, OC-74174 6Q → OC-6300-2 A5.** The drawn source changes the colour along
  a car. The recording has one colour per car, and OC-6300-1 O4 as the source
  fits all four colours checked (codes 0, 2, 6, A) (video only).
- **[70]–[72]** may be MC-42-1 outputs 2 and 6: line counts 40–5F and C0–DF make
  the cars turn back outside the road's edges (video only). With the pads open
  the cars drift over the verges.
- **OC-74173-3 2Q (not connected as drawn)** seems to hide the picture while it
  is 0 and FLAG is low. Without that, debris pictures show for about half a
  second before the truck; the recording has none (video only).
- **Timing:** OC-74174 takes the values from before the counter edge, like
  OC-74374-3. No wiring change.

## Not checked

- Supply pins and package grouping (not drawn).
- The resistor values not printed (OC-6300-2 pull-ups, the two A0/A1
  resistors, the OC-74283-1 A1 pull-up).
- OC-74161-1 QA–QB, the p16/p17 rows and the long CP RUOTE route were matched
  across the seam by position (±7 px) and line order, not re-read at ×5 on
  both pages.
- The contents of OC-6300-1, OC-6300-2 and OC-2708: not in this repository
  and not assumed. Which MAME file is which socket is not assigned.
- The sources of [2], [3], [7]–[14], [56]–[64], [70]–[74] and the users of
  [48], [53], [73]: on sheets 2–3 (pp. 12–15), not yet traced.
- stonedDiscord's redraw covers Monaco only; there is nothing to compare for
  Monza.

## Notes for the other Monza traces

- Sheets 2–3 should supply [2] (counter load / FLAG clock), [3] (counter
  clock), the data [7]–[14] and strobes [56]–[59], the 8-bit compare value
  [57]–[64] (but see U8), [70]–[72], [74], and should receive [73] CP RUOTE
  and [48]. Check each number against U8 and the video trace's V5.
- [38], [49]–[52], [54] and [55] agree with the other video trace.
- Nothing here uses connector A or C directly; the link to the CPU bus has to
  be on sheets 2–3.
