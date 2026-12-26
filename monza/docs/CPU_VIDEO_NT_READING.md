# Monza GP CPU & I/O board: the video-side pins the trace left untraced

11 December 2026. CPU_IO_TRACE.md marked many video-side pins "not traced"
(the netlist's `EXT:CPU_NT`) or uncertain (`EXT:CPU_UNC`). They were read on
the scan here, in two independent parts: reading 1 is the screen-RAM address
side on page 6, reading 2 is the control lines and BUF-B. Each part was read
from its own crops first. The
two parts overlap on four items (the sources of STL and SVA, BUF-VA /G2,
the RAM-B1 DATA OUT row), and they agree on all four.

Source: `monzagp_manualandschematics.pdf`, PDF pages 6-9, rendered with PyMuPDF at zoom 3. Crops are
`p<page> (left, top, right, bottom)` in pixels of that render, as in the trace.

## Checked again by hand

The RAM-B1 and RAM-B2 DATA OUT rows, crop p6 (400,1700,1000,2060) x2. Each
row has a dot that goes up to DEC-V C (RAM-B1) or DEC-V G1 (RAM-B2). Each row
also runs on left to a faint vertical, the BUF-125B output. This confirms
reading 1 (BUF-125B 8 and 11) and reading 2 (the DEC-V C branch) together.

## What changed in the netlist (`monza/board/netlist/sheet_cpu.net`)

- **Screen-RAM address bus.** There are ten lines, SA1-SA10 (made-up labels,
  named after the DP8350 pins). Through BUF-TL they carry CPU A0-A4 and
  P20-P22; through BUF-125A they carry P23-P24. The DP8350's A1-A10 drive
  them too. The bus reaches 2114 pins 5, 6, 7, 4, 3, 2, 1, 17, 16, 15 and
  2102 pins 8, 4, 5, 6, 7, 2, 1, 16, 15, 14. These are probable, because the
  wires are faint.
- **One select for the four screen RAMs** (2114 /CS, 2102 /CE): MUX-ROW 1Y.
  Probable, because it crosses the p6/p7 seam.
- **STL**, the BUF-TL and BUF-125A enable, comes from AND-a 8. **SVA**, the
  MUX-VA select and BUF-125B enables, comes from AND-b 11 and also reaches
  BUF-VA /G2.
- **RAM-B1 DATA OUT** is on BUF-125B 8, DEC-V C and C37 (net CV).
  **RAM-B2 DATA OUT** is on BUF-125B 11, DEC-V G1 and C38 (G1V).
- **BUF-B.** Its inputs are on DB7..DB0. Its outputs are on the SD lines at
  pads C36, C40, C35, C34, C33, C20, C21 and C22. /G2 goes to ground.
- **RAM-C1 11 and RAM-C2 12.** These wires were followed to C34 (VA8) and C21
  (VA5). The trace had both only by elimination. The reading agrees with
  that elimination but rests on the wires themselves.
- **The write line WE_V** is driven by OR-g 3. OR-g 2 is /WR, so WE_V =
  OR(Q of 74-B, /WR).
- **Smaller items.** MUX-ROW S is on T74B (74-B 8/12). Q4-D 5 is on Q74B.
  BUF-D /G1 is on SEL_C (OR-c 3). The vertical through DEC-V /G2A ends at
  pad C39.

## Still open

- Q74B also runs down and left onto p6, past p6 (1358,1030). It was not
  followed, so the net keeps a `CPU_NT` port.
- The RAM-V /WE row. On p6 it is at y~1343 (RAM-V1/V2 pin 10). The trace puts
  the RAM-V3..V6 part along p7 y~1177. The p7 part was not read again.
- LATCH-V D0 keeps its `CPU_UNC` port, unchanged.

## What the simulation shows about write timing (an observation, not a reading)

`monza/tests/tb_board_cpu.v` part B was rewritten for the new wiring. In the
simulation, the drawn wiring gives the screen RAMs their write strobe before
their address:

- **CPU writes.** /WR reaches WE_V through one gate (OR-g). It enables the
  address through three stages: OR-a/OR-b, then AND-a (STL), then BUF-TL and
  BUF-125A. For a few ns the RAMs see /WE low with SA undriven (3FF through
  the 2.2k pull-ups). BUF-125A (SA9, SA10) also drives before BUF-TL (SA1-SA8),
  so the address is briefly {SA10, SA9, FF}.
- **The DP8350 clearing 74-B.** If /Clear Line Counter clears 74-B while /WR
  is low, WE_V (from Q, one gate) falls before MUX-ROW (from /Q) deselects the
  RAMs.

The cell models write at once, so they store these glitches. A real 2114 or
2102 needs a write pulse far longer than a few gate delays, so on the board
these are probably harmless. That is not established, and it is not a
reading. The bench does not model the glitches. It marks those cells unknown
until they are written properly, and does not compare the data side when they
are read.

Test results (11 December 2026, `python scripts/run_tests.py`): all six
Monza benches pass. `tb_board_cpu` ran 10047288 checks:

- part A: 100 program loops, 600 A2 writes, 96 interrupts;
- part B: 20000 steps, with 2033 screen-RAM writes, 2011 screen-RAM reads,
  2067 character writes, 2035 character reads and 9802 display-phase steps;
- the data side was not compared in 551 steps (address just moved) and in 737
  (a glitched cell).

Three hand mutations of the generated sheet were each caught on a 4000-step
run:

- SA1/SA2 swapped on RAM-C1: 1231 failed checks;
- OR-g taking /WR in place of 74-B Q: 18857;
- BUF-125B's A6/A7 inputs swapped: 1877.

## Reading 1: screen-RAM address side (page 6)

Source: the scan, zoom-3 pixel boxes. Read from crops and pixel profiles
(column/row intensity profiles on the zoom-3 greyscale render; a "dot" was
accepted only when it shows as a filled blob at x4-x5 zoom). 

Names: "SA1..SA10" below are only row labels for this table, named after the
DP8350 pin they carry (SA1 = CRTC 35 = A1, ..., SA10 = CRTC 26 = A10). They
are not names on the drawing.

### A. The top bus (BUF-TL inputs, BUF-125A inputs)

On p6, ten parallel lines leave the bus to BUF-TL and BUF-125A as nested
corners: the topmost line turns down into the leftmost pin. Count and order are
the same at every profile from p6 x 600 to x 1784, across p7, and into p8
(p6 x 1780 lines 314..462 = p7 x 398 lines 318..466; p7 x 1700 lines 305..455 =
p8 x 600 lines 316..467). The BUF-VA dots (p6 x 1367-1450) appear again in the
p6/p7 overlap (p7 x 8-68) and anchor lines 5-10 across that seam.

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| BUF-TL 2 | Line 1 (top line; p6 y 316 at x 1135). Up from the pin, right; dot at MUX-VA 2 (p6 x 1142); on to p7 and p8; on p8, dot at x 858, then down to LATCH-ADR 2 (Q0). = **A0** | probable (two seams, matched by order) | p6 (440,310,620,470) x12; p6 (550,280,1200,620) x4; p6 (1150,280,1785,620) x4; p7 (0,280,900,620) x3; p7 (880,280,1785,620) x3; p8 (300,270,1150,760) x3 |
| BUF-TL 4 | Line 2: dot at MUX-VA 5; p8, LATCH-ADR 5 (Q1). = **A1** | probable (seams) | same |
| BUF-TL 6 | Line 3: dot at MUX-VA 11; p8, LATCH-ADR 6 (Q2). = **A2** | probable (seams) | same |
| BUF-TL 8 | Line 4: dot at MUX-VA 14; p8, LATCH-ADR 9 (Q3). = **A3** | probable (seams) | same |
| BUF-TL 12 | Line 5: dot at BUF-VA 2; p8, LATCH-ADR 12 (Q4). = **A4** | probable (seams) | same |
| BUF-TL 14 | Line 6: dot at BUF-VA 4; p8, dot at (1065,402), down to the row of CPU 21. = **P20 (A8)** | probable (seams) | same + p8 (1000,280,1500,1000) x3; p8 (1050,380,1180,520) x12; p8 (1050,1120,1180,1270) x12; p8 (1180,1140,1360,1270) x9 |
| BUF-TL 16 | Line 7: dot at BUF-VA 6; p8, dot at (1079,419), down to CPU 22. = **P21 (A9)** | probable (seams) | same |
| BUF-TL 18 | Line 8: dot at BUF-VA 8; p8, dot at (1096,436), down to CPU 23. = **P22** | probable (seams) | same |
| BUF-125A 2 | Line 9: dot at BUF-VA 12; p8, dot at (1115,457), down to CPU 24. = **P23** | probable (seams) | same + p6 (250,250,1100,900) x3 |
| BUF-125A 5 | Line 10: dot at BUF-VA 14; p8, a corner (no dot) at x 1133, down to CPU 35. = **P24** | probable (seams) | same |

On p8 the seven verticals (x 1065, 1079, 1096, 1115, 1133, 1148, 1163) turn
into CPU pins 21, 22, 23, 24, 35, 36, 37 as nested corners. Every crossing on
the way is plain (checked at p8 (1050,680,1180,780) x9 and at the CPU rows).
The bus lines on p6/p7 have no other dots (dot scan along each line, x 600-1120 on p6 and the whole of p7).

### B. The screen-RAM address lines (BUF-TL/BUF-125A outputs, CRTC 26-35, 2.2k pull-ups, RAM address pins)

Eight BUF-TL outputs (3..17, in order left to right) and BUF-125A 3 and 6 each
run straight down as one vertical: ten parallel verticals that never cross one
another and keep their order down to RAM-B2. The verticals are faint (about
200-225 on a 236-250 background). Their count (10) was checked with column/row
profiles at p6 y 860, 1150, 1200, 1240, 1270 and in every zoom crop. BUF-125A 3 runs down to y 745 and
left to x 603; BUF-125A 6 runs down to y 760 and left to x 620. From those
corners they run down. Each CRTC pin row runs left to a **dot** on one vertical (a
staircase). Each pull-up row runs right from its 2.2k resistor to a dot on the
same vertical. CRTC 35's row is itself the pull-up row (a dot in the middle at
x 468). The CRTC row and the pull-up row of neighbouring lines lie close
(33/SA2, 31/SA3, 29/SA4, 27/SA5). There is no wire between the two dots in any
of these places (pixel maps of p6 (476..512, 884..898), (495..545, 915..935),
(512..580, 950..970), (533..612, 987..1006)). At RAM-C1, RAM-C2 and RAM-B1 each address row ends
in a dot on its vertical. At RAM-B2 (the end of the bus) the verticals end in
nested corners.

| Pin(s) | Where the wire goes | Verdict | Crops |
|---|---|---|---|
| CRTC 35 (A1) = SA1 | vertical 1 (p6 x 466-482): **BUF-TL 3** (A0 in); pull-up row y 853 (1st resistor); **RAM-C1 5, RAM-C2 5** (2114 A0); **RAM-B1 8, RAM-B2 8** (2102A A0) | probable (faint vertical) | p6 (380,640,900,1000) x4; p6 (420,660,640,860) x9; p6 (400,840,680,1000) x9; p6 (400,1230,690,1380) x9; p6 (400,1520,690,1640) x9; p6 (400,1740,700,1860) x9; p6 (400,2010,700,2130) x9 |
| CRTC 34 (A2) = SA2 | vertical 2: **BUF-TL 5** (A1 in); pull-up row y 892; **RAM-C1 6, RAM-C2 6** (A1); **RAM-B1 4, RAM-B2 4** (A1) | probable (faint) | same + p6 (470,875,520,905) x24 |
| CRTC 33 (A3) = SA3 | vertical 3: **BUF-TL 7** (A2); pull-up y 927; **RAM-C1 7, RAM-C2 7** (A2); **RAM-B1 5, RAM-B2 5** (A2) | probable (faint) | same |
| CRTC 32 (A4) = SA4 | vertical 4: **BUF-TL 9** (A3); pull-up y 962; **RAM-C1 4, RAM-C2 4** (A3); **RAM-B1 6, RAM-B2 6** (A3) | probable (faint) | same |
| CRTC 31 (A5) = SA5 | vertical 5: **BUF-TL 11** (A4); pull-up y 998; **RAM-C1 3, RAM-C2 3** (A4); **RAM-B1 7, RAM-B2 7** (A4) | probable (faint) | same + p6 (400,1360,690,1490) x9; p6 (400,1840,700,1960) x9 |
| CRTC 30 (A6) = SA6 | vertical 6: **BUF-TL 13** (P20 in); pull-up y 1032; **RAM-C1 2, RAM-C2 2** (A5); **RAM-B1 2, RAM-B2 2** (A5) | probable (faint) | same + p6 (400,980,680,1150) x9 |
| CRTC 29 (A7) = SA7 | vertical 7: **BUF-TL 15** (P21); pull-up y 1066; **RAM-C1 1, RAM-C2 1** (A6); **RAM-B1 1, RAM-B2 1** (A6) | probable (faint) | same + p6 (400,1620,690,1730) x9; p6 (400,2110,700,2240) x9 |
| CRTC 28 (A8) = SA8 | vertical 8: **BUF-TL 17** (P22); pull-up y 1101; **RAM-C1 17, RAM-C2 17** (A7); **RAM-B1 16, RAM-B2 16** (A7) | probable (faint) | same |
| CRTC 27 (A9) = SA9 | vertical 9 (p6 x 601-622): **BUF-125A 3** (in: P23); pull-up y 1137; **RAM-C1 16, RAM-C2 16** (A8); **RAM-B1 15, RAM-B2 15** (A8) | probable (faint) | same |
| CRTC 26 (A10) = SA10 | vertical 10 (p6 x 620-642): **BUF-125A 6** (in: P24); pull-up y 1173 (10th resistor); **RAM-C1 15, RAM-C2 15** (A9); **RAM-B1 14, RAM-B2 14** (A9) | probable (faint) | same + p6 (330,1130,900,1520) x4; p6 (300,820,470,1200) x4 |
| BUF-TL 3,5,7,9,11,13,15,17 | as rows SA1..SA8 above. No dots between BUF-TL and the CRTC rows: they cross the BUF-125B rows (y 782, 800) plainly | probable (faint) | p6 (420,660,640,860) x9 |
| BUF-125A 3, 6 | SA9, SA10 as above | probable (faint) | p6 (380,640,900,1000) x4 |
| 2.2k pull-ups | 10 resistors on one left rail (+5). Their rows at p6 y 855, 893, 929, 964, 1001, 1037, 1073, 1107, 1142, 1176 (left end) are, in order, SA1..SA10. Each crosses the verticals to its left without a dot | clear | p6 (300,820,470,1200) x4 |

So the address order is the same on all four RAMs: CPU A0-A4, P20-P24 drive
RAM address A0-A9 through BUF-TL / BUF-125A. CRTC A1-A10 drive the same lines
(CRTC A0, pin 36, is not drawn).

### C. Chip selects, enables, S

| Pin(s) | Where the wire goes | Verdict | Crops |
|---|---|---|---|
| RAM-C1 8, RAM-C2 8 (/CS) | One vertical left of the bus (p6 x 421 at y 1250, drifting to x 438 by y 2310): dot on RAM-C1 8 (422,1295), dot on RAM-C2 8 (426,1544). At its top: a corner at (421,1246), then right along y 1246→1235 (plain crossings) → x 1052, up → corner (1050,999), right along y 998→992 to the p6 edge. On p7 the line is at y 996 (first of the 4-line group: p6 992/1011/1023/1045 = p7 996/1015/1026/1049) and runs right to **MUX-ROW 4 (1Y)** at p7 (1235,984). At its bottom: a corner at (438,2315), right along y 2312 to a dot at (724,2312) on **RAM-B2 13 (/CE)**, on to x 1000, up to a corner at (995,1868), then left along y 1870 into **RAM-B1 13 (/CE)**. All crossings plain | p6 part (C1 8, C2 8, B1 13, B2 13 one net): clear. MUX-ROW 4 as the source: probable (seam) | p6 (405,1225,470,1275) x15; p6 (400,1230,690,1380) x9; p6 (400,1520,690,1640) x9; p6 (330,2150,1000,2526) x3; p6 (690,2280,1010,2335) x6; p6 (940,1830,1040,1900) x15; p6 (745,1845,1000,1895) x9; p6 (950,940,1150,1060) x9; p6 (900,1150,1150,1330) x6; p7 (1100,850,1400,1150) x4; p7 (1180,965,1245,1000) x15 |
| BUF-TL 1 (/G1) | Up to an open triangle (ground) | clear | p6 (250,250,1100,900) x3 |
| BUF-TL 19 (/G2), BUF-125A 1, 4 (net STL) | BUF-TL 19 down to y 710, right through the dot (772,706) on the BUF-125A 1/4 tie, right to a corner at (1060,703) (it does not join the y 717 line: corner, p6 (1030,685,1110,735) x15), down x 1060→1064 to a corner at y 1073, right along y 1073→1066 to the p6 edge (one plain crossing at x 1279) = p7 y 1069 (5th of the group above). On p7 right to a corner at (1321,1055), down x 1321-1323 to a corner at y 1317. It does not reach the dot at (1325,1336) below: there is a gap, rows 1320-1329 are white. Right along y 1317 to a corner at (1665,1317), down to y 1370, right into **AND-a 8** (74LS08 9,10→8, p7 ≈ (1665,1345,1745,1395)) | probable (seam; the p6 part is clear) | p6 (600,580,1600,760) x3; p6 (1000,980,1200,1120) x6; p6 (1260,1055,1300,1090) x15; p7 (1290,1020,1360,1075) x15; p7 (1280,1290,1420,1380) x9; p7 (1300,1150,1500,1330) x6; p7 (1550,1230,1785,1400) x6; p7 (1630,1290,1720,1390) x12 |
| BUF-125A 2, 5 | P23, P24 (section A) | probable (seams) | see A |
| BUF-125A 3, 6 | SA9, SA10 (section B) | probable (faint) | see B |
| MUX-VA 1 (S), BUF-125B 10, 13 (net SVA) | BUF-125B 10 and 13 are tied on a short vertical at x 975 (dot on 13). It runs down to a corner at y 718 and right along y 717: **dot at (1077,717)**, then a dot at (1130,714) where MUX-VA 1 comes down, then one continuous line right to x 1520 and up into **BUF-VA 19**. The "line from the left" is only BUF-125B's own tie. The source leaves the dot at (1077,717) downward: x 1078→1084 down to a corner at (1084,1051), right along y 1051→1046 to the p6 edge (no dots) = p7 y 1049 (4th of the group). On p7 right to a corner at (1338,1036), down to a corner at y 1297, right along y 1297-1300 (faint) to a corner at (1655,1300), down (it crosses the STL row y 1317 plainly, checked by pixel map) to a corner at y 1441, right into **AND-b 11** (74LS08 12,13→11) | p6 part clear; AND-b 11 as source: probable (seam; one faint segment p7 y 1297) | p6 (960,600,1160,740) x9; p6 (1030,685,1110,735) x15; p6 (1100,690,1530,735) x6; p6 (1040,650,1560,790) x4; p6 (1000,980,1200,1120) x6; p7 (1290,1020,1360,1075) x15; p7 (1550,1230,1785,1400) x6; p7 (1550,1380,1785,1560) x6; p7 (1630,1400,1700,1470) x12 |
| BUF-VA 19 (/G2) | Down to y 707 and left along y 707→714. It is the same line as MUX-VA 1's (the dot at 1130,714). So it is on net SVA (above); x≈975 is BUF-125B's enable tie | clear (on p6); source as SVA | p6 (1100,690,1530,735) x6; p6 (1040,650,1560,790) x4 |

### D. Seen on the way (outside my pin list)

| Item | Reading | Verdict | Crops |
|---|---|---|---|
| BUF-125B 8 (3Y) | down to y 782, left to a corner at x 428, then a faint vertical (x 428→445) down past the whole address bus with no dot (plain crossings at the CRTC, pull-up and RAM-C rows), to a corner at (445,1785) on the **RAM-B1 12 (DATA OUT)** row. That row also has a dot at (652,1785): up, then right | probable (faint vertical, profile-tracked) | p6 (420,660,640,860) x9; p6 (400,1740,700,1860) x9 |
| BUF-125B 11 (4Y) | down to y 800, left to a corner at x 447, faint vertical (x 447→464) down to a corner at (463,2035) on the **RAM-B2 12 (DATA OUT)** row (dot at 655,2036) | probable (faint) | p6 (400,1930,700,2040) x9; p6 (400,2010,700,2130) x9 |

### Could not settle

- Nothing in my list stays open. The only weak steps are the seam matches
  (p6→p7→p8) for the top-bus identities and for the STL/SVA/CS sources, the
  faint address verticals, and one faint segment of SVA (p7 y≈1297).
- Not followed: where the RAM-B1 12 branch at (652,1785) goes up and right,
  and AND-a / AND-b inputs (already in the netlist).

## Reading 2: control lines and BUF-B (pages 6-8)

Method: zoom-3 renders of PDF pages 6/7/8, crops at x2-x6
(zoom 4-18), and a pixel wire follower (it follows a wire and reports
crossings, corners and junction dots by their blob size) and
column/row minimum profiles for faint wires. Every dot and corner that a verdict
depends on was checked by eye at x4-x6.
Coordinates are in pixels of the zoom-3 render.

### Table

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| BUF-B 2 (A in) | right along p7 y~2127 (row is DB7 at the p7 right edge, y~2104) -> single dot on the connector-C pad **C11** vertical (p7 x~423). The row goes on right (dots up into BUF-D/E at p7 x~1069, 1294), crosses to p8 by bundle order (p8 y~2116), then turns up at p8 x~970 to **74LS374 pin 18 (D7)** (address latch above the CPU) | clear | p7 (0,1950,500,2400) x4/3; p7 (280,2100,440,2320) x4; p8 (0,1900,900,2400) x2/3; p8 (700,650,1300,1050) x2.5/3 |
| BUF-B 4 | p7 y~2144 -> dot on **C9** (x~403) -> on to 374 pin 17 (D6) (DB6 row) | clear | same |
| BUF-B 6 | p7 y~2161 -> dot on **C8** (x~387) -> 374 pin 14 (D5) (DB5) | clear | same |
| BUF-B 8 | p7 y~2179 -> dot on **C7** (x~373) -> 374 pin 13 (D4) (DB4) | clear | same |
| BUF-B 12 | p7 y~2196 -> dot on **C6** (x~352) -> 374 pin 8 (D3) (DB3) | clear | same |
| BUF-B 14 | p7 y~2213 -> dot on **C5** (x~335) -> 374 pin 7 (D2) (DB2) | clear | same |
| BUF-B 16 | p7 y~2231 -> dot on **C4** (x~320) -> 374 pin 4 (D1) (DB1); corner at p8 (867,2221) checked x4 | clear | same + p8 (820,2190,900,2250) x4 |
| BUF-B 18 | p7 y~2249 -> dot on **C3** (x~300) -> 374 pin 3 (D0) (DB0) | clear | same |
| BUF-B 3 (Y out) | left along p6 y~2125, corner down at p6 x~1121 = pad **C36** vertical (no line above the corner); on it a dot at y~2162 with a row from the left -> up p6 x~913..901 -> dot on the **RAM-C1 14** row at p6 (901,1394) (that row also goes on to DEC-V 2) | clear | p6 (880,2050,1440,2400) x5/3; p6 (1090,2090,1250,2300) x5; p6 (740,1300,1000,1560) x5/3 |
| BUF-B 5 | p6 y~2144, corner down at x~1139 = **C40** vertical; dot at y~2180 with a row from the left -> up x~896..886 -> dot on **RAM-C1 13** row at (886,1412) (on to DEC-V 1) | clear | same |
| BUF-B 7 | p6 y~2161 -> dot on **C35** vertical (x~1157); 2 px faint stretch just right of the dot (row profile p6 y 2162). Below, dot at y~2196 with a row from the left -> up x~880..869 -> corner into **RAM-C1 12** row (y~1429) | probable (faint 2 px next to the dot) | same + row profile p6 y 2150-2172 |
| BUF-B 9 | p6 y~2179 -> dot on **C34** vertical (x~1175); dot at y~2214 with a row from the left -> up x~863..852 -> corner into **RAM-C1 11** row (y~1447). The vertical is faint from y~1790 to 1450: column-minimum profile is unbroken (no pixel >= 222; worst 212), no dots on the way | probable (faint vertical, profiled) | same + p6 (780,1420,900,1480) x4 |
| BUF-B 11 | p6 y~2196 -> dot on **C33** vertical (x~1191); dot at y~2232, row left -> up x~846..839 -> corner into **RAM-C2 14** row (y~1642) | clear | same + p6 (740,1540,1000,1900) x1.5 |
| BUF-B 13 | p6 y~2213 -> dot on **C20** vertical (x~1209); dot at y~2251, row left -> up x~830..819 -> corner into **RAM-C2 13** row (y~1659) | clear | same + p6 (760,1650,860,1710) x4 |
| BUF-B 15 | p6 y~2231 -> dot on **C21** vertical (x~1222); dot at y~2269, row left -> up x~812..804 -> corner into **RAM-C2 12** row (y~1677). Faint from y~2147 to 1680: column profile unbroken (worst 219) | probable (faint vertical, profiled) | same + p6 (760,1650,860,1710) x4 |
| BUF-B 17 | p6 y~2250 -> dot on **C22** vertical (x~1243); dot at y~2286, row left -> up x~794..786 -> corner into **RAM-C2 11** row (y~1694) | clear | same |
| BUF-B 19 (/G2) | short stub right to an open triangle = **ground** (drawn on both p6 and p7) | clear | p6 (1470,2050,1560,2110) x4; p7 (100,2060,180,2110) x4 |
| BUF-D 1 (/G1) | up p7 x~1210 to y~1601, right along p7 y~1600 (continuous) ... same path on the p8 copy of BUF-D: up p8 x~65 to y~1608, right along p8 y~1608 (faint, 2 px gap at x~171; row profile unbroken otherwise), plain corner into the vertical p8 x~701 = **OR-c 3** output (OR-c 3 -> right to x~702 -> down; dot at (700,1433) = AND-b 12). So BUF-D /G1 = SEL_C | clear | p7 (1150,1550,1300,1760) x8/3; p8 (0,1450,300,1800) x4/3; p8 (640,1560,760,1660) x4; p8 (500,780,800,960) x4/3 |
| OR-c 3 branch "left at p8 y~1609" | the same wire as above: ends at **BUF-D 1** | clear | same |
| WE_V driver | the RAM-C/RAM-B write vertical p6 x~771..777 (corner into RAM-C1 10 at y~1307, dots left at y~1552 RAM-C2 10 and y~1834 RAM-B1 3, ends in RAM-B2 3 at y~2119) has one more dot at p6 (777,2081): a row from the right along p6 y~2076-2083 <- down p6 x~1310..1324 from y~978 <- left along p6 y~978 <- **OR-g 3** (p6 (1695,920), left to x~1675, down). The same down vertical has a dot at p6 (1314,1347) whose row runs right along p6 y~1343 to dots on **RAM-V1 10** (1516,1344) and **RAM-V2 10** (1759,1340). On p7 the OR-g 3 wire matches: left to x~291, down to y~981, left along p7 y~981-987 to the p6 seam | clear | p6 (730,2040,830,2130) x10/3; p6 (1600,880,1720,1000) x2; p6 (1280,1300,1360,1390) x3; p6 (1280,1150,1785,1460) x0.87; p7 (270,860,480,1045) x2 |
| AND-a 8 | left to p8 x~519, up to y~1327, left along p8 y~1328 (crosses AND-b's vertical, no dot) to x~183, up to y~1062, left -> p7 (row matched by order: p8 1063 = p7 1055) along p7 y~1055..1077 (faint, no dots) -> p6 (order: p6 y~1069) left to p6 x~1063, corner up to y~701, left along p6 y~701-710 -> dot at p6 (771,709) whose vertical goes up to **BUF-125A 1 and 4** (tied, dot) -> row continues left to x~617, up to **BUF-TL 19**. So AND-a 8 = the netlist's STL | probable (long faint run across p7, two seams matched by bundle order) | p8 (480,1290,560,1460) x3; p8 (0,1020,540,1350) x1.17; p7 (200,980,460,1140) x2; p6 (1150,900,1785,1200) x0.93; p6 (550,600,1250,1120) x0.8; p6 (580,560,800,730) x2 |
| AND-b 11 | left to p8 x~508, up to y~1309, left along p8 y~1309 to x~199, up to y~1044, left -> p7 (order: p7 y~1037) along p7 y~1037..1055 (faint) -> p6 (order: p6 y~1048) left to p6 x~1085, corner up to y~717 -> dot at p6 (1077,717) on a row: left to x~975, up to the dot joining **BUF-125B 10 and 13**; right to a dot at (1131,714) = **MUX-VA 1 (S)**, and on right along p6 y~714..707 to x~1522, up into **BUF-VA 19 (/G2)**. So AND-b 11 = the netlist's SVA, and SVA also includes BUF-VA 19 | probable (same reasons as AND-a) | p8 (480,1290,560,1460) x3; p6 (1020,990,1200,1110) x7/3; p6 (980,560,1250,760) x5/3; p6 (940,560,1100,760) x2; p6 (1470,630,1560,730) x10/3 |
| MUX-ROW 1 (S) | left along p7 y~932-937 to x~704, up to the dot at p7 (704,867) on the 74-B 8/12 row (y~867). The neighbouring wire that turns up at x~686 is separate (2 px-wide gap between the two corners, row profile p7 y 936-937). So S = T74B | clear | p7 (1100,820,1320,1020) x5/3; p7 (640,830,780,960) x8/3; p7 (660,895,730,950) x4 |
| 74-B 8/12 net, branch down at p7 x~704 | = the MUX-ROW 1 wire above | clear | same |
| 74-B 9 (Q) net, line to the right | from the dot at p7 (427,923) right along p7 y~923..914 (crosses x~686 and x~704 with no dots), up at p7 x~1173 (faint y~740-770, profile and x6 zoom show it unbroken) to y~721, right into **Q4-D 5**. Seen the same on the p8 copy (p8 x~31, corner at y~923). Note: the Q vertical also goes on down from 74-B 9 past both dots to p7 y~1027 and left to p6 (row p6 y~1029, dot at p6 (1358,1030)); not followed further | probable (faint stretch at p7 x~1173) | p7 (270,860,480,1045) x2; p7 (1050,620,1300,940) x1.17; p7 (1140,690,1220,930) x7/3; p7 (1155,730,1195,775) x6; p8 (0,680,140,940) x5/3; p7 (395,940,465,1040) x10/3 |
| OR-g 2 | right along p7 y~939 (crosses the Q vertical at x~427, no dot) to x~686, up (crosses rows 920 and 867, no dots) to y~586, right along p7 y~586..578 to a dot at p7 (1220,584); the p8 copy shows the same dot at p8 (83,591) = Q4-D 4 on **/WR** (row continues right to p8 x~1250, down, dot at (1250,1032) branch right, on down to the CPU pin 10). So OR-g 2 = /WR | clear | p7 (270,860,480,1045) x2; p7 (660,560,760,620) x8/3; p8 (0,540,400,680) x4/3 |
| OR-g 3 | left to p7 x~291, down to y~981, left to the seam; on p6: = the WE_V driver (row above) | clear | see WE_V |
| DEC-V 3 (C) | left to p6 x~919, down: dot at y~1512 (upper 2.2k to +5), dot at (924,1745), on down x~924..930 to y~2148, right to x~1106, down to pad **C37**. The left branch at (924,1745): left along p6 y~1747 to x~651, corner down, dot at p6 (652,1785) on the **RAM-B1 12 (DATA OUT)** row (wire under the "12" label). That row also goes on left to p6 x~443 and up (faint; not followed) | clear | p6 (880,1260,1070,1600) x4/3; p6 (840,1680,1010,1920) x5/3; p6 (610,1720,780,1860) x2; p6 (630,1735,700,1800) x4; p6 (900,2120,1140,2360) x4/3 |
| DEC-V 4 (/G2A) vertical | dot at p6 (953,1303) on the pin-4 wire; the vertical goes down x~953..963 (no other dot) to y~2113, right to x~1070, down to pad **C39**. Up: to y~1212, right to x~1033, up to y~1019, right along p6 y~1015 (towards MUX-ROW 3Y, as the trace has it; not re-followed) | clear | p6 (920,1280,1000,1390) x10/3; p6 (900,2120,1140,2360) x4/3 |
| Q4-D 5 | = the 74-B Q net (row "74-B 9 line to the right" above): pin 5 left to p7 x~1173 / p8 x~31, down to p7 y~914 / p8 y~923, left to the dot at p7 (427,923) | probable (faint stretch) | p8 (0,680,140,940) x5/3; p7 (1140,690,1220,930) x7/3 |

### Could not settle / not followed
- Nothing in my list is left uncertain. Not followed (outside the list): the
  Q74B continuation on p6 beyond the dot at p6 (1358,1030); the RAM-B1 12 row
  beyond p6 x~443 (it goes up, faint); the RAM-V /WE row's p7 part (on p6 it
  is at y~1343, while the trace names p7 y~1177 for it).

### Against the trace / netlist
- RAM-B1 12 (DATA OUT): the netlist guesses "C39?". It is on the DEC-V C / C37 /
  2.2k net (through the dot at p6 (924,1745)). C39 is DEC-V /G2A (MUX-ROW 3Y net).
- STL source = AND-a 8; SVA source = AND-b 11, and SVA also has BUF-VA 19, which
  the netlist lists as a separate EXT net.
- WE_V is driven by OR-g 3 (74-B Q OR /WR).
- OR-g 2 = /WR; Q4-D 5 = Q74B; MUX-ROW S = T74B; BUF-D /G1 = SEL_C; BUF-B /G2 = GND.
- RAM-C1 11 -> C34 (VA8) and RAM-C2 12 -> C21 (VA5): the trace got these only
  "by elimination". Now followed (faint, probable), and the result agrees.
