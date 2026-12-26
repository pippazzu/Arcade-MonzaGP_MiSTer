# Monza GP logic board: the pins the traces left open (12 December 2026)

The netlists of sheets MC, OC, ROAD and VT kept placeholder ports
(`EXT:MC_NT`, `EXT:MC_U8`, `EXT:MC_U11`, `EXT:OC_U1`, `EXT:OC_U3`, `EXT:OC_U8`,
`EXT:ROAD_U3`, `EXT:VT_74367_1`) for pins whose wires the traces did not follow
or could not settle.

Three separate readings looked at them on the scan (PDF pages 10-17). They
followed these rules: the scan is the only source, a dot joins and a
crossing does not, and nothing is decided by elimination. Their tables are
below, unchanged. The two MC findings that change the most were checked again
by hand on the scan before the netlist was changed:

- **MC-157's B inputs.** Pin 10's lead jogs left to the leftmost vertical.
  Checked on crops p15 (100,950,420,1300) x2 and p15 (120,1650,320,1850) x3.
  The verticals end at the dots in the order pin 10, pin 3, pin 6.
- **MC-139-1 /1G.** The faint row turns down at x~389 to the dot on the
  MC-7410-5 pin 12 net. Checked on crop p15 (250,1380,560,1600) x2.

## What changed

### Sheet MC (`monza/board/netlist/sheet_mc.net`)
No placeholder port is left.

- **U8:** MC-139-1 /1G (pin 1) is on the MC-7410-5 pin 12 net (which is also
  MC-7474-2 D). Clear.
- **U11, A inputs:**
  - 2A (pin 5) is MC-161-4 QC. Probable: the match across the page seam is by
    bundle order.
  - 3A (pin 11) is MC-7411-2's output (6). Clear.
- **U11, B inputs: a correction.**
  - 1B (pin 3) is MC-161-5 QC, 2B (pin 6) is MC-161-5 QD, and 3B (pin 10) is
    MC-161-6 QA.
  - The trace, and the netlist after it, had 1B = QA, 2B = QC and 3B = QD.
    The dot positions were right; the pin-to-dot pairing was shifted by one.
  - Each step from pin to dot is clear. The step from dot to counter is
    probable (seam).
- **Untraced pins:**
  - MC-7410-5 pin 13 and MC-7404-5 pin 8 are one net. Clear.
  - MC-7411-3 pin 9 is on BLU (MC-287 O4, [19]). Clear.
  - MC-7411-3 pin 10 is on ROSSO (MC-287 O3, [18]). Clear.

`monza/tests/tb_board_mc.v` follows the new wiring.

### Sheet OC
Comments only. The OC-7408-3 output join (U1) and 2Y -> OC-6300-2 A1 (U3)
are now clear; they were probable. U1 stays a separate port, for the reason
the netlist header gives: as drawn, a totem-pole output sits on the 74173s'
three-state bus.

### Sheets ROAD and VT
No change.

## Still open

- **OC U3: OC-7408-2 pins 12 and 13.** Three input lines end on the gate (2Y,
  1Y, 1Y). The "12" and "13" labels sit between them, so the gate stays the
  `EXT:OC_U3` port. Crop p16 (1530,2160,1700,2245). Checked by hand on p16
  (980,1840,1640,2260) x1.3, which also shows the 220 pF capacitor and the two
  unvalued resistors to an unlabelled circle (U12).
- **OC U8: pads [56]-[59], each drawn twice.** Every drawing is a load and
  nothing on the sheet drives them, so whether the two drawings of one number
  are one signal cannot be settled from this sheet. The ports stay.
- **ROAD U3: ROAD-42 inputs A, B and C.** The lines stop at x~1730 with only
  blank paper beyond: no pad, label or continuation. The ports stay.
- **VT: VT-74367-1.** The type "74 367" is legible, and all nine drawn pins
  were followed clear. Every wire agrees with the netlist. But the drawn pin
  numbers do not fit a 74367: drawn outputs land on input pins and drawn
  inputs on output pins (V3). The part stays unmodelled. Pad C31 carries only
  the wire from the pin drawn "9"; what C31 is on the CPU board (V4) needs the
  CPU strips.

## Tests

`python scripts/run_tests.py`.

Two hand mutations of the generated sheet MC were each caught on a 10-frame
run:

- the trace's old B-input order: 287 failed checks;
- 2A on MC-161-4 QB instead of QC: 191 failed checks.


## Reading A: sheet MC (pages 14-15)

### Monza GP logic board, sheet MC (My Car): open pins read on the scan

Pages: PDF p14 (left half), p15 (right half). Boxes in zoom-3 render pixels (1785 x 2526); `xN` = magnification of the crop
(zoom 3N). Wire following used column/row intensity profiles
on the zoom-3 grey render; junction vs crossing decided by
dark-pixel count in an 11 x 11 window: drawn dots 74-94 px, plain crossings 18-45 px. Every crossing named below was
checked this way and on a magnified crop.

Seam p14 <-> p15: matched by row order. p15 x=8 rows (y 991,1028,1050,1068,1087,1146,1184) = p14 x=1633 rows
(984,1021,1044,1062,1080,1139,1178); p15 x=8 rows (1617,1697,1718,1736,1757,1774,1793,1813,1833,...) = p14 x=1633 rows
(1611,1691,1711,1729,1751,1767,1787,1807,1826,...): same order and same spacing, offset 6-7 px.

Pinouts relied on: pin numbers as printed beside each lead on the scan; names from standard TTL data: 74157 (1 S,
2 1A, 3 1B, 5 2A, 6 2B, 10 3B, 11 3A), 74161 (14 QA, 13 QB, 12 QC, 11 QD), 74139 (1 /1G), 7410 (1,2,13 -> 12),
7411 (9,10,11 -> 8), 7404 (9 -> 8), 74S287 (9 O4, 10 O3, as the trace's National datasheet table).

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| U8: MC-139-1 /1G (pin 1) | Pin 1 lead is visible on p15 itself (x~16, label "1"); down to y~1418, right along a slightly rising line (y 1418 -> 1411 at x 384; faint in the shaded margin, row profile continuous: wire 142-157 vs paper 230-245), plain crossings at x~97,116,134,172,194 (no dots); corner at p15 (389,1412); down x~389-391 continuously (crossings at y~1488, 1510 without dots) to the dot p15 (390,1547) (the row going right to MC-7474-2 12) and on down to the corner at y~1607, which is the output of MC-7410-5 pin 12. So /1G = MC-7410-5 12 = MC-7474-2 D net (this is the "riser on x~389" the trace left unfollowed). | clear (faint stretch checked by intensity profile) | p15 (0,1370,200,1450) x5 [u8a]; p15 (330,1380,440,1600) x3 [u8b]; p15 (100,1350,460,1650) x2.5 [b1]; p15 (0,850,700,1700) x1 [o1] |
| U11: MC-157 2A (pin 5) | Down to p15 y~1080, left (plain crossings x~206,185,165,109,90,76) to the p15 edge at y~1087 = p14 row y~1080 (5th of the 7-row bundle, order matched); on p14 left, plain crossing at x~1461 (the 1A/QB riser, 35 px, no dot), corner at p14 (1384,1080); down x~1384 (plain crossings y~1217 QA row and y~1257 QB row) to the dot p14 (1384,1295) on the MC-161-4 pin 12 line. So 2A = **MC-161-4 QC (12)**. | probable (seam crossing matched by bundle order; everything else clear) | p15 (100,960,400,1200) x3 [a1]; p15 (0,990,140,1120) x5 [g1]; p14 (1540,980,1785,1120) x3 [g2]; p14 (1230,1040,1560,1340) x2 [h1] |
| U11: MC-157 3A (pin 11) | Down x~246 to y~1372, left to x~135, down (drifting to x~147; ~20 plain crossings, none a dot, max 40 px) to y~2006, right to x~475, down x~475: plain crossing y~2077 (MC-7404-5 pin 9 line), dot p15 (477,2156) = MC-7411-2 pin 6 output, dot p15 (477,2182) = MC-7400-3 pin 1, continues down to y~2233 and turns right (not followed further; the same net). So 3A = **MC-7411-2 6 net** (with MC-7400-3 1). | clear | p15 (100,960,400,1200) x3 [a1]; p15 (100,1350,460,1650) x2.5 [b1]; p15 (80,1900,480,2250) x2 [f1]; p15 (380,1980,760,2300) x2 [f2] |
| U11: MC-157 1B (pin 3) | Lead x~184 straight down (plain crossing with the pin-10 jog at y~1022) to x~200, ends in the dot p15 (200,1768) on row 1774(edge) = p14 row 1767 -> left to p14 corner (1148,1766), up x~1148 to MC-161-5 pin 12 row (y~1571). Gap check: p14 row 1766 is blank between x 1112 and 1147 except the plain crossing of x~1132. So 1B = **MC-161-5 QC (12)**. | 157 pin -> dot: clear; dot -> counter: probable (seam) | p15 (150,990,250,1060) x10 [j1]; p15 (150,1740,250,1830) x8 [d1]; p14 (860,1440,1260,1840) x2 [e1] |
| U11: MC-157 2B (pin 6) | Lead x~205 straight down to x~222, ends in the dot p15 (222,1788) on row 1793(edge) = p14 row 1787 -> left to p14 corner (1132,1786), up x~1132 to MC-161-5 pin 11 row (y~1611). So 2B = **MC-161-5 QD (11)**. | 157 pin -> dot: clear; dot -> counter: probable (seam) | same as 1B |
| U11: MC-157 3B (pin 10) | Lead x~224 down to y~1022, left (plain crossings of pin 6 and pin 3 leads) to corner x~165, down to x~179, ends in the dot p15 (179,1810) on row 1813(edge) = p14 row 1807 -> left to p14 corner (1110,1806), up x~1110 to MC-161-6 pin 14 row (y~1766, which stops at x~1110). So 3B = **MC-161-6 QA (14)**. | 157 pin -> dot: clear; dot -> counter: probable (seam) | same as 1B; p15 (100,960,400,1200) x3 [a1] |
| MC-7410-5 pin 13 | Left to corner p15 (160,1633) (column above it blank from y 1592 to 1630 apart from the pin-2 row crossing), down x~160-165 (16 plain crossings, 23-45 px, no dot) to corner p15 (165,2084), right to the output bubble of MC-7404-5 pin 8. So **MC-7410-5 13 = MC-7404-5 8**. | clear | p15 (60,1560,360,1800) x3 [c1]; p15 (80,1900,480,2250) x2 [f1] |
| MC-7404-5 pin 8 (output) | Same wire as above: goes only to MC-7410-5 pin 13. | clear | as above |
| MC-7411-3 pin 9 | Up x~1237 (plain crossing y~1707 with MC-85-2 pin 7 run), corner p15 (1234,1648), right along y~1648 -> 1642 (plain crossings x~1285,1307,1443,1519,1556,1577), corner x~1596, up to the dot p15 (1596,1583) on the BLU line to [19], and the same vertical on up to the dot p15 (1592,1449) on MC-287 pin 9 (O4). So pin 9 = **BLU net = MC-287 O4 (9) = [19]**. | clear | p15 (1000,1700,1500,2060) x1.5 [k1]; p15 (1080,1540,1340,1720) x3 [k2]; p15 (1250,1560,1785,1760) x1.5 [k3]; p15 (1440,1260,1785,1700) x2 [k4] |
| MC-7411-3 pin 10 | Up x~1212 (plain crossing y~1707), corner p15 (1212,1685), right along y~1685 -> 1679 (plain crossings x~1234 (pin 9 riser, 32 px), 1286,1307,1519,1556), corner x~1577, up (plain crossing with the pin-9 row at y~1642) to y~1503, right to the dot p15 (1610,1503) on the ROSSO line to [18]; that vertical has the dot p15 (1611,1426) on MC-287 pin 10 (O3). So pin 10 = **ROSSO net = MC-287 O3 (10) = [18]**. | clear | same as pin 9 |

### Could not settle

Nothing in this set; only seam steps are graded probable (2A and the three B inputs' counter end).

### Contradictions with trace / netlist

- MC-157 B inputs: the scan gives 1B (3) = MC-161-5 QC, 2B (6) = MC-161-5 QD, 3B (10) = MC-161-6 QA. The trace and
  `sheet_mc.net` lines 127-129 have 1B = MC-161-6 QA, 2B = MC-161-5 QC, 3B = MC-161-5 QD (rotated by one). The trace's
  dot positions are right; the pin-to-dot pairing is wrong: pin 10's lead jogs left at y~1022 to become the leftmost
  vertical.
- MC-7410-5 pin 12 net also feeds MC-139-1 /1G (U8 resolved).
- `EXT:MC_NT` on MC-7410-5 13 and MC-7404-5 8 are one net; MC-7411-3 9/10 are not BLANK-side unknowns but the BLU and
  ROSSO colour outputs.

## Reading B: sheets OC (pages 16-17) and ROAD (pages 12-13)

### Monza GP — open pins, sheets OC (p16-17) and ROAD (p12-13): scan reading

Read 12 December 2026, from crops of the zoom-3 render only.
Pinouts relied on: 74LS173 (TI) 3 = 1Q, 7 = CLK, 9/10 = /G1 /G2, 15 = CLR; 74LS374 11 = CLK;
74LS283 6 = B1, 2 = B2, 15 = B3, 11 = B4; 74LS153 7 = 1Y, 9 = 2Y; MMI 6300 5 = A0, 6 = A1;
74LS161 3 = A; 7432 12,13 → 11; 7427 13 = input; 74LS42 15 = A, 14 = B, 13 = C.
Seam OC: p16 (x,y) = p17 (x−1655, y+6) — checked here by bundle order (see U1).
Pixel profiles were used (ink thickness across the line; a dot is
5-9 px wide with thickness ≥ 5 over several columns, a plain crossing is 1-2 columns).

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| **U8 [56], drawing 1** (p16 top, x≈919) | Pad, small circle, **arrowhead pointing down into the board** (input symbol). Straight down, crossing the data rows [7]–[14] with no dots, to OC-74374-1 pin 11 (CLK). Nothing else. | clear | p16 (850,130,1250,330) x6; p16 (850,150,1500,560) x4 |
| **U8 [56], drawing 2** (p17 top, x≈638; = p16 x≈2293, outside p16, so a separate drawing) | Pad and small circle, **no arrowhead**. Straight down, crossing the 7404-11 row (y≈332) and the 7427-2 row (y≈446) without dots, to 7427 (OC-7427-2) pin 13. Nothing else. | clear | p17 (600,140,680,260) x12; p17 (0,150,760,720) x3.6; p17 (590,300,700,480) x12; p17 (600,420,690,500) x15 |
| **U8 [57], drawing 1** (p16 top, x≈1183) | Pad, circle, down-arrow (input). Dot just under the pad: (a) straight down to OC-74173-1 pin 7; (b) right along y≈225, then down at x≈1412 to OC-74173-2 pin 7, crossing the 15/9/10 tie row (y≈410) with **no dot** (dots only on pins 9 and 10). | clear | p16 (850,150,1500,560) x4; p16 (1360,370,1460,450) x15 |
| **U8 [57], drawing 2** (p17 right edge, y≈874) | Pad with a small circle, **no arrowhead**. Row left, crossing the verticals at p17 x≈1600 and x≈1620 without dots, to OC-74283-2 pin 6 (B1). | clear | p17 (1450,560,1785,920) x6; p17 (1100,740,1700,1000) x4.5; p17 (1580,740,1640,900) x12 |
| **U8 [58], drawing 1** (p16 x≈1757 = p17 x≈93, one drawing on both halves) | Pad, circle, down-arrow (input). Straight down to OC-74374-2 pin 11 (CLK). | clear | p17 (0,150,200,470) x6 |
| **U8 [58], drawing 2** (p17 right edge) | Circle, no arrowhead. Row left, plain crossings, to OC-74283-2 pin 2 (B2). | clear | as [57] drawing 2 |
| **U8 [59], drawing 1** (p17 x≈357) | Pad, circle, down-arrow (input). Straight down to OC-74173-3 pin 7, crossing the 9/10 tie row with **no dot** (dots on 9 and 10 only). | clear | p17 (0,150,760,720) x3.6; p17 (320,380,400,440) x15 |
| **U8 [59], drawing 2** (p17 right edge) | Circle, no arrowhead. Row left to x≈1380, down to OC-74283-2 pin 15 (B3). The neighbouring line that jogs at x≈1340 (y≈796→814) is a separate wire, not joined. | clear | p17 (1100,740,1700,1000) x4.5; p17 (1340,740,1400,830) x15 |
| U8 — same signal? | Every one of the eight drawings is a **load** on this sheet (clock pins or adder B inputs, plus 7427 13). **Nothing on this sheet drives any of them**, so the sheet cannot show whether the two drawings of a number are one signal. Symbol difference: the four top drawings of [56] p16, [57], [58], [59] carry a down-arrowhead; the [56] p17 drawing and all right-edge pads [57]–[64] carry only the circle. | can't settle (same/different signal) | as above |
| **U1** OC-7408-3 pin 6 | p17: pin 6 down to row y≈752, left to the p17 edge with two plain crossings (x 60, 138). Seam: on p17 the three 74374-2 output corners above sit at (22,715), (40,732) and the next row down carries a dot at (60,791); on p16 the same corners are at (1677,709), (1695,726) and the dot at (1714,785) — so the 7408 row is p16 row y≈745. p16: row y≈745, continuous (intensity < 170, background 232) from x 1069 to 1785; dot (1298,745) up to **OC-74173-2 pin 3**; dot (1144,743) down to **OC-74161-3 pin 3** (A) — the line sits right of the "3" label, as every pin line on that chip does; corner at x 1069 up to **OC-74173-1 pin 3**. Other columns along the row are 1-column crossings (no dot). Net = OC-7408-3.6, OC-74173-1.3, OC-74173-2.3, OC-74161-3.3, nothing else. | clear (seam matched by bundle order and by the dot below) | p16 (1000,500,1785,900) x3; p16 (1400,640,1785,820) x6; p17 (0,500,400,800) x4.5; p17 (0,640,380,820) x6; p16 (1040,720,1240,920) x6; p16 (1040,500,1320,760) x4.5 |
| **U3** OC-74153-1 pin 7 (1Y) | Vertical x≈1553 from pin 7 down: plain crossings y 1971/1991/2009/2031 (2031 is the 2Y row, no dot); **dot (1553,2049)** — row left along y≈2043-2049, continuous, plain crossings at x 1457, 1287, 1173, 1137, dot (1096,2045) to a resistor, corner (1022,2043) up to **OC-6300-2 pin 5** (A0), dot (1022,1888) on the 220 pF capacitor to pin 6. Back on the vertical: **dot (1551,2200)** → right to the gate body (middle line), **dot (1553,2222)** → right to the gate body (bottom line); on down to an arrowhead at y≈2330-2358 pointing at **pad [38]**. | clear | p16 (1300,1850,1785,2420) x4; p16 (980,1860,1620,2120) x4; p16 (1000,1900,1160,2080) x15; p16 (1520,1870,1620,1950) x15 |
| **U3** OC-74153-1 pin 9 (2Y) | Vertical x≈1591 from pin 9: plain crossings y 1971/1991/2009; **dot (1591,2031)** — row left along y≈2024-2031, continuous, plain crossings at 1553, 1288, 1173, dot (1137,2026) to the second resistor, corner (1097,2026) up through the capacitor dot (1097,1888) to **OC-6300-2 pin 6** (A1). Vertical continues down with no further crossing to corner (1590,2185), right to the gate body (top line). | clear | same crops |
| **U3** OC-7408-2 inputs | **Three** lines end on the gate's flat input side: top (y≈2184) = 2Y; middle (y≈2200) = 1Y; bottom (y≈2221) = 1Y. Labels: "12" sits between top and middle, "13" between middle and bottom. Which line is pin 12 and which is 13 (and whether 2Y reaches a pin at all) is not shown. The gate is labelled "7408" and drawn with an output bubble. | uncertain — candidates: 12 = 2Y and 13 = 1Y; or 12 = 13 = 1Y with 2Y unlabelled | p16 (1530,2160,1700,2245) x30 |
| **U3** OC-7432-3 pin 12 | From the bubble of OC-7408-2 pin 11, right and down into OC-7432-3 pin 12. Same on the p17 copy. Nothing else on it. | clear | p16 (1670,2180,1785,2320) x15; p17 (0,2160,160,2330) x12 |
| **ROAD U3** ROAD-42 pins 15 (A), 14 (B), 13 (C) | Three horizontal lines from the 7442 right edge (x≈1497) at y≈1912, 1952, 1992 run right with no crossings and no dots and stop at x≈1730-1733. Beyond: paper only (min 228-244 out to the page edge x 1785); no pad, label, arrow or faint continuation. No source on this sheet. | clear as drawn (the source can't be settled from this sheet) | p13 (1150,1600,1785,2526) x2.4; p13 (1400,1860,1785,2040) x6; p13 (1650,1880,1785,2020) x15; p13 (1560,150,1785,2450) x1.2 |

Side note (not asked): the two resistors on the A0/A1 rows join below and go to an **unlabelled
open circle** at about p16 (1096,2194) — p16 (1060,2040,1170,2240) x6.

### Could not settle
- U8: whether each top strobe pad and the right-edge pad with the same number are one signal. Both drawings are loads only on this sheet; the scan here does not show who drives them.
- U3: which of the three input lines of OC-7408-2 are pins 12 and 13. The labels sit between lines.
- ROAD U3: where ROAD-42 A/B/C come from. The lines end unlabelled at p13 x≈1730.

## Reading C: sheet VT, the 74367 (pages 10-11)

### VT-74367-1 (Monza GP logic board, Video & Test, p10) — scan reading

Pinout relied on: the datasheet VIDEO_TEST_TRACE cites (TI SN54365A..SN74LS368A,
rev. March 1988, p. 1, '367A N package), as tabulated in the trace:
1 /1G, 2 1A1, 3 1Y1, 4 1A2, 5 1Y2, 6 1A3, 7 1Y3, 9 1Y4, 10 1A4, 11 2Y1, 12 2A1,
13 2Y2, 14 2A2, 15 /2G. This agrees with the 74LS367 pinout. The
datasheet itself was not re-opened; the scan was the only source for wiring.

The crops cited below by name (zoom-3 page pixels; xN = output zoom / 3):
ov.png p10 (1000,1750,1785,2526) x0.67; chip.png p10 (1060,1800,1700,2300) x2;
pins.png p10 (1380,1800,1480,2030) x4; lnum.png p10 (1360,1820,1400,1980) x5;
rnum.png p10 (1462,1820,1500,1980) x5; up.png p10 (1100,1250,1785,1850) x1.33;
g20.png p10 (1520,1410,1650,1560) x4; vert.png p10 (1500,1540,1700,1860) x2;
cross.png p10 (1380,2180,1700,2300) x4; pads.png p10 (1350,2280,1720,2460) x3;
arr.png p10 (1400,2380,1680,2440) x5; bot.png p10 (0,2280,1785,2526) x0.5;
legend.png p11 (720,1990,1100,2200) x1.33.

### Part type

Printed inside the box, in two lines: "74" / "367" (pins.png, x4). Legible,
no doubt. No "LS", no "8T97" or other suffix/prefix. Box p10 (1387,1812,1465,2010).
Only nine pins are drawn: left 4, 5, 12, 13; right 2, 7, 10, 15; bottom 9.
Pins 1, 3, 6, 11, 14 (and 8, 16) are not drawn at all.

### Pins

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| Type label | "74 367" printed in the box | clear | pins.png p10 (1380,1800,1480,2030) x4 |
| drawn "4" (left, top) | left at y~1850 → x~1080 → down → VT-2101 pin 10 (DO1). Outermost of four nested L's, no crossings | clear | chip.png p10 (1060,1800,1700,2300) x2; lnum.png x5 |
| drawn "5" (left) | left y~1891 → x~1120 → down → VT-2101 pin 12 (DO2) | clear | same |
| drawn "12" (left) | left y~1930 → x~1155 → down → VT-2101 pin 14 (DO3) | clear | same |
| drawn "13" (left) | left y~1969 → x~1195 → down → VT-2101 pin 16 (DO4) | clear | same |
| drawn "2" (right, top) | right y~1850 → x~1547 → up → junction dot with VT-7432-2 pin 13 row (y~1539) → continues up → VT-7420-4 pin 9. It crosses the 7432 pin 10 and pin 4 rows without dots | clear | up.png p10 (1100,1250,1785,1850) x1.33; g20.png p10 (1520,1410,1650,1560) x4; vert.png p10 (1500,1540,1700,1860) x2 |
| drawn "7" (right) | right y~1890 → x~1582 → up → dot with VT-7432-2 pin 10 row (y~1498) → up → VT-7420-4 pin 10. Crosses the pin 4 row with no dot | clear | same |
| drawn "10" (right) | right y~1928 → x~1617 → up → dot with VT-7432-2 pin 4 row (y~1463) → up → VT-7420-4 pin 12; pin 13 is tied to the same row by the bracket drawn round 12/13 | clear | same |
| drawn "15" (right, bottom) | right y~1968 → x~1655 → down; crosses the four 2101 DI lines (y~2203/2225/2244/2263) with no dots → arrow pointing DOWN (away from chip) → square pad [55] | clear | chip.png x2; cross.png p10 (1380,2180,1700,2300) x4; pads.png, arr.png |
| drawn "9" (bottom) | down from box bottom at x~1427; crosses the four DI lines with no dots → arrow pointing UP (toward the chip) → circle pad "31". Circle = CONNETTORE "C" per the legend on p11 → C31 | clear | chip.png x2; cross.png x4; pads.png p10 (1350,2280,1720,2460) x3; arr.png p10 (1400,2380,1680,2440) x5; legend.png |

### Fit against the 74367 pinout

Direction as drawn (2101 outputs come in on the left; gates/pads on the right;
C31 arrow points into the sheet toward pin 9; [55] arrow points out):

| Drawn pin | Datasheet function | Drawn use | Fits? |
|---|---|---|---|
| 4 | 1A2 (input) | driven by 2101 DO1 | yes |
| 5 | 1Y2 (output) | driven by 2101 DO2 | no (output pin driven) |
| 12 | 2A1 (input) | driven by 2101 DO3 | yes |
| 13 | 2Y2 (output) | driven by 2101 DO4 | no |
| 2 | 1A1 (input) | drives 7432-2.13 / 7420-4.9 | no (input pin as source) |
| 7 | 1Y3 (output) | drives 7432-2.10 / 7420-4.10 | yes |
| 10 | 1A4 (input) | drives 7432-2.4 / 7420-4.12,13 | no |
| 15 | /2G (enable) | to pad [55], arrow out | no |
| 9 | 1Y4 (output) | from C31, arrow in | no (an output pin drawn as fed from outside) |

No /1G (pin 1) is drawn, so no enable for buffer 1 is shown at all. Under the
datasheet, 4 and 5 (1A2/1Y2) would be one buffer's in and out, yet both are
drawn tied to different 2101 outputs, and 10/9 (1A4/1Y4) would be one buffer
whose output goes to C31 while C31's arrow points into the sheet.
The drawn numbers do not fit a 74367 as inputs/outputs. The scan does not say
which pins are really used; I give no corrected pinout (rule 3).

### V4 (C31)

What p10 shows: one wire, drawn pin "9" of VT-74367-1 straight down to circle
pad 31 (connector C), arrow toward the chip, no junctions on the way (four plain
crossings with the DI lines, checked x4). The pad number "31" is clear at x5.
The VT sheet therefore says C31 feeds 74367 "9" and nothing else on p10.
Whether that is VA0 (as CPU_IO_TRACE has it) cannot be settled from this sheet;
the conflict needs the CPU board strips (p6-p9), which were outside my area.

### Could not settle

- Which physical '367 pins the board actually uses (drawn numbers contradict
  the part): can't settle from the scan.
- Whether C31 is VA0 (CPU board) or a dedicated enable: can't settle from p10
  alone; not read on p6-p9.
- Enable for buffer 1 (/1G, pin 1): not drawn; can't settle.
