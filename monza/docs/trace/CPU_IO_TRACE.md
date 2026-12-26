# Monza GP — C.P.U. & I/O board trace

Source: Olympia, **MONZA G.P., "C.P.U. & I.O. BOARD — SHEET 1 OF 1"**,
drawn 25.VII.80, project "BB". `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), **PDF pages 6, 7, 8 and 9**. The sheet is one
large drawing scanned in four overlapping strips, left to right.

**Status: transcription, 5 November 2026, two passes.** The CPU core,
program memory, CPU-side I/O (pages 8–9) and the connectors are traced pin
by pin. Connector C is now traced pad by pad. On the video side, the DP8350
strapping and outputs, the screen RAM and its data bus, the
character-generator address and selects, and the 74LS138 are traced. Several
timing parts (the "1/4" boxes, the 74LS74 dividers, BUF-D/E) are only partly
traced; the gaps are listed. Every row has a confidence;
rows marked **uncertain** or **not traced** must not be used as facts. The
anomalies that most need a second look are in [Unresolved](#unresolved).

Only the schematic was used, plus standard datasheet pinouts of the parts
(8035, 2708, 2114, 2102, 74LS-series, 81LS95, 7407). No emulator, other core,
footage or memory of the game was used. Manual page 5 was read only to name
the DIP switches.

**Revision, 5 November 2026 (second pass).** The DP8350, 81LS95, 2102A and
2708 pinouts below come from the datasheets listed here, not from memory. The
second pass also adds the screen-RAM and character-generator wiring, the
74LS138 outputs, connector C pad by pad, and a re-check of the ROM A6/A7
anomaly (U1).

**Correction, 6 November 2026.** A second and a third reading
agree against this trace on four
points, which are corrected below. Each corrected row is marked with that date.
- **D1:** /INT is driven by DP8350 **pin 4 (Vertical Sync)**, not pin 13.
  AND3-b pin 11 is a separate net from pins 9/10. Node N-INT was two nets,
  and the CPU gets one interrupt a frame, not one a line. U5 is settled.
- **D2:** SHIFT-V CLK (7) comes from **Q4-A pin 16**. The MUX-ROW 2Y / C41
  line crosses pins 7 and 15 without dots. U14 is settled.
- **D3:** SHIFT-V SH/LD (15) comes from **OR-f pin 6** (OR-f 4 ← DP8350 18).
- **D4:** ALE does not reach Q4-A 16. Its row turns down at p7 x≈740 and goes
  to **Q4-C pin 2** (probable).

**Correction, 7 November 2026.** The video-out and
timing wires still open were read. Each changed
row is marked with that date.
- **AND3-a's third input** is **INV-10 pin 10**, and INV-10's input (11) is
  **DP8350 pin 2, Vertical Blanking**. The text video is /QH AND Line Rate
  Clock AND NOT Vertical Blanking. Clear.
- **AND3-a 6 → 680 Ω → B 2 and → C 44; AND3-b 8 → 680 Ω → B 2 and → C 45**:
  now clear (were probable).
- **BUF-VA /G1 is ground** (it joins MUX-VA /G at a dot under an open
  triangle). It is not ALE. Clear.
- The line from the left into the D3 junction is 74-A's pin "7" wire only;
  OR-f 6 is the only gate output on the SH/LD net. Q4-A 8 ← 74-A 5 and
  Q4-C 1, 3 and 19 are confirmed as the trace has them. The trace's extra
  branch "74-A 5 … also left on p6 y≈567" was not found and is now marked
  uncertain.

### Datasheets used

| Part | Source | Pages |
|---|---|---|
| DP8350 | National Semiconductor, *DP8350 Series CRT Controllers*, in the 1986 National Interface Databook, section 4: <http://bitsavers.trailing-edge.com/components/national/_dataBooks/1986_National_Interface_Databook.pdf> | book pp. 4-8 to 4-15 (PDF pages 477–484); connection diagram on 4-8 |
| 81LS95 | Fairchild, *DM81LS95A • DM81LS96A • DM81LS97A 3-STATE Octal Buffer*, DS006435 (1991, rev. 1999), the second-source sheet of National's part: <https://datasheet.chipsmall.com/DM81LS96AN/516162.pdf> | connection diagram, p. 1 |
| 2102A | Intel, *2102A 1K × 1 Bit Static RAM*, 1978 Intel Component Data Catalog: <http://bitsavers.trailing-edge.com/components/intel/_dataBooks/1978_Intel_Component_Data_Catalog.pdf> | p. 3-30 (PDF page 62) |
| 2708 | Intel, *2708/8708 8K and 4K UV Erasable PROM*, same catalog | p. 4-38 (PDF page 230) |
| 2114, 8035, 74LS-series, 7407 | standard pinouts (2114: same catalog PDF p. 126; 8035: PDF pp. 394–395) | |

## Reading conventions

- **Render:** PyMuPDF, zoom 3, upright: each page is 1785 × 2526 px. Every
  crop is `p<page> (left, top, right, bottom)` in pixels of that render.
  To repeat a crop:
  `fitz.open(pdf)[page-1].get_pixmap(matrix=fitz.Matrix(3,3), clip=fitz.Rect(l/3, t/3, r/3, b/3))`
  (use a larger matrix with the same clip to magnify).
- **Overlap between strips** (measured by image registration; the scans are
  slightly rotated, so take these as ±5 px):
  - p7 (x, y) = p6 (x + 1376, y − 6)
  - p8 (x, y) = p7 (x + 1138, y − 8 … −12)
  - p9 (x, y) ≈ p8 (x + 1560, y + 23 at the top, + 17 lower down). The p9
    scan is at a slightly larger scale than p8.
  A wire leaving one strip at its edge was matched to the next strip by its
  row order in the bundle, not by coordinate alone.
- **No IC designators are printed** on this sheet. The names in the
  [IC list](#ic-list) are this trace's own, by type and position. Later Monza
  traces should use them (see [Conventions](#conventions-for-later-monza-traces)).
- `/NAME` = overbar or active low. A drawn dot is a junction; a crossing
  without a dot is not. **Pin numbers are written to the left of (or above)
  the wire they belong to**, in a box between the wires; this was checked on
  every 2708 and 2114 (p9 (40,560,300,820)).
- **Ground symbol:** an open triangle (drawn pointing in any direction). "+5",
  "+12", "−5", "−12" are labelled open circles.
- Labels are Italian. Translations: CONNETTORE = connector; CONTATORI =
  counters (coin meters); GETTONI = tokens/coins (coin mechanisms); BF
  (bassa frequenza) = audio; OUT VIDEO = video out; SELECTOR (English on the
  drawing) = the 8-way DIP switch.
- Confidence: **clear** = legible and followed on the scan; **probable** =
  followed, but one step depends on a faint wire, a strip seam or a crowded
  bundle; **uncertain** = see Unresolved; **not traced** = not attempted.
- Some wires on pages 6–7 (the DP8350 address bundle, the 74LS125 outputs)
  are drawn very faint: about 225 on a 236 background, at the limit of the
  scan.

## IC list

Pages and boxes are on the zoom-3 render. "Type" is as printed on the drawing.

| Name | Type (printed) | Page, box | Role (as far as the wiring shows) |
|---|---|---|---|
| CPU | 8035 | p8 (1350,1117,1416,1713) | Main CPU (MCS-48, external program memory) |
| LATCH-ADR | 74LS374 | p8 (841,735,1042,803) | Address latch A0–A7 |
| ROM0 | 2708 | p8 (1351,732,1579,802) | Program ROM, 000–3FF |
| ROM1 | 2708 | p8 (1614,735,…) = p9 (54,716,281,783) | Program ROM, 400–7FF |
| ROM2 | 2708 | p9 (318,716,548,783) | Program ROM, 800–BFF |
| ROM3 | 2708 | p9 (583,718,792,785) | Program ROM, C00–FFF |
| DEC-ROM | 74LS42 | p9 (857,399,926,540) | Program-ROM select |
| INV-ALE | 74LS04 section 9→8 | p8 (985,1035,1030,1095) | ALE inverter for LATCH-ADR |
| INV-CLK | 74LS04 section 13→12 | p8 (1125,1310,1165,1370) | Drives CPU XTAL1 |
| INV-10 | 74LS04 section 11→10 | p7 (1200,1090,1290,1140) = p8 (60,1100,150,1150) | Inverts CRTC 2 (Vertical Blanking) into AND3-a's third input (2026-11-07) |
| INV-VID | 74LS04 section 1→2 | p8 (270,1090,330,1190) | Inverts 74LS166 QH |
| BUF-A1 | 81LS95 | p9 (994,786,1061,1032) | Reads connector A1 (8 inputs) |
| LATCH-A2 | 74LS374 | p9 (992,1067,1059,1278) | Drives connector A2 (8 outputs) |
| BUF-SW | 81LS95 | p9 (987,1453,1058,1666) | Reads DIP 1–5 and three coin latches |
| SW1 | "SELECTOR" (8-way DIP) | p9 (1264,1420,1333,1600) | DIP switches 1–8 |
| DRV-MTR | 7407 | p9 (1402,1561,1471,1703) | Coin-meter drivers |
| FF-C1, FF-C2 | ½ 74LS74 (pins 1–6) ×2 | p9 (1158,1773,1225,1876), (1159,2084,1224,2183) | Coin latches |
| FF-C3 | ½ 74LS74 (pins 8–13) | p9 (1159,1913,1224,2018) | Coin latch |
| OR-A2 | OR gate 12,13→11 (type not printed; 7432 numbering) | p9 (781,1017,858,1072) | LATCH-A2 clock |
| OR-a … OR-e | 74LS32 sections (9,10→8; 12,13→11; 1,2→3; 4,5→6; 9,10→8) | p8 (440,690,560,1010) = p7 (1580,700,1700,1020) | Port-1 selects |
| AND-a, AND-b | 74LS08 sections 9,10→8 and 12,13→11 | p8 (480,1330,620,1480) | Combine the selects |
| AND3-a, AND3-b | 74LS11 sections (3,4,5→6) and (9,10,11→8) | p8 (500,1070,590,1200) | Video and sync out |
| Q4-A … Q4-D | unlabelled boxes marked "1/4" | p6/p7, see their tables | **Type not printed** (see U3) |
| MUX-ROW | 74LS157 | p8 (98,834,164,1012) = p7 (1235,826,1300,1003) | Port-1 bits or 0 → decoder |
| 74-A | ½ 74LS74 (pins 2,3,5,6 + "7") | p7 (391,572,463,642) | Divider (toggle) |
| 74-B | ½ 74LS74 (pins 8,9,11,12,13) | p7 (392,745,462,869) | Divider (toggle) |
| 74-C | ½ 74LS74 (pins 8,11,12) | p7 (800,690,869,795) | Divider (toggle) |
| OR-f | 74LS32 section 4,5→6 | p7 (480,700,560,760) | Timing logic |
| OR-g | 74LS32 section 1,2→3 | p7 (280,880,360,940) = p6 (1700,896,1771,957) | Timing logic |
| CNT | 74LS161 | p7 (968,689,1139,759) | Divider for the CPU clock |
| CRTC | 8350 (National DP8350) | p6 (674,814,743,1204) | CRT controller |
| RAM-C1, RAM-C2 | 2114 | p6 (679,1275,750,1486), (683,1521,751,1732) | Screen RAM (1K × 8) on the CRTC address bus; data = SD0–SD7 |
| RAM-B1, RAM-B2 | 2102 | p6 (685,1760,754,1994), (688,2010,756,2225) | 1-bit RAMs on the CRTC address bus |
| DEC-V | 74LS138 | p6 (991,1268,1059,1479) | Video-side decoder |
| BUF-TL | 81LS95 | p6 (426,608,631,678) | CPU address → CRTC address bus |
| BUF-125A | ½ 74LS125 (1–6) | p6 (670,603,735,672) | Tri-state buffers |
| BUF-125B | ½ 74LS125 (8–13) | p6 (1011,596,1076,667) | Buffers latched A6, A7 |
| MUX-VA | 74LS157 | p6 (1114,594,1319,666) | Video address VA0–VA3: CPU A0–A3 or CRTC |
| BUF-VA | 81LS95 | p6 (1356,589,1564,661) | CPU A4, A8, A9, P22–P26 → SD/VA lines |
| RAM-V1 … RAM-V6 | 2114 ×6 | p6 (1336,1366,1544,1436), p6 (1576,1366,…); p7 (412…640), (671…873), (887…1109), (1143…1338) on row y≈1366–1430 | Character-generator RAM (3 pairs, 1K × 8 each), on VA0–VA9 / VD0–VD7 |
| ROM-V1 … ROM-V4 | 2708 ×4 | p6 (1342,1713,1580,1785), p6 (1609,1713,…); p7 (503,1691,742,1783), (774,1708,1011,1780) | Character-generator ROMs (drawn upside down: outputs on top) |
| LATCH-V | 74LS374 | p7 (1373,1350,1579,1421) = p8 (233,1358,433,1430) | Video data latch |
| SHIFT-V | 74LS166 | p7 (1375,1210,1578,1281) = p8 (236,1221,435,1293) | Video shift register |
| BUF-B | 81LS95 | p6 (1415,2050,1483,2279) = p7 (50,2056,114,2286) | DB0–7 → SD (CPU writes screen data), enabled by OR-a |
| BUF-D, BUF-E | 81LS95 ×2 | p7 (1048,1738,1241,1804), (1272,1738,1477,1807) | BUF-D: DB → VD (write); BUF-E: VD → DB (read) |

## What the wiring settles

1. **CPU, clock and reset.** The 8035's EA (7) is tied to +5 with VDD (26)
   and /SS (5): program memory is external only. /RESET (4) has only a
   1 µF capacitor to ground (the 8035's internal pull-up does the rest).
   XTAL2 (3) is not drawn; XTAL1 (2) is driven by INV-CLK, whose input is
   CNT (74LS161) pin 13 (QB), and CNT is clocked from CRTC pin 23. So the
   CPU clock is derived from the DP8350's oscillator, not from its own
   crystal. The ratio is bounded but not settled (U6):
   - CNT loads B = C = 0, while A (3) and D (6) are not drawn.
   - /LOAD comes from Q4-C 19, which is fed by RCO.
   - If the undrawn inputs float high and Q4-C passes RCO through as the
     load, CNT counts 9 → 15 and XTAL1 runs at the dot clock ÷ 7.
   - If /LOAD never asserts, it runs at the dot clock ÷ 4.
2. **Program memory.** ALE → INV-ALE → LATCH-ADR clock; LATCH-ADR latches DB0–7.
   A0–A5 come from LATCH-ADR Q0–Q5; A8, A9 from P20, P21. The 74LS42
   decodes A10 (P22), A11 (P23) and /PSEN (as input C, D grounded) into four
   chip selects, ROM0–ROM3. **ROM A6 and A7 are not drawn from
   LATCH-ADR** (Q6, Q7 go elsewhere): they are drawn to pin 11 of the two
   2102s (U1). Read as drawn, the program map is 4 × 1 KB at 000–FFF.
3. **CPU-side I/O.** Selection is by Port-1 bits with /RD or /WR; the
   8035's low address byte is not decoded for these devices on this sheet.
   - P13 low + MOVX read → BUF-A1 reads the 8 lines of connector A1.
   - P13 low + MOVX write → LATCH-A2 (clocked by /WR OR P13) drives 8 lines
     on connector A2, which also carries ±12 V, −5 V, +5 V, GND and the audio
     line BF: this looks like the sound-board connector.
   - P14 low + MOVX read → BUF-SW reads DIP 1–5 (bits 0–4) and three coin
     latches (bits 5–7).
   - P10, P11, P12 combine with two strobes from Q4-D (made from /RD and
     /WR) in OR-a…OR-e: selects for the video RAM and off-board devices
     (connector C). Partly traced.
   - P15, P16, P17 go out on connector A (26, 24, 22) with the full
     address/data bus, /RD, /WR, ALE and /PSEN.
   - T0 reads DIP 6, T1 reads DIP 7 (2.2 kΩ pull-ups). DIP 8 is not connected.
   - /INT is fed from CRTC pin 4, Vertical Sync: one interrupt a frame
     (clear; corrected 2026-11-06; it was pin 13, the Line Rate Clock).
4. **Coins.** Three coin inputs (connector F pins 6, 7, 2; 180 Ω pull-ups,
   33 Ω series) each preset a 74LS74 (FF-C1…3). The CPU reads them via
   BUF-SW and clears them by pulsing PROG (pin 25), which clocks all three
   (D grounded). The same three inputs also drive the coin meters directly
   through paired 7407 sections (F5, F4, F3; meter supply on F1 with
   1N4002 flyback diodes). The meters count coins without the CPU.
5. **CRT controller** (pin functions from the National datasheet). The
   crystal sits between X2 (21, through 560 Ω) and X1 (22), with 10 pF to
   ground on each side. **No frequency or part number is printed.** The
   standard DP8350 mask uses 10.92 MHz (datasheet Table IV), but a custom
   mask is possible, so this sets no value.
   - Strapping:
     - Refresh Control (3) is grounded, which selects rate f0 (50 Hz on the
       standard mask).
     - Full/Half (5) is high (full-page addressing).
     - /Reset (15) gets a power-on RC, 22 kΩ and 1 µF.
     - Address Mode (11), Register Select A/B (39, 1), Register Load (38),
       Horizontal Sync (14), Cursor Enable (19), Line Buffer Clock and
       Recirculate (16, 12) and External Char/Line Clock (17) are not
       drawn.
     - So the CPU cannot load the DP8350's registers: the row-start and
       top-of-page registers run on their own after reset.
   - Address pins A1–A10 (35…26) carry pull-ups and address the screen RAM.
     A0 (36) and A11 (25) are not drawn. RAM Address Enable (37) is driven
     from the right (Q4-B area).
   - Line counter LC0–LC3 (9…6) feeds MUX-VA's B inputs. During display it
     becomes the low four bits (scan line) of the character-generator
     address.
   - Dot Rate Clock (23) clocks CNT (and so, divided, the CPU) and Q4-A.
   - Latch Character Generator Address (24) goes to Q4-B.
   - Line Rate Clock (13) goes to both video-out gates (AND3-a, AND3-b 9/10).
   - Vertical Sync (4) goes to CPU /INT and AND3-b 11 (corrected
     2026-11-06).
   - /Load Video Shift Register (18) goes to OR-f 4, whose output drives
     SHIFT-V SH/LD.
   - Vertical Blanking (2) goes through INV-10 (11 → 10) to AND3-a's third
     input, and nowhere else on its drawn route (2026-11-07). Clear
     Line Counter (10) runs into the p7 timing logic (not followed).
6. **Screen RAM and character generator.** These form one pipeline.
   - RAM-C1 and RAM-C2 (2114, 1K × 8) are the screen RAM. They are
     addressed by the DP8350, or by the CPU through BUF-TL and BUF-125B.
   - Their 8-bit data bus (SD0–SD7) becomes, unchanged, the high part of
     the character-generator address:
     - six bits as VA4–VA9 to the six 2114s (RAM-V) and four 2708s (ROM-V);
     - two bits to the 74LS138 (DEC-V) A and B inputs, which select one
       RAM-V pair or ROM-V.
   - The low address VA0–VA3 is the DP8350 line counter, or CPU A0–A3
     through MUX-VA.
   - The CPU writes screen data from DB0–DB7 through BUF-B, enabled by
     OR-a (P10 strobe). BUF-VA lets the CPU drive SD/VA directly from A4,
     A8, A9 and P22–P26. Its /G1 is grounded, so /G2 alone enables it
     (2026-11-07; /G2's source not traced).
   - The SD/VA bus goes out on connector C1, and the CPU data bus on C2.
   - Two 2102s (RAM-B1/B2) are addressed alongside RAM-C. One DATA OUT
     (RAM-B2) leaves on C38.
7. **Video out.** The character-generator outputs ("video data bus") go to
   LATCH-V, BUF-D/E and connector C4.
   - LATCH-V Q feeds SHIFT-V's parallel inputs.
   - SHIFT-V QH (13) → INV-VID → AND3-a input 3.
   - AND3-a (pixel AND Line Rate Clock AND NOT Vertical Blanking, the last
     through INV-10; 2026-11-07) and AND3-b (Line Rate Clock AND
     Vertical Sync; corrected 2026-11-06) each go through 680 Ω to
     connector B pin 2 "OUT VIDEO". AND3-a 6 also goes to C44, AND3-b 8 to
     C45. Clear (2026-11-07; was probable).
   - SHIFT-V's clock (7) comes from Q4-A pin 16, and SH/LD (15) from OR-f 6
     (/Load Video Shift Register on OR-f 4, ORed with OR-f 5). Clear; corrected
     2026-11-06. Before, the clock was read as MUX-ROW 2Y / C41 (U14).

## Memory map (program memory, /PSEN)

| CPU address | Device | Select | Confidence |
|---|---|---|---|
| 000–3FF | ROM0 (p8, left) | 74LS42 output 0 (pin 1) | probable (pin-1 net crosses the p8/p9 seam) |
| 400–7FF | ROM1 | 74LS42 output 1 (pin 2) | clear |
| 800–BFF | ROM2 | 74LS42 output 2 (pin 3) | clear |
| C00–FFF | ROM3 | 74LS42 output 3 (pin 4) | clear |

The 74LS42 inputs: A (15) = P22 = A10, B (14) = P23 = A11, C (13) = /PSEN,
D (12) = ground. Outputs 4–9 are not drawn. Valid only if ROM A6/A7 really
carry CPU A6/A7 (U1).

**ROM names and CRCs are not assigned here.** The position-to-file mapping
needs MAME's ROM list (allowed for names and CRCs only) and a check of
which physical socket is which. The sheet gives no socket labels.

## I/O map (MOVX and port pins)

| Access | Condition as drawn | Device | Data | Confidence |
|---|---|---|---|---|
| MOVX read | P13 = 0 | BUF-A1 (/G1 = /RD, /G2 = P13) | A1 inputs 0–7 → DB0–7 | clear |
| MOVX write | P13 = 0 | LATCH-A2 (CLK = /WR OR P13) | DB0–7 → A2 outputs 0–7 | clear |
| MOVX read | P14 = 0 | BUF-SW (/G1 = /RD, /G2 = P14) | DIP1–5 → DB0–4; coin latches F6, F7, F2 → DB5, DB6, DB7 | probable |
| MOVX read/write | P10 = 0 | OR-a (strobe 18), OR-d (strobe 17) → BUF-B /G1, AND-a, connector C 43; MUX-ROW 1B | video side (partly traced) | probable |
| MOVX read/write | P11 = 0 | OR-b (strobe 18) → connector C 16; MUX-ROW 2B | off-board | probable |
| MOVX read/write | P12 = 0 | OR-c (strobe 18), OR-e (strobe 17) → AND-b, BUF-E /G1; MUX-ROW 3B → DEC-V /G2A | video side (partly traced) | probable |
| port output | P15, P16, P17 | connector A 26, 24, 22 | off-board | probable (seam) |
| port output | P20–P26 | address A8–A11 during fetch; A8, A9, P22–P26 into BUF-VA (video address) | | probable |
| port output | P27 (38) | not drawn | | clear |
| test input | T0 (1) | DIP 6 | | probable |
| test input | T1 (39) | DIP 7 | | probable |
| strobe | PROG (25) | clocks FF-C1…3 (clears coin latches) | | probable |
| interrupt | /INT (6) | CRTC pin 4, Vertical Sync (once a frame) | | clear (corrected 2026-11-06; was pin 13) |
| MOVX write | P10 = 0 (OR-a) | BUF-B: DB0–7 → screen data bus SD0–7 (RAM-C1/C2 data, char-gen address) | | probable |

"Strobe 18" and "strobe 17" are Q4-D outputs 18 and 17. Q4-D takes /WR (4)
and /RD (6). Which strobe is read and which is write is not settled (U3).
None of these selects includes an address bit on this sheet. The low address
byte goes out on connector A, so devices on other boards may decode it.

## DIP switches (SW1, "SELECTOR")

The part has pins 1–8 on one side, all tied together to ground, and 16–9 on the
other. Switch n is taken as pins n and 17−n (DIP-switch convention). The
switch names are from manual page 5 ("POSIZIONI DEL MICRO SWITCH").

| Switch | Pin | Goes to | Read as | Manual (p5) | Confidence |
|---|---|---|---|---|---|
| 1 | 16 | BUF-SW 2 (2.2 kΩ pull-up) | P14 read, DB0 | credito gettoniera sinistra (left coin mech credit), with 2 | probable |
| 2 | 15 | BUF-SW 4 | DB1 | ditto | probable |
| 3 | 14 | BUF-SW 6 | DB2 | credito gettoniera destra (right coin mech credit), with 4 | probable |
| 4 | 13 | BUF-SW 8 | DB3 | ditto | probable |
| 5 | 12 | BUF-SW 12 | DB4 | grado di difficoltà (difficulty), with 6 | probable |
| 6 | 11 | T0 (2.2 kΩ pull-up) | JT0 / JNT0 | ditto | probable |
| 7 | 10 | T1 (2.2 kΩ pull-up) | JT1 / JNT1 | "vuoti: non utilizzati" (unused) | probable |
| 8 | 9 | not connected (short stub only) | — | unused | probable |

A closed switch reads 0. Crops: p9 (880,1400,1420,1760) at ×1.6; T0 path
p9 (900,1270,1240,1720).

## Pin tables

### CPU — 8035 (p8 (1350,1117,1416,1713); crop p8 (1150,1000,1700,1780))

| Pin | Datasheet | Connection as drawn | Confidence |
|---|---|---|---|
| 1 | T0 | right → p9 → SW1 pin 11 (DIP 6), 2.2 kΩ to +5 | probable (seam) |
| 2 | XTAL1 | ← INV-CLK pin 12 | clear |
| 3 | XTAL2 | not drawn | clear |
| 4 | /RESET | 1 µF (+ at pin) to ground only | clear |
| 5 | /SS | tied to 7 and 26, to +5 | clear |
| 6 | /INT | left along y≈1469 → up x≈989 → left along y≈1224 → x≈497 → up to the dot on AND3-b **11** only → that net ← **CRTC 4** (Vertical Sync). Not joined to AND3-b 9/10 or CRTC 13 (gap above pin 11). | clear (corrected 2026-11-06; U5 settled) |
| 7 | EA | +5 | clear |
| 8 | /RD | up x≈1266 → y≈610 → x≈333 → Q4-D pin 6; branch along y≈995 right → p9: BUF-A1 1, BUF-SW 1, connector A 25 | clear (p9 part probable) |
| 9 | /PSEN | up → y≈980 → right → p9 → 74LS42 pin 13 and connector A 21 | probable (seam) |
| 10 | /WR | up x≈1247 → y≈591 left (→ Q4-D pin 4 at p8 x≈83, and on to p7/p6); branch y≈1031 right → p9: OR-A2 12, connector A 27 | clear |
| 11 | ALE | 1 nF to ground, 1.5 kΩ to +5, INV-ALE in (9); up x≈1217 → y≈297 → right → connector A 28; also, from a dot at p8 (1217,557), left along y≈556 → p7 y≈551 → down at p7 x≈740 → y≈882 right → **Q4-C 2**. It does not reach Q4-A 16. | clear; Q4-C 2 probable (corrected 2026-11-06) |
| 12–19 | DB0–DB7 | rows y≈840, 856, 872, 889, 910, 924, 943, 961 on p8: LATCH-ADR D0–7, ROM O1–O8, p9 BUF-A1, LATCH-A2 D, BUF-SW, connector A 9, 10, 11, 18, 17, 16, 15, 14; also down to rows y≈2239…2116 → left to the video side (not traced) | clear (video branch not traced) |
| 20 | VSS | ground | clear |
| 21 | P20 | y≈402 bus: ROM 23 (A8), connector A 12, BUF-VA 4 (p6) | clear |
| 22 | P21 | y≈417: ROM 22 (A9), connector A 13, BUF-VA 6 | clear |
| 23 | P22 | y≈433: 74LS42 15 (A), connector A 19, BUF-VA 8 | clear |
| 24 | P23 | y≈455: 74LS42 14 (B), connector A 20, BUF-VA 12 | clear |
| 25 | PROG | 1 resistor to +5 (value not legible), → p9 → CLK of FF-C1…3 | probable |
| 26 | VDD | +5 | clear |
| 27 | P10 | y≈626 → x≈369: OR-a 10, MUX-ROW 3 (1B), OR-d 5 | clear |
| 28 | P11 | y≈644 → x≈384: OR-b 13, MUX-ROW 6 (2B) | clear |
| 29 | P12 | y≈660 → x≈401: OR-c 2, MUX-ROW 10 (3B), OR-e 10 | clear |
| 30 | P13 | loop below the CPU → y≈1013 → p9: BUF-A1 19, OR-A2 13 | clear |
| 31 | P14 | loop → y≈1328 → p9 → BUF-SW 19 | probable |
| 32 | P15 | right → p9 → connector A 26 | probable |
| 33 | P16 | → connector A 24 | probable |
| 34 | P17 | → connector A 22 | probable |
| 35 | P24 | y≈468 left → p6 BUF-VA 14 | probable |
| 36 | P25 | y≈486 left → BUF-VA 16 | probable |
| 37 | P26 | y≈503 left → BUF-VA 18 | probable |
| 38 | P27 | not drawn | clear |
| 39 | T1 | → p9 → SW1 pin 10 (DIP 7), 2.2 kΩ to +5 | probable |
| 40 | VCC | +5 | clear |

### LATCH-ADR — 74LS374 (p8; crops p8 (780,490,1060,740) ×3, p8 (820,690,1220,1120) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /OE | ground | clear |
| 11 CLK | ← INV-ALE pin 8 (/ALE) | clear |
| 3, 4, 7, 8, 13, 14, 17, 18 (D0–7) | DB0–DB7 in order | clear |
| 2 (Q0) | bus y≈318: ROM 8 (A0), connector A 8, MUX-VA 2 | clear |
| 5 (Q1) | y≈333: ROM 7 (A1), connector A 7, MUX-VA 5 | clear |
| 6 (Q2) | y≈350: ROM 6, connector A 6, MUX-VA 11 | clear |
| 9 (Q3) | y≈366: ROM 5, connector A 5, MUX-VA 14 | clear |
| 12 (Q4) | y≈384: ROM 4, connector A 4, BUF-VA 2 | clear (BUF-VA probable) |
| 15 (Q5) | y≈681: ROM 3 (A5), connector A 3 | clear |
| 16 (Q6) | y≈521 left → p6 BUF-125B 9 | probable |
| 19 (Q7) | y≈538 left → p6 BUF-125B 12 | probable |

The p6 top bus also carries A0–A4 on to BUF-TL (not individually followed).

### ROM0–ROM3 — 2708 (p8 (1330,280,1785,960); p9 (40,560,300,820) ×3; p8 (1430,540,1785,760) ×2.5)

All four are wired alike. Address, data and supplies are bussed.

| Pin | Datasheet | Connection as drawn | Confidence |
|---|---|---|---|
| 8, 7, 6, 5, 4 | A0–A4 | LATCH-ADR Q0–Q4 | clear (ROM1's pin 7 dot not seen by the line tool; it is visible on the crop) |
| 3 | A5 | LATCH-ADR Q5 (y≈681 p8 / 658 p9) | clear |
| 2 | A6 | row y≈699 (p8) → x≈823 → down to y≈2101 → left → p7 → p6 → **RAM-B1 pin 11 = 2102A DATA IN** (p6 (740,1740,1010,2100)); also connector A 2. No driver on the net. | clear as drawn; meaning unresolved (U1) |
| 1 | A7 | row y≈717 → x≈807 → y≈2085 → p6 → **RAM-B2 pin 11 = DATA IN**; connector A 1. No driver on the net. | clear as drawn; unresolved (U1) |
| 23 | A8 | P20 | clear |
| 22 | A9 | P21 | clear |
| drawn "21" | datasheet VBB (−5 V) (Intel p. 4-38: 20 = /CS/WE, 21 = VBB) | **chip select** from 74LS42: ROM0 ← pin 1, ROM1 ← 2, ROM2 ← 3, ROM3 ← 4 | clear as drawn (U2) |
| drawn "20" | datasheet /CS/WE | **−5 V rail** (p8 y≈593 / p9 y≈573) | clear as drawn (U2) |
| 19 | VDD +12 V | +12 V rail (p8 y≈556) | clear |
| 9, 10, 11, 13–17 | O1–O8 | DB0–DB7 in order | clear |
| 24 | VCC | +5 (drawn between packages, shared) | clear |
| 12 | VSS | ground rail along the bottom | probable |
| 18 | PGM | ground rail | probable |

### DEC-ROM — 74LS42 (p9; crop p9 (830,380,1010,680) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 15 A | P22 (A10); connector A 19 | clear |
| 14 B | P23 (A11); connector A 20 | clear |
| 13 C | /PSEN; connector A 21 (dot at x≈843) | probable |
| 12 D | ground | clear |
| 1 (Y0) | y≈453 → x≈1013 → y≈643 left → p8 y≈661 → ROM0 "21" | probable (seam) |
| 2 (Y1) | → x≈995 → y≈627 → ROM1 "21" | clear |
| 3 (Y2) | → x≈980 → y≈611 → ROM2 "21" | clear |
| 4 (Y3) | → x≈960 → y≈595 → ROM3 "21" | clear |
| 5–7, 9–11 | not drawn | clear |

### INV-ALE, INV-CLK — 74LS04 sections (p8; crops p8 (960,980,1200,1200) ×2.5, p8 (1000,1250,1450,1500) ×2)

| Section | Connection | Confidence |
|---|---|---|
| 9 (in) | ALE | clear |
| 8 (out) | LATCH-ADR 11 | clear |
| 13 (in) | y≈1293 → x≈1232 → up → y≈573 left → p7 y≈565 → CNT pin 13 (QB) | clear (p8), probable (p7) |
| 12 (out) | CPU XTAL1 (2) | clear |

The drawn triangles agree with the datasheet: 9 and 13 are inputs.

### BUF-A1 — 81LS95 (p9; crops p9 (940,600,1560,1080) ×1.4, p9 (1220,560,1520,1420) ×1.5)

81LS95 pinout from the datasheet: /G1 = 1, /G2 = 19 (both must be low);
A1–A8 on pins 2, 4, 6, 8, 12, 14, 16, 18; Y1–Y8 on pins 3, 5, 7, 9, 11, 13,
15, 17. The pairs are 2→3, 4→5, 6→7, 8→9, 12→11, 14→13, 16→15, 18→17. The
drawing matches: the connector side uses the A pins and the bus side the Y
pins. The bit numbering below is settled as far as the order of the DB rows
was followed.

| Pin | Connection | Confidence |
|---|---|---|
| 1 /G1 | /RD | clear |
| 19 /G2 | P13 | clear |
| 2 → 3 | A1 pad 1 (100 Ω series, 2.2 kΩ pull-up) → DB0 | clear (pairing per datasheet; pad order read at ×1.4) |
| 4 → 5 | A1 pad 3 → DB1 | clear |
| 6 → 7 | A1 pad 5 → DB2 | clear |
| 8 → 9 | A1 pad 6 → DB3 | clear |
| 12 → 11 | A1 pad 7 → DB4 | probable |
| 14 → 13 | A1 pad 8 → DB5 | probable |
| 16 → 15 | A1 pad 9 → DB6 | probable |
| 18 → 17 | A1 pad 10 → DB7 | probable |

### LATCH-A2 — 74LS374 (p9; crops p9 (940,1060,1560,1380) ×1.4, p9 (700,940,1010,1300) ×2.2)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /OE | ground | clear |
| 11 CLK | ← OR-A2 11 (= /WR OR P13) | clear |
| 3, 4, 7, 8, 13, 14, 17, 18 | DB0–DB7 in order | clear |
| 2 Q0 | A2 pad 1 | clear |
| 5 Q1 | A2 pad 3 | clear |
| 6 Q2 | A2 pad 5 | clear |
| 9 Q3 | A2 pad 7 | clear |
| 12 Q4 | A2 pad 9 | probable |
| 15 Q5 | A2 pad 11 | probable |
| 16 Q6 | A2 pad 13 | probable |
| 19 Q7 | A2 pad 14 | clear |

### OR-A2 — OR gate 12,13→11 (p9 (781,1017,858,1072))

| Pin | Connection | Confidence |
|---|---|---|
| 12 | /WR (p9 y≈1011, from p8 y≈1031) | clear |
| 13 | P13 (dot on the BUF-A1 /G2 line) | clear |
| 11 | LATCH-A2 11 | clear |

### BUF-SW — 81LS95 (p9; crops p9 (880,1400,1420,1760) ×1.6, p9 (1040,1540,1200,1800) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /G1 | /RD (vertical x≈888 from the /RD row) | probable |
| 19 /G2 | P14 | probable |
| 2, 4, 6, 8, 12 | SW1 16, 15, 14, 13, 12 (DIP 1–5), 5 × 2.2 kΩ pull-ups | clear |
| 14 | FF-C1 Q (pin 5) — coin F6 | clear |
| 16 | FF-C3 Q (pin 9) — coin F7 | clear |
| 18 | FF-C2 Q (pin 5) — coin F2 | clear |
| 3, 5, 7, 9, 11, 13, 15, 17 | DB0–DB7 | clear |

### SW1 — "SELECTOR", 8-way DIP

See [DIP switches](#dip-switches-sw1-selector). Pins 1–8 are tied together
to ground (p9 (1240,1400,1760,1760) ×1.6).

### FF-C1, FF-C2, FF-C3 — coin latches (p9; crops p9 (880,1740,1420,2200) ×1.6, p9 (1040,1600,1180,2180) ×2.5)

| Latch | /PR | D | CLK | Q | Confidence |
|---|---|---|---|---|---|
| FF-C1 (top, pins 2–5) | 4 ← F6 line | 2 = ground | 3 = PROG | 5 → BUF-SW 14 | clear |
| FF-C3 (middle, pins 9–12) | 10 ← F7 line | 12 = ground | 11 = PROG | 9 → BUF-SW 16 | clear |
| FF-C2 (bottom, pins 2–5) | 4 ← F2 line | 2 = ground | 3 = PROG | 5 → BUF-SW 18 | clear |

/CLR (1, 13) and /Q (6, 8) are not drawn. The CLK line comes from the left
along p9 y≈1734 and was matched to PROG across the seam (probable).

### DRV-MTR — 7407 (p9; crop p9 (1240,1400,1760,1760) ×1.6)

| Pins | Connection | Confidence |
|---|---|---|
| 1, 3 (tied) | F6 coin line | clear |
| 5, 9 (tied) | F7 coin line | clear |
| 11, 13 (tied) | F2 coin line | clear |
| 2, 4 (tied) | 1N4002 to F1, and 33 Ω → F5 | clear |
| 6, 8 (tied) | 1N4002 to F1, 33 Ω → F4 | clear |
| 10, 12 (tied) | 1N4002 to F1, 33 Ω → F3 | clear |

### Q4-D — "1/4" (p7 (1203,687,1269,759) = p8 (62,695,133,767); crops p8 (0,560,240,800) ×3, p7 (1100,560,1400,800) ×2.5)

| Pin | Connection | Confidence |
|---|---|---|
| 4 | /WR (dot on the y≈591 row) | clear |
| 6 | /RD | clear |
| 5 | left, down (not followed) | not traced |
| 17 (drawn dashed) | → OR-d 4, OR-e 9 | clear |
| 18 (drawn dashed) | → OR-a 9, OR-b 12, OR-c 1 | clear |

### OR-a … OR-e — 74LS32 (p8; crops p8 (60,600,620,880) ×1.7, p8 (60,860,620,1110) ×1.7)

| Gate | Inputs | Output → | Confidence |
|---|---|---|---|
| OR-a (9,10→8) | 9 Q4-D 18; 10 P10 | x≈652 → AND-a 9; → y≈2012 left → p7 → BUF-B 1 (/G1) | clear (BUF-B probable) |
| OR-b (12,13→11) | 12 Q4-D 18; 13 P11 | x≈668 → connector C 16 | probable |
| OR-c (1,2→3) | 1 Q4-D 18; 2 P12 | x≈702 → AND-b 12; y≈1609 left (not followed) | clear / not traced |
| OR-d (4,5→6) | 4 Q4-D 17; 5 P10 | x≈683 → AND-a 10; connector C 43 (right group) | probable |
| OR-e (9,10→8) | 9 Q4-D 17; 10 P12 | x≈717 → AND-b 13; y≈1622 → BUF-E 1 (/G1) | clear |

### AND-a, AND-b — 74LS08 (crop p8 (440,1300,740,1500) ×2.6)

| Gate | Inputs | Output | Confidence |
|---|---|---|---|
| AND-a (9,10→8) | OR-a, OR-d | 8 → left, up (not followed) | not traced beyond the gate |
| AND-b (12,13→11) | OR-c, OR-e | 11 → left, up (not followed) | not traced beyond the gate |

### MUX-ROW — 74LS157 (p8 (98,834,164,1012); crops p8 (60,860,620,1110) ×1.7, p7 (880,780,1320,1060) ×1.8)

| Pin | Connection | Confidence |
|---|---|---|
| 2, 5, 11 (1A, 2A, 3A) | ground | clear |
| 15 /G | ground | clear |
| 3 (1B) | P10 | clear |
| 6 (2B) | P11 | clear |
| 10 (3B) | P12 | clear |
| 1 S | line from the left (p7 y≈927) | not traced |
| 4 (1Y) | left → p6 (y≈997) → toward RAM-C1 left side | uncertain |
| 7 (2Y) | → p8 x≈64 → y≈1026 → … → the line that comes down at p8 x≈246 and runs along y≈1205 → x≈769 → connector C 41 (the stretch from y≈1026 to x≈246 is the first pass's reading, not re-read). That line crosses SHIFT-V 7 and 15 **without dots**: it is not SHIFT-V's clock. | probable (corrected 2026-11-06) |
| 9 (3Y) | left → p6 → DEC-V 4 (/G2A) | probable |
| 12–14 | not drawn | clear |

### AND3-a, AND3-b — 74LS11; INV-VID (crop p8 (300,1060,600,1240) ×3)

| Pin | Connection | Confidence |
|---|---|---|
| AND3-a 3 | INV-VID 2 (= /QH of SHIFT-V) | clear |
| AND3-a middle input (4 or 5, unlabelled) | CRTC 13 Line Rate Clock (dot), also AND3-b 9/10. Not /INT. | clear (corrected 2026-11-06) |
| AND3-a bottom input (unlabelled) | INV-10 pin 10: left along p7 y≈1106 → down at x≈1303 → y≈1121 left into INV-10's output. INV-10 11 ← CRTC 2 (Vertical Blanking). No dot on the way (it crosses the x≈1642 Line Rate Clock drop plainly) | clear (2026-11-07; was not traced) |
| AND3-a 6 | right → p8 y≈1102 → dot at p8 x≈752: up through the right-hand 680 Ω to the dot at p8 (705,736) → connector B 2 "OUT VIDEO"; down to connector C 44 | clear (2026-11-07; was probable) |
| AND3-b 9, 10 | bracketed together; CRTC 13 Line Rate Clock, also AND3-a middle input | clear (corrected 2026-11-06) |
| AND3-b 11 | a separate net, with a clear gap above its dot: CRTC 4 Vertical Sync, also CPU /INT | clear (corrected 2026-11-06) |
| AND3-b 8 | right → p8 y≈1171 → dot at p8 x≈736: up to y≈840 → left → up through the left-hand 680 Ω to the same dot → connector B 2; down to connector C 45 | clear (2026-11-07; was probable) |
| INV-VID 1 | SHIFT-V 13 (QH). The pin is drawn **"7"** (read on both halves at ×8); 1 by function | clear (label: drafting slip, probable) |

### LATCH-V, SHIFT-V — 74LS374, 74LS166 (crop p8 (0,1100,460,1640) ×1.6)

| Pin | Connection | Confidence |
|---|---|---|
| LATCH-V 1 /OE | ground | probable |
| LATCH-V D (3, 4, 7, 8, 13, 14, 17, 18) | video data bus rows (p8 y≈1467–1600), shared with RAM-V6 I/O, BUF-D/E and connector C | probable (bit order not followed) |
| LATCH-V 11 CLK | → p8 x≈216 → y≈1186 → x≈299 → y≈644 left → p7 y≈636 → Q4-B 14 | probable |
| LATCH-V Q → SHIFT-V | 2→2 (A), 19→3 (B), 16→4 (C), 15→5 (D), 12→10 (E), 9→11 (F), 6→12 (G), 5→14 (H) | clear (column pairing as drawn) |
| SHIFT-V 7 CLK | wire at p8 x≈265 → y≈611 left → p7 y≈603 → up at p7 x≈570 → y≈554 left → **Q4-A 16** | clear (corrected 2026-11-06; was MUX-ROW 2Y / C41) |
| SHIFT-V 15 SH/LD | wire at p8 x≈282 → y≈627 left → p7 y≈620 → down at p7 x≈635 (dot: 74-A pin "7") → **OR-f 6** | clear (corrected 2026-11-06; was Q4-A's right-hand pin) |
| SHIFT-V 6 CLK INH | ground | probable |
| SHIFT-V 13 QH | INV-VID 1 | clear |
| SHIFT-V 1 SER, 9 /CLR | not drawn | clear |

### CRTC — DP8350 (p6; crops p6 (300,760,1000,1240) ×1.4, p6 (740,980,1000,1080) ×4)

Functions are from National's connection diagram and pin descriptions (see
[Datasheets used](#datasheets-used)).

| Pin | Datasheet function | Connection as drawn | Confidence |
|---|---|---|---|
| 1 | Register Select B | not drawn | clear |
| 2 | Vertical Blanking (out) | right along y≈1133 → p7 (y≈1129) → p7 y≈1110 at x≈1135 → steps down at x≈1141 to y≈1122 → **INV-10 11**; INV-10 10 → AND3-a's third input. No branch on the way (2026-11-07: the "end near RAM-V6" was this step) | clear (2026-11-07; was uncertain) |
| 3 | Refresh Control (in) | ground → refresh rate f0 (50 Hz on the standard DP8350 mask; custom masks differ) | clear |
| 4 | Vertical Sync (out) | right y≈1114 → p7 y≈1090 → down at x≈1371 → y≈1121 right → down at x≈1582 → y≈1176 right → AND3-b 11 and, down, CPU **/INT** (6) | clear (corrected 2026-11-06) |
| 5 | Full/Half Row Control (in) | +5 → full-page addressing | clear |
| 6 | LC3 | MUX-VA 13 (4B) → VA3 | clear |
| 7 | LC2 | MUX-VA 10 (3B) → VA2 | clear |
| 8 | LC1 | MUX-VA 6 (2B) → VA1 | clear |
| 9 | LC0 | MUX-VA 3 (1B) → VA0 | clear |
| 10 | Clear Line Counter (out) | right y≈833 → p7 (not followed) | not traced |
| 11 | Address Mode (in) | not drawn (open) | clear |
| 12 | Line Buffer Recirculate Enable | not drawn | clear |
| 13 | Line Rate Clock (out) | right y≈1097 → p7 y≈1070 → down at x≈1476 → y≈1085 right → AND3-a middle input and AND3-b 9/10. Not /INT. | clear (corrected 2026-11-06) |
| 14 | Horizontal Sync (out) | **not drawn** | clear |
| 15 | /Reset (in) | 22 kΩ to +5 and 1 µF (+) to ground: power-on reset, as the datasheet suggests | clear |
| 16 | Line Buffer Clock | not drawn | clear |
| 17 | External Char/Line Clock | not drawn (open is allowed) | clear |
| 18 | /Load Video Shift Register (out) | right y≈729 → p7 y≈735 → OR-f 4 | probable |
| 19 | Cursor Enable (out) | not drawn | clear |
| 20 | GND | not drawn | clear |
| 21 | X2 (crystal) | 560 Ω → crystal; 10 pF to ground on the crystal side | clear |
| 22 | X1 (crystal) | crystal other end; 10 pF to ground | clear |
| 23 | Dot Rate Clock (out) | Q4-A 7 (bottom); right y≈709 → p7 y≈710 → CNT 2 (CLK) | probable |
| 24 | Latch Character Generator Address (out) | Q4-B 9 (bottom) | probable |
| 25 | A11 | not drawn | clear |
| 26–35 | A10 … A1 (26 = A10, 35 = A1) | each to its own 2.2 kΩ pull-up and up to the screen-RAM address bus: RAM-C1/C2 and RAM-B1/B2 address pins, BUF-TL outputs | probable (faint wires; which address pin each feeds is not settled) |
| 36 | A0 | not drawn | clear |
| 37 | RAM Address Enable (in; high = outputs driven) | → x≈1017 → y≈1036 right → p7; dot at x≈1359 → Q4-B 11. Driver not traced. | probable |
| 38 | /Register Load | not drawn | clear |
| 39 | Register Select A | not drawn | clear |
| 40 | VCC | not drawn | clear |

No crystal frequency or part number is printed (p6 (740,980,1000,1080) ×4).
The register-load pins are not drawn, so the DP8350's internal registers
(top-of-page, row start, cursor) are never loaded by the CPU. A0 and A11 are
unused: the screen RAM sees A1–A10. Horizontal Sync is not used. The Line Rate
Clock is the only line-rate signal sent to the video output. /INT takes
Vertical Sync, once a frame (corrected 2026-11-06).

### MUX-VA — 74LS157 (p6; crop p6 (860,500,1340,760) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 2, 5, 11, 14 (A) | CPU A0, A1, A2, A3 (top bus) | probable |
| 3, 6, 10, 13 (B) | CRTC 9, 8, 7, 6 | clear |
| 4, 7, 9, 12 (Y) | VA0, VA1, VA2, VA3: RAM-V pins 5, 6, 7, 4; ROM-V address; connector C1 group | probable |
| 1 S | tied to BUF-125B enables (10, 13) and a line from the left | probable; source not traced |
| 15 /G | ground | clear |

### BUF-VA — 81LS95 (p6; crop p6 (1340,280,1600,700) ×2.2)

| Input (top) | Signal | Output (bottom) → | Confidence |
|---|---|---|---|
| 2 | A4 (LATCH-ADR Q4) | 3 → VA4 = SD (RAM-C2 11), RAM-V pin 3, C22 | probable |
| 4 | A8 (P20) | 5 → VA5, C21 | probable |
| 6 | A9 (P21) | 7 → VA6 = SD (RAM-C2 13), C20 | probable |
| 8 | P22 | 9 → VA7 = SD (RAM-C2 14), C33 | probable |
| 12 | P23 | 11 → VA8, C34 | uncertain |
| 14 | P24 | 13 → VA9 = SD (RAM-C1 12), C35 | uncertain |
| 16 | P25 | 15 → SD line of RAM-C1 13 → DEC-V 1 (A), C40 | probable |
| 18 | P26 | 17 → SD line of RAM-C1 14 → DEC-V 2 (B), C36 | probable |
| 1 /G1 | line at p6 y≈553, possibly ALE. *2026-11-06:* ALE's p7 row (y≈551) starts at p7 x≈740 and does not run left to p6, so if this line is ALE it is not by that row. Not followed further. *2026-11-07:* the y≈553 line runs left to a dot on the vertical at p6 x≈1282, which goes down to MUX-VA 15 (/G) and up to an open triangle (ground). **/G1 = ground.** Not ALE | clear (2026-11-07; was uncertain) |
| 19 /G2 | down to p6 y≈707 → left; followed only to p6 x≈975 | not traced |

### BUF-125B, BUF-125A — 74LS125 (crops p6 (400,560,800,800) ×2.2, p6 (860,500,1340,760) ×2)

| Pin | Connection | Confidence |
|---|---|---|
| 125B 9 (3A) | LATCH-ADR Q6 (A6) | probable |
| 125B 12 (4A) | LATCH-ADR Q7 (A7) | probable |
| 125B 10, 13 (enables) | tied; to MUX-VA 1 (S) | probable |
| 125B 8 (3Y) | down → p6 y≈783 → left into the BUF-TL / CRTC address area (p6 (440,680,640,880) ×3). Which address line it joins is not settled (faint). | uncertain |
| 125B 11 (4Y) | down → p6 y≈801 → left → x≈447 → down (same area) | uncertain |
| 125A 2, 5 | top bus (not identified) | not traced |
| 125A 1, 4 (enables) | tied; to BUF-TL 19 | clear |
| 125A 3, 6 | down (not followed) | not traced |

### BUF-TL — 81LS95 (p6; crop p6 (400,560,800,800) ×2.2)

| Pin | Connection | Confidence |
|---|---|---|
| 1 /G1 | ground | clear |
| 19 /G2 | → BUF-125A 1, 4 | clear |
| top (2, 4, 6, 8, 12, 14, 16, 18) | top bus (CPU address lines, not individually identified) | not traced |
| bottom (3, 5, 7, 9, 11, 13, 15, 17) | screen-RAM address bus (CRTC 26–35 lines) | probable (faint) |

### RAM-C1, RAM-C2 (2114), RAM-B1, RAM-B2 (2102) — p6 (620,1230,1010,2260)

2102A pinout (Intel): 1 A6, 2 A5, 3 R/W, 4 A1, 5 A2, 6 A3, 7 A4, 8 A0,
9 GND, 10 VCC, 11 DATA IN, 12 DATA OUT, 13 /CE, 14 A9, 15 A8, 16 A7. The
drawing's 9 = ground and 10 = +5 agree.

**Screen data bus SD0–SD7.** RAM-C1 and RAM-C2 are drawn with pins 14, 13,
12, 11 (I/O1–I/O4) on the right, each wire just below its label (crop p6
(640,1250,880,1750) ×1.8). They are followed at threshold 195 (p6 x≈775).

| RAM pin | SD line also reaches | Confidence |
|---|---|---|
| RAM-C1 14 | DEC-V 2 (B), BUF-VA 17, BUF-B 2123 row, connector C36 | probable |
| RAM-C1 13 | DEC-V 1 (A), BUF-VA 15, BUF-B, C40 | probable |
| RAM-C1 12 | VA9: RAM-V 15, ROM-V1, BUF-B, C35 | probable |
| RAM-C1 11 | runs to p6 (854,1562), then faint; by elimination VA8 (C34) | uncertain |
| RAM-C2 14 | VA7: RAM-V 17, BUF-VA 9, BUF-B, C33 | probable |
| RAM-C2 13 | VA6: RAM-V 1, BUF-VA 7, BUF-B, C20 | probable |
| RAM-C2 12 | runs to p6 (810,2115), then faint; by elimination VA5 (C21) | uncertain |
| RAM-C2 11 | VA4: RAM-V 3, BUF-VA 3, BUF-B, C22 | probable |

| Item | Connection | Confidence |
|---|---|---|
| RAM-C, RAM-B address pins | screen-RAM address bus (CRTC A1–A10, BUF-TL) | probable; individual lines not followed |
| RAM-C1 10, RAM-C2 10, RAM-B1 3, RAM-B2 3 | one shared write line, which also reaches RAM-V1 and continues to p7 | probable |
| RAM-C1 8, RAM-C2 8 (/CS) | left along the top of each chip (not followed) | not traced |
| RAM-B1 11 (DATA IN) | ROM A6 net (U1) | clear as drawn |
| RAM-B2 11 (DATA IN) | ROM A7 net (U1) | clear as drawn |
| RAM-B2 12 (DATA OUT) | connector C38 | probable |
| RAM-B1 12 (DATA OUT) | up (not followed); possibly C39 (that pad reaches p6 (960,1890)) | uncertain |
| RAM-B1/B2 13 (/CE) | right, down (not followed); C37 reaches p6 (925,1809) nearby | uncertain |

### DEC-V — 74LS138 (p6; crops p6 (790,1230,1120,1720) ×1.8, p6 (1050,1350,1420,1730) ×1.8)

Output wires lie just below their labels.

| Pin | Connection | Confidence |
|---|---|---|
| 1 A | SD line (RAM-C1 13, C40) | probable |
| 2 B | SD line (RAM-C1 14, C36) | probable |
| 3 C | 2.2 kΩ to +5, and a line down (not followed) | probable / not traced |
| 6 G1 | 2.2 kΩ to +5, and a line down (not followed) | probable / not traced |
| 4 /G2A | MUX-ROW 9 (3Y: P12 or 0) | probable |
| 5 /G2B | ground | clear |
| 15 (Y0) | → p7 → RAM-V3 8 and RAM-V4 8 (/CS) | probable |
| 14 (Y1) | → p7 → RAM-V5 8 and RAM-V6 8 | probable |
| 13, 12 (Y2, Y3) | not drawn | clear |
| 11 (Y4) | RAM-V1 8 and RAM-V2 8 (/CS), **and** ROM-V1 pin 20 (/CS), with a drawn dot | clear as drawn (U12) |
| 10 (Y5) | ROM-V2 pin 20 | probable |
| 9 (Y6) | → p7 → ROM-V3 pin 20 | probable |
| 7 (Y7) | → p7 → ROM-V4 pin 20 | probable |

### RAM-V1…V6 (2114), ROM-V1…V4 (2708) — the character generator (p6 (1250,1150,1785,1830), p7 row y≈1330–1800)

| Item | Connection | Confidence |
|---|---|---|
| RAM-V pins 5, 6, 7, 4 (A0–A3) | VA0–VA3 (MUX-VA Y: LC0–LC3 or CPU A0–A3); connector C31, C25, C26, C30 | probable (V1, V2 followed) |
| RAM-V pins 3, 2, 1, 17, 16, 15 (A4–A9) | VA4–VA9 = SD bits (see above); connector C22, C21, C20, C33, C34, C35 | probable |
| ROM-V address pins 8…1, 23, 22 (A0–A9) | VA0–VA9 in the same order (ROM-V1 and V2 followed: pin 8 = VA0 … pin 23 = VA8) | probable |
| RAM-V 8 (/CS) | pairs: V1+V2 ← DEC-V Y4; V3+V4 ← Y0; V5+V6 ← Y1 | probable |
| RAM-V 10 (/WE) | one common line along p7 y≈1177 (all six) → p6 | probable; source not traced |
| RAM-V I/O (14–11) | video data bus VD0–VD7. V2, V4, V6 carry VD0–3; V1, V3, V5 carry VD4–7. So each pair is 1K × 8. | probable |
| ROM-V outputs (drawn on top: 9, 10, 11, 13–17 = O1–O8) | VD0–VD7 | probable |
| ROM-V pin 20 (/CS/WE per datasheet) | DEC-V Y4 (V1), Y5 (V2), Y6 (V3), Y7 (V4) | probable |
| ROM-V pin 19 (VDD) | +12 V rail | probable |
| ROM-V pin 21 (VBB) | rail running down (presumably −5 V) | uncertain |

The video ROMs use pin 20 as chip select, as the datasheet has it. Only the
program ROMs show the 20/21 swap (U2).

### BUF-B, BUF-D, BUF-E — 81LS95 (crops p7 (1020,1660,1500,1880) ×2; p6 (1380,2030,1500,2300))

| Part | /G1 (1) | /G2 (19) | A inputs | Y outputs | Role | Confidence |
|---|---|---|---|---|---|---|
| BUF-B | OR-a (P10 strobe) | not traced | right side, on DB0–DB7 rows (DB0 at p7 y≈2228 … DB7 at 2104) | left side, onto SD lines (VA4–VA9 rows plus the C36/C40 lines) | CPU writes the screen data bus | probable |
| BUF-D | up; driver not traced | ground | bottom (2, 4, …, 18), on DB0–DB7 | top (3, 5, …, 17), on VD0–VD7 | CPU writes the character-generator RAM | probable |
| BUF-E | OR-e (Q4-D 17 + P12) | ground | top (2, 4, …, 18), on VD0–VD7 | bottom (3, 5, …, 17), on DB0–DB7 | CPU reads the character generator | probable |

### Timing logic — Q4-A…C, 74-A…C, OR-f, OR-g, CNT, INV-10

Crops: p7 (180,540,640,760) ×2.2; p7 (0,600,700,1000) ×1.3;
p7 (400,640,900,960) ×1.8; p7 (560,560,1180,960) ×1.6.

| Part, pin | Connection | Confidence |
|---|---|---|
| CNT 2 (CLK) | CRTC 23 Dot Rate Clock | probable |
| CNT 13 (QB) | INV-CLK → CPU XTAL1 | probable (p7 part) |
| CNT 4, 5 (B, C) | ground | clear |
| CNT 3, 6 (A, D), 1 (/CLR), 7, 10 (ENP, ENT), 11, 12, 14 | not drawn | clear |
| CNT 9 (/LOAD) | Q4-C 19, and 470 pF to ground | clear (re-read 2026-11-07: dot at p7 (1070,846); the vertical below it is faint but unbroken) |
| CNT 15 (RCO) | Q4-C 3 (p7 y≈879, crossing x≈1070 with no dot → up at x≈1106) | clear (re-read 2026-11-07) |
| Q4-C 1 | 74-C D = /Q node (8, 12): p7 y≈846 → up at x≈771 → dot on 74-C 8 → 74-C 12 | clear (re-read 2026-11-07) |
| Q4-C 2 | ALE: from the dot at p8 (1217,557) left along p7 y≈551 → down at p7 x≈740 → y≈882 right | probable (added 2026-11-06; the stretch p7 x≈790–900 is faint) |
| 74-C 11 (CLK) | 74-B /Q node (8, 12): a ÷2 chain | clear |
| 74-B 8, 12 | tied (toggle); also OR-f 5 and 74-C 11 (two dots on the p7 x≈501 vertical → y≈868 → x≈836 → up to 74-C 11; a dot at p7 x≈704 sends a branch down, not followed) | clear (re-read 2026-11-07) |
| 74-B 11 (CLK) | Q4-B 13 | clear |
| 74-B 13 (/CLR) | line from the left (not followed) | not traced |
| 74-B 9 (Q) | OR-g 1, and a line to the right (p7 y≈923) | clear / not traced |
| OR-g 2 | line from the right (p7 y≈932) | not traced |
| OR-g 3 | down/left (not followed) | not traced |
| OR-f 4 | CRTC 18 /Load Video Shift Register | probable |
| OR-f 6 | up to the net of 74-A's pin labelled "7" (U7), and on up to SHIFT-V 15 SH/LD. The line from the left into that dot starts at 74-A's "7" pin and has no other branch, so OR-f 6 is the only gate output on the net (2026-11-07) | clear (destination added 2026-11-06) |
| 74-A 3 (CLK) | Q4-A 15 | clear |
| 74-A 6, 2 | tied (toggle) | clear |
| 74-A 5 (Q) | Q4-A 8 (right to p7 x≈498 → up to y≈572 → left → down into Q4-A 8) | clear; Q4-A 8 re-read 2026-11-07 |
| 74-A 5, extra branch | This trace: "also left on p6 y≈567". Later reading: p6 y≈567 is the same Q4-A 8 row seen in the p6/p7 overlap; on both pages the row starts at the pin-8 corner and nothing runs further left (dumps p7 x 225–279, y 548–594; p6 x 1600–1679, y 540–579). Both kept | uncertain (2026-11-07); settled by another reading of p6 x 1500–1660, y 555–580, or board continuity from the 74LS74 pin 5 |
| Q4-A 16 | SHIFT-V 7 CLK (p7 y≈554 → x≈570 → y≈603 → p8). Not ALE: ALE's row is a separate segment that turns down at p7 x≈740 | clear (corrected 2026-11-06) |
| Q4-A 7 (bottom) | CRTC 23 Dot Rate Clock | probable |
| Q4-A (right-hand pin, 15) | 74-A 3 only. Not SHIFT-V 15: that pin goes to OR-f 6 | clear (corrected 2026-11-06) |
| Q4-B 14 | LATCH-V 11 (CLK) | probable |
| Q4-B 11 | CRTC 37 RAM Address Enable | probable |
| Q4-B 9 (bottom) | CRTC 24 Latch Character Generator Address | probable |
| Q4-B 13 | 74-B 11 | clear |
| INV-10 (11→10) | 11 ← CRTC 2 (Vertical Blanking); 10 → AND3-a's third input | clear (2026-11-07; was not traced) |

**"1/4" parts, candidate type.** Q4-A…D use pins 1–9, 11 and 13–19 of a
20-pin package, never 10, 12 or 20. Pins 13, 15, 17, 18 and 19 are used as
outputs. Pins 1–9, 11, 14 and 16 are used as inputs, and Q4-C 3 is fed by
CNT's RCO. That fits a 20-pin programmable logic array of the 16L8 kind:
inputs on 1–9 and 11, outputs on 12 and 19, pins 13–18 either way, 10 = GND,
20 = VCC. This is a **candidate only (U3)**: no type is printed, and it would
need its equations to model.

*Update, 2026-11-06:* Q4-A 16 was counted as an input because it was
read as ALE. It is on SHIFT-V's clock with no other source drawn, so it is
an output (pin 16 can be either way on a 16L8). ALE goes to Q4-C 2 instead,
an input pin. The candidate type still fits.

## Off-sheet signals

"In" and "out" are as seen from this board. Arrows drawn on the pads were
used where present. Pad numbers are as printed; groups A1 and A2 have no
printed numbers and are counted **from the top, starting at 1**.

### Connector A — top row (p9 (560,170,1060,640); crop ×1.6)

| Pad | Signal | Source on this sheet | Dir | Confidence |
|---|---|---|---|---|
| 8 | A0 | LATCH-ADR Q0 | out | clear |
| 7 | A1 | Q1 | out | clear |
| 6 | A2 | Q2 | out | clear |
| 5 | A3 | Q3 | out | clear |
| 4 | A4 | Q4 | out | clear |
| 3 | A5 | Q5 | out | clear |
| 2 | "A6" (ROM A6 net) | see U1 | out | clear as drawn |
| 1 | "A7" (ROM A7 net) | see U1 | out | clear as drawn |
| 12 | A8 | P20 | out | clear |
| 13 | A9 | P21 | out | clear |
| 19 | A10 / P22 | P22 | out | clear |
| 20 | A11 / P23 | P23 | out | clear |
| 21 | /PSEN | CPU 9 | out | probable |
| 28 | ALE | CPU 11 | out | probable |
| 29, 30 | GND | tied, ground symbol | — | clear |

### Connector A — bottom row (p9 (470,2150,840,2400); crop ×2.4)

| Pad | Signal | Source | Dir | Confidence |
|---|---|---|---|---|
| 25 | /RD | CPU 8 | out | clear |
| 27 | /WR | CPU 10 | out | clear |
| 22 | P17 | CPU 34 | out | probable |
| 24 | P16 | CPU 33 | out | probable |
| 26 | P15 | CPU 32 | out | probable |
| 9 | DB0 | data bus | bidir | clear |
| 10 | DB1 | | bidir | clear |
| 11 | DB2 | | bidir | clear |
| 18 | DB3 | | bidir | clear |
| 17 | DB4 | | bidir | probable |
| 16 | DB5 | | bidir | probable |
| 15 | DB6 | | bidir | probable |
| 14 | DB7 | | bidir | probable |
| 23, 31 | +5 V | tied | — | clear |
| 34 | +12 V | | — | clear |
| 35 | −5 V | | — | clear |
| 33 | −12 V | | — | clear |

Connector A carries the whole CPU bus off the board. The destination board is not named on this sheet.

### Connector A1 — 10 pads, unnumbered (p9 (940,600,1560,1080) ×1.4)

| Pad (from top) | Signal | Dir | Confidence |
|---|---|---|---|
| 1 | input 0 → BUF-A1 2 → DB0 | in | probable |
| 2 | GND | — | clear |
| 3 | input 1 → BUF-A1 4 → DB1 | in | probable |
| 4 | +5 V | — | clear |
| 5 | input 2 → 6 → DB2 | in | probable |
| 6 | input 3 → 8 → DB3 | in | probable |
| 7 | input 4 → 12 → DB4 | in | probable |
| 8 | input 5 → 14 → DB5 | in | probable |
| 9 | input 6 → 16 → DB6 | in | probable |
| 10 | input 7 → 18 → DB7 | in | probable |

Each input has 2.2 kΩ to +5 and 100 Ω in series. **What is wired to A1 is
not named on this sheet.** The issue's start, steering, accelerator, gear and
test inputs are not labelled anywhere on pages 6–9 (U8).

### Connector A2 — 14 pads, unnumbered (p9 (940,1060,1560,1380) ×1.4)

| Pad (from top) | Signal | Dir | Confidence |
|---|---|---|---|
| 1 | LATCH-A2 Q0 | out | clear |
| 2 | +5 V | — | clear |
| 3 | Q1 | out | clear |
| 4 | GND (also G 12) | — | clear |
| 5 | Q2 | out | clear |
| 6 | +12 V | — | clear |
| 7 | Q3 | out | clear |
| 8 | −5 V | — | clear |
| 9 | Q4 | out | probable |
| 10 | −12 V | — | clear |
| 11 | Q5 | out | probable |
| 12 | BF (audio) → connector G 7 | in | clear |
| 13 | Q6 | out | probable |
| 14 | Q7 | out | clear |

Supplies plus an audio return suggest the sound board. The sheet doesn't say so.

### Connector B — "OUT VIDEO" (p8 (590,220,820,300))

| Pad | Signal | Confidence |
|---|---|---|
| 2 | video: AND3-a 6 and AND3-b 8, each through 680 Ω; the resistors join at a dot at p8 (705,736). "OUT VIDEO" is written over pads 3–2; read as pad 2's (probable) | clear (2026-11-07; was probable) |
| 1 | arrow to the right, not followed | not traced |
| 3 | arrow to the left, not followed | not traced |

### Connector C (pages 6–8)

Groups as drawn. Pad numbers read at ×2.4–×5 (p6 (1040,2250,1360,2390),
p7 (250,2230,800,2390), p8 (450,2240,820,2390)).

Each pad was followed up from the pad (threshold 195). All arrows point out
of the board, except C4 pads 10, 17, 12 and the unnumbered one, whose arrows
point in.

| Pad | Signal | Reaches on this sheet | Confidence |
|---|---|---|---|
| **C1 group (p6)** | | | |
| 31 | VA0 | MUX-VA 4 (1Y), RAM-V 5, ROM-V 8 | probable |
| 25 | VA1 | MUX-VA 7, RAM-V 6, ROM-V 7 | probable |
| 26 | VA2 | MUX-VA 9, RAM-V 7, ROM-V 6 | probable |
| 30 | VA3 | MUX-VA 12, RAM-V 4, ROM-V 5 | probable |
| 22 | VA4 = SD (RAM-C2 11) | BUF-VA 3, BUF-B, RAM-V 3, ROM-V 4 | probable |
| 21 | VA5 = SD | BUF-VA 5, BUF-B, RAM-V 2, ROM-V 3 | probable |
| 20 | VA6 = SD (RAM-C2 13) | BUF-VA 7, BUF-B, RAM-V 1, ROM-V 2 | probable |
| 33 | VA7 = SD (RAM-C2 14) | BUF-VA 9, BUF-B, RAM-V 17, ROM-V 1 | probable |
| 34 | VA8 = SD | BUF-B, RAM-V 16, ROM-V 23 | probable |
| 35 | VA9 = SD (RAM-C1 12) | BUF-B, RAM-V 15, ROM-V 22 | probable |
| 40 | SD (RAM-C1 13) | DEC-V 1 (A), BUF-VA 15, BUF-B | probable |
| 36 | SD (RAM-C1 14) | DEC-V 2 (B), BUF-VA 17, BUF-B | probable |
| 38 | RAM-B2 DATA OUT (12) | — | probable |
| 37 | runs to p6 (925,1809), near the 2102 /CE lines | — | uncertain |
| 39 | runs to p6 (960,1890), near RAM-B1 DATA OUT | — | uncertain |
| **C2 group (p6/p7)** | | | |
| 3 | DB0 | BUF-B, BUF-D, BUF-E | probable (seam) |
| 4 | DB1 | same | probable |
| 5 | DB2 | same | probable |
| 6 | DB3 | same | probable |
| 7 | DB4 | same | probable |
| 8 | DB5 | same | probable |
| 9 | DB6 | same | probable |
| 11 | DB7 | same | probable |
| **C3 group (p7)** | | | |
| 32, 19 | +5 V | | clear |
| 2 | +12 V | | clear |
| 1 | −5 V | | clear |
| 43, 28 | GND | | clear |
| **C4 group (p8)** | | | |
| 10 (arrow in) | VD0 (p8 row y≈1467) | BUF-D | probable |
| 17 (in) | VD1 (y≈1485) | BUF-D, BUF-E, LATCH-V 4 | probable |
| 12 (in) | VD2 (y≈1503) | BUF-E, LATCH-V 7 | probable |
| unnumbered (in) | VD3 (y≈1522) | BUF-E, LATCH-V 8 | probable |
| 15 | VD4 (y≈1540) | RAM-V6, LATCH-V 13 | probable |
| 14 (or 19, U9) | VD5 (y≈1558) | RAM-V6, BUF-E, LATCH-V 14 | probable |
| 24 | VD6 (y≈1575) | RAM-V6, BUF-E, LATCH-V 17 | probable |
| 23 | not followed (expected VD7) | — | uncertain |
| 27 | not followed | — | not traced |
| 16 | OR-b 11 (P11 strobe) | — | probable |
| 43 (duplicate number, U9) | OR-d 6 (P10, strobe 17) | — | probable |
| 45 | AND3-b 8 (Line Rate Clock AND Vertical Sync; corrected 2026-11-06) | — | clear (2026-11-07; was probable) |
| 44 | AND3-a 6 (text video: /QH AND Line Rate Clock AND NOT Vertical Blanking) | — | clear (2026-11-07; was probable) |
| 41 | MUX-ROW 2Y. Not SHIFT-V's clock (corrected 2026-11-06) | — | probable |

So connector C carries, to the video board: the character-generator
address (VA0–VA9 plus two more screen-data bits), the CPU data bus, the
character-generator data bus (some lines arrive from outside), two P1x
strobes and MUX-ROW 2Y, the text video, and the sync made from the line-rate
and vertical-sync signals.

### Connector F — coin and meters (p9 (1240,1400,1760,2200))

| Pad | Signal | Dir | Confidence |
|---|---|---|---|
| 1 | "CONTATORI +": meter supply, common of the 3 × 1N4002 | in | clear |
| 5 | meter 1 (DRV-MTR 2/4, 33 Ω): counts coin F6 | out | clear |
| 4 | meter 2 (6/8): counts coin F7 | out | clear |
| 3 | meter 3 (10/12): counts coin F2 | out | clear |
| 6 | coin input → FF-C1 /PR, DRV-MTR 1/3; 180 Ω to +5, 33 Ω series | in | clear |
| 7 | coin input → FF-C3 /PR, DRV-MTR 5/9 | in | clear |
| 2 | coin input → FF-C2 /PR, DRV-MTR 11/13 | in | clear |
| 8 | "GETTONI" (coin mechs): ground | — | clear |

Which coin input is left or right ("gettoniera sinistra/destra" in the
manual) is not stated on the sheet.

### Connector G — power and audio (p9 (960,290,1600,560) ×1.5)

| Pad | Signal | Confidence |
|---|---|---|
| 9, 10, 11 | GND | clear |
| 4, 5, 6 | +5 V | clear |
| 1 | +12 V | clear |
| 3 | −5 V | clear |
| 2 | −12 V | clear |
| 7 | BF (audio) out, from A2 pad 12 | clear |
| 12 | BF, tied to ground | clear |

There is one 10 µF 16 V tantalum on each rail ("4 × 10 µF 16 V TANT.").

The pencil sketch on p8 (1090,1760,1700,2200) shows a board outline with A1,
A2, F, G on one edge and A, C on the other. It is a later note, not part of the
drawing.

## Unresolved

| # | Item | Crop | What would settle it |
|---|---|---|---|
| U1 | **Program-ROM A6 and A7 are drawn to RAM-B1/B2 pin 11, which is 2102A DATA IN (Intel datasheet), not to LATCH-ADR Q6/Q7.** Re-checked in the second pass with the 2708 and 2102A pinouts. The path was followed from ROM pins 2/1 (all four ROMs) to connector A pads 2/1 and to RAM-B1/B2 pin 11. Every turn is a drawn corner, not a crossing; each corner was viewed at ×3–×5: p8 (770,670,860,740), p8 (770,2060,860,2120), p7 (130,2010,220,2130), p6 (1510,2010,1600,2130), p6 (940,1770,1020,2080). The nested pair keeps its order across both strip seams. No dot or tee joins anything else to it. On this sheet the net has **no driver**: 2708 address pins and 2102 DATA IN are inputs. LATCH-ADR Q6/Q7 go to BUF-125B inputs instead, and BUF-125B's outputs run into the CRTC-address area (faint, not settled). As drawn the program could not run past 64-byte blocks. A link is missing from the drawing; I have not invented one. | as listed, plus p8 (740,690,900,2120) | Continuity test on a board: ROM socket pins 2/1 to the 74LS374 pins 16/19, to the 74LS125 pins 8/11 and to the 2102 pins 11/12; or a sharper scan of the faint 74LS125 outputs |
| U2 | **Program-ROM pins drawn "20" and "21" are swapped against the Intel datasheet** (20 = /CS/WE, 21 = VBB). "21" carries the 74LS42 select and "20" the −5 V rail, on all four program ROMs. The four video ROMs are drawn the datasheet way: pin 20 carries the DEC-V select, 19 +12 V, 21 a separate rail. So this is a drafting slip on the program ROMs: select on 20, −5 V on 21. | p8 (1430,540,1785,760) ×2.5; p6 (1050,1350,1420,1730) ×1.8 | Board check |
| U3 | **The "1/4" parts (Q4-A…D)**: no type printed. The pin usage fits a 20-pin 16L8-style programmable array (see the timing-logic section). Q4-D takes /RD and /WR and gives two strobes, 17 and 18, drawn dashed. Their logic is unknown. | p7 (1100,560,1400,800) ×2.5; p6 (1590,570,1700,850) | Read the part on a board; dump it if it is a PAL |
| U4 | DP8350: **pin functions now assigned from the National datasheet.** Still open: the crystal frequency (not printed; 10.92 MHz is only the standard-mask value) and whether this is a custom mask (no suffix printed). | p6 (300,760,1000,1240) ×1.4, p6 (740,980,1000,1080) ×4 | Crystal and DP8350 markings on a board |
| U5 | **Settled 2026-11-06.** /INT is CRTC 4 (Vertical Sync), through AND3-b 11. The unidentified line (p8 y≈1187 → x≈437 → y≈1132 → left) is CRTC 4. AND3-b 11 is not joined to 9/10: there is a clear gap above its dot. CRTC 13 feeds only AND3-a and AND3-b 9/10. Two readings of three agree. | p8 (380,1060,560,1250) ×6, p7 (1560,1050,1720,1240) ×6, p7 (1280,1000,1560,1200) ×4 | Board: 8035 pin 6 to DP8350 pins 4 and 13 |
| U6 | CPU clock ratio, bounded. CNT runs on the DP8350 Dot Rate Clock and loads B = C = 0 with A, D, ENP, ENT and /CLR not drawn. If the undrawn inputs float high and Q4-C passes RCO to /LOAD, CNT counts 9 → 15: XTAL1 = dot clock ÷ 7, duty 4/7. If /LOAD never asserts: dot clock ÷ 4. | p7 (560,560,1180,960) ×1.6 | Q4-C function; scope on a board |
| U7 | 74-A: a pin labelled "7" (GND on a 74LS74) sits on the net driven by OR-f 6. So it is an input, probably a mislabelled /PR (4) or /CLR (1). Its /Q (6) is drawn tied to D (2). | p7 (180,540,640,760) ×2.2, p7 (400,640,900,960) ×1.8 | Board check |
| U12 | DEC-V Y4 (pin 11) selects RAM-V1/V2 **and** ROM-V1 together, with a drawn dot. Read cycles would make them fight on the VD bus unless one of them never reads (for example, RAM-V1/V2 only written). | p6 (1050,1350,1420,1730) ×1.8 | Board check |
| U13 | DEC-V input C (3) and G1 (6) have pull-ups and lines going down that were not followed. DEC-V /G2A is MUX-ROW 3Y. The source of MUX-ROW S (1) is not traced, so when the CPU can reach RAM-V3…V6 is not settled. | p6 (790,1230,1120,1720) ×1.8 | Follow the lines on p6 |
| U14 | **Settled 2026-11-06.** SHIFT-V's clock (7) comes from Q4-A 16, and SH/LD (15) from OR-f 6. The MUX-ROW 2Y / C41 line along p8 y≈1205 crosses both pins without dots. Two readings of three agree. | p8 (200,1150,340,1250) ×6, p7 (150,480,600,640) ×2.5, p7 (600,630,700,770) ×6 | Board: 74LS166 pin 7 to the Q4-A socket's pin 16 |
| U8 | Start, steering, accelerator, gear, tilt and test inputs are not named on this sheet. Candidates: connector A1 (8 inputs read with P13) and off-board readers on the connector A bus. | p9 (940,600,1560,1080) | Wiring of the harness and of the other boards |
| U9 | Connector C right group: the pad after 15 reads "14" or "19" (19 is also used in the supply group), and "43" appears in both the supply group and this group. One pad has no number. | p8 (480,2270,700,2350) ×5, p7 (600,2240,780,2340) ×5 | Board connector, or the other boards' sheets for the matching pin |
| U10 | **Settled.** 81LS95 pin pairing confirmed from the DM81LS95A datasheet (A1 = 2 … A4 = 8, A5 = 12 … A8 = 18; Y1 = 3 … Y4 = 9, Y5 = 11 … Y8 = 17). The A1, DIP and coin bit numbers stand as given. | | |
| U11 | **Settled.** 2102A pinout from the Intel datasheet: 9 GND, 10 VCC, 11 DATA IN, 12 DATA OUT, 13 /CE. It agrees with the drawing. | | |

| U15 | Connector C2 pad 3: its line has a junction dot with the horizontal line just above the connector, which the other pads cross without dots. Probably just how DB0 arrives from its bus line, but not confirmed. Noted in the spot-check of 2026-11-06. | p7 (250,2230,800,2390) ×1.8 | Follow pad 3's line on p7 |

## Spot-check (2026-11-06)

Eight rows were checked again against zoom-3 renders of the same boxes. Rows 1, 2, 3, 5, 7 and 8 agree; U1 stays unresolved as a probable drafting error. Rows 4 and 6 were checked only in part: the crops show the wires arriving at the 74LS157 (row 4) and leaving the 2114s (row 6), not their other ends. On row 8, CNT data pins 4/5 (B, C) are grounded and that A (3) and D (6) are not drawn, which agrees with U6. Row 7 has the pad 3 dot (U15). No board is known to be available for continuity checks.

## Evidence from the MAME driver, 16 December 2026

The pin tables above stay **as drawn**. These points come from running the
game's own program and ROMs in a MAME driver (not in this repository) and comparing with
the gameplay recording (youtube.com/watch?v=sO_pX4Ki2PY). "Strong" = the program
or the ROM contents decide it. "Video only" = it fits the recording and
nothing else supports it. The recorded board has a RAM fault, so it is not
used to judge character shapes. All of it still needs a board check.

- **LATCH-V 3 (D0) and BUF-E 18 must join VD0: a missing junction dot
  (strong).** The wire crosses the VD rows without a dot
  ([CPU_LEFTOVERS_READING](../CPU_LEFTOVERS_READING.md), item 3), so as drawn
  the CPU reads DB0 = 1 from the character generator. The program builds the
  title logo from bytes it reads there (8CD–8FD). With DB0 stuck at 1 every
  part of the logo has wrong pixels; with VD0 it is clean in both ROM sets:
  OLYMPIA in set 2, MONZA G.P. in set 1. Only VD1–VD7 are shown, so normal
  text does not reveal the fault.
- **Not a wiring matter:** the program can lose a logo byte. Its interrupt
  handler restores port 2 from R2, while the logo routine holds its address
  in R4 (interrupt between 8EC and 8FA). The next title pass repairs it. This
  was seen in simulation only: the recording shows a complete logo.
- **U4, the clock: the board draws 48.55 pictures a second, not 50 (measured).**
  The camera films at 30.000 frames a second, and the screen flickers in it at
  11.447 Hz, steady over 120 s, with a second line at 7.11 Hz. The flicker's
  phase moves along the scan lines, so it is the screen's refresh: 60 − 11.447
  = 48.553 Hz (the second line is twice that). Two readings fit within 0.01 Hz:
  - 10.604 MHz with the standard 700 × 312 dots. The core and the driver use
    this one.
  - 10.535 MHz with 310 lines, which needs a custom DP8350 mask. MAME's board
    notes list an "oscillator 10535" (comparison only).
  The standard 10.92 MHz with 312 lines gives 50.00 Hz and does not fit. The
  marking on a real crystal would settle it.
- The recording shows no marks on the text from CPU accesses to the screen or
  character RAM (video only).

## Not checked

- On the video side, still not traced:
  - RAM-C1/C2 /CS and the address-pin order (which CRTC address line feeds
    which RAM pin);
  - RAM-B /CE and RAM-B1 DATA OUT;
  - BUF-TL inputs and BUF-125A;
  - BUF-125B outputs (faint);
  - BUF-B /G2 and BUF-D /G1;
  - the common RAM-V /WE source;
  - ROM-V pin 21;
  - DEC-V C and G1 sources, and MUX-ROW S;
  - 74-B /CLR, OR-g 2 and 3, Q4-D 5 (Q4-C 2 is ALE; INV-10 traced);
  - CRTC 10 destination (CRTC 4 and CRTC 2 traced);
  - BUF-VA /G2's source (followed to p6 x≈975 only), and the branch
    going down from the dot at p7 x≈704 on the 74-B 8/12 net;
  - connector C pads 23, 27, 37, 39.
- The p6/p7 top-bus lines below y≈600 other than those listed.
- Resistor values not printed or not legible: the PROG pull-up and the
  resistor next to the 8035 pins 7/26/5.
- No comparison with Monaco GP: this board has no Monaco equivalent.
- ROM file names and CRCs (MAME list) are not mapped to sockets.

## Conventions for later Monza traces

- Use the IC names in the [IC list](#ic-list) for this board. For other
  boards, name ICs as `<board>-<type>-<n>` when the sheet prints no number,
  and keep any printed number.
- Name buses by function and keep these names. Port bits are `P1x`/`P2x`.
  - A0–A7 (LATCH-ADR) and A8–A11 (P20–P23).
  - DB0–DB7: CPU data.
  - SD0–SD7: screen-RAM data. Six of these bits are also VA4–VA9.
  - VA0–VA9: character-generator address, on connector C1.
  - VD0–VD7: character-generator data, on connector C4.
  - N-INT: the node feeding /INT. Since 2026-11-06 it is the CRTC 4
    (Vertical Sync) net: CPU 6 and AND3-b 11.
  - DP8350 signals by their datasheet names (LC0–LC3, Line Rate Clock,
    Dot Rate Clock, /LVSR, LCGA).
- Give connector pads as `<connector><pad>`, for example `A21`, `C16`, `F6`.
  For the unnumbered groups use `A1.n` and `A2.n`, counting from the top.
- Match other sheets to this one through the [off-sheet tables](#off-sheet-signals):
  connector A (CPU bus), A2 (sound latch), C (video), B (video out), F
  (coins), G (power).
- Give crops as `p<page> (l,t,r,b)` on the zoom-3 render, with the
  magnification used for reading.
