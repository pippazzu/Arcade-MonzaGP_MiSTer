# Monza GP sound sheets D-7, D-6, D-4 compared with Monaco GP

Source: `monzagp_manualandschematics.pdf`
(SHA-256 `f3789b9c…f480ea`), PDF pages 24–25 (OTHER CAR CONTROL, Sega D-7),
26–27 (OTHER CAR SOUND, D-6) and 31–32 (MIXER, D-4). Title blocks: "MONZA
G.P.", Olympia, dated 25.VII.80. Compared with this repository's
`docs/trace/SOUND_D7_TRACE.md`, `SOUND_D6_TRACE.md`, `SOUND_D4_TRACE.md` and
`docs/SOUND_LOGIC.md`.

Date: 5 November 2026. Nothing was simulated and no HDL was changed.

## Method and conventions

- Pages rendered with PyMuPDF at zoom 3 (1785 × 2526 px), upright. Every
  box is **(left, top, right, bottom) on that render**, with its PDF page as
  `pNN`. Reading crops were taken at ×1.7–×2 and checked at ×4–×7 where a
  glyph or a dot mattered.
- A drawn dot is a junction; a crossing without a dot is not.
- IC numbers are those **printed on the Monza sheet**. Where Monza prints a
  different number from Monaco for the same function, both are given
  ("Monza IC12 = Monaco IC14"). Parts are matched by function and net, not by
  number (README rule 4). Where Monza prints no number, the Monaco number is
  given in brackets and marked as such.
- Pads are written `<pad>` as printed on the sound sheets (8, K, 9, L, 10,
  14, C). Connector pads of the CPU board are written `<connector><pad>`, as
  in CPU_IO_TRACE.
- Confidence: **clear** = legible at ×4 or more and followed; **probable** =
  one step relies on a faint glyph or the overview scale; **uncertain** = see
  "Uncertain readings", with what would settle it.
- **Labels.** Every label on these six pages is in English or is a part
  number ("OTHER CAR CONTROL", "OTHER CAR SOUND", "MIXER", "SOUND", "FRONT",
  "BACK", "SLIP ZONE SOUND", "SHIFT A", "BACK SOUND", "DIP SW2", "DRAWN BY",
  "DATE", "PROJECT"). No Italian label was found on them, so none needed a
  translation. Odd spellings are kept as written ("CAM SOUND", "PRINT
  OTHER", "BHO").
- Datasheets used for pin checks: TI LM339 (SLCS006Z), TI SN74LS123
  (SDLS043), TI CD4016B (SCHS026E). LM339, 14-pin: 3 VCC, 12 GND, outputs
  1, 2, 13, 14; each output pairs with its inputs as 1 ↔ 6−/7+, 2 ↔ 4−/5+,
  13 ↔ 10−/11+, 14 ↔ 8−/9+ (the pairing Monaco's IC29–IC31 rows use). 74LS123:
  1 1A, 2 1B, 3 /1CLR, 4 /1Q, 5 2Q, 6 2Cext, 7 2Rext/Cext, 8 GND, 9 2A,
  10 2B, 11 /2CLR, 12 /2Q, 13 1Q, 14 1Cext, 15 1Rext/Cext, 16 VCC. CD4016B:
  switches 1↔2 (control 13), 3↔4 (5), 8↔9 (6), 10↔11 (12). LM324, TL081
  and MC3340 pin numbers were taken from the Monaco traces, which agree with
  the standard pinouts; their datasheets were not fetched for this task.

## Short answer

The three Monza sheets are the same circuits as Monaco's D-7, D-6 and D-4,
part for part and block for block, but they are **not identical**. The
drawing differs in about forty places. Most are relabelled or renumbered
parts and pin-number slips. Some are value or connection differences that
would change the sound if the board is built as drawn:

- **D-7:** R129 4.7K (Monaco 47K), R158 56K (51K), R136 6.2K (6.8K), the
  first trigger stage's pull-up 20K (Monaco R178 2.2K), C37 1.2µ (2.2µ),
  R175 4.9K (4.7K). R190 is drawn 6.8K, which **agrees with the Monaco
  board photo and not with Monaco's schematic (68K)**.
- **D-6:** NO2 cell-1 timing capacitor C20 **200P** (Monaco 6800P), R71
  **100K** (10K), R109 **33K** (Monaco .33K = 330 Ω), and a **drawn dot
  joining TR7's base to the 6 V column**.
- **D-4 mixer:** every bank resistor is **220K** (Monaco 100K, 39K, 51K,
  220K, 82K, 100K); EXTEND CP enters through **22µ and 1K** (Monaco 2.2µ and
  R402 220K); the explosion amplifier's feedback is **100K** (Monaco R400
  1M); the mute shunt is **1K** (R406 100 Ω); the skid 555's DIS–TH
  resistor is **68K** (R384 47K) and its output divider **33K/33K into
  100µ** (10K/10K into 10µ); IC71 pin 6 is **33p** (680 pF). Both mixer
  amplifiers are drawn with **+ and − (and pins 2/3, 5/6) swapped**, so the
  inputs sum on the + pins as drawn.

## Sheet D-7: Other Car Control (PDF pages 24–25)

Overview boxes: p24 (450,300,1785,2300), p25 (0,100,1785,2300). The two
halves overlap by about 180 px (p24 x≈1600–1785 = p25 x≈0–185).

### Matching parts

Read on the boxes given; value, connection and pins agree with
SOUND_D7_TRACE.md.

| Monza part (printed) | Monaco equivalent | What matches | Box | Confidence |
|---|---|---|---|---|
| IC36 "145" | IC36 74145 | A15 ← B, B14 ← C, C13 ← D, D12 GND; outputs 1–4 tied, R225 4.7K to Vcc, to IC56.13 and IC38.10; 5/6 tied to IC38.9 | p24 (500,320,1000,1000) | clear |
| IC38 (OR body, input bubbles = NAND) | IC38 | 10, 9 → 8, out to the inverter | p24 (500,320,1000,820) | clear |
| inverter "4?" 9 → 8, OC slash | IC47 | 9 ← IC38.8, 8 → 1.2K | p24 (500,320,1000,820) | probable (numeral "47" half legible) |
| IC56 13 → 12 | IC56 | 13 ← decoder 1–4, 12 → IC55.13 and .3 | p24 (500,320,1000,820) | clear |
| 1.5K, no label, at pins 7/9 dot | R124 1.5K | pins 7 and 9 tied at its lower end | p24 (860,400,1010,640) ×4 | clear (but see D7-1 for its upper end) |
| R125 1K | R125 | to 12 V | p24 (860,400,1010,640) | clear |
| R126 33K, R150 33K | R126, R150 | feed → integrator − inputs | p24 (950,380,1450,880), (950,850,1450,1450) | clear |
| C28/C29, C32/C31 "22µ×2" | same | back-to-back between 2 and 6 | same | clear |
| R151 10K / R127 10K | same | 12 V / GND divider at the + inputs | p24 (950,380,1450,880) | clear |
| TR12, R173 100 Ω, R228 10K | same | collector → 100 Ω → IC.2; base ← IC59 Q13 | p24 (950,850,1450,1450) | clear |
| TR13 C458, R172 100 Ω, R227 10K, R226 10K | same | as Monaco | p24 (950,850,1450,1450) | clear |
| IC15 6/5 → 7, R132 100K, R133 47K | same | upper buffer | p24 (950,380,1450,880) | clear |
| R130 5.1K / R131 6.8K | same | IC15 + reference | p24 (950,850,1450,1450) | clear |
| R147 6.8K / R122 2.7K | reference B | 12 V / GND, marker (B) | p24 (950,380,1450,880) | clear |
| R140 5.6K + R144 330 Ω | reference C upper | from 12 V | p24 (1380,820,1785,1220) | clear |
| R141 5.1K / R116 1K | reference D | 12 V / GND | p24 (1380,1180,1785,1580) | clear |
| R152 10K / R153 10K | same | second-stage reference | p24 (950,850,1450,1450) | clear |
| R176 2.2K, R177 100K, R154 2.2K, 100K, R415 2.2K, R174 4.7K | same | first and second trigger stages | p24 (920,1500,1420,2000) | clear |
| IC55 1/2/13 → 12, 4/5/3 → 6, 9/11/10 → 8 (AND bodies with input bubbles = NOR) | IC55 7427 | inputs and outputs as Monaco | p24 (500,820,1000,1750) | clear |
| IC46 3 → 4, 5 → 6 | IC46 | as Monaco | p24 (500,1250,1000,1750) | clear |
| IC59 second half: A9 GND, B10 ← IC55.8, Q5 → R227 and R200 | IC59 | as Monaco | p24 (500,1250,1000,1750) | clear |
| IC58: A9 GND, B10 ← IC55.12, CL11 Vcc, C81 47µ, 47K to Vcc, Q5 → IC55.10 | IC58 | as Monaco (C84-like, R320) | p24 (500,1250,1000,1750) | clear |
| R162 10K, R163-position 5.1K, reference A 10K/5.1K | IC17 6/5 → 7 | upper shaper | p24 (1380,450,1785,850) | clear |
| R145 10K, R146 10K | IC16 6/5 → 7 | | p24 (1380,820,1785,1220) | clear |
| R143 51K, 51K to D | IC16 2/3 → 1 | | p24 (1380,1180,1785,1580) | clear |
| R138 10K, R139 5.1K, + → (A) | IC17 9/10 → 8 | | p24 (1380,1180,1785,1580) | clear |
| R123 51K → (B), R134 51K, R135 3.3K | IC17 13/12 → 14 | | p24 (1380,1550,1785,1950) | clear |
| R120 10K, R121 10K, + → (C) | IC16 9/10 → 8 | | p24 (1380,1550,1785,1950) | clear |
| R118 51K, R117 51K → (D), 13 tied to 14 | IC16 13/12 → 14 | | p24 (1380,1900,1785,2300) | clear |
| IC24 8↔9 ctl 6, R196 10K | same | → IC18.5 sum | p25 (0,450,550,1000) | clear |
| IC24 11↔10 ctl 12, 10K | IC24, R195 | → same sum | p25 (0,450,550,1000) | clear |
| IC24 4↔3 ctl 5, R212 10K; 1↔2 ctl 13, R213 10K | same | → IC32.10 sum | p25 (0,1500,550,2050) | clear |
| IC23 8↔9 ctl 6, 10K; 11↔10 ctl 12, R193 10K | IC23, R194/R193 | → IC18.3 sum | p25 (450,1000,1000,1550) | clear |
| IC23 4↔3 ctl 5, R210 10K; 1↔2 ctl 13, R211 10K | same | → IC32.12 sum | p25 (0,1500,550,2050), (0,2000,550,2400) | clear |
| IC31 7+/6−/1, R185 2.2K, 100K fb, R183 2.2K | IC31, R184 | → IC24 ctl 5 and IC31.4 | p25 (0,1500,550,2050) | clear |
| IC31 5+/4−/2, R186 2.2K | same | → IC24 ctl 13 | p25 (450,1500,1000,2050) | clear |
| IC30 11+/10−/13, R165 2.2K | same | → IC23 ctl 12 | p25 (450,1000,1000,1550) | clear |
| R164 2.2K, R166 100K | IC30 9/8 → 14 | → IC23 ctl 6 | p25 (450,1000,1000,1550) | clear |
| HREF: 10K/10K + C33 10µ | R208/R209, C33 | to IC31.11, IC30.11, the 5 pins | p25 (450,1000,1000,1550) | clear |
| IC18 5/6 → 7 follower → IC20 CON 2 | same | | p25 (450,450,1000,1000) | clear |
| IC18 3/2 → 1 follower | same | → the back MC3340's CON | p25 (750,1100,1300,1650) | probable (long route) |
| IC32 10/9 → 8 follower → IC34 CON 2 | same | | p25 (450,1500,1000,2050) | clear |
| R197 100K, R198 100K, R192 5.1K, R191 5.6K | CAR CON NO1 stage IC18 9/10 → 8 | out → "NO1" | p25 (750,200,1300,700), (450,450,1000,1000) | clear |
| R188 100K, R187 100K, R189 5.6K | CAR CON NO2 stage IC18 13/12 → 14 | out → "NO2" | p25 (750,1100,1300,1650) | clear |
| IC20 MC3340 CON2/IN1/OUT7, C35 2.2µ, IC25 8 → 9, R202/R205 10K, 2.2µ, R207 10K | NO1 front | → IC32.6 | p25 (750,200,1300,700) | clear |
| R203/R206 10K, R216 10K, R215 10K, TR11 C458, 10K base–GND | NO1 back, TR11 | as Monaco | p25 (750,650,1785,1150), (1150,1100,1785,1650) | clear |
| IC34 MC3340, C45 2.2µ, IC25 4 → 3 ctl 5, R218/R221 10K, C28 2.2µ, 10K | NO2 front (Monaco C38-labelled, R204) | → IC32.6 | p25 (750,1600,1300,2150) | clear |
| IC33 MC3340, 2.2µ, C42 2.2µ, IC25, R219/R222 10K, C40 2.2µ, R217 51K | NO2 back | → BACK bus | p25 (750,1600,1785,2150) | clear |
| TR10 C458, R200 10K, R201 10K, R199 10K | TR10 | collector → IC25 controls | p25 (950,2000,1500,2400) | clear |
| IC32 6/5 → 7, R426 33K, + at "6V", 2.2µ C15 | front mixer | → "FRONT…" | p25 (1250,150,1785,650), (1250,650,1785,1150) | clear |

### Differences, read in full

| # | Item | Monza reading | Monaco (SOUND_D7_TRACE) | Box | Confidence |
|---|---|---|---|---|---|
| D7-1 | R125/R124 junction with the feed | The R125–1.5K vertical **crosses** the feed line (R149 to R126) **without a dot**; the dot is 30 px to the right, where the feed meets the vertical to R150 | R125 and R124 both join the feed | p24 (860,400,1010,640) ×4 | clear reading; see "Uncertain readings" |
| D7-2 | Decoder 1.2K label | **R149** 1.2K | R169 1.2K (duplicate of the IC31.13 pull-up) | p24 (500,320,1000,820) | clear |
| D7-3 | Decoder 5/6 pull-up | **4.7K**, no label | "47K" | p24 (500,320,1000,820) | clear (Monaco's 47K may have lost a decimal point; check the Sega scan) |
| D7-4 | Upper integrator number | **"12"** (TL081 2/3 → 6) | IC14 | p24 (1080,500,1170,590) ×6 | clear |
| D7-5 | IC59 first half | timing **C25** 2.2µ, **R234** 10K; CL pin printed **11** (74LS123: /1CLR is 3) | C75, R259, /CLR 3 | p24 (500,820,1000,1300); (720,1050,880,1150) ×5 | clear (pin 11 is a drafting slip) |
| D7-6 | IC59 second half | C85, value **2.2µ or 8.2µ**; timing resistor **R391** 10K to 5 V | C85 2.2µ, R371 10K | p24 (820,1220,980,1320) ×5 | value uncertain; label probable |
| D7-7 | IC58 timing | capacitor label **C81** 47µ; second timing pin printed **2** (74LS123: 2Rext/Cext is 7) | C84-like, pins 6/7 | p24 (500,1250,1000,1750) | clear (pin 2 a slip) |
| D7-8 | IC46 section 5 → 6 | numeral reads "16" or "46" | IC46 | p24 (500,1250,1000,1750) | probable |
| D7-9 | TR12 base–GND resistor | **11K**? (two strokes like "11") | 10K | p24 (950,850,1060,940) ×5 | uncertain |
| D7-10 | C30 | capacitor from the integrators' + node to GND, **no label, no value** | C30 22µ | p24 (950,1050,1050,1150) ×5 | clear (absent) |
| D7-11 | Lower IC15 section feedback | **R129 4.7K** ("4,7K", decimal clear) | R129 47K | p24 (1290,980,1420,1050) ×6 | clear |
| D7-12 | Lower IC15 section input | 100K, **no label** | R128 100K | p24 (950,850,1450,1450) | clear |
| D7-13 | First trigger stage, upper | comparator marked "339", **no package number**; pins printed **2 +, 3 −, out 1** (LM339: out 1 pairs with 6/7; 2 is an output, 3 is VCC) | 7+, 6−, 1 | p24 (920,1500,1420,2000) | clear reading; pins are a slip |
| D7-14 | First trigger stage, upper pull-up | **R128 20K** to 12 V | R178 2.2K | p24 (1080,1530,1240,1660) ×5 | clear ("20 K", no decimal visible) |
| D7-15 | Divider for the first stage | **R157 3.3K** (upper), **R158 3.3K** (lower) | R157-like, R156 | p24 (920,1500,1420,2000) | clear; settles Monaco's D7-U2 as R157 |
| D7-16 | First trigger stage, lower | "339" plus "24" | IC29 | p24 (1100,1690,1220,1760) ×6 | probable ("24" may be the drafter's "29") |
| D7-17 | Second trigger stages | marked **"334"** and "24" | IC29 LM339 | p24 (1240,1660,1380,1770) ×5 | clear reading ("334" is a slip for 339) |
| D7-18 | IC29.13 pull-up | **R175 4.9K** | R175 4.7K | p24 (1320,1760,1440,1860) ×5 | probable (the 9 matches the drafter's 9s) |
| D7-19 | IC17 6/5 → 7 feedback label | **R63** 5.1K | R163 | p24 (1380,450,1785,850) | clear |
| D7-20 | IC17 2/3 → 1 | input R148 **no value**; feedback **R158 56K**; + input resistor **R151** 3.3K | R148 51K, R158 51K, R159 3.3K | p24 (1480,670,1640,750) ×5 | 56K probable; others clear |
| D7-21 | IC24 caption | **"4816"** | 4016 | p24 (1380,450,1785,850) | clear (slip) |
| D7-22 | IC16 6/5 → 7 | numeral **"14"** | IC16 | p24 (1380,820,1785,1220) | clear |
| D7-23 | Reference C lower | **R117** 3.3K (R117 is also the 51K at IC16.12) | R119 3.3K | p24 (1380,820,1785,1220) | clear |
| D7-24 | IC16 2/3 → 1, 3 to D | 51K labelled **R130** (also IC15's 5.1K); D's marker drawn as a circled "+" | R136 51K, marker D | p24 (1610,1310,1680,1370) ×6 | clear label; marker identity probable |
| D7-25 | IC17 9/10 → 8 | − input printed **"4"** (LM324: 9) | 9 | p24 (1530,1450,1650,1530) ×6 | clear reading; slip or the drafter's 9 |
| D7-26 | IC17 13/12 → 14, + to GND | **R136 6.2K** | R136 6.8K | p24 (1540,1700,1620,1760) ×7 | clear |
| D7-27 | IC24 11 → 10 sum resistor | labelled **R197** 10K (R197 is also the 100K of the CAR CON NO1 stage) | R195 | p25 (0,450,550,1000) | clear |
| D7-28 | IC31 upper comparator | pins **7 +, 8 −, out 19**; feedback **R175** 100K; input **R171** 2.2K; pull-up **R168** 2.2K | 9+, 8−, 14; R170; R171; R168-like | p25 (0,450,550,1000) | clear readings; 7/19 are slips; settles Monaco's D7-U3 as R168 |
| D7-29 | IC31 HREF comparator | pins **12 −, 11 +, out 13**; R169 2.2K | 11+, 10−, 13 | p25 (450,450,1000,1000) | clear (12 is GND on the LM339; slip) |
| D7-30 | IC30 9/8 → 14 | input **R131** 2.2K (R131 is also IC15's 6.8K); package number not seen | R167 | p25 (0,1000,550,1550) | clear |
| D7-31 | IC31 7/6 → 1 feedback | **R80** 100K | R184 | p25 (0,1500,550,2050) | clear |
| D7-32 | IC30 7/6 → 1 | pins printed **2 +, 6 −, 1**; R181 2.2K, R182 100K; pull-up **R183 "22K"? from "?V"** (R183 also the IC31.1 pull-up) | 7+, 6−, 1; R180 2.2K to 12 V | p25 (380,2090,470,2240) ×6 | uncertain (value and rail faint) |
| D7-33 | IC23 caption | **"4076"** / "4096" | 4016 | p25 (0,1500,550,2050), (0,2000,550,2400) | clear (slips) |
| D7-34 | MC3340 for NO1 back | numeral **"14"**; OUT pin numeral illegible; output pin to IC25 printed **13** (4016: 11↔10) | IC19, OUT 7, IC25 11 → 10 | p25 (930,960,1200,1040) ×4 | clear numerals; pin slip |
| D7-35 | NO1 back caps / resistor | **C34** 2.2µ, **C21** 2.2µ, **R270** 51K | C38, C41, R220 | p25 (750,650,1785,1150) | clear |
| D7-36 | NO1 input coupling to IC20 | **C37 1.2µ** | C37 2.2µ | p25 (960,700,1060,770) ×6 | probable |
| D7-37 | **R190** | **6.8K** | schematic 68K; Monaco's model uses 6.8K from a board photo | p25 (750,1100,1300,1650) | clear. **Supports Monaco's 6.8K** |
| D7-38 | IC32 12/13 → out | output printed **10** (LM324: 14); IC33 CON printed **3** (Monaco 2); IC33 OUT printed 2; IC25 1↔2 control printed **3** (4016: 13) | 14, CON 2, OUT 7, ctl 13 | p25 (750,1600,1300,2150) | clear readings; slips |
| D7-39 | NO2 sound input | the node between C45 and the IC33 input capacitor runs right as a **stub with no arrow and no label** | arrow "NO2 CAR SOUND (D-6/7)" | p25 (950,1760,1250,1860) ×3 | clear |
| D7-40 | Off-sheet labels | "NO1", "FRONT…", "BACK…", "NO2" at the right edge, cut by the scan; input "SOUND" (one only); no sheet references printed | CAR CON NO1/NO2 (D-6), FRONT OTHER CAR MIXへ (D-4), BACK OTHER CAR (D-2), NO1/NO2 CAR SOUND | p25 (1600,400,1785,1450); p25 (750,650,1300,1150) | clear (text cut at the edge) |
| D7-41 | Supply note and parts tally | **not drawn** on p24–25 | 4016/3340/339/324/081 at 12 V; tally | whole pages | clear (absent) |

### D-7 package list (Monza numbers)

| Package as printed | Function | Sections used |
|---|---|---|
| 36 "145" | 74145 decoder | inputs 15/14/13/12, outputs 1–7, 9 |
| 38 | NAND | 10, 9 → 8 |
| "4?" | OC inverter (Monaco IC47) | 9 → 8 |
| 56 | inverter | 13 → 12 |
| 55 | 3-input NOR (7427) | 1/2/13 → 12, 3/4/5 → 6, 9/10/11 → 8 |
| 46 | inverter | 3 → 4, 5 → 6 |
| 59, 58 "123" | 74123 | as Monaco, pin slips D7-5, D7-7 |
| 12, 28 | TL081 integrators (type not printed) | 2/3 → 6 |
| 15 | LM324 | 6/5 → 7, 2/3 → 1 |
| 17, 16 (one upper section printed "14") | LM324 shapers | all four sections each |
| 18, 32 | LM324 followers, CAR CON, front mixer | 18: all four; 32: 10/9 → 8, 12/13 → "10", 6/5 → 7 |
| unnumbered "339", "24", "334 24" | LM339 trigger stages (Monaco IC29) | D7-13, D7-16, D7-17 |
| 31, 30 | LM339 selectors | four sections each |
| 24 ("4816"), 23 ("4076"), 25 | 4016 | four switches each |
| 20, "14", 34, 33 | MC3340 (Monaco IC20, IC19, IC34, IC33) | CON, IN, OUT |
| TR10–TR13 | C458 | |

## Sheet D-6: Other Car Sound (PDF pages 26–27)

Overview boxes: p26 (380,450,1785,1900), p27 (0,450,750,1900). Structure as
Monaco: two banks of three cells; NO1 uses IC10/IC9/IC8 sections A·B (2,3 →
1 and 6,5 → 7), NO2 sections D·C (13,12 → 14 and 9,10 → 8); a shared 6 V
half-rail R82/R83 1K with C22/C23 100µ; MC3340 IC12 (NO1) and IC11 (NO2).

### Matching parts

| Part (Monza) | Matches Monaco | Box | Confidence |
|---|---|---|---|
| NO1 c1: R103 150K, R104 51K, R102 51K, C21 6800P ∥ 470P, 68K (no label), TR9 C458, R101 2.2K, R105 51K, R106 100K, R107 10K | yes | p26 (380,480,900,900), (850,480,1400,900) | clear |
| NO1 output: C26 22µ, R108 10K, IC12 "3340" CON2/IN1/OUT7, C27 10µ, R11 10K bus load, D11/D10 MA150 | yes (R109 differs, below) | p26 (850,480,1400,900), (850,950,1250,1350) | clear |
| NO1 c2: R95 270K, R96 51K, R94 51K, C19 4700P, R92 120K, TR8, R93 2.2K, R97 51K, R98 100K, R99 10K | yes | p26 (500,950,1000,1350), (850,950,1250,1350) | clear |
| NO1 c3: R87 220K, R88 51K, R86 51K, C17 0.022, R84 100K, TR7, R85 2.2K, R89 51K, R90 100K, R91 10K | yes (connection D6-7 differs) | p26 (500,1350,1000,1800), (850,1350,1250,1800) | clear |
| Half-rail: R82 1K, R83 1K, C22 100µ (12 V–mid), C23 100µ (mid–GND) | yes | p26 (820,1580,1100,1880) ×3 | clear |
| NO2 c1: R75 150K, R76 51K, R74 51K, 470P, R72 68K, TR6, R73 2.2K, R77 51K, R78 100K, R79 10K | yes (C20 differs) | p26 (1350,450,1785,950), p27 (0,550,420,1000) | clear |
| NO2 c2: R67 270K, R68 51K, R66 51K, R64 120K, TR5, R65 2.2K, R69 51K, R70 100K, D6 MA150 | yes (cap and R71 differ) | p26 (1350,950,1785,1400), p27 (0,950,420,1400) | clear |
| NO2 c3: R60 51K, 51K (no label), C16 0.022, R56 100K, TR4, R57 2.2K, R61 51K, R62 100K, D5 MA150 | yes | p26 (1350,1350,1785,1850), p27 (0,1350,420,1850) | clear |
| NO2 output: C24 22µ, R80 10K, R81 3.3K, IC11 CON2/IN1, C25 10µ, R150 10K, D9/D8 MA150 | yes | p27 (350,450,750,950), (350,950,750,1400) | clear |
| Six output/feedback crossings of the 6 V columns (Monaco D6-V02) | no dots, as Monaco | p26 (840,1210,920,1310) ×7 and the cell crops | clear |

### Differences, read in full

| # | Item | Monza reading | Monaco (SOUND_D6_TRACE) | Box | Confidence |
|---|---|---|---|---|---|
| D6-1 | **NO2 cell-1 timing capacitor** | **C20 200P**, read on both halves of the fold | C20 6800P | p26 (1680,500,1785,680) ×5; p27 (0,500,220,700) ×4 | clear |
| D6-2 | Cell-1 adjustment capacitors | 470P on both banks, **no ※ADJ mark** | 470P "※ADJ" | p26 (380,480,900,900); p27 (0,500,220,700) | clear (mark absent) |
| D6-3 | **R109** | **"33 K"**, no decimal point visible | ".33 K" = 330 Ω (user-confirmed D6-V01) | p26 (1175,640,1260,720) ×7 | probable (a lost point cannot be excluded) |
| D6-4 | D14 and D7 type | **"MA80"** | MA150 | p26 (870,800,960,870) ×7; p27 (0,550,420,1000) | clear reading; probably the same part abbreviated |
| D6-5 | NO1 cell-2 feedback diode | labelled **D8** (D8 is also NO2's cell-3 bus diode) | D13 | p26 (850,950,1250,1350) | clear |
| D6-6 | NO1 cell-3 feedback diode | labelled **D2** | D12 | p26 (850,1350,1250,1800) | clear |
| D6-7 | **TR7 base and the 6 V column** | the base line (R85, D2 cathode) meets the NO1 6 V column **at a drawn dot** (883,1617); the column continues down to the R82/R83 midpoint | no joint (base node and reference column separate) | p26 (840,1530,920,1640) ×7; (820,1580,1100,1880) ×3 | clear reading; electrically implausible, see "Uncertain readings" |
| D6-8 | NO1 cell-3 amplifier | IC8 section A: **no package numeral, no pin numbers** | IC8 2,3 → 1 | p26 (500,1350,1000,1800) | clear (absent) |
| D6-9 | NO2 cell-2 timing capacitor | drawn, **no label and no value** | C18 4700P | p27 (0,950,420,1400) | clear (absent) |
| D6-10 | **R71** | **100K** | R71 10K | p27 (0,950,420,1400) | clear |
| D6-11 | NO2 cell-3 feedback resistor label | **R13** 10K | R63 | p27 (0,1350,420,1850) | clear |
| D6-12 | NO2 cell-3 input resistor label | **R39** 220K | R59 | p26 (1350,1350,1785,1850) | probable |
| D6-13 | IC11 OUT pin numeral | reads **"6"** | 7 | p27 (350,450,750,950) | uncertain glyph |
| D6-14 | Off-sheet labels | inputs "NO1", "NO2"; outputs "NO1", "NO2"; no sheet references, no "CON"/"SOUND" words | OTHER CAR CON NO1/NO2 (D-7/7), OTHER CAR SOUND NO1/NO2 (D-7/7) | p26 (380,480,900,900), (850,480,1400,900), (1350,450,1785,950); p27 (350,450,750,950) | clear |
| D6-15 | Notes and tally | no "OP AMP は LM324" note, no tally | present on Monaco | whole pages | clear (absent) |

## Sheet D-4: Mixer (PDF pages 31–32)

Overview boxes: p31 (450,300,1785,2300), p32 (0,300,1300,2050).

### Matching parts

| Part (Monza) | Matches Monaco | Box | Confidence |
|---|---|---|---|
| IC62 (type not printed): 4 ← 12 V, 1 and 2 tied → GND, 3 → noise node | S2688 | p31 (550,330,1100,800) | clear |
| Noise node ↑ "SLIP ZONE SOUND" arrow; C79 1µ, R361 150K, IC63 9/10 → 8, R362 51K, + ← "6V"; C80 1µ, R385 100K | yes (R361 150K agrees, as BOARD_DIFFERENCES says) | p31 (550,330,1100,800) | clear |
| IC63 b 5/6 → 7: C93 4.7µ, 4.7K (R345, below), C95/C96 0.01, 220K | yes except R386 (below) | p31 (1000,250,1785,650) | clear |
| C82 1µ, R397 33K, IC65 MC3340 IN1, pin 6 680p, CO 2, OUT 7, C83 1µ, R365 150K | yes | p31 (1000,250,1785,650); p32 (0,300,500,850) | clear |
| IC63 a 3/2 → 1: C92 4.7µ, R388 4.7K, R389 8.2K, 0.047 ×2, 220K | yes | p31 (1000,600,1785,950) | clear |
| IC71 MC3340 IN1 ← 33K ← 1µ; OUT 7 → 1µ → 100K | yes (pin-6 capacitor differs) | p31 (1000,600,1785,950); p32 (0,300,500,850) | clear |
| R423 + DIP contact "215" (contacts 2–15) across the explosion amplifier | yes (R423 value not printed) | p32 (0,300,500,850) | clear |
| 74123 envelopes: IC61 a R360 47K, 4.7µ, Q13 → R377 330 Ω, D30 MA150, C77 10µ, 330K; IC61 b C86 4.7µ, R372 47K, Q5 → R376 330 Ω, D3 MA150, C78 10µ, R375 1M; IC69 C87 4.7µ, 47K | yes (labels below) | p31 (400,820,1000,1250), (540,1120,900,1360) ×2.5, (400,1300,1000,1750) | clear |
| Followers IC66 13/12 → 14, IC64 13/12 → 14; inverters IC66 9/10 → 8 (R367, R369 10K), 9/10 → 8 (R363, R364 10K); R368 8.2K / R366 3.9K | yes | p31 (1000,900,1600,1350) | clear |
| Inverter outputs → IC65 CO 2 and IC71 pin 2 | yes | p31 (1000,250,1785,950) | probable (long routes) |
| Skid triangle: IC64 5/6 → 7, R392 51K from 6 V, R393 100K, R394 6.8K, C94 10µ; IC64 3/2 → 1 follower; R390 68K → IC63 13 | yes | p31 (400,1550,1000,2000), (520,1820,1000,2150) ×2.2 | clear |
| IC63 13/12 → 14, R386 10K, + ← 6 V, C81 33µ → 555 pin 5 | yes | p31 (400,1300,1000,1750) | clear |
| 555 (type not printed): 4 RES, 5 CON, 7 DIS, 2/6 tied, 3 OUT; DIS ← 47K from Vcc | yes (R283 label, 68K, C89 below) | p31 (900,1550,1600,2000) | clear |
| Mixer amp b: 220K from amp a via 10µF, feedback **22K** | R401 220K, R414 22K | p32 (450,600,900,900) | clear |
| Output: 10µ → 1K → node → 1K → SOUND OUT | C103, R413, R407 | p32 (600,650,1150,900) | clear |
| BACK input: 220K, DIP SW2 contact, capacitor in series | R424, DIP SW 2, C114 | p32 (950,820,1300,1200) | clear (values below) |
| Pads 8, K, 9, L, 10 with 470 Ω pull-ups (K's value not printed) | yes | p32 (200,1100,750,2000) | clear |
| IC60 b 6,5 → 4 (input bubbles = NOR), IC60 c 12,11 → 13 (NOR), IC60 d 8,9 → 10 (OR with output bubble = NOR) | yes | p32 (200,1100,750,1550), (200,1500,750,2000) | clear |
| IC60 a pin 2 ← pad L directly; IC60 c 12 ← pad K; inverter 13 → 12 (pad K) → IC67.9 | yes | p32 (200,1100,750,2000) | clear |
| 7432 4 ← IC60 a out; 5 ← pad 9 section; out → 555 RES | yes | p32 (200,1500,750,2000); p31 (700,1750,1600,2300) | probable (long route) |
| IC67 9,10 → 8 (OR) → OC buffers 3 → 4 (mute) and 5 → 6 ("BACK SOUND") | yes (IC57 number not printed) | p32 (200,1500,750,2000), (650,1500,1300,2050) | clear |
| EX.CP pad 14 with 470 Ω pull-up | yes (label R125) | p31 (400,1950,1000,2300) | clear |

### Differences, read in full

| # | Item | Monza reading | Monaco (SOUND_D4_TRACE) | Box | Confidence |
|---|---|---|---|---|---|
| D4-1 | **Explosion amp (Monaco IC66 a) polarity** | inputs (R365, the IC71 100K, R423/DIP, feedback) sum at a pin printed **3 "+"**; pin **2 "−"** goes to an unlabelled left arrow and on to amp b's pin 6 | sum at 2 (−); 3 (+) ← 6 V and on to IC66.5 | p32 (0,300,500,850) | clear reading; probably a drafting slip (as drawn, positive feedback) |
| D4-2 | **Explosion amp feedback** | **100K**, no label | R400 1M | p32 (0,300,500,850) | clear |
| D4-3 | **Mixer amp b polarity** | R401-position 220K and the bank enter pin **5 "+"**; pin **6 "−"** ← the 6 V line from D4-1; 22K feedback 7 → 5 | bank at 6 (−), 5 (+) at 6 V | p32 (450,600,900,900) | clear reading; same drafting slip as D4-1 |
| D4-4 | **Summing bank values** | all **220K**, no designators: CAR, HI SCORE, SLIP ZONE, "BHO", "PRINT OTHER", BACK | R411 100K (CAR), R408 39K (HI SCORE), R412 51K (SLIP ZONE), R410 220K (RESCUE), R409 82K (PRINT OTHER CAR), R424 100K (BACK) | p32 (580,820,1100,1200), (680,940,1050,990) ×5 | clear for the first three; "BHO" and "PRINT OTHER" values probable (scribbled K) |
| D4-5 | "BHO" input | label reads **"BHO"**; by its place in the bank it is Monaco's RESCUE (D-2) | RESCUE (D-2/7) | p32 (680,1060,1100,1160) ×4 | uncertain identity |
| D4-6 | **EXTEND CP path** | pad 14 → R125 470 Ω node → **22µ** → **1K** → bus | pad 14 → R425 470 Ω → 2.2µ → R402 220K → bus | p31 (700,1750,1600,2300), (1380,820,1785,2300); p32 (0,820,250,1000), (580,820,1100,1200) | probable (followed across the fold at ×1.1–×2.5) |
| D4-7 | **Skid 555 path** | 555 OUT 3 → **33K** → node → **33K** → GND; node → **100µ** → **220K** (leftmost bank resistor) | R405 10K / R404 10K, C101 10µ, R403 220K | p31 (1000,1950,1785,2300), (700,1750,1600,2300); p32 (580,820,1100,1200) | probable (route across the fold) |
| D4-8 | 555 timing | DIS–TH/TR resistor **68K**; DIS pull-up label **R283** 47K; C89 **no value** | R384 47K, R383 47K, C89 4700 pF | p31 (900,1550,1600,2000) | clear |
| D4-9 | **Mute shunt** | **1K**, no label, node → IC57-position buffer pin 4 | R406 100 Ω | p32 (600,650,1150,900) | clear |
| D4-10 | **IC71 pin-6 capacitor** | **33p** | 680 pF | p31 (1000,600,1785,950) | probable (×1.7) |
| D4-11 | Upper band-pass divider | **R386 2.7K or 2.1K** (last glyph a 1 with a flag or a 7); input resistor labelled **R345** 4.7K; feedback labelled "R34?" 220K | R396 27K (Monaco corrected from 2.7K on 1 Nov), R395, R391 | p31 (1260,480,1350,560) ×7, (1240,370,1360,420) ×6 | uncertain value |
| D4-12 | Lower band-pass | C48 1µ, 33K and 220K unlabelled | C98, R398, R387 | p31 (1000,600,1785,950) | clear |
| D4-13 | IC61 a | timing pin printed **12** (74LS123: 1Cext is 14); CL 3 drawn as a **stub, no Vcc**; envelope resistor labelled **R371** 330K | 14/15; CL → Vcc; R374 | p31 (560,950,680,1100) ×5, (820,1040,950,1110) ×6 | clear readings |
| D4-14 | IC61 b | B printed **14** (2B is 10) and **looped to CL 11, no Vcc drawn**; diode **D3** | B 10 and CL 11 → Vcc; D31 | p31 (540,1120,900,1360) ×2.5 | clear reading; whether the loop reaches Vcc is not drawn |
| D4-15 | IC69 timing resistor | labelled **"R375"** 47K (R375 is also the 1M) | R373 | p31 (400,1300,1000,1750) | probable glyph |
| D4-16 | IC64 c polarity marks | pin 9 marked "+", 10 "−" (pins as Monaco) | 9 −, 10 + | p31 (1000,900,1600,1350) | clear reading; slip |
| D4-17 | **IC60 a** | drawn as a **plain AND, no bubbles**, captioned "7402" | NOR | p32 (330,1240,460,1310) ×6 | clear reading; caption and symbol disagree |
| D4-18 | Pad inverters (Monaco IC68) | drawn as **triangles without output bubbles**, no package number; **pad 9 → 5 → 6**, pad L → 3 → 4, **pad 10 → 1 → 2**; pad-K inverter 13 → 12 also without bubble | inverters; pad 9 → 1 → 2, pad 10 → 5 → 6 | p32 (200,1500,750,2000) | clear reading |
| D4-19 | 7432 | output printed **1** | 6 | p32 (200,1100,750,1550) | clear (slip) |
| D4-20 | Alarm input to IC67.10 | **"11-D (D-5/7)"** | "アラーム (D-5/7)" (alarm) | p32 (200,1500,750,2000) | clear |
| D4-21 | Output labels | IC60 b → **"CAM SOUND"**; IC60 d → "SHIFT A"; buffer 5 → 6 → **"BACK SOUND"** | "(D-3/7) MY CAR SOUND ON", "(D-3/7) SHIFT A", "BACK SOUND STB. (D-2/7)" | p32 (650,1100,1300,1550), (650,1500,1300,2050) | clear |
| D4-22 | SOUND OUT pad | square pad **with no number**, label "SOUND OUT" | pad 13 "SOUND OUT (GND 近くに出す)" | p32 (overview, x≈1170, y≈780) | clear |
| D4-23 | Designators and notes | most mixer resistors unlabelled; no S2688, 555, 7417 type captions; no "keep the S2688 away" note | printed on Monaco | whole pages | clear (absent) |
| D4-24 | IC66 a output numeral | **1** | numeral smudged on Monaco (U4) | p32 (0,300,500,850) | clear |

## Off-sheet signals

"In"/"out" as seen from the sound board. "Monaco" gives the Monaco label and
sheet; "drives it on Monza" is only what these six pages show.

| Sheet | Label or pad (Monza) | Dir | Local net | Monaco equivalent | Other end on Monza | Confidence |
|---|---|---|---|---|---|---|
| D-7 | B, C, D (arrows) | in | IC36 15, 14, 13 | S-ACCE B/C/D from D-3 | not drawn here (My Car Sound sheet, p22–23, not read) | clear local |
| D-7 | pad C (boxed) | in | R311 2.2K to Vcc; IC55.1, .4 | Trg / F-SOUND (sheet H) | **not drawn**; see "Pad drivers" | clear local |
| D-7 | "SOUND" (arrow in) | in | C37 → IC20 IN, C36 → IC14 IN | NO1 CAR SOUND (D-6) | D-6 "NO1" output (by function; no sheet reference) | probable |
| D-7 | unlabelled stub | in? | C45 / IC33-input-capacitor node | NO2 CAR SOUND (D-6) | D-6 "NO2" output (by function only) | uncertain (D7-39) |
| D-7 | "NO1" | out | IC18.8 | CAR CON NO1 → D-6 | D-6 "NO1" input | probable (by function) |
| D-7 | "NO2" | out | IC18.14 | CAR CON NO2 → D-6 | D-6 "NO2" input | probable |
| D-7 | "FRONT…" | out | IC32.7 → C15 2.2µ | FRONT OTHER CAR → D-4 | D-4 "PRINT OTHER" bank input | probable |
| D-7 | "BACK…" | out | R270/R217 sum | BACK OTHER CAR → D-2 | not on these pages (Rescue sheet) | probable |
| D-7 | "6V" | in | IC32.5 | 6 V rail (D-5) | not traced | clear local |
| D-6 | "NO1", "NO2" (arrows in) | in | the two CV lines | OTHER CAR CON (D-7) | D-7 "NO1"/"NO2" | probable |
| D-6 | "NO1", "NO2" (arrows out) | out | IC12.7, IC11 OUT | OTHER CAR SOUND (D-7) | D-7 inputs | probable |
| D-4 | "SLIP ZONE SOUND" (arrow up) | out | S2688 noise node | → D-1 | Slip Zone sheet (p28, not read) | clear local |
| D-4 | "6V" arrows | in | IC63.10, R392, amp a/b reference | 6 V from D-5 | not traced | clear local |
| D-4 | CAR | in | 220K → bus | CAR SOUND OUT (D-3) via R411 | My Car Sound (not read) | clear local |
| D-4 | HI SCORE | in | 220K | HI SCORE SOUND OUT (D-5) via R408 | Bonus Sound (not read) | clear local |
| D-4 | SLIP ZONE | in | 220K | SLIP ZONE SOUND (D-1) via R412 | Slip Zone (not read) | clear local |
| D-4 | BHO | in | 220K | RESCUE (D-2) via R410 | Rescue (not read) | uncertain identity |
| D-4 | PRINT OTHER | in | 220K | PRINT OTHER CAR (D-7) via R409 | D-7 "FRONT" | probable |
| D-4 | BACK | in | 220K + DIP SW2 + capacitor | BACK SOUND (D-2) via R424, C114 | Rescue (not read) | clear local |
| D-4 | 11-D (D-5/7) | in | IC67.10 | alarm (D-5/7) | Bonus Sound (not read) | clear local |
| D-4 | pads 8, K, 9, L, 10 | in | pull-ups, gates | /S-ACC1, /COIN IN, NON ROAD & POOL SLIP, /GAME, SHIFT | **not drawn**; see "Pad drivers" | clear local |
| D-4 | pad 14 | in | R125 470 Ω, 22µ, 1K | EX.CP via R425, 2.2µ, R402 | not drawn | clear local |
| D-4 | CAM SOUND | out | IC60 b.4 | MY CAR SOUND ON (D-3) | My Car Sound (not read) | clear local |
| D-4 | SHIFT A | out | IC60 d.10 | SHIFT A (D-3) | My Car Sound | clear local |
| D-4 | BACK SOUND | out | OC buffer 6 | BACK SOUND STB. (D-2) | Rescue | clear local |
| D-4 | SOUND OUT (unnumbered pad) | out | 1K/1K node, mute | pad 13 SOUND OUT | not drawn here; see below | clear local |
| all | 12V, Vcc, 5V, GND | supply | | | | clear |

### Mixer inputs and outputs

**Inputs to the summing bus** (amp b, 22K feedback; gain = 22K / input
resistor, inverting if the polarity in D4-3 is a slip):

| Input | Monza series parts | Gain | Monaco series parts | Monaco gain |
|---|---|---|---|---|
| explosion (amp a, internal) | 10µF, 220K | 0.1 | C100 10µ, R401 220K | 0.1 |
| EXTEND CP (pad 14) | 22µ, **1K** | **22** | 2.2µ, R402 220K | 0.1 |
| skid 555 (internal) | 33K/33K, 100µ, 220K | 0.1 | 10K/10K, 10µ, R403 220K | 0.1 |
| CAR (My Car Sound) | 220K | 0.1 | R411 100K | 0.22 |
| HI SCORE (Bonus Sound) | 220K | 0.1 | R408 39K | 0.56 |
| SLIP ZONE | 220K | 0.1 | R412 51K | 0.43 |
| BHO (= RESCUE?) | 220K | 0.1 | R410 220K | 0.1 |
| PRINT OTHER (D-7 FRONT) | 220K | 0.1 | R409 82K | 0.27 |
| BACK | 220K, DIP SW2, capacitor | 0.1 (switch closed) | R424 100K, DIP SW 2, C114 2.2µ | 0.22 |

Explosion amplifier (amp a): R365 150K and the IC71 path 100K into a
**100K** feedback (‖ R423 + DIP contact 2–15): gains 0.67 and 1.0, against
Monaco's 6.7 and 10 with R400 1M.

**Outputs:** SOUND OUT (unnumbered pad) through 10µ, 1K, 1K, with the mute
buffer pulling the 1K/1K node low through **1K**. Unloaded, that divides the
signal by about 2 (−6 dB) when muted, against about 0.09 (−21 dB) with
Monaco's 100 Ω; the cabinet amplifier's load is not on these pages. Other
outputs: CAM SOUND, SHIFT A, BACK SOUND, SLIP ZONE SOUND (noise).

**Speaker and volume: not on these pages.** No speaker, amplifier or volume
control is drawn on p24–27 or p31–32. Per CPU_IO_TRACE, connector A2 pad 12 carries "BF" (bassa frequenza, audio) into the
CPU board and on to connector G pad 7, with G 12 "BF" tied to ground. That
fits SOUND OUT reaching the cabinet through A2 and G, but no page read here
connects SOUND OUT to A2 12; it is a candidate, not a reading.

### Pad drivers on Monza

These pages draw only the sound board's pads (C on D-7; 8, K, 9, L, 10, 14
on D-4), each with its pull-up; **none shows what drives them**. On Monaco
they come from the game logic (sheets A, F, H). Per CPU_IO_TRACE, the CPU writes an 8-bit latch, LATCH-A2 (74LS374,
clocked by /WR OR P13, so a MOVX write with P13 low), whose outputs Q0–Q7 go
to connector A2 pads 1, 3, 5, 7, 9, 11, 13, 14, on the connector that also
carries the supplies and BF. That latch is the likely source of the sound
pads, but:

- the mapping from A2 pads to sound-board pads is drawn on neither the CPU
  sheet nor these pages;
- the sound board has more game inputs than eight: the seven here plus the
  pads of D-1, D-2, D-3 and D-5 (not read for this task). So either some
  pads are driven from elsewhere (a display or video board) or tied off.

Settling it needs the board's harness or a continuity check from A2 to the
sound board's edge pads. Until then the latch bits have no assigned sound.

## Behaviour, as far as the wiring settles it

1. **Same machine.** Each Monza sheet has Monaco's blocks and nets: the
   S-ACCE decoder and two ramp integrators with transistor resets, the
   74123 trigger logic on pad C, the shapers, comparators and 4016 selectors
   driving four MC3340s and the two CAR CON outputs (D-7); two three-cell
   engine banks and their MC3340s (D-6); the S2688 explosion chain, the 555
   skid tone, the gates and the summing mixer (D-4). The cross-sheet flow is
   the same: D-7's CAR CON sets D-6's pitch, D-6's notes return to D-7's
   MC3340s, the front pair goes to the mixer and the back pair to the Rescue
   sheet.
2. **If built as drawn, these values change the sound:**
   - car 2's IC15 buffer gain falls from 0.47 to 0.047 (R129 4.7K), so its
     shaping signals swing about a tenth as much as car 1's;
   - R190 6.8K gives car 2's CAR CON reference 6.58 V, like the model that
     uses Monaco's board photo; the stage is not pinned at the rail;
   - NO2's cell 1 has 670 pF in place of 7270 pF, so its modulation
     oscillator runs roughly 11 times faster than NO1's;
   - R109 33K would bias NO1's MC3340 control near 9.2 V (10K/33K from
     12 V) in place of Monaco's 0.39 V;
   - the mixer's levels differ: every bank input at gain 0.1, the explosion
     amplifier ten times quieter, EXTEND CP 220 times louder, the mute only
     about −6 dB.
3. **Probably drawing errors, not circuit changes** (each would stop the
   stage working as drawn): the swapped + / − on both mixer amplifiers
   (D4-1, D4-3) and on IC64 c (D4-16); IC60 a drawn as AND; the pad
   inverters drawn without bubbles; TR7's base joined to the 6 V rail (D6-7);
   R125/R124 crossing the feed without a dot (D7-1), which would leave the
   feed with no pull-up; and many pin numerals that do not exist on the part
   (D7-5, D7-7, D7-13, D7-25, D7-28, D7-29, D7-32, D7-34, D7-38, D4-13,
   D4-14, D4-19).
4. **Not settled by these pages:** which game event drives each pad on
   Monza, the 6 V rail's source, and whether the value differences are on
   real boards.

## Uncertain readings and how to settle them

| # | Reading | Box | What would settle it |
|---|---|---|---|
| D7-1 | R125/R124 vertical crosses the feed without a dot | p24 (860,400,1010,640) | Board continuity R125 ↔ R126; as drawn the feed has no pull-up, so a missing dot is likely |
| D7-6 | C85 2.2µ or 8.2µ | p24 (820,1220,980,1320) | Part on a board |
| D7-9 | TR12 base resistor 11K or 10K | p24 (950,850,1060,940) | Board |
| D7-16 | trigger comparator numeral "24" or "29" | p24 (1100,1690,1220,1760) | Board silkscreen |
| D7-18 | R175 4.9K (4.7K?) | p24 (1320,1760,1440,1860) | Board |
| D7-20 | R158 56K or 51K | p24 (1480,670,1640,750) | Board |
| D7-32 | IC30.1 pull-up "22K"/"2.2K", rail "12V"? | p25 (380,2090,470,2240) | Board, or a better scan |
| D7-36 | C37 1.2µ (2.2µ?) | p25 (960,700,1060,770) | Board |
| D7-39 | NO2 sound input stub, unlabelled | p25 (950,1760,1250,1860) | Board: trace from IC11's output on D-6 |
| D6-3 | R109 33K or .33K | p26 (1175,640,1260,720) | Board (Monaco's sheet has a clear point) |
| D6-7 | TR7 base dot to the 6 V column | p26 (840,1530,920,1640) | Board continuity TR7 base ↔ R82/R83 midpoint; Monaco has no such joint |
| D6-13 | IC11 OUT numeral "6" | p27 (350,450,750,950) | MC3340 pinout (OUT is 7 on Monaco's reading) |
| D4-1/3 | mixer polarity swapped | p32 (0,300,900,900) | Board: which LM324 pins carry the sums |
| D4-4 | "BHO", "PRINT OTHER" values 220K | p32 (680,940,1050,990) | Board |
| D4-5 | "BHO" = RESCUE? | p32 (680,1060,1100,1160) | Rescue sheet (p29–30) output label, or the board |
| D4-6/7 | EX.CP and skid routes across the fold | p31 (700,1750,1785,2300); p32 (0,820,250,1000) | Higher-zoom pass along each route, or the board |
| D4-10 | IC71 pin 6 33p | p31 (1000,600,1785,950) | ×4 crop of the value; board |
| D4-11 | R386 2.7K or 2.1K | p31 (1260,480,1350,560) | Board (Monaco reads 27K) |
| D4-14 | IC61 b B/CL loop without Vcc | p31 (540,1120,900,1360) | Board |
| D4-15 | IC69 resistor label R375/R373 | p31 (400,1300,1000,1750) | Board silkscreen |

## Not checked

- The KiCad redraw (stonedDiscord) was not compared: it is Monaco's board,
  not Monza's, and has no sound-board wiring (SOUND_D6_TRACE).
- Pages 20–23 (Bonus Sound, My Car Sound), 28 (Slip Zone) and 29–30 (Rescue),
  so the other ends of CAR, HI SCORE, SLIP ZONE, BHO, BACK, B/C/D, CAM SOUND,
  SHIFT A and BACK SOUND were not followed.
- The 6 V rail's source.
- Supply pins of every package (not drawn on these pages).
- MC3340, LM324 and TL081 datasheets were not fetched; their pin numbers
  rest on the Monaco traces.
- Every long route was followed at ×1.1–×2; only those named above were
  checked at ×4 or more.
- No real Monza board was examined; no recording was used.
