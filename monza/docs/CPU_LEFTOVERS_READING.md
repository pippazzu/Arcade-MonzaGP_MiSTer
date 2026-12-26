# Monza GP CPU & I/O board: the last scan-readable pins, and the board-only items (12 December 2026)

This follows `CPU_VIDEO_NT_READING.md`. A separate reading took the eight
CPU-board items that the Monza scan could still settle (pages 6-9). Its table is at the end, unchanged. The finding
that changes the bench most, RAM Address Enable, was checked again on the scan:

- p6 (950,950,1500,1200) x2 shows the dot at p6 (1359,1030), with a vertical
  up and the row on to the left corner at x~1017.
- p6 (600,1080,1060,1260) x2 shows the row from DP8350 pin 37 into that
  corner.

## What changed in `monza/board/netlist/sheet_cpu.net`

- **RAM Address Enable (DP8350 37) is on the Q74B net.** That net is 74-B 9,
  OR-g 1, Q4-D 5 and Q4-B 11. Q74B's run onto p6 ends at the dot p6
  (1359,1030). From there one wire goes up into Q4-B 11, and one goes left and
  down into DP8350 37. Probable: the p6/p7 seam is matched by bundle order.
  - The separate "driver not traced" port on pin 37 is gone.
  - The last `CPU_NT` port is gone. One `EXT:CPU_Q4` port stands for Q4-D 5
    and Q4-B 11, whose directions are unknown (U3).
  - So the DP8350 drives the screen-RAM address exactly in the display phase
    (74-B Q high). That is an observation about the drawn wiring, not the
    reason for the reading.
- **The RAM-V /WE row** is one row at p6 y~1343 / p7 y~1340, not at p7 y~1177
  as the trace says. It has dots on all six pin 10s and joins OR-g 3 (WE_V)
  at p6 (1315,1347). It goes on to **pad C27**; probable, because the p7/p8
  seam is matched by bundle order. On the Video & Test sheet, pad C27 is
  VT-2101 /WE (`sheet_vt.net`), so the two boards agree.
- **Pad C23** is on VD7 (the dot on LATCH-V 18). Clear.
- **LATCH-V D0** goes only to BUF-E 18, crossing the VD rows without dots.
  Clear. Both are inputs, so as drawn nothing drives the net; it keeps its
  `CPU_UNC` port. (16 December 2026: the program shows this net must be VD0,
  so a dot is missing. See CPU_IO_TRACE, "Evidence from the MAME driver".)
- **Confirmed with no change:**
  - DP8350 10 goes only to 74-B 13.
  - The T74B branch down from p7 x~704 is MUX-ROW S.
  - Pad C37 is DEC-V C / RAM-B1 DATA OUT.
  - Pad C39 is DEC-V /G2A / MUX-ROW 3Y (probable, seam).
- **U15 is not an anomaly.** Each connector C2 pad ends in a dot on its own
  row of the data-bus bundle. Pad 3's row (DB0) is the lowest, which is why
  the other pads cross it without dots.

`monza/tests/tb_board_cpu.v` now takes RAM Address Enable from 74-B Q (it was
a bench input) and checks pads C23 and C27. Two more bench choices are needed
because the display phase now always reads at the DP8350's address:

- When the DP8350 clears 74-B in the middle of a step, the reference does not
  follow it, and the data side of that step is not compared.
- The bench never drives the VD pads in the display phase, because what the
  screen RAMs select changes as the DP8350's address moves.

## The board-only items: Vega and MAME (12 December 2026)

No Monza board was at hand. Olympia's **Vega** schematic and MAME's Monza
skeleton driver were compared after the reading, never used as a source.

### Vega schematic

The PDF is `Olympia-Vega.pdf`: 10 pages, sha256
7888fe267ca6ebf5bddbfbe4a3f030355917b690e4effcc8604b0b04e6994fc1. It is not
in the repository.

A separate reading compared it with this board. Its full table is in
`monza/docs/VEGA_COMPARISON.md`. **Vega's CPU sheet (VEGA 3, PDF pages 6 and
5) is not the same board as Monza's CPU & I/O board.**

- **Shared building blocks:**
  - the 8035;
  - a 374 address latch;
  - a 74LS42;
  - a DP8350-type controller;
  - 2114 screen RAM;
  - a 374 -> 166 video serializer.
- **Different:**
  - the program ROMs are C3 2532 and C4 2716, not four 2708s. Checked by
    hand on vega p5 (1450,150,2900,1250) x1.5;
  - Vega has a further 40-pin part, C2, on the data bus near the audio
    output. Checked by hand on vega p2 (900,300,2200,1800) x1.2. Its type is
    not printed; the reading takes it for an AY-3-8910-type sound chip from
    its pins;
  - Vega has 8255-type parts;
  - Vega has no 2102s, no RAM character generator and no "1/4" parts;
  - the DP8350 is strapped differently.

Under the rule used here (a Vega reading counts only where both drawings agree
around it), Vega settles none of the open items.

### MAME's skeleton driver (`src/mame/olympia/monzagp.cpp`)

The copy compared is from mamedev/mame master, fetched 12 December 2026:
21,693 bytes, sha256
3a1d6886503c506657ffea3962e4bb1e8c45ca4d5249ff2752cc3dd90bf5afdc, by Tomasz
Slanina, BSD-3-Clause. It is not working, and no code was copied.

- **Agrees with the drawings:**
  - P10 low addresses the screen RAM with P2 and the low five address bits.
  - P12 low reaches the character side.
  - P14 low reads DIP 1-5 and three coin bits.
  - DP8350 pin 5 is tied to +5. Its comment says "pins 21/22 connected to
    XTAL, 3 to GND, 5 to +5", and p6 shows pin 5 to +5.
- **Differs from the drawings:**
  - It addresses the character side with P2 bits 0-6 and ignores A6/A7. The
    drawing takes A6 to the 74LS138's C and A7 to its G1 (BUF-125B).
  - Its header describes one PCB: "6x 2708", "4x 2114 (4e,7e,6f,7f)",
    "oscillator 10535", "position 2 is empty". The drawing has 8 2708s and
    8 2114s on this board.
- `vega.cpp` was not opened. Vega is a different board, so no open question
  led there.

### The seven items

| Item | Status |
|---|---|
| U1 program-ROM A6/A7 | Still open. Vega takes its ROMs' A6/A7 from the latch, but its ROMs are other types, so this says nothing about Monza. MAME maps the program linearly over 0000-0FFF: an emulator choice, not wiring. The 8035 program runs past 64-byte blocks (`CPU_PROGRAM_SOUND.md`), so a link is missing from the drawing. |
| U3 the "1/4" parts | Still open. Vega has discrete flip-flops and gates instead, and no pin correspondence could be made. MAME is silent. |
| U4 DP8350 crystal and mask | Still open. Vega marks its crystal "10,7 MHz" and prints no mask suffix; its series resistor and strapping differ. MAME's skeleton uses 10.92 MHz (the standard-mask value). Its PCB note says "oscillator 10535". The drawings don't show the frequency. |
| U6 CPU clock ratio | Still open. Vega divides the dot clock by 2 with a flip-flop; Monza draws a 74LS161. MAME's skeleton says 12 MHz / 4, with "???" in its own comment. The drawings don't settle it. |
| U7 74-A pin "7" | Still open. Vega's matching flip-flop is drawn without that pin. |
| U12 DEC-V Y4 | Still open. Vega has no RAM character generator. MAME is silent. |
| Two sound bytes, one latch | Still open. Vega's "A2 374" feeds its on-board sound part. "A2" is a grid position on Vega but a connector on Monza, so the match is a coincidence. MAME's P13-low path only logs. |

## Connector C pads C25, C26, C30, C31 and the DP8350 outputs (13 December 2026)

A further reading took the connector C pads whose names clash between the
boards. The logic board's sheets call C25 "CP DOT" and C31 a 74367 enable
(VT, V4), and C26 "CP ENDRIGA" and C30 "BLN VERT" (ROAD, U7). Those names
suggested DP8350 outputs. The CPU strips say otherwise:

- **C31, C25, C26, C30 are VA0, VA1, VA2, VA3, clear.** Each MUX-VA output
  (4, 7, 9, 12) runs straight down to its pad, with exactly two dots (the
  RAM-V and ROM-V address rows). The wires are dark, not faint, so the
  trace's "probable, faint" is raised to clear. The pad ends were checked by
  hand on p6 (1180,2150,1360,2400) x3 and the box end on p6
  (1150,600,1400,1100) x2.
- **No DP8350 output reaches a connector C pad directly.** Dot Rate Clock
  goes only to Q4-A 7 and CNT 2; /LVSR only to OR-f 4; Line Rate Clock
  only to AND3-a 4 and AND3-b 9/10; Vertical Blanking only to INV-10 11.
  Line Rate Clock and Vertical Blanking reach pads C44 and C45 only through
  AND3-a 6 and AND3-b 8.
- **So the clash is between the sheets**, and the CPU sheet cannot settle
  it. Either the logic board's pad numbers are not the CPU board's
  connector C numbers, or one drawing is wrong. VT V4 and ROAD U7 stay open.
- **"43" is printed twice:** on p8 at SEL_D (as the netlist has it), and on
  p7 at a supply pad joined to pad 28 and an open triangle (ground). The C3
  supply group (32, 19, 2, 1, 43, 28) is not modelled. "19" is also
  printed twice (p8 and a +5 pad on p7).
- C40 (SDA), C41 (MUX-ROW 2Y) and the unnumbered VD3 pad agree with the
  netlist.

### Reading: connector C pads (pages 6-8)


Read only from the scan (p6-p8, zoom-3 render, 1785 x 2526). Crops are `p<page> (l,t,r,b) xN`, where
N = output zoom / 3. Pixel work: the wires were followed column by column and row by row on the zoom-3 render
(threshold 200 on a background of about 236-240; a dot = a dark blob 5-8 px wide over several rows/columns), then
every dot, corner and crossing a verdict depends on was checked at x3-x5.
Pinouts used: 74LS157 (1 S, 4 1Y, 7 2Y, 9 3Y, 12 4Y; pin numbers as printed on the drawing), 2114 (5 A0, 6 A1,
7 A2, 4 A3, 13 I/O2), 2708 (8 A0, 7 A1, 6 A2, 5 A3), 74LS374 (8 = D3), DP8350 (2 VB, 13 LRC, 18 /LVSR, 23 DRC; National
connection diagram as cited in the trace). DP8350 pin rows read on the scan: label above its wire, right-hand group
6, 7, 8, 9, 23, 24, 18, 10 at p6 y about 846, 864, 882, 899, 918, 936, 954, 972, and 13, 4, 2 at y about 1096, 1113, 1128.

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| 1a. Pad **C30** | Pad vertical at p6 x 1259 (bottom), straight up, drifting with the scan's slant to x 1230 at y 666. It ends at the MUX-VA box edge in the lead to the right of the printed "12": **MUX-VA 12 (4Y) = VA3**. On the way: dot p6 (1254,1949), a row right to ROM-V1..V4 **pin 5**; dot p6 (1241,1281), a row right to RAM-V1..V6 **pin 4**. Everything else is a plain crossing. No gap (column profile unbroken, minimum about 70-190). | clear | p6 (1180,2150,1360,2400) x3; p6 (1080,540,1340,760) x3; p6 (1180,640,1340,960) x3; p6 (1180,950,1340,1260) x3; p6 (1200,1330,1330,1640) x3; p6 (1200,1630,1330,1940) x3; p6 (1190,1240,1350,1380) x4; p6 (1190,1900,1350,2040) x4 |
| 1b. Pad **C26** | Pad vertical at p6 x 1278, straight up to x 1250 at y 666: **MUX-VA 9 (3Y) = VA2** (lead right of "9"). Dots: (1274,1967), a row to ROM-V **pin 6**; (1261,1297), a row to RAM-V **pin 7**. No other dot, no gap. | clear | same as 1a |
| 1c. Pad **C25** | Pad vertical at p6 x 1295, straight up to x 1270 at y 666: **MUX-VA 7 (2Y) = VA1** (lead right of "7"). Dots: (1292,1983), a row to ROM-V **pin 7**; (1281,1310), a row to RAM-V **pin 6**. No other dot, no gap. | clear | same as 1a |
| 1d. Pad **C31** | Pad vertical at p6 x 1312, straight up to x 1287 at y 666: **MUX-VA 4 (1Y) = VA0** (lead right of "4"). Dots: (1307,2001), a row to ROM-V **pin 8**; (1297,1331), a row to RAM-V **pin 5**. It is lighter at y 1350-1352 (profile minimum 205-214 against a 238 background) but unbroken on the crop. | clear | same as 1a |
| 2. MUX-VA 4, 7, 9, 12 (VA0-VA3) | Each output lead *is* the pad wire of item 1: it runs down from the box straight to its own pad (4 to C31, 7 to C25, 9 to C26, 12 to C30). Between the box (y 666) and the pad it has exactly two dots. (a) The RAM row: it crosses the RAM-V1 and RAM-V2 pin-5/6/7/4 leads on p6 with dots (pin 5 = VA0, 6 = VA1, 7 = VA2, 4 = VA3, labels read at x4). On p7 it crosses RAM-V3..V5 with dots on the same leads and ends in corners down into RAM-V6 5/6/7/4. The verticals that come down from above end in dots on the VA4-VA9 rows only, not on these four. (b) The ROM row: dots on ROM-V1 pin 8/7/6/5 (labels read at x3) and ROM-V2, then on p7 ROM-V3, ending in corners up into ROM-V4 8/7/6/5. No other branch, and no other connector C pad, on any of the four. | clear for the pad and the RAM-V1/V2 and ROM-V1 pins; probable for the rows' continuation onto p7 (p6/p7 seam, matched by bundle order: the four rows plus the /WE row keep their order, p6 y 1273/1292/1307/1325/1340 at the edge to p7 y 1277/1296/1311/1328/1344) | p6 (1340,1180,1440,1370) x4; p6 (1230,1250,1600,1400) x2; p7 (300,1230,1000,1350) x1.5; p7 (950,1230,1200,1350) x2; p7 (1080,1220,1360,1375) x2.5; p6 (1230,1890,1785,2030) x1.33; p6 (1340,1770,1470,2015) x3; p7 (520,1770,1020,2040) x1.33 |
| 3a. Pad **C40** (p6, C1 group, label "40" read at x4) | Pad vertical at p6 x 1139, up. Dot at (1139,2181): a row from the left, which goes left to a corner at (898,2183) and up a vertical (x 898 to 885) to the dot at **(887,1411)** on the **RAM-C1 13** row. That row goes on right into **DEC-V 1** (the 74LS138, label "1" above its wire). The vertical goes on up to a corner at (874,742), then right along y 742 to 730 to a corner at x 1471 and up into **BUF-VA 15** (lead right of "15"). Above the dot, the pad vertical turns right at a corner at (1139,2145) along y about 2145 into **BUF-B 5**. All other crossings are plain. | clear | p6 (1050,2290,1200,2370) x4; p6 (1060,2110,1200,2210) x4; p6 (1300,2090,1440,2180) x3; p6 (850,2120,980,2220) x3; p6 (560,1330,960,1460) x1.5; p6 (900,1330,1080,1470) x2; p6 (820,690,960,790) x3; p6 (1380,650,1620,780) x2 |
| 3b. Pad **C41** (p8) | Pad vertical at p8 x 765, up to a corner at (769,1207), with no dot. Then left along y about 1205, with no dot: it crosses SHIFT-V 7 and 15 plainly, at p8 (255-282,1204). It reaches a corner at (246,1204), goes up to a corner at (246,1028), then left along y 1026 to a corner at (64,1026), up to y 905, then right into **MUX-ROW 7 (2Y)** (label "7" read). | clear | p8 (660,2270,800,2360) x4; p8 (640,1150,800,1260) x3; p8 (180,1150,300,1240) x4; p8 (150,980,300,1060) x4; p8 (0,800,260,1080) x2 |
| 3c. Pad **C43**, p8 (C4 group: "16 43" read at x4) | Pad vertical at p8 x 680, up. Dot at **(682,1397)** on the **AND-a 10** row (74LS08, inputs 9, 10 to output 8). It goes on up to a corner at (684,962), then left along y 962 into **OR-d 6** (the OR printed 4, 5 to 6). It crosses the x 652 and 668 verticals plainly. No other dot, no gap. | clear | p8 (660,2270,800,2360) x4; p8 (380,900,800,1450) x1; p8 (480,900,700,1000) x2.5; p8 (620,1360,720,1440) x4; p8 (480,1330,720,1460) x2 |
| 3d. Pad **"43"**, p7 (C3 group: "32 19 2 1 43 28" read at x3) | A second pad printed "43". Pads 43 and 28 are joined by a dot at p7 (~762,2272). The vertical goes up to a corner at (761,2026), then right to an **open triangle (ground)**. Beside it: 19 + 32 join (dot) to "+5"; 2 to "+12"; 1 to "-5". So the number 43 is printed twice: GND on p7, OR-d 6 / AND-a 10 on p8. | clear (as drawn: the number appears twice) | p7 (200,2150,900,2420) x1; p7 (690,2050,830,2330) x3; p7 (700,1990,900,2190) x2.5; p7 (540,2180,720,2330) x3 |
| 3e. **Unnumbered pad** (p8, 4th of C4: "10 17 12 _ 15 19 24 23 27"; up-arrow, no number printed, x4) | Pad vertical at p8 x 546, up to a corner at (547,1522). That is the 4th row of the VD staircase (rows 1467/1483/1503/1522/1538/1555/1573/1592 turn down at x 496/514/530/547/563/578/596/614). The row runs left to the dot at **(319,1522) on LATCH-V 8 (D3)**. It goes on left: dot at (214,1522) on a vertical down (towards BUF-E, not followed), then on left past RAM-V6 (whose dots are on rows 1539-1593) towards p7 (not followed). So it is the **VD3** row. | clear (pad to LATCH-V 8) | p8 (470,2250,590,2370) x4; p8 (200,1440,620,1620) x1.67; p8 (300,1490,600,1560) x3; p8 (0,1400,300,1660) x1.33 |
| 4a. DP8350 **23 (Dot Rate Clock)** | Row right from pin 23 (p6 y 918, to y 903 at x 1638), no dot, to a corner at (1637,902). Then up x 1637: crosses the /LVSR row at y 730 plainly, then the dot at **(1636,709)**, then on up into **Q4-A 7**. From the dot a row goes right along y 709 to 707 to the p6 edge. The dot is seen again on p7 at (252,712), so the seam matches. On p7 it runs to a corner at (670,708), up to (670,657), then right along y 657 to a corner at x 1005 and down into **74LS161 (CNT) 2**. No dot anywhere else, **no connector C pad**. | clear | p6 (640,680,1100,1220) x1.33; p6 (1480,600,1785,1000) x1.33; p6 (1590,680,1680,920) x2; p7 (220,560,760,800) x1.2; p7 (600,540,1250,980) x1; p7 (620,630,1020,720) x2 |
| 4b. DP8350 **18 (/LVSR)** | Row right from pin 18 (p6 y 955, to 938 at x 1605), no dot, to a corner at (1605,938). Then up x 1605 to a corner at (1605,729), then right along y 729 to the p6 edge with no dot. On p7 it is row y 734, the middle of the three rows 712/734/747 (p6 edge 707/730/745). It runs right into **OR-f 4** (74LS32, inputs 4, 5 to output 6). **No connector C pad.** | probable (p6/p7 seam, matched by bundle order) | p6 (1480,600,1785,1000) x1.33; p6 (1590,680,1680,920) x2; p7 (220,700,600,790) x2 |
| 4c. DP8350 **13 (Line Rate Clock)** | Row right from pin 13 (p6 y 1097, to y 1080 at the edge), no dot on p6. It is the 2nd of the five rows 1066/1080/1098/1115/1136 (p7 1069/1082/1101/1117/1138). On p7 it runs, with no dot, to a corner at (1476,1070), down to y 1085, then right to the dot at p7 (1640,1085) = p8 (498,1096). From there it goes into the **AND3-a middle input (4)**, and down x 498 to the dot on **AND3-b 9/10**. There is a clear gap at p8 y 1172-1181 (profile 196-230) above the AND3-b 11 dot, so it is **not** joined to 11. It reaches **no connector C pad directly**. Only through the gates: AND3-a 6 dots onto the C44 vertical at p8 (753,1102), and AND3-b 8 onto the C45 vertical at (736,1172). | clear on each page; the p6/p7 step is by bundle order (probable), the p7/p8 dot is seen on both pages | p6 (640,680,1100,1220) x1.33; p7 (1100,1040,1785,1260) x1; p8 (380,1040,620,1220) x2; p8 (470,1140,530,1200) x5; p8 (600,960,800,1400) x1.5 |
| 4d. DP8350 **2 (Vertical Blanking)** | Row right from pin 2 (p6 y 1128, to y 1114 at the edge), no dot. It is the 4th row of the five (p7 y 1117). On p7 it runs, with no dot, to x 1140, steps down to y 1122, then right into **INV-10 11** (74LS04). INV-10 10 goes into AND3-a. **No connector C pad** (only the gate output C44, through INV-10 and AND3-a). | probable (p6/p7 seam by bundle order); clear on each page | p6 (640,680,1100,1220) x1.33; p7 (1100,1040,1785,1260) x1; p7 (1090,1085,1260,1140) x3 |

#### Could not settle / not followed
- Nothing on the listed items stays open.
- Not followed (outside the list): the VD3 row beyond p8 x 214 (the vertical down from the dot at (214,1522), and the row's
  continuation onto p7); where the verticals above the C44/C45 dots go (p8 x 753 up to y about 800, x 736 up to y about 840;
  probably the 680-ohm resistors to connector B); the AND3-b 11 / VSYNC route.

#### Against the trace / netlist / other sheets
- **C25, C26, C30, C31 are VA1, VA2, VA3, VA0 on the CPU strips**, exactly as the netlist has them. The wires are not faint:
  dark, unbroken verticals with no corner between the MUX-VA box and the pad. The trace's "probable" can be raised to clear.
- So the logic-board sheets' names for these pads (VT: C25 "CP DOT", C31 a 74367 enable; ROAD: C26 "CP ENDRIGA",
  C30 "BLN VERT") **do not match the CPU sheet**. On the CPU strips none of the DP8350 outputs (Dot Rate Clock, Line Rate
  Clock, Vertical Blanking, /LVSR) reaches any connector C pad. Line Rate Clock and Vertical Blanking reach C44 and C45
  only through AND3-a and AND3-b. The conflict lies between the sheets (pad numbering or labelling on one side). The CPU
  sheet does not resolve it.
- **The number "43" is printed twice:** on p7 (C3 group, GND, joined to 28) and on p8 (C4 group, OR-d 6 and AND-a 10).
  The netlist's SEL_D / BOARD:C43 is right for the p8 pad. The netlist has no ground pad 43/28 (the C3 supply group
  32, 19, 2, 1, 43, 28 is not in it).
- C40 = RAM-C1 13 / DEC-V 1 / BUF-B 5 / BUF-VA 15, C41 = MUX-ROW 7 and the unnumbered pad = VD3 (LATCH-V 8 row)
  all agree with the netlist (SDA, `ICMUXROW.7 BOARD:C41`, VD3 / BOARD:C_NN).
- Minor: the trace gives DP8350 23 and 18 as "right y≈709" and "right y≈729". Those are the rows after the risers at
  p6 x 1637 and 1605. The pins themselves leave at y 918 and 955. The connections are as the trace and netlist have them
  (DRC: Q4-A 7, CNT 2; /LVSR: OR-f 4).
- On p8 the pad after 15 reads "19" (as does the leftovers reading), not "14". "19" is also printed on p7 as a +5 pad,
  so it is another doubled number (outside this list).


## Reading: the eight CPU-board items (pages 6-9)

### Monza CPU & I/O board: open pins read on the scan (2026-12-12)

Source: the scan, pages 6-8 only (zoom-3 pixel boxes). Method: crops,
column/row intensity profiles, a pixel line follower, a filled-dot finder and
straight-segment checks. Every dot finder hit near a path was looked at on a crop; hits on
printed digits are excluded below.

Pin numbers: read as printed on the drawing (labels sit above or left of their
wire). Functions from the trace's pinout table: DP8350 10 = /Clear Line Counter,
37 = RAM Address Enable; 74LS157 1 = S, 9 = 3Y; 74LS138 3 = C, 4 = /G2A;
74LS374 3 = D0, 18 = D7; 2114 10 = /WE; 2102 12 = DATA OUT.

Seams: p6 to p7 at about p6 x = p7 x + 1376, y -6 to -8. p7 to p8 at about
p7 x = p8 x + 1140, y +10. Each seam match below uses row order in the bundle
or a dot seen on both pages, not coordinates alone.

| Pin(s) | Where the wire goes (route, ends at chip.pin / pad / other wire) | Verdict | Crops |
|---|---|---|---|
| 1. Q74B (74-B 9), run down and left | From 74-B 9, the vertical at p7 x~427 runs down past the OR-g 1 and Q4-D 5 dots to a corner at p7 y~1027. It then runs left along p7 y~1026-1036 to the p7 edge without a break or dot. That row is the 7th of the bundle at the edge: p7 rows 967/986/1002/1022/1036/1055 = p6 960/979/995/1015/1028/1048, same spacing. On p6 it reaches the dot at **p6 (1359,1030)**. From that dot: (a) a vertical goes UP at x~1358 to a corner at y~801, then right along y~801 into **Q4-B 11**. The row crosses the BUF-VA output verticals with no dots. (b) The row goes on LEFT along p6 y~1030-1035 to a corner at (1017,1036), down x~1017 to y~1165 (light but unbroken at y 1111-1130), then left along y~1165-1168 into **DP8350 pin 37** (label "37" read, p6 x~743). No other dot on the run. | probable (only the p6/p7 seam, matched by row order; each page's part is clear) | p7 (0,840,500,1100) x5; p7 (270,860,480,1045) profiles; p6 (1000,900,1785,1400) x2.4; p6 (1310,980,1420,1080) x12; p6 (1000,560,1400,1060) x4; p6 (1000,990,1380,1060) x7.5; p6 (900,1020,1120,1300) x6; p6 (985,1080,1050,1145) x15; p6 (650,1080,830,1215) x9; p6 (1330,600,1560,1040) x4; p6 (1340,780,1520,820) x9 |
| 2. RAM-V1..V6 pin 10 (/WE) | All six pin-10 leads end in dots on one row. On p6 it runs along y~1340-1347: dots RAM-V1 10 (1512,1344) and RAM-V2 10 (1758,1340). The RAM-V2 10 dot is also seen on p7 at (380,1343), which matches the seam. On p7 the row runs along y~1336-1344: dots RAM-V3 10 (622,1340), V4 10 (855,1342), V5 10 (1090,1337), V6 10 (1325,1336). The row has no gap except one faint pixel. **Not at p7 y~1177** as the trace says. Source: at the left end, the dot at **p6 (1315,1347)** joins the vertical at p6 x~1308-1325. That vertical goes up to a corner at (1308,980), right along y~980-972 to x~1676, then up into **OR-g 3** (the 74LS32 output labelled 3). The same vertical goes on down to the RAM-C/RAM-B write row, as the 2026-12-11 reading has it. No dot on that vertical between y 980 and 1347. At the right end the row does **not** stop at RAM-V6. It goes on right along p7 y~1335 past LATCH-V (no dots) to a corner at p7 (1774,1336), then down. On p8 it is the 3rd row of the group above the 374 (p8 y~1346), with a corner at p8 (634,1346). It runs down x~634 to 624, plain crossings at the AND-gate 9 row, the VD rows and the DB rows, no dots, to **pad C27**. Pad order from the verticals at p8 y 1650-2050: 563 = 15, 579 = 19, 596 = 24, 614 = 23, 632 = 27. | clear for the six pins and OR-g 3; probable for the extension to C27 (p7/p8 seam matched by row order) | p6 (1280,1150,1785,1460) x3; p6 (1700,1300,1785,1380) x12; p6 (1270,1300,1360,1390) x12; p6 (1270,950,1360,1010) x12; p6 (1480,860,1785,990) x6; p6 (1240,1960,1380,2100) x5; p7 (0,1130,1400,1450) x2; p7 (0,1305,420,1375) x6; p7 (1050,1300,1420,1375) x6; p7 (1300,1290,1420,1370) x12; p7 (1400,1300,1785,1370) x6; p7 (1600,1300,1785,1480) x8; p7 (1500,1290,1785,1400) x6; p8 (350,1270,700,1400) x4; p8 (590,1320,700,1400) x10; p8 (580,1440,690,1640) x6; p8 (580,2080,690,2300) x6; p8 (560,2150,680,2400) x7 |
| 3. LATCH-V D0 (pin 3) | The pin-3 lead is the leftmost lower lead (label "3" left of it), at p8 x~264-266. It runs straight down. It crosses the VD0..VD7 rows (p8 y 1467-1594) and two more rows (y~1594, 1608) with no dot. The dots on those rows are on leads 4, 7, 8, 13, 14, 17, 18. It ends at the top of the 81LS95 below (BUF-E), in the lead to the right of the label "18": **BUF-E 18**. It reaches no VD row, no ROM-V and no pad. | clear | p8 (220,1420,420,1610) x5; p8 (200,1590,330,1760) x7; p8 (150,1640,450,1830) x5 |
| 4. DP8350 pin 10 (/Clear Line Counter) | The 8th row of the right-hand group, in label order 6,7,8,9,23,24,18,10: p6 y~970 at x 900. It runs right (y 970 to 956) to a corner at p6 x~1582, up x~1582 to y~832, then right along y~832 into **74-B 13**. The 74-B box edge and the "13" label are visible on p6 itself at x~1772, so there is no seam. No dot anywhere on the run. The corner at (1582,956) does not go on right or down. The row y~832 starts at the corner and does not touch the Q4-B box (gap at x 1568-1580). | clear | p6 (660,800,1000,1100) x4.5; p6 (735,925,830,990) x12; p6 (1480,860,1785,990) x6; p6 (1480,780,1785,880) x6; p6 (1690,780,1785,880) x9; p7 (300,780,480,880) x6 |
| 5a. Pad C23 | p8 vertical x~612-614 up to a corner at y~1594. That is the lowest (8th) row of the VD staircase: rows 1468, 1486, 1504, 1525, 1540, 1558, 1573, 1594 turn down at x 497, 515, 532, 548, 565, 581, 598, 614 into pads 10, 17, 12, unnumbered, 15, 19, 24, 23. Row y~1594 runs left with no gap to the dot at p8 (386,1593) on **LATCH-V 18** (D7), the VD7 row. | clear | p8 (440,1450,700,1630) x5; p8 (220,1420,420,1610) x5; p8 (440,2200,800,2400) x5 |
| 5b. Pad C27 | = the RAM-V /WE row of item 2 (WE_V, OR-g 3). | probable (p7/p8 seam) | as item 2 |
| 5c. Pad C37 | Up x~1104 to y~2147, left to x~929, then up a slanted vertical (x 929 to 918). Plain crossings, except dots at **p6 (923,1746)** and **p6 (920,1512)**. It ends at a corner at (918,1373) into **DEC-V 3 (C)**. The dot at 1512: a row right to the upper 2.2k resistor (no value printed on it; the lower one is "2.2K") and on to +5. The dot at 1746: a row left along y~1748 to a corner at p6 x~651, down to the dot at **p6 (651,1785)** on the **RAM-B1 12 (DATA OUT)** row. That row also runs on left to p6 x~446 and turns up (faint). I did not follow its upper end. The dot at p6 (936,1551) is on the neighbouring x~935 vertical (lower 2.2k), not on this one. | clear (C37 = DEC-V 3 + pull-up + RAM-B1 12) | p6 (880,2080,1380,2400) x3; p6 (880,1180,1080,1500) x4; p6 (870,1340,990,1560) x5; p6 (900,1480,1120,1600) x4; p6 (860,1540,1000,1830) x4; p6 (600,1720,800,1830) x6; p6 (380,1700,680,1820) x4 |
| 5d. Pad C39 | Up x~1070 to y~2112, left to x~962, then up a slanted vertical (x 963 to 953, profiles: unbroken). Plain crossings: the dot at p6 (944,1992) is on the x~944 vertical. It reaches the dot at **p6 (953,1303)** on **DEC-V 4 (/G2A)**. From the dot it goes up to y~1214, right to x~1034, up to a corner at (1034,1021), then right along p6 y~1021 to 1012 to the p6 edge. The Q74B row (y 1030) and the dot at (1359,1030) are a separate row, about 12 px lower. On p7 it is the row at x14 y~1022 (bundle order as in item 1). It runs right along p7 y~1022 to 1002 (one faint pixel at x 729-730, mean 143 in a 10-row band), to a corner at p7 (1139,1002). From there it goes up x~1139 to y~862, then right into **MUX-ROW 9 (3Y)**. No dot on the p7 part. | probable (p6/p7 seam by row order) | p6 (880,2080,1380,2400) x3; p6 (900,1960,1000,2030) x8; p6 (880,1180,1080,1500) x4; p6 (990,990,1080,1230) x6; p7 (1040,900,1320,1060) x5; p7 (1040,780,1320,920) x5 |
| 6. U15: pad C2-3 dot | Pads 3, 4, 5, 6, 7, 8, 9, 11 each go up to their own row of the DB bundle and end there in a dot, in a staircase. Pad 3 has the lowest row (p7 y~2243), so no other row lies below its dot. Pads 4-11 cross that row plainly on their way to higher rows. The dot at **p7 (300,2244)** is that ordinary T. The row runs left into **BUF-B 18** (label "18", p7 y~2247). It runs right with dots on **BUF-D 18** (p7 (1184,2234)) and **BUF-E 17** (p7 (1415,2230)). That BUF-E dot is also seen on p8 at (270,2243), which matches the seam. On p8 it runs on along y~2239 to a corner at x~847, then up x 847 to 857, with no dots, to **LATCH-ADR 3 (D0)**. Just below that chip there is a dot at p8 (855,841) on this lead, with a row going right along p8 y~841 (towards the CPU/ROM data bus; not followed). This is DB0, as the netlist has it. | clear | p7 (200,2050,560,2400) x3; p7 (270,2150,440,2300) x6; p7 (40,2040,220,2300) x4.5; p7 (1030,1790,1490,2260) x2.4; p7 (1040,1730,1490,1840) x4; p8 (0,2060,1000,2290) x1.8; p8 (820,700,1060,840) x5; p8 (800,810,1000,880) x6 |
| 7. DP8350 37 (RAM Address Enable) | The same wire as item 1, read from the other end. Pin 37 goes right along p6 y~1165, up x~1017, right along y~1036 to 1030 to the dot at p6 (1359,1030). There it meets the vertical up to **Q4-B 11** and the row right into p7, which goes up into **74-B 9 (Q)**. The p7 vertical also carries the OR-g 1 and Q4-D 5 dots. Of those pins, only 74-B 9 is a known output (74LS74 Q). Q4-B's pin direction is unknown (U3). | probable (p6/p7 seam, as item 1) | as item 1 |
| 8. T74B, branch down at p7 x~704 | The dot at p7 (703,867) on the 74-B 8/12 row. From it a vertical goes down x~704 to a corner at y~937, then right along p7 y~936 to 931, unbroken (row profile x 705-1238 at thr 215) and with no dots. It crosses the x~1140 and x~1205 verticals plainly and ends in **MUX-ROW 1 (S)**. The x~686 vertical beside it turns the other way at its corner and is a separate wire. | clear | p7 (640,820,800,980) x9; p7 (1080,880,1320,990) x6 |

### Disagreements with the trace / netlist

- **Q74B, CRTC 37, Q4-B 11 are one net.** The netlist has `net - EXT:CPU_Q4 ICCRTC.37`
  ("driver not traced") separate from Q74B. On the scan, CRTC 37 and Q4-B 11 join
  Q74B at the dot at p6 (1359,1030). The trace's pin-37 route (x~1017, y~1036,
  dot at x~1359, Q4-B 11) is right. It just stopped at p7.
- **RAM-V /WE row:** on p7 it is at y~1336-1344 (the same row as p6 y~1343),
  not at y~1177. All six pin 10s are on it, and it is joined to OR-g 3 (WE_V) as the
  netlist has it. It also continues to **pad C27**, which the netlist does not have
  on WE_V. The trace lists C27 as "not followed".
- C23 = VD7 (LATCH-V 18 row): agrees with the trace's "expected VD7".
- C37 = DEC-V 3 / 2.2k / RAM-B1 12 and C39 = DEC-V 4 / MUX-ROW 9 agree with the
  netlist's CV and G2A_V nets. The RAM-B1 12 row's far-left upper end was not followed,
  so BUF-125B 8 in the netlist's CV net was not checked here.
- U15: the pad-3 dot is a normal T onto the DB0 row, as on every other C2 pad.
  Nothing anomalous.

### Could not settle / not followed

- The RAM-B1 12 row beyond p6 x~446, where it turns up (faint). It was outside the list.
- The p8 row y~841 from the LATCH-ADR 3 dot (DB0 bus), not followed to its end.
