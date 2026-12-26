# Olympia Vega schematic compared with Monza GP's CPU & I/O board (12 December 2026)

A reading made for `CPU_LEFTOVERS_READING.md`, unchanged. Vega crops are `vega p<page> (l,t,r,b)` on a zoom-3 render of the 1200 x 1500 pt pages of `Olympia-Vega.pdf` (sha256 7888fe26...4fc1, not in the repository).

## Olympia Vega schematic as evidence for Monza GP's CPU & I/O board

Reading of 12 December 2026. Sources: vega.pdf (10 pages) and monza.pdf
(pages 6-9), plus the Monza trace files, read as context.
No emulator source, ROM or redraw was opened. Vega boxes are in pixels of a zoom-3 render of a
1200 x 1500 pt page (3600 x 4500). Monza boxes are on the zoom-3 render
(1785 x 2526). "xN" is the output zoom.

## 0. Vega page map

The title boxes ("VEGA 1".."VEGA 4", circled sheet number
top right) are on the **odd** pages, and the even pages are the left halves.

| Sheet | Left half | Right half (title) | Pairing evidence | Content |
|---|---|---|---|---|
| VEGA 1 | p2 | p1 | page order. F4 367 is split between p2 and p6, so all four sheets are one board | 40-pin C2 (sound chip, see item 7), 40-pin C1, LM380 amplifier; p1: colour/video output resistors ("VIDEO"), 2716 I3/L3, 174s, 253/257, E6 138, 161 H2/I2, 191 F6/G6 |
| VEGA 2 | p4 | p3 | a box straddles the seam: p4 (2900,900,3600,1120) x5 shows "139 . M7" with pins 4, 5, 6, 3; p3 (0,880,300,1120) x5 shows its right side (pin 1 to a ground symbol, pin 2) | 2716 N8/M8/L8, 191 L10/M10, 86 L9, 374 I8, 253 H8, 93 C7/L7; p3: 161 M9/N9/P9, 374 M10/P10, 2716 P8, 174 P7, 32/02/86 gates, "5 MHz" pad 11 |
| VEGA 3 | p6 | p5 | A1 374 straddles the seam: its outputs on p6 (2900,1100,3600,1600) x4, its inputs on p5 (0,250,1100,1600) x3 | **the CPU and CRT-controller sheet**: 8035 (F2), CRT controller (C5), 8255-type (F1), program ROMs C3 2532 + C4 2716, A1 374 address latch, G3 42, A2 374 + F4 367, 2114 A3/B3, character ROMs C6/C7 2716, 374 + D8 166 serializer, 74 A4/A5, 107 A6/G4, E3 "SELETTORE" DIP |
| VEGA 4 | p8 | p7 | page order (not checked by a straddle) | object/position hardware: 191 counters (H11, G11, I11, F11, L11, E11), 161s, 81LS95s, 374 B11/C11/A11, 2716 D9/E9, 374 F8/F9, 253 G8/G9, 173 N11/P11, 138 E10, 367 H7 |

Page 9 (DIP table) and page 10 (handwritten notes) were not needed.

## (a) Board correspondence

**Position labels.** Vega prints a grid position for every IC (letters A-P,
numbers 1-11: A1, C5, F2, G3 ...). Monza prints **no** position labels: it
prints part types only ("8035", "2708", "74LS374", "8350", "1/4" ...)
(monza p8 (0,0,1785,2526) x1.4, monza p6 (300,760,1000,1240) x3). Vega, the
other way round, leaves the type off its large parts: C5, F2, F1, C1 and C2
carry no type; they are identified below from their drawn pin numbers.

**Identification of Vega's unlabelled 40-pin parts** (from drawn pin use):
- F2 = 8035/8048-family CPU: pin 4 with 1 uF to ground, 6, 10; top 21-24 and
  35-38, 39, 1; 27-34 to the DIP switch; 12-19 bus; 11; 25; 9; 20 ground;
  40/26/5/7 to +5; 2/3 clock. vega p5 (450,500,1700,1250) x3.6.
- F1 = 8255-type PPI: 36, 5, 6, 9, 8 on one side; 34-27 on a bus; 18-25; 14,
  15, 16; 37-40, 1-4; 35; 7 and 26. vega p5 (80,2150,1050,2500) x4.
- C5 = DP8350-type CRT controller: crystal on 21/22; 6-9; 23, 18, 10; 20
  ground; 40 supply; 37; address pins on top. vega p6 (1250,2280,2100,2620)
  x5, label p6 (1550,2340,1850,2430) x10 (only "C5"; the faint mark before
  it is not a type).
- C2 = AY-3-8910-type sound generator: 37-30 on the 39-46 bus, 22 from pad
  12, pin 1 to ground, outputs 4 and 38 tied together into the LM380 stage.
  vega p2 (900,300,2200,1800) x2.6.

| Monza part (trace name) | Vega part, position | Same or different | Crops |
|---|---|---|---|
| CPU 8035 | F2 (no type printed) | same CPU type. Different use of the ports: Vega P10-P17 (27-34) all go to E3 "SELETTORE" (DIP); Monza P10-P12 make video selects, P13/P14 select I/O, P15-P17 go to connector A | vega p5 (450,500,1700,1250) x3.6; monza p8 (1150,1000,1700,1780) |
| CPU clock: INV-CLK (74LS04) ← CNT 74LS161 QB, CNT on Dot Rate Clock, /LOAD from Q4-C | 74 A4 (pins 2,3,5,6) toggled by the Dot Rate Clock; Q → XTAL2 and through F3 (04) 5→6 → XTAL1 | **different** (no 161, no "1/4" part) | see item 4 |
| LATCH-ADR 74LS374 | A1 374 | same type and role (address latch; Q0-Q7 to program-ROM A0-A7) | vega p6 (2500,150,3600,1500) x2.7 |
| ROM0-ROM3, 4 x 2708 | C3 2532 + C4 2716 | **different** (two parts, other types) | vega p5 (1450,150,2900,1250) x3 |
| DEC-ROM 74LS42 (A = P22, B = P23, C = /PSEN, D = ground) | G3 42 (D = pin 12 to ground; A, B, C from three top-bus rows, sources not followed) | same type, D grounded on both; inputs not shown to be the same | vega p6 (2050,550,2950,1650) x3; monza p9 (830,380,1010,680) x3 |
| none | F1 8255-type PPI, C1 40-pin | **Vega only** | vega p5 (80,2150,1050,2500) x4 |
| BUF-A1, BUF-SW (81LS95), SW1 on BUF-SW, coin FFs 74LS74 | DIP E3 on CPU port 1; 107 A6/G4 and 81LS95s elsewhere | **different** | vega p5 (450,500,1700,1250) x3.6, p5 (1250,1850,1800,2600) x4 |
| LATCH-A2 74LS374 → connector A2 (sound board); OR-A2 clock; /OE ground | A2 374 → bus pads 46..39 → C2 sound chip; /OE tied to F4 367 /G2 | **different** (see item 7) | vega p6 (1000,1150,2050,2250) x3.6 |
| none (sound is off-board) | C2 AY-type sound chip + LM380 amplifier | **Vega only** | vega p2 (900,300,2200,1800) x2.6 |
| CRTC 8350 | C5 (no type printed) | same function. **Strapping differs**: Monza pin 5 → +5, pin 3 → ground, 2.2 kΩ pull-ups on 26-35, 15 → RC reset; Vega pin 5 → ground symbol, pin 3 → a line down, no pull-ups drawn, pin 15 → a line to the left | vega p6 (1200,1950,2200,2350) x4.5, p6 (900,2250,2100,3200) x3; monza p6 (300,760,1000,1240) x3 |
| CRTC crystal: 560 Ω on 21, 10 pF each side, no value printed | R42 on 21 (value written "47" with a mark, not 560), C10/C11 10 pF, crystal "10,7 MHz" | same form, different resistor value | vega p6 (980,2300,1450,2850) x7, p6 (1180,2470,1330,2620) x10; monza p6 (740,980,1000,1080) x8 |
| RAM-C1/C2 2114 (screen RAM) | 2114 A3, B3 | same type; wiring not compared | v6 overview |
| RAM-B1/B2 2102 | none seen | **Monza only** | — |
| RAM-V1-V6 (2114) + ROM-V1-V4 (2708), DEC-V 74LS138 | C6, C7 2716 (character ROMs) | **different** (no RAM character generator on Vega) | vega p5 (0,3300,1650,4000) x2.4 |
| LATCH-V 74LS374 → SHIFT-V 74LS166 (all 8 bits: 2→2, 19→3, 16→4 ...), CLK INH ground | 374 (no position printed) → D8 166: 2→3, 5→4, 6→5, 9→10, 12→11, 15→12, 16→14; 19 goes elsewhere; 166 pin 6 to ground | same parts, **different bit wiring** (7 bits to B-H on Vega) | vega p5 (0,3300,1650,4000) x2.4; monza p8 (0,1100,460,1640) |
| Q4-A..Q4-D "1/4" boxes | none in the C5 timing area; discrete 74 A4 (two halves), unlabelled 74, 74 A5, 107 A6, 32 E5, 08 F5, 04 B4 | **different** | vega p6 (950,2700,2300,4100) x2.4, p6 (2200,2700,3600,4100) x2.4; monza p7 (150,520,1420,980) x2 |
| CNT 74LS161 | none on C5 23 | **Monza only** | same crops |
| BUF-TL/BUF-VA/BUF-B/D/E 81LS95, MUX-VA/MUX-ROW 157, BUF-125 | not found on sheet 3; 81LS95s and 157/257s appear on sheets 1, 2 and 4 in other roles | different | overview renders |

**Conclusion.** Vega's CPU/video sheet (VEGA 3, pages 6+5) is **not the same
board** as Monza's C.P.U. & I/O board. It is a later Olympia design built from
some of the same blocks: 8035 CPU, a 374 address latch, a 74LS42 with D
grounded, a DP8350-type controller, 2114 screen RAM, and a 374 → 166 video
serializer. It differs in the program-ROM types and count, the 8255-type
PPIs, the on-board AY-type sound chip, the DIP on CPU port 1, the CPU clock
divider, the DP8350 strapping, the character generator (ROM only) and the
whole timing area (no "1/4" parts, no 161). Under rule 5, **no Vega reading
transfers to Monza as same-board evidence.** Every item below stays open for
Monza. The Vega facts are recorded only as context.

## (b) Items

### 1. U1: program-ROM A6/A7

- **Monza:** ROM pins 2 and 1 run to RAM-B1/B2 pin 11 (2102 DATA IN) and to
  connector A 2/1, with no driver. LATCH-ADR Q6/Q7 go to BUF-125B instead.
  monza p8 (740,640,1785,820) x2; trace boxes p8 (740,690,900,2120),
  p6 (940,1770,1020,2080).
- **Vega:** A1 374 outputs 2, 5, 6, 9, 12, 15, 16, 19 rise in order to the top
  bus rows 1-8, each with a dot (vega p6 (2500,150,3600,1500) x2.7,
  p6 (2900,1100,3600,1600) x4). The rows cross to p5 in the same order (row
  y ≈ 274-480 on p6, 280-485 on p5). On p5 each row drops with a dot to C3
  pins 8, 7, 6, 5, 4, 3, 2, 1 and runs on to C4 pins 8 ... 1
  (vega p5 (0,150,1450,1250) x3, p5 (1450,150,2900,1250) x3). So on Vega,
  ROM A6 (pin 2) = A1 Q6 (16) and A7 (pin 1) = A1 Q7 (19). Clear on each
  page; the seam crossing is probable (row order kept).
- **Surroundings agree?** No. Vega's ROMs are a 2532 and a 2716, not 2708s.
  Vega has no 2102s and no 74LS125 on Q6/Q7.
- **Verdict: still open.** Vega shows the ordinary latch-to-ROM wiring for
  its own ROMs, but the parts around it differ.

### 2. U3: the "1/4" parts Q4-A..D

- **Monza:** four boxes marked "1/4", pins 1-9, 11, 13-19. They make the
  shift clock (Q4-A 16), drive RAM Address Enable (Q4-B 11 → CRTC 37), the
  74-B clock (Q4-B 13) and the LATCH-V clock (Q4-B 14), load the CNT (Q4-C 19),
  and make strobes from /RD and /WR (Q4-D 17/18). monza p7 (150,520,1420,980)
  x2, p7 (1180,670,1290,780) x10.
- **Vega:** there is no "1/4" box in the C5 timing area. What Vega draws
  there, from the crops:
  - C5 23 → B4 (04) 3 → 4 → clock 11 of the second half of A4 (74);
  - C5 23 also → CP 3 of the first half of A4 (see item 4);
  - C5 18 → E5 (32) input 2; E5 1 comes from the right and E5 3 runs right;
  - C5 bottom pin drawn "22" (illegible; 22 is already the crystal pin at the
    top left, so this is probably 24) → B4 9 → 8;
  - C5 10 → down;
  - C5 37 → right, then down. Not followed.
  - Other parts nearby: an unlabelled 74 (pins 11, 13, 12, 8, 9), A5 (74),
    A6 (107 JK), E5 4/5 → 6, F5 (08), and a 100 pF delay on the second A4
    half's /CLR. Crops: vega p6 (950,2700,2300,4100) x2.4,
    p6 (2200,2700,3600,4100) x2.4, p6 (1000,2550,1750,3200) x4.5.
  - Vega's CPU-side selects use G3 (42) and F5 (08) gates, not /RD, /WR
    strobes made by a "1/4" part (vega p6 (2050,550,2950,1650) x3).
  - Aside: p3 has a box whose type reads like "1/4" beside "M7" (or "H7")
    (vega p3 (0,1500,600,1900) x6). Its pins (2-5, 7, 9-13) all fit a 16-pin
    part; Monza's Q4 boxes use pins 13-19. Two boxes cannot both be M7, so
    the label is not clean either. It does not explain Monza's "1/4".
- **Surroundings agree?** No. The parts and pins around the DP8350 outputs
  differ: no 161, no "1/4" part, no OR of /RD and /WR. **No Monza pin
  correspondence is established, so no logic is given for any Monza pin.**
- **Verdict: still open.**

### 3. U4: DP8350 crystal and mask

- **Monza:** "8350" printed, no suffix. 560 Ω on pin 21, a crystal with no
  value, 10 pF to ground on each side. monza p6 (300,760,1000,1240) x3,
  p6 (740,980,1000,1080) x8.
- **Vega:** C5 prints no type at all (vega p6 (1550,2340,1850,2430) x10).
  - Crystal written **"10,7 MHz"**, i.e. 10.7 MHz.
  - Pin 21 → R42 → crystal and C10 10 pF to ground. R42's value is written as
    "47" with a scribbled mark (not 560).
  - Pin 22 → other crystal end and C11 10 pF to ground.
  - Crops: vega p6 (980,2300,1450,2850) x7, p6 (1180,2470,1330,2620) x10.
  - Vega labels its pad 11 "5 MHz" (vega p3 (2650,830,2900,1020) x6). Pad 11
    is the 74 A4 /Q output, i.e. the dot clock ÷ 2 (see item 4). 10.7 / 2 ≈
    5.35, which is consistent with that label.
- **Surroundings agree?** Partly:
  - the crystal network has the same form, but the series resistor differs;
  - the controller's strapping differs (pin 5 to ground on Vega, +5 on
    Monza; pin 3; no address pull-ups on Vega);
  - the board differs.
- **Verdict: still open.** No mask suffix is printed on either drawing. 10.7
  MHz is Vega's value for its own C5 and does not transfer.

### 4. U6: the CPU clock ratio

- **Monza:** CNT (74LS161) clocked by CRTC 23; QB → INV-CLK → XTAL1; XTAL2 not
  drawn; /LOAD from Q4-C 19. monza p7 (560,560,1180,960).
- **Vega:**
  - C5 23 (dot clock) has a dot at vega p6 (1337,2695). From there it runs
    right along y ≈ 2698 to a corner at x ≈ 1830, down to y ≈ 2827, right,
    and down into **A4 CP 3**. The corners are clear and the crossings carry
    no dots: vega p6 (1300,2620,2450,2900) x4, p6 (1760,2660,2100,2860) x9.
  - A4 is a toggle: D (2) is tied to /Q (6). Its Q (5) → right → up at
    x ≈ 2333 → corner at y ≈ 2531 → right (plain crossings):
    vega p6 (2150,2480,2420,2990) x5, p6 (2000,2380,3600,2900) x2.6.
  - The line crosses to p5 at y ≈ 2528 and runs right to x ≈ 1335, then up:
    vega p5 (0,2380,1400,2640) x3, p5 (1150,1850,1550,3000) x3.
  - There it reaches F2 pin 3 (XTAL2) with R40 470 Ω to +5, and F3 (04)
    input 5. F3 6 → F2 pin 2 (XTAL1), with R41 to +5:
    vega p5 (1180,1430,1850,1650) x6.
  - So the Vega 8035 clock is the **dot clock ÷ 2** (A4 Q on XTAL2, its
    inverse on XTAL1). With "10,7 MHz" that is ≈ 5.35 MHz. The seam crossing
    is probable; all else is clear.
  - A4 /Q also goes to pad 11, "5 MHz": vega p6 (1950,2850,2250,3750) x4,
    p6 (1990,2930,2120,3130) x10, p6 (950,3600,2150,3800) x3. The A6 /Q line
    crosses this net without a dot: vega p6 (1980,3510,2120,3640) x12.
- **Surroundings agree?** No. Vega uses a 74 toggle and an inverter; Monza
  uses a 74LS161 with a load from a "1/4" part and drives XTAL1 only.
- **Verdict: still open.**

### 5. U7: 74-A's pin "7"

- **Monza:** ½ 74LS74, pins 2, 3, 5, 6 (D tied to /Q) plus a pin labelled "7"
  on the OR-f 6 net. CLK ← Q4-A 15, Q → Q4-A 8. monza p7 (180,540,640,760)
  x2.2.
- **Vega:** the toggle that most resembles it is A4's first half: pins 2, 3,
  5, 6, with D tied to /Q. **No /PR, /CLR or "7" pin is drawn.** Its CLK is
  the dot clock directly, and its Q is the CPU clock (item 4).
  vega p6 (1650,2550,2400,3200) x4.5.
- **Surroundings agree?** No. Monza's 74-A is clocked through Q4-A and its Q
  returns to Q4-A, not to the CPU. They are not shown to be the same flip-flop.
- **Verdict: still open.**

### 6. U12: DEC-V Y4 selecting RAM-V1/V2 and ROM-V1

- **Monza:** 74LS138 Y4 (11) → RAM-V1/V2 /CS and ROM-V1 pin 20, with a dot.
  monza p6 (790,1230,1420,1800) x2.
- **Vega:** no RAM character generator. The character ROMs C6/C7 (2716) feed
  a 374 and D8 166 (vega p5 (0,3300,1650,4000) x2.4). Vega's 138s (E6 on p1,
  E10 on p7) and the 139/138 M7 (p4/p3) are elsewhere and drive no
  2114/2716 pair together.
- **Verdict: still open.** Vega is silent here.

### 7. The sound latch

- **Monza:** one 74LS374 (LATCH-A2). D = DB0-7, CLK = OR(/WR, P13), /OE
  grounded, Q → connector A2 (with the supplies and BF). monza
  p9 (700,940,1560,1380) x2.
- **Vega:**
  - "A2 374": D inputs (bottom 3, 4, 7, 8, 13, 14, 17, 18) tap eight bus rows
    with dots. Those rows were not followed to their source.
  - Its Q outputs (top) go up to the boxed bus labels 46..39, each with a dot:
    vega p6 (1000,230,1700,1250) x3.3.
  - That bus is the 37..30 bus of C2, the AY-type sound chip, on sheet 1:
    vega p2 (900,300,2200,1800) x2.6.
  - A2 pin 1 (/OE) is **not grounded**. It joins F4 (367) pin 15 at a dot and
    continues down. F4 12/14 come down from the bus rows.
  - A2 CLK 11 comes from the cross-sheet line just above box [14] (probable).
  - Crops: vega p6 (1000,1150,2050,2250) x3.6.
  - Vega has no second latch and no connector like Monza's A2. Sound is made
    on board by C2, whose 27/28/29 control pins are driven separately
    (sheet 1).
- **Surroundings agree?** No: different destination, /OE, clock source and
  sound system. The matching "A2" is a coincidence: on Vega it is a grid
  position, on Monza a connector name.
- **Verdict: still open.** Vega says nothing about where Monza's second byte
  (address FF) goes.

### U2, U9, U15 (brief)

- U2 (2708 pins 20/21 swapped on Monza's program ROMs): Vega has no 2708, so
  it is silent. Still open.
- U9, U15 (connector C pad numbers, C2 pad 3 dot): Vega has no connector C
  with these numbers, so it is silent. Still open.

## Notes

- Every reading above was made from crops by eye. Seam crossings are
  "probable". Items not followed are marked as such.
- Vega's sheets 2 and 4 (191/161 counters, 81LS95s, 374s and 2716s) might be
  worth comparing with Monza's video and test boards, not its CPU board. That
  was outside this reading and was not done.
