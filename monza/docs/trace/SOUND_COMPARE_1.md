# Monza GP sound board vs Monaco GP — D-5, D-3, D-1, D-2

Date: 5 November 2026.

Source: `monzagp_manualandschematics.pdf` (SHA-256
`f3789b9c…f480ea`), PDF pages 20–21 (BONUS SOUND = Sega D-5), 22–23
(MY CAR SOUND = D-3), 28 (SLIP ZONE SOUND = D-1) and 29–30 (RESCUE SOUND =
D-2). All four title blocks read "MONZA G.P.", "OLYMPIA", dated 25.VII.80.

Compared with this repository's Monaco traces: `docs/trace/SOUND_D5_TRACE.md`,
`SOUND_D3_TRACE.md`, `SOUND_D1_TRACE.md`, `SOUND_D2_TRACE.md`, and
`docs/SOUND_LOGIC.md`. "Monaco" below means those documents, including their
review sections, which take precedence over their first tables.

**Status:** comparison by function and net, part by part, on zoomed crops.
Not a full independent netlist of the Monza sheets: where a Monza part
matches Monaco in value and connection, it is listed in a matching-parts
table rather than given a full pin table. Every difference found is given in
full. Nothing was simulated.

## Reading conventions

- **Render:** PyMuPDF, zoom 3, upright: 1785 × 2526 px per page. Crops are
  `p<page> (left, top, right, bottom)` on that render, as in
  `monza/README.md` and the CPU & I/O trace. They were viewed at 2× to 5×.
- **Page 28 is drawn sideways** on the sheet (title block running down the
  right edge). Its crops are given on the upright render, as the rule
  requires, and were rotated 90° anticlockwise only for viewing.
- A drawn dot is a junction; a crossing without a dot is not.
- IC numbers are those printed on the Monza sheets. Monza keeps Sega's
  numbering almost everywhere; where it prints a different number for the
  same part, both are given. Per the CPU & I/O trace's conventions, an IC
  with no printed number is named by role (for example `D5-BUF-UPPER`).
  IC numbers prove nothing on their own: matches below are by function,
  value and net.
- Pads are written as printed (`3`, `E`, `J`, …). These are the sound
  board's own edge pads, not the CPU board's connectors. Connector pads of
  the CPU & I/O board are written `<connector><pad>` as in that trace
  (`A2.1` = group A2, pad 1 counted from the top).
- Confidence: **clear** (legible and followed), **probable** (followed, one
  step depends on faint ink, a page seam or the overview), **uncertain**
  (see the Unresolved table, with what would settle it).
- Labels are mostly English on these four sheets. Italian or misspelt
  labels are kept and translated where they occur.
- "Drafter's slip" means the drawing as printed cannot work or contradicts
  a standard pinout; the drawn reading is always kept and recorded.

## Summary of differences from Monaco

Values and connections first, then labels. "Monaco" is the Sega reading in
this project's traces.

| # | Sheet | Item | Monza as drawn | Monaco | Effect if real | Confidence |
|---|---|---|---|---|---|---|
| 1 | D-5 | Tempo capacitor (Monaco C106), IC27.12 to GND | **No value and no designator printed**; polarised symbol (+ at the IC27.12 node) | C106 47 µF tantalum | Sets the tempo; Monza's value is not given by the drawing | clear (absence) |
| 2 | D-5 | Clock-gate delay cap (Monaco C116), IC27.2 to GND | Designator **C5**, value reads **"0.40µ"** (could be 0.10µ) | C116 .001 µF | RC with R427 220 Ω: 22–90 µs instead of 0.22 µs; negligible against a 40–70 ms clock | value uncertain (U1) |
| 3 | D-5 | IC21 PROM type | **"288"** | "188" | 74S288 (three-state) vs 74S188 (open collector): same 32 × 8 data and pinout; the outputs drive TTL inputs only here | clear |
| 4 | D-5 | Inverter between IC38.11 and IC35.9 / IC46.11 | Triangle labelled **"16"**, **no bubble**, no pin numbers | IC46 13→12 inverter | As drawn non-inverting, the counter clock gate would run only at END; read as a missing bubble (7416-style inverter) | uncertain (U2) |
| 5 | D-5 | Pulse-shaper NAND (Monaco IC38 pulse gate, pins unresolved) | Labelled **"78"**, pins **1, 2 → 3** | IC38, 1/2/3 or 10/9/8 (D5-U2) | Same function; Monza prints 1,2→3 | numeral uncertain (U3) |
| 6 | D-5 | Upper note bank pull-up (Monaco R23 ADJ 1K) | 1K to 12 V, **no designator, no ADJ** | R23 ADJ 1K | None in value | clear |
| 7 | D-5 | Upper bank C branch series resistor (Monaco R45) | **"630 Ω"**, R45 | R45 680 Ω | 630 is not an E24 value; C-upper range shifts slightly | uncertain (U4) |
| 8 | D-5 | Upper bank C trimmer (Monaco VR6) | **1K** | VR6 2K | Narrower C range in the upper bank (see tones) | clear |
| 9 | D-5 | Upper bank trimmers' designators | VR4/VR5/VR6 not printed | VR4, VR5, VR6 | label only | clear |
| 10 | D-5 | Lower bank C branch series resistor (Monaco R21) | **"220"**, no designator | R21 680 Ω | C-lower range moves up | probable (U5) |
| 11 | D-5 | Lower bank B branch (Monaco R2 220 Ω, VR2 2K) | R2 and VR2 printed, **no values** | R2 220 Ω, VR2 2K | values not given | clear (absence) |
| 12 | D-5 | R3 (lower note common → IC1.13) | **"79K"** | R3 39K | 79K is not an E24 value; R4 in the same role reads 39K | uncertain (U6) |
| 13 | D-5 | R10 (IC1.10/.12 reference, to GND) | **1K, clean, no overwrite** | 1K over a crossed-out value; the model uses 10K | See "R10" below: with 1K the tone oscillators cannot reach the printed notes | clear |
| 14 | D-5 | IC1 d output and R6 | Output pin printed **"11"**; R6's right-hand riser **crosses the output line without a dot** and goes on only to R36 | IC1.14; R6 feedback 14→13; R35 and R36 both from IC1.14 | As drawn IC1 d has no feedback and IC3.3 is fed through R6+R36 from IC1.13: cannot work. Read as a missing dot and "11" for 14 | uncertain (U7) |
| 15 | D-5 | C5 (IC3 integrator, 6→2) | **"0,22µ"** | C5 .022 µF ±5% | 10× slower ramp, one octave-plus lower in the lower-bank voice if real | uncertain (U8) |
| 16 | D-5 | R29 | **"5K"** (crammed against the body) | overwritten, read 5…, 51K adopted | Same open question; Monza does not settle it | uncertain (U9) |
| 17 | D-5 | R30 (TR2 base to GND) | **"2,1K"** | 2.2K | negligible | uncertain (U10) |
| 18 | D-5 | D2 type | **MA150**, clear | MA156-like (D5-U3) | Settles the drawn type as MA150 on Monza | clear |
| 19 | D-5 | IC5 hysteresis resistor (Monaco R34 100K) | 100K labelled **"R30"** (duplicate of R30) | R34 | label only | clear |
| 20 | D-5 | Vibrato input resistor (Monaco R14 100K) | 100K labelled **"R11"** (duplicate of R11 2.2K) | R14 | label only | clear |
| 21 | D-5 | R52 (C14 to GND) | **"476K"** | R52 470K | read as 470K with a malformed 0 | uncertain (U11) |
| 22 | D-5 | IC6 b output pin; R57 | Output printed **"4"**; feedback labelled **R51** 15K | IC6.7; R57 15K | label only (LM324 pin 4 is V+) | clear (as drawn) |
| 23 | D-5 | R50 (5 V side of the IC6.5 divider) | 2.7K labelled **"R5"** (duplicate of R5 51K) | R50 2.7K | label only | clear |
| 24 | D-5 | Mixer-filter R46 | 4.7K labelled **"R16"** (duplicate of R16 51K) | R46 4.7K | label only | clear |
| 25 | D-5 | 74123 timing cap | **C71** 3.3 µF (curved plate) | C74 3.3 µF tantalum | label only | probable (glyph) |
| 26 | D-5 | Upper-bank and H buffers | Four stacked open-collector triangles, **no IC numbers, no pin numbers** | IC13.11/.5/.9 → .10/.6/.8 and IC48.1→.2 | none | clear |
| 27 | D-5 | Pads | HI SCORE pad is **"3", no label**; MUTE pad is **"4", no label**; output arrows of IC35.4 and the 6 V reference carry **no destination labels**; audio out labelled **"SOUD OUT"** (sic) | HI SCORE pad 3; MUTE pad number not established; labelled D-4/7 destinations | label only; Monza gives MUTE's pad number, 4 | clear |
| 28 | D-5 | Decoupling notes | One unvalued cap on 5 V and one 47 µF on 12 V; the Sega "0.1 ×10, 47µ ×2 …" notes are absent | notes present | none for the model | clear |
| 29 | D-3 | **R302 / 4016 (the issue's question)** | IC54 "4016": input (pin number not printed) from IC49.8, pin 10 → **R302 68K** → LAG, control 12 ← IC47.12 and R310 4.7K to 12 V. **A second resistor also labelled R302**, 470K, sits in Monaco's R301 position (IC50.10 → SHIFT inverter) | R302 68K on the 4016 path; R301 470K on the SHIFT path | **None: the circuit is Monaco's.** The 470K "R302" is R301 mislabelled | clear |
| 30 | D-3 | Pad 7 driver | Buffer **1→2, open collector, no bubble**, numeral 47-like | IC47 5→6 inverter, bubble, OC | As drawn pad 7 would follow SOUND ON instead of its inverse | uncertain (U12) |
| 31 | D-3 | SOUND ON → IC54.5 buffer | 13→12, OC, numeral **"47"/"57"-like** | IC57.13→12 | label only | uncertain glyph (U12) |
| 32 | D-3 | R294 | **"57K"** (or 51K) | R294 51K | 57K is not an E24 value | uncertain (U13) |
| 33 | D-3 | R313 power rating | **"1/4 W"** | ½ W | none electrically | uncertain (U13) |
| 34 | D-3 | C65 | **"4760p"** | 4700 P ±5% | read as 4700 pF | uncertain (U14) |
| 35 | D-3 | Designators | Cell 1 transistor **TR13** (Monaco TR18); cell 3 collector resistor 100K labelled **"R319"** (Monaco R317; duplicate of R319 51K); clamp resistor 680 Ω ½ W labelled **R311** (Monaco R341); audio-bus coupling cap 10 µF labelled **"C14"** (Monaco C64); DAC weight 220K labelled **R246**-like (Monaco R296-like); cell-1 100K labelled **"R"** with no number (Monaco "R339") | as listed | label only | clear |
| 36 | D-3 | SHIFT inverter note | **"D63R16"** under both inverters | "06 OR 16" | a copying error of Sega's note; no part change | clear |
| 37 | D-3 | Off-sheet labels | SHIFT input labelled **"SHIFTA"**; SOUND ON input and MY CAR SOUND MIX output are **unlabelled arrows**; the 6 V input is an arrow "6V" | labelled with D-4/7 | label only | clear |
| 38 | D-1 | 4016 | Box **"51"**, type "4016" (faint), control pin printed **"3"** | IC54, control 13 | Pin 3 is a switch terminal on a 4016: read as 13 with the 1 lost | uncertain (U15) |
| 39 | D-1 | Slip-zone driver (Monaco IC56 7416 5→6 inverter) | Triangle **"56", pins 5→6, no input bubble, no "16" type** | 7416 inverter, input circle | As drawn pad J low would open the switch instead of closing it | uncertain (U16) |
| 40 | D-1 | Designators | Input resistor **R315** (Monaco R345 by user check); shunt transistor **TR9**; base resistor **R313** 10K (Monaco R343); follower pins printed **2 (+), 3 (−), 4 (out)** (Monaco 12, 13, 14) | as listed | label only; Monza's R315 agrees with Monaco's first reading, which designators cannot settle | clear |
| 41 | D-1 | C70, C71 values; VR7 designator | **Not printed** | 0.022 µF each; VR7 | values not given | clear (absence) |
| 42 | D-1 | R352 to 12 V | Solid line | Dashed line | none | clear |
| 43 | D-2 | IC41 MC3340 input capacitor (Monaco C51 2.2 µF) | **"10µ"**, no designator, in a different handwriting from the rest of the sheet | C51 2.2 µF | A later modification or note; lower high-pass corner into IC41 IN | probable value; status uncertain (U17) |
| 44 | D-2 | 555 IC39 pins | Pin **"2"** at the R268/R269 junction, pin **6** at the R269/C47 node, **pin 7 not drawn** | 7 at R268/R269, 6+2 at C47 | As drawn there is no discharge path: no astable. Read as "2" for 7 | uncertain (U18) |
| 45 | D-2 | R255 | **"49K"** | 4.7K (2 Nov check) | With 47–49K the front-trigger reference would be about 10.5 V instead of 4.90 V | uncertain (U19) |
| 46 | D-2 | D19 type | **MA150** | "MA80" as written | small-signal diode either way | clear |
| 47 | D-2 | R239 | **"8.8K"**, without the "8.2+680" note and without the "2.8V" note | "8.8K" with note 8.2K + 680 Ω, "2.8V" | same value | clear |
| 48 | D-2 | IC41 output pin | **"4"** | 7 | label only | clear (as drawn) |
| 49 | D-2 | Designators | VCO transistor **TR14** (Monaco TR16); front-envelope caps **C37, C38** 47 µ ×2 (Monaco C56, C57); R264 labelled **"R284"** 8.2K; R263 labelled **"R269"** 3.3K; R284 (node Q to IC43.3) labelled **"R254"**; IC43 d − input printed **"8"** (Monaco 9); C53/C54 caption **"33µ x2"** without a type word | as listed | label only | clear |
| 50 | D-2 | Off-sheet labels | Input pad **P** with no text; BACK OTHER CAR arrow labelled **"BACK"**; BACK SOUND STB. arrow (R275) **unlabelled**; MIX AMP BACK SOUND diagonal labelled **"VZ"**; pad **R**; **"FRONT RESCUE"** | /RESCUE CP; BACK OTHER CAR (D-7/7); BACK SOUND STB. (D-4/7); MIX. AMP BACK SOUND (D-4/7); R; FRONT RESCUE | label only | clear |

Items 13 (R10) and 1 (tempo capacitor) matter most for the fanfare model; item 29
answers the R302 question.

## The R302 / 4016 question (D-3)

A first, sheet-level comparison noted that Monza prints R302 on a 470K and
"doesn't seem to draw" the 4016 path the same way. On the scan:

- **The 4016 path is drawn, and matches Monaco.** p22 (900,300,1450,800):
  a box "54 / 4016"; its left-hand pin (number not printed) joins the IC49.8
  node; pin **10** → **68K, labelled R302** → the LAG node (D21 anode, R300
  150K, C62 47 µ, IC50.12); control pin **12** ← R310 4.7K from 12 V and the
  line from the S-ACCE D inverter (`13 → 12`, numeral 47) (p22
  (330,780,1000,1180), p22 (950,700,1785,1180)). This is Monaco's IC54
  11↔10 / ctl 12 with R302 68K. Confidence: clear (the input pin number is
  the only thing missing; 11 by the 4016 pinout).
- **The 470K is Monaco's R301, carrying the label R302 a second time.**
  p22 (1400,380,1785,640), p23 (0,380,450,640): IC50.14 → R303 220K →
  IC50.10, with **"R 302 470K"** from that node down a riser; the riser
  reaches the SHIFT inverter's output along the bottom loop (p22
  (950,700,1785,1180)). Monaco: R301 470K, IC50.10 → SHIFT inverter output.
  Confidence: clear.

So Monza's My Car Sound has the same lag (R302 68K switched by the 4016 while
S-ACCE D is low) and the same SHIFT scaling (470K / 220K) as Monaco. Only a
designator is duplicated. Nothing changes for the shared model.

## D-5 — BONUS SOUND (PDF pages 20–21)

Pages 20 and 21 overlap: the vibrato and envelope circuit (R13, R12, R11,
R15, R16, IC6 a/b, C14, R52, R55) appears on both strips.

### Facts for the fanfare model (fanfare PROM, tempo clock, tones)

#### PROM IC21 wiring

p20 (880,380,1300,800), (980,730,1300,1000), (1180,230,1600,680),
(1400,360,1785,560), p21 (300,230,800,700), (300,1350,750,1850).

| IC21 pin (label) | Monza connection | Monaco | Confidence |
|---|---|---|---|
| 1 (A) | IC26 load A (3) | same | clear |
| 2 (B) | IC26 B (4) | same | clear |
| 3 (C) | IC26 C (5) | same | clear |
| 4 (D) | IC26 D (6) | same | clear |
| 5 (E) | wire **C**: top buffer of the upper stack → 630 Ω (R45) + 1K trimmer → upper common; lower buffer 3→4 → VR3 2K + "220" → lower common; DIP contact 16 to GND | C = PROM 5; upper VR6 2K + R45 680 Ω; lower VR3 2K + R21 680 Ω; DIP pole 16 | route clear; values: see differences 7, 8, 10 |
| 6 (F) | wire **B**: second buffer → R41 220 Ω + 1K trimmer → upper common; lower 13→12 → VR2 (no value) + R2 (no value) → lower common; DIP contact 15 | B = PROM 6; VR5 1K + R41 220 Ω; VR2 2K + R2 220 Ω; pole 15 | clear |
| 7 (G) | wire **A**: third buffer → 1K trimmer → upper common; lower 1→2 → VR1 1K → lower common; DIP contact 14 | A = PROM 7; VR4 1K; VR1 1K; pole 14 | clear |
| 9 (H) | fourth buffer → down the riser at x≈1580 → R55 68K → C14 / IC6 a input 3 | IC48.1→2 → R55 68K → IC6.3/C14 | clear |
| 10–14 (address "A B C D E") | IC22 '393' pins 11, 10, 9, 8, 3 respectively; pin 8 also to the second half's clock (pin 1, short loop); A also to IC38.12, E also to IC38.13 | same (10=A0 … 14=A4) | clear (address pin numbers not printed on Monza; the order A–E is) |
| 15 (/CE, printed "S" with bubble) | R112 1K to Vcc, and DIP contact **13 "N.CL"** (normalmente chiuso, normally closed) to GND | R112 1K; pole 4–13 normally closed | clear |
| type | **"288"** | "188" | clear |

The wire labels A, B, C are joined to the PROM risers by dots at p20
(1180,230,1600,680): C on the line from pin 5, B on pin 6's, A on pin 7's,
the same bit order as Monaco's corrected reading (C = bit 4, B = bit 5,
A = bit 6, H = bit 7 of the byte; bits 0–3 the duration). The three DIP
contacts 14, 15, 16 ground A, B, C respectively; their other pin numbers are
not printed. Monaco's data cannot be checked against Monza's from the
drawing: the PROM's contents are not on the sheet.

#### Tempo clock (IC27, 74132-style Schmitt NAND)

p20 (440,300,720,620), (200,200,760,760), (860,220,1400,700), (860,250,1080,380).

| Part | Monza | Monaco | Confidence |
|---|---|---|---|
| IC27 12/13 → 11 | 12 = timing node; 13 = enable (IC38.11 node, also IC26 /CLR1) | same | clear |
| R114 | 1K, IC27.11 → IC27.12 | same | clear |
| R113 | 22K, IC27.12 → GND | same | clear |
| Timing capacitor | IC27.12 → GND, polarised (+ at the node), **no value, no designator** | C106 47 µF tantalum | clear (absence) |
| IC27 9/10 → 8 | both inputs from 11; 8 → R427 220 Ω → IC27.2 | same | clear |
| C116 position | **C5, "0.40µ"** IC27.2 → GND | C116 .001 µF | value uncertain (U1) |
| IC27 1 → Vcc; 3 → 4/5; 6 = CLK | 6 → IC26 CLK 2 and IC46.1 | same | clear |
| Gate type | "27" with a Schmitt glyph; no type printed | 74132-style, type not printed | clear as drawn |

**Nominal period.** The oscillator is IC27 a with R114 from its output to its
input and R113 ∥ C from the input to ground. Seen from the input, the output
drives a Thévenin source of V_out·R113/(R113 + R114) through
R = R113 ∥ R114 = 956.5 Ω; the LS input also sources a current I_T out of the
pin. The capacitor swings between the thresholds VT− and VT+:

- rising (output high): t1 = R·C·ln((V_H − VT−)/(V_H − VT+)),
  V_H = 3.4 V·22/23 + I_T·R
- falling (output low): t2 = R·C·ln((VT+ − V_L)/(VT− − V_L)),
  V_L = 0.25 V·22/23 + I_T·R

Typical figures from TI's SN74LS132 data sheet (SDLS047, p. 4): VT+ 1.6 V
(1.4–1.9), VT− 0.8 V (0.5–1.0), V_OH 3.4 V, V_OL 0.25 V, I_T+ −0.14 mA,
I_T− −0.18 mA. With I_T = 0.16 mA:

- **T ≈ 1.39 ms per µF of the timing capacitor** (t1 ≈ 0.35 ms/µF,
  t2 ≈ 1.04 ms/µF). With 0.2 mA, as in `docs/SOUND_LOGIC.md`,
  1.45 ms/µF.
- With Monaco's 47 µF: about **65 ms** (68 ms with 0.2 mA, the figure in
  SOUND_LOGIC). Within the data sheet's threshold limits the same 47 µF
  gives anything from about 31 ms (VT+ 1.4, VT− 1.0) to 148 ms (VT+ 1.9,
  VT− 0.5): the period depends more on the gate than on the capacitor's
  marking.
- Monza's drawing gives no capacitor value, so it **does not settle a
  nominal period**. For reference only: a 54 ms clock (the figure
  `monza/README.md` gives from the recording, which is not circuit evidence)
  corresponds to an effective 39 µF at these typical figures, and Monaco's
  42 ms to 30 µF.
- The R427/C5 delay into IC27.2 (220 Ω × 0.1–0.4 µF, 22–90 µs) gates the
  clock edge, and does not change the period.

**Duration counter and address**, the same as Monaco (p20
(880,380,1300,800), (600,640,1100,1100), (380,600,1250,1350)): IC26 "26/6"
(read as IC26, a 74161 by function; the "/6" is unexplained, U20): /CLR 1
from the IC27.13 node, CLK 2 from IC27.6, loads 3–6 from PROM 1–4, enables
7 and 10 to Vcc, /LOAD 9 ← IC35.13, carry 15 → IC35.12 and IC35.8. A row
lasts 16 − (duration bits) clocks, as on Monaco. IC22 '393' 1CK 13 ← IC35.10;
resets 2/12 ← IC37.8 (also IC35.11).

**74123 note envelope**, same as Monaco: A 1 ← IC35.13 / IC26 /LOAD; B 2 ←
Vcc; /CLR 3 ← the IC38.11 node (probable: followed at p20 (1180,640,1600,1000)
and the overview); timing 47K (no designator) from Vcc, C71 3.3 µF to pin
14, diode "MA150 D" anode at the RC node, cathode to pin 15; Q 13 → D4 →
R49 1K → C14 6.8 µF, R52 "476K" (470K, U11), R55 68K, IC6 a pin 3. With
47K and 3.3 µF the pulse is tw = 0.25·R·C·(1 + 0.7/R[kΩ]) = **39 ms** (the
formula with the diode used in `docs/SOUND_LOGIC.md`; same parts as Monaco).

#### Tone oscillators

Same topology and the same values as Monaco except where listed in the
differences table (C branch resistors and trimmers, R3, R10, C5, the R6
junction). Two voices:

- **Upper voice** (upper bank → R4 39K → IC1 c (9−, 10+, 8), R9 10K
  feedback; IC1.8 → R26 51K → IC2.2 and R27 51K / R29 "5K" → IC2.3; C4
  0.022 µF 2↔6; comparator IC4 (−2 ← IC2.6; +3 ← R32 47K from 6 V and R25
  100K from IC4.6); IC4.6 → R24 10K → D2 MA150 → TR2 C458 (R30 "2,1K" base
  to GND); TR2 collector → R22 560 Ω → IC2.2). p21 (300,230,800,700),
  (780,300,1200,750), (1150,380,1500,800).
- **Lower voice** (lower bank → R3 "79K" → IC1 d (13−, 12+, out "11"), R6
  10K; R35 51K → IC3.2, R36 51K → IC3.3 with R37 51K to GND; C5 "0,22µ"
  2↔6; comparator IC5 (−2 ← IC3.6; +3 ← R40 47K from 6 V and "R30" 100K
  from IC5.6); IC5.6 → R33 10K → D3 MA150 → TR3 C458 (R38 2.2K); TR3
  collector → R28 560 Ω → IC3.2). p21 (480,1000,1000,1450),
  (950,1000,1500,1450), (700,1400,1150,1800), (1060,1290,1180,1460).
- IC1.10 and IC1.12 both take the R20 33K (12 V) / R10 1K (GND) node.
  p21 (580,620,1150,1060), (700,560,800,680).

**Standard-formula estimate** (ideal op-amps; comparator output limits
taken as 1.5 V and 10.5 V on the 12 V rail, as for a TL081; the IC2–IC5
types are not printed on Monza; reset time and vibrato neglected):

- IC1's output is V8 = V_ref·(1 + R9/R4) − V_bank·R9/R4, with
  V_ref = 12 V·R10/(R20 + R10), and V_bank the bank common: 12 V through
  the 1K pull-up against the selected branch to ground (and R4 to V_ref).
- The integrator falls at V8/(2·R26·C4) (R29 = 51K assumed, so its +
  input is V8/2); the comparator's thresholds are 6 V + (V_out − 6 V)·47/147,
  a swing ΔV ≈ 0.32 × 9 V = 2.9 V. So **f ≈ V8 / (2·R26·C4·ΔV)
  ≈ V8 × 155 Hz/V**.
- **With R10 = 1K, as Monza draws it**: V_ref = 0.353 V and V8 can never
  exceed 0.44 V, so f ≤ about **68 Hz** for any trimmer setting, and the
  B and C branches give V8 ≤ 0 (no oscillation). This agrees with
  SOUND_LOGIC's SPICE note for Monaco ("about 68 Hz or stall").
- **With R10 = 10K** (the Monaco model's choice; V_ref = 2.79 V), each
  branch's range over its trimmer's full travel is about:

  | Branch | Upper voice (Monza values) | Lower voice (Monza values) | Monaco, both banks |
  |---|---|---|---|
  | A (PROM 7): 1K trimmer only | 306–543 Hz | 306–543 Hz | 306–543 Hz |
  | B (PROM 6): 220 Ω + trimmer | 283–457 Hz (1K trimmer) | VR2/R2 values not printed; with Monaco's 2K + 220 Ω: 218–457 Hz | upper 283–457 (VR5 1K), lower 218–457 (VR2 2K) |
  | C (PROM 5): series R + trimmer | 630 Ω + 1K: about 250–360 Hz | "220" + 2K: 218–457 Hz | 680 Ω + 2K: 200–351 Hz |
  | none selected | about 75 Hz (enveloped out) | same | same |

  The lower voice's C5 reads 0.22 µF on Monza: if that were real, every
  lower-voice figure would be ten times lower (about 20–55 Hz), which no
  note design would use; it is recorded as uncertain (U8), not adopted.
  R3 "79K" instead of 39K would halve the bank's effect on the lower voice
  (V8 = V_ref·1.13 − 0.127·V_bank), raising its notes; also uncertain
  (U6). The printed nominal targets on Monaco's sheet (do/mi/so
  262/330/392 Hz) are **not printed on Monza's sheet**.
- So the drawing does not fix the note frequencies: they are set by six
  trimmers, and Monza's drawn R10 does not allow audible notes at all. A
  recording-based fit has to treat R10 (and the trimmers) as free.

**Vibrato**, same values as Monaco (p21 (0,1000,520,1450)): R13 15K / R12
47K divider, R11(=R14) 100K → IC1.2, R15 51K / R16 51K → IC1.3, C3 0.47 µF
2↔1; IC1 b R17 100K, R19 **180K**, R18 10K, D1 (type not printed), TR1
C458, R11 2.2K base to GND, R5 51K collector → IC1.2; C1/C2 4.7 µF with
R7/R8 1M into IC1.13/IC1.9. Monza's 180K confirms the R19 correction.

### D-5 matching parts (value and connection as Monaco)

R4 39K, R9 10K, R20 33K, R7/R8 1M, C1/C2 4.7 µF, R26/R27 51K, C4 0.022 µF,
R25 100K, R32 47K, R24 10K, R22 560 Ω, R35/R36/R37 51K, R40 47K, R33 10K,
R28 560 Ω, R38 2.2K, D3 MA150, TR1–TR3 C458, R31 100K, R39 220K, R115 100K
(IC15 c 9−/10+/8), R43 4.7K, C13 0.033 µF, C12 6800 pF, C10/C11 (one
"6800" printed), R44 12K, R42 22K, C8 1 µF, MC3340 (CON 2, IN 1, OUT 7,
pin 6 C100 680 pF), C15 2.2 µF, R53/R54 1K, C6/C7 100 µF, R48 33K, R47
5.1K, C9 47 µF, C14 6.8 µF, R55 68K, R49 1K, D4, R112 1K, R113 22K, R114
1K, R427 220 Ω, R223 2.2K, HI SCORE pull-up 470 Ω, R267 220 Ω, C46
2200 pF; IC35 (8,9→10; 11,12→13; 5,6→4, all NOR), IC37 (two
cross-coupled latches, 13/12→11, 10/9→8, 1/2→3, 4/5→6), IC38 12,13→11,
IC46 1→2 and 11→10, IC22, IC26. Crops: p20 (380,600,1250,1350),
(400,1050,1000,1500), (400,1400,1250,1800), (1250,950,1785,1400),
p21 (580,620,1150,1060), (1000,1500,1600,1900), (650,1850,1150,2200).
Confidence: clear unless the differences table says otherwise.

HI SCORE line: the IC46.10 riser crosses the pad-3 horizontal at p20
(670,1250,800,1360) with no dot; the dot just below it is the branch to the
pulse inverter. Read as a crossing (probable), as on Monaco.

### D-5 off-sheet table

| Signal | Pad / arrow | Direction | Local endpoint | Other end (Monaco name) | Confidence |
|---|---|---|---|---|---|
| (HI SCORE) | pad **3**, no label | in | 470 Ω to Vcc; IC37.9, IC37.5 | game logic | clear |
| (MUTE) | pad **4**, no label | in | R223 2.2K to Vcc; IC35.6 | game logic | clear |
| alarm / ファンファーレ | arrow from IC35.4, bottom of p20 into p21, **no label** | out | IC35.4 | D-4 mute gate | clear route; label absent |
| SOUD OUT ("SOUND OUT", hi-score sound) | arrow | out | IC7.7 via C15 2.2 µF | D-4 mixer | clear |
| 6V | arrow "6V" | out | R53/R54, C6/C7 midpoint | D-1, D-2, D-3 6 V inputs | clear |
| 12V, 5V (Vcc), GND | pad groups: 12 V four unnumbered pads; 5 V pads 1, 2, A and one more; GND 15, 16, S, T | power | | | clear (p20 (400,1780,900,2140)) |

## D-3 — MY CAR SOUND (PDF pages 22–23)

### D-3 differences in full

Pad 7 driver (difference 30), p22 (1300,1600,1785,2100), (1380,1900,1480,1980),
(900,1850,1500,2080):

| Pin | Monza | Monaco | Confidence |
|---|---|---|---|
| input 1 | SOUND ON line (branch at the R417 node) | IC47.5 | clear |
| output 2 | pad **7**; open-collector slash, **no bubble** | IC47.6, bubble and OC | uncertain (U12) |
| numeral | "47"-like | IC47 | uncertain |

The other SOUND ON branch: buffer 13→12, OC, numeral "47"/"57", output along
the bottom to IC54.5 / R357 4.7K (as Monaco's IC57.13→12). The S-ACCE C and D
buffers (3→4, 5→6) carry no numeral (Monaco IC48); A and B are IC57 11→10
and 9→8, as Monaco. p22 (330,300,900,820), (330,780,1000,1180).

### D-3 matching parts

DAC: pads E/5/F/6 (wire letters A, B, C, D beside them); R420, R422, R421,
R418 470 Ω to Vcc; 12 V pull-ups R316, R315, R314 1K ½ W and R313 1K
("1/4 W", U13); weights R297 390K, 220K, R295 100K, R294 "57K" (U13); R298
390K from 12 V. Lag: IC49 c (10+, 9−, 8), R299 33K, D21 MA150 (cathode to
R299), R300 150K, IC54 4016 with R302 68K, R310 4.7K, C62 47 µF, IC50 d
(12+, 13−, 14). Scaling: R303 220K, "R302" 470K (= R301), IC50 c (10+,
9−, 8). Cells: R334 150K, R335/R336 51K, C67 6800 pF, C113 470 pF (no
ADJ note seen), R339 51K, 100K, TR13 C458, R344 68K, R340 10K, D26 MA150,
R337 2.2K; R327 270K, R328/R330 51K, C65 "4760p" (U14), R331 51K, R332 100K,
R326 120K, unlabelled C458, R333 10K, D25, R329 2.2K; R318 220K, R319/R320
51K, C61 0.022 µF, R322 51K, R323 100K, "R319" 100K, TR16 C458, R324 10K,
D23, R321 2.2K; D24, D22 MA150 to the bus, R325 10K. Processor: IC51 12/13→14
→ R305 10K → IC51.10; C66 22 µF → R304 10K → IC51.9; R306 10K; D27/D28
"MA 150×2" antiparallel to the R311 680 Ω ½ W / R342 330 Ω ½ W midpoint.
Output: bus → "C14" 10 µF → IC52 3340 IN 1; CO 2 ← IC51.8; OUT 7 → IC54
4016 pin 4; IC54 (output pin not printed) → R356/R355 51K → C72 22 µF →
arrow. Tachometer: IC49 12/13→14 → pad H. Crops: p22 (330,300,900,820),
(900,300,1450,800), (1400,380,1785,640); p23 (0,380,450,640),
(350,450,1000,1100), (350,1150,1000,1650), (350,1580,1000,2050),
(930,560,1300,1150), (1250,560,1700,1000), (0,1600,400,2100).
Confidence: clear for values and the connections listed; the CV
distribution taps were not followed individually (see Not checked).

### D-3 off-sheet table

| Signal | Pad / arrow | Direction | Local endpoint | Confidence |
|---|---|---|---|---|
| S-ACCE A, B, C, D | pads E, 5, F, 6 | in | R420/R422/R421/R418, IC57.11, IC57.9, C buffer 3, D buffer 5 (and IC47.13) | clear |
| SHIFTA | arrow "SHIFTA" | in | R419 470 Ω to Vcc; SHIFT inverter ("D63R16") → R302(=R301) 470K | clear |
| (MY CAR SOUND ON) | unlabelled arrow | in | R417 470 Ω to Vcc; buffers 1 and 13 | clear |
| 6V | arrow "6V" | in | comparator bias resistors | probable |
| (MY CAR SOUND MIX) | unlabelled arrow | out | C72 22 µF | clear |
| tachometer | pad H | out | IC49.14 | clear |
| 7 | pad 7 | out | buffer 2 (see U12) | clear route |

## D-1 — SLIP ZONE SOUND (PDF page 28)

All crops on the upright render of p28; the drawing is rotated on the
sheet.

### D-1 differences in full

| Part / pin | Monza | Monaco | Confidence |
|---|---|---|---|
| Switch box | "51", type "4016" (faint) | IC54 4016 | clear numeral |
| IN | 1 ← IC53.7 | 1 | clear |
| OUT | 2 → R353/R354 51K node → C73 → arrow | 2 | clear |
| control | **"3"** ← R352 10K from 12 V and the slip-zone driver output | 13 | uncertain (U15) |
| Slip-zone driver | triangle "56", in 5 ← pad J (R312 470 Ω to Vcc), out 6 → control; **no bubble, no "16"** | 7416 section 5→6, input circle | uncertain (U16) |

Crops: p28 (1000,1300,1700,1900), (1200,1680,1500,1900),
(430,1020,620,1180), (430,420,640,700).

### D-1 matching parts

C68 1 µF; R315 (= R345) 10K; C105 0.1 µF (faint "0,1µ"); R350 10K;
R349 100 Ω (designator faint); C71, C70 (no values); R348 220K; IC53 a
(2−, 3+, 1), + to the "6V" arrow; C69 2.2 µF; R347 33K; R346 100K; IC53 b
(6−, 5+, 7); TR9 C458; R313 (= R343) 10K; R308 10K; IC53 follower ("2" +,
"3" −, "4" out); IC53 c (9−, 10+, 8); R309 10K; R307 100K; C63 22 µF to
GND from the pin-9 riser; R351 1K; "20K VR" with "1.8V" note across 12 V
and GND; R352 10K; R353/R354 51K; C73 2.2 µF. Crops: p28
(1000,380,1600,1000), (1000,950,1650,1400), (1300,880,1640,1200),
(750,850,1150,1350), (600,1250,1150,1800), (600,1650,1300,2000),
(900,1800,1550,2150). The C63 plate and the R307/R351 junctions are faint
on this scan; they look like Monaco's reading (pin 9 riser to the top
plate, R307 to the pin-10 dot), probable.

### D-1 off-sheet table

| Signal | Pad / arrow | Direction | Local endpoint | Confidence |
|---|---|---|---|---|
| SLIP ZONE | pad **J**, "SLIP ZONE" | in | R312 470 Ω to Vcc; driver "56" pin 5 | clear |
| (noise from the S2688, D-4) | unlabelled arrow | in | C68 | clear |
| 6V | arrow "6V" | in | IC53.3, IC53.5 | clear |
| (SLIP ZONE SOUND to the mixer) | arrow after C73, label not read | out | C73 | probable |

## D-2 — RESCUE SOUND (PDF pages 29–30)

### D-2 differences in full

555 IC39 (difference 44), p29 (650,1680,1250,2050):

| 555 pin | Monza | Monaco | Confidence |
|---|---|---|---|
| 4 | 12 V | same | clear |
| "2" | R268 10K (from 12 V) / R269 680K junction | (pin 7 there) | uncertain (U18) |
| 6 | R269 / C47 0.68 µF node (short stub into the package) | 6 and 2 | clear |
| 7 | not drawn | R268/R269 junction | clear (absence) |
| 5 | C48 0.01 µF to GND | same | clear |
| 3 | D15 MA150 (cathode to pin 3) → R230 22K → node W | same | clear |

IC41 input (difference 43), p29 (950,1350,1500,1720), (1200,1650,1785,2050):
IC40.14 → the upper horizontal → a capacitor marked "10µ" in a rounder,
looser hand than the drafter's → IC41 IN 1. No designator. Monaco C51
2.2 µF.

R255 (difference 45), p29 (1150,1030,1785,1500), (1300,1360,1430,1420):
"R255 49K" from the R252 6.8K / R254 1K node to GND.

### D-2 matching parts

Pad P, R278 4.7K, R280 2.2K, TR15 C458, R281 10K, R243 10K; IC42 c (9−,
10+, 8), R249 **8.2K** (settles Monaco's old 1.2K/8.2K question as 8.2K,
agreeing with the 2 November check), 3.3K, R247 1K, R246 100K, R248 10K,
R242 10K; IC42 latch: 13 ← R241 1K ← out 1, 2 ← R245 1K ← out 14 (the X,
checked), R240/R244 100K; node L on IC42 pin 1's riser (pin 14's riser
ends at the X), p29 (1250,650,1420,1120); D18/R283 51K, R282 82K/D17;
C53/C54 33 µF ×2; IC42 b (6−, 5+ "6V", 7). IC43 a (13−, 12+, 14), R254 1K,
R253 100K, R252 6.8K, C55 0.68 µF, node Q: R251 10K, D "MA80", "R254"(=R284)
10K → IC43.3, "R285" 100K, IC43.2 ← 6V; IC43 latch: 6 ← R288 1K ← out 8,
"8"(=9) ← R257 1K ← out 7, R289/R256 100K, R287/R286 10K divider into 5,
10 ← R258 10K / R259 10K node. IC44 a: D20 MA150 / R291 10K, D19 MA150 /
R290 220K, C37/C38 47 µF ×2, + ← "6V"; IC44 d: R264 8.2K **from 12 V**
(checked: its top ends on a "12V" mark, p30 (700,1200,820,1290)), R263
3.3K, R260 1K, R261 100K. Followers: IC40 c (R237 100K, R236 51K), IC44 c
(R262 100K, R265 51K), the 2.8 V rail R239 8.8K / R238 2.7K. VCO: R233
3.9K, R235 12K, R232 30K, R234 51K, R416 51K, C49 0.033 µF, R231 680 Ω on
IC40.13, TR14 C458, IC40 a (R272 51K from 6V, R273 100K), R271 10K, D16
(cathode toward the base), base resistor to GND (value not printed). MC3340
IC41 (CON 2) and IC45 (CON 2, IN 1 with 1 µF, OUT 7); C52 2.2 µF; C58
2.2 µF, R292 10K, R293 100K, C60 2.2 µF. Back sound: R276 18K, R277 22K,
IC40 b (6−, 5+ 6V, 7), C50 10 µF, R274 1K, R279 1K, R275 50 Ω.
Crops: p29 (680,600,1400,1120), (600,1080,1200,1380), (1150,1030,1785,1500),
(950,1350,1500,1720), (880,1560,1080,1720), (1200,1650,1785,2050),
(1180,1950,1450,2120); p30 (0,1000,450,1500), (380,1050,1080,1450),
(0,1350,400,1650), (0,1600,650,1900), (650,1350,1500,1700),
(280,1750,650,2050), (1350,1550,1785,1800).

### D-2 off-sheet table

| Signal | Pad / arrow | Direction | Local endpoint | Confidence |
|---|---|---|---|---|
| (/RESCUE CP) | pad **P**, no text | in | R278 4.7K to Vcc; R280 → TR15 | clear |
| 6V | arrows "6V" | in | IC42.5, IC43.2, IC44.3, IC40 R272, IC40.5, IC44.5 | clear |
| BACK (BACK OTHER CAR, from D-7) | arrow "BACK" at the R276 / IC40.6 junction | in | IC40.6 | clear |
| FRONT RESCUE | arrow | out | C60 | clear |
| (BACK SOUND OUT) | pad **R** | out | R279 1K from node Z | clear |
| (BACK SOUND STB., to D-4) | unlabelled arrow | out | R275 50 Ω from node Z | clear |
| (MIX AMP BACK SOUND, to D-4) | diagonal arrow "VZ" | out | node Z | clear |

## Sound input pads: what drives them on Monza

These four sheets show the sound board's input pads and their pull-ups. They
do not show what drives them: no connector of another board is named on
them.

| Pad (sheet) | Monaco signal | Monza load | Driver on these pages |
|---|---|---|---|
| 3 (D-5) | HI SCORE | 470 Ω to Vcc, IC37 latches | not shown |
| 4 (D-5) | MUTE | R223 2.2K to Vcc, IC35.6 | not shown |
| E, 5, F, 6 (D-3) | S-ACCE A–D | 470 Ω to Vcc, OC buffers | not shown |
| SHIFTA (D-3) | SHIFT A (from D-4) | R419 470 Ω, inverter | not shown (on Monaco it comes from D-4's gates) |
| unlabelled (D-3) | MY CAR SOUND ON (from D-4) | R417 470 Ω, two buffers | not shown (D-4 on Monaco) |
| J (D-1) | SLIP ZONE | R312 470 Ω, driver "56" | not shown |
| P (D-2) | /RESCUE CP | R278 4.7K, TR15 | not shown |

Per CPU_IO_TRACE, the CPU board's LATCH-A2 (74LS374,
clocked by /WR OR P13, written by MOVX with P13 low) drives eight outputs on
connector A2 (pads A2.1, A2.3, A2.5, A2.7, A2.9, A2.11, A2.13, A2.14), and
the same group carries +5 V, GND, ±12 V, −5 V and the audio line BF
(A2.12). That trace reads it as probably the sound board's control. These
four sheets do not reference A2 or BF, and the mapping from A2.n to the
pads above is **not established**. These sheets alone take eight lines
from the game logic (pads 3, 4, E, 5, F, 6, J, P), and on Monaco D-4's
control pads (/S-ACC1, /GAME, /COIN IN, SHIFT, /NON ROAD & POOL SLIP) and
the other-car sheets take more: more lines than LATCH-A2's eight bits, so
some inputs must come from elsewhere, be decoded on an intermediate board,
or be tied off. The harness or the remaining
sheets (D-4, D-6, D-7, pages 24–27 and 31–35) would settle it.

## Behaviour summary (as far as the wiring settles it)

- **D-5:** the same sequencer as Monaco: HI SCORE sets two latches; the
  Schmitt clock (R113/R114 and an unvalued capacitor) steps a 74161 that
  counts each PROM row's length and a 74393 that steps the address; END =
  NAND(A0, A4) stops at address 17; each row's bits 4–6 ground one note
  branch in both banks and bit 7 selects the faster envelope decay; a
  74123 (39 ms) and the IC6 envelope shape each note through the MC3340.
  The alarm (IC35.4 = NOR(latch 2, pad 4)) leaves as a logic line. The
  drawing does not fix the tempo (no capacitor value) or the notes (six
  trimmers; and with R10 as drawn, 1K, no audible note is reachable).
- **D-3:** identical to Monaco, including the 4016-switched R302 68K lag and
  the 470K SHIFT scaling. Pad 7's polarity is drawn opposite (uncertain).
- **D-1:** identical to Monaco except the switch driver drawn without
  inversion and the 4016 control pin numeral (both uncertain slips).
- **D-2:** identical to Monaco's 2 November reading (R249 8.2K, R264 from
  12 V, R231 on pin 13, latch cross-coupling, node L on pin 1), except IC41's
  input capacitor (10 µF, apparently a later note), R255 "49K", and the
  555's pin numbering (a slip as drawn).

## Unresolved

| ID | Item | Crop | What would settle it |
|---|---|---|---|
| U1 | C5 (Monaco C116) value "0.40µ" / "0.10µ" | p20 (860,250,1080,380) | Board; irrelevant to the tempo |
| U2 | "16" triangle without bubble between IC38.11 and IC35.9/IC46.11 | p20 (740,800,920,900) | Board check of the part (7416?) and its pins |
| U3 | Pulse NAND numeral "78" (IC38?) | p20 (400,1050,1000,1500) | Board |
| U4 | R45 "630 Ω" | p21 (380,260,560,580) | Board (colour code) |
| U5 | Lower C-branch "220" with no designator, and whether "R2" belongs to the B branch | p21 (320,1480,560,1620) | Board |
| U6 | R3 "79K" | p21 (560,1240,680,1330) | Board; a 79K would shift the lower voice's notes |
| U7 | IC1 d output "11" and no dot at the R6 riser crossing | p21 (660,1220,900,1380), (720,1240,820,1370) | Continuity IC1.14–R6–R36 on a board; read as a missing dot |
| U8 | C5 (IC3 integrator) "0,22µ" | p21 (900,1230,1020,1320) | Board; 0.022 µF expected |
| U9 | R29 "5K" (5.1K or 51K) | p21 (830,520,900,610) | Board |
| U10 | R30 "2,1K" | p21 (960,700,1100,760) | Board |
| U11 | R52 "476K" | p20 (1440,980,1590,1090) | Board |
| U12 | D-3 pad-7 buffer without bubble; numerals "47"/"57" | p22 (1380,1900,1480,1980), (1100,1880,1300,2060) | Board, or D-4/harness use of pad 7 |
| U13 | R294 "57K"/51K; R313 "1/4 W" | p22 (690,470,900,620) | Board |
| U14 | C65 "4760p" | p23 (560,1185,700,1235) | Board |
| U15 | D-1 4016 control pin "3", box "51" | p28 (1200,1680,1500,1900) | Board; 13 expected |
| U16 | D-1 driver "56" without bubble | p28 (430,1020,620,1180) | Board (7416 inverter?) |
| U17 | D-2 IC41 input "10µ", other handwriting: factory change or service note | p29 (950,1350,1500,1720) | Board |
| U18 | D-2 555 pin "2" at R268/R269, pin 7 absent | p29 (650,1680,1250,2050) | Board; 7 expected |
| U19 | D-2 R255 "49K" vs Monaco 4.7K | p29 (1300,1360,1430,1420) | Board; changes the front-trigger reference |
| U20 | IC26 label "26/6" | p20 (880,380,1300,800) | Board |
| U21 | Tempo capacitor value (not printed) | p20 (440,300,720,620) | Board marking; the main unknown of the fanfare model |
| U22 | R10 1K as drawn vs audible notes | p21 (700,560,800,680) | Board: measure R10, or IC1.10's voltage (0.35 V with 1K, 2.8 V with 10K) |

## Not checked

- Pin-by-pin re-reading of the parts listed as matching: they were compared
  by value and connection on the crops above, not netted pin by pin.
- D-3: the individual CV distribution taps (R334, R335, R327, R328, R318,
  R319 from IC50.8), the 6 V column crossings, the tachometer and lamp
  notes and the parts tally.
- D-5: IC37's full pin list (connections compared, not every numeral);
  IC1.12's riser to the R20/R10 node beyond the overview; IC15.10's 6 V
  connection.
- D-2: IC40 c and IC44 c pin numerals; the IC43 Schmitt's output route to
  the R287/R286 divider foot beyond the overview; TR14's base resistor
  value (not printed).
- D-1: the faint C63 / R307 / R351 junctions beyond the probable reading.
- Monza pages 24–27 and 31–35 (D-7, D-6, D-4, power), and the harness.
- No comparison with stonedDiscord's redraw (it has no wired sound nets) and
  no use of MAME, footage or recordings as circuit evidence; the 54 ms
  figure is quoted from `monza/README.md` only as arithmetic context.

## Short report

**Established.** All four sheets are Sega's circuits with Sega's numbering.
On D-3 the R302 / 4016 path is drawn exactly as on Monaco: R302 68K
switched by the 4016 IC54. The 470K labelled "R302" is Monaco's R301,
so the label appears twice. D-2 agrees with Monaco's 2 November reading,
and R249 reads 8.2K. Monza confirms R19 180K. D2 is an MA150. The PROM
is a "288" (Monaco "188"), and its wiring is the same as Monaco's: C/B/A
on PROM 5/6/7, H on 9, address A–E from the 393, /CE through the
normally closed DIP contact 13. The tempo resistors are R113 22K and
R114 1K. The 74123 note pulse is about 39 ms. R10 is a clean 1K. MUTE
is pad 4.

**Still uncertain.** The tempo capacitor has no value, so the drawing
gives no nominal period. At typical 74LS132 figures it is about
1.39 ms per µF, so about 65 ms with Monaco's 47 µF. With R10 at 1K as
drawn, no audible note is possible, so the notes can't be predicted
from the drawing. Possible value differences: C-branch resistors
630 Ω and 220 Ω, the upper C trimmer 1K (Monaco VR6 2K), R3 "79K", C5 "0.22µ", R255 "49K",
IC41's input capacitor 10 µF in a second hand. Possible drafting slips:
the R6 junction, the D-5 "16" and D-1 "56" gates and the D-3 pad-7
buffer with no inversion bubble, the 4016 control pin "3", and 555
pin "2". Every sound input pad's driver is unknown. LATCH-A2 is a
candidate per CPU_IO_TRACE, but it has fewer
bits than the inputs.

**Not checked.** The matching parts were not netted pin by pin. Also
the D-3 CV taps, the D-4, D-6 and D-7 sheets (pages 24–27, 31–32), the
power sheets and the harness.
