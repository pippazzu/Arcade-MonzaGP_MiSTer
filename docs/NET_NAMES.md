# Board transcription: netlist files, wire names and layout

`monza/board/` is a part-for-part transcription of Monza GP's boards, from the
traces in `monza/docs/trace/`, written so that it can be read with the schematic
open and turned into a MAME netlist. The format was made for the transcription of
Monaco GP and Pro Monaco GP, so the examples below use those boards' names; what
Monza needs beyond it is at the end.

The trace is kept in netlist files, written the way MAME writes its TTL
netlists (`src/mame/atari/nl_tank.cpp`: `TTL_7408_DIP(IC_A11)`,
`NET_C(IC_A11.3, IC_B12.1)`). The Verilog is generated from them.

## Files

| File | Holds |
|---|---|
| `monza/board/netlist/sheet_<x>.net` | One schematic sheet: its chips and its wires. The source of the trace. |
| `monza/board/netlist/board_<name>.net` | One board: its sheets, and the notes of its chip list. |
| `monza/board/monza_sheet_<x>.v` | One module per sheet. Generated. |
| `monza/board/monza_board_<name>.v` | One board: its sheets joined, its chip list and IC-type count. Generated. |
| `cores/monacogp/board/ttl_cells.v` | One module per TTL package. Ports are the physical pins (`p1`, `p2`, ...). Written by hand. |
| `monza/board/monza_cells.v` | The 8035 and the DP8350. Written by hand. |

`python scripts/netlist_gen.py` writes the generated files; `--check` writes
nothing and fails when one is stale. Do not edit a generated file: change the
netlist and run the script.

| Board | Sheets |
|---|---|
| logic board, "LOGIC BOARD" | VT (Video & Test), ROAD, MC (My Car), OC (Other Car) |
| display board | DISP |
| C.P.U. & I/O board, "SHEET 1 OF 1" | CPU |

A pin is never guessed: where the trace is in doubt, a comment points to the
trace's "Unresolved" item.

## Netlist format

One statement a line. `#` starts a comment.

```
sheet E                                   # the sheet this file draws
chip IC108 74161                          # every chip drawn on the sheet, by board location
chip IC64  7641 OFFSET=4096               # a parameter of the cell (here: the PROM's place in +ROM)
net  H_LOAD_n IC115.8 IC108.9 IC107.9     # one wire: its label, then every pin it joins
net  -        IC102.15 IC100.10           # a wire with no label
net  HS_n     IC95.3 BOARD:FJ (B) (D) (M) # leaves the board at pad FJ; drawn going to sheets B, D, M
net  14MHZ'   IC1.8 BOARD:D6              # a second net with the label 14MHZ (see below)
bus  H0_3 H0 H1 H2 H3                     # nets H0..H3 are one vector, bit 0 first
net  VCC  IC108.1 IC108.7                 # pins tied high
net  GND  IC108.3                         # pins tied low
net  NC   IC24.4 IC24.10                  # outputs drawn as stubs
net  OPEN IC74.PR_n                       # inputs drawn floating (an open TTL input reads high)
## horizontal: 456 clocks a line          # a heading over the chips that follow
```

- **chip.** Declare a chip on every sheet that draws part of it, with the
  same type. The generator splits gate packages (7400, 7410, ...) and the
  halves of 7474, 74107, 74393 and the latches of a 74279 by their DIP
  pin-outs (`SECTIONS` in `scripts/netlist_gen.py`). A pin that is on no
  section of its package is an error: that check finds tracing mistakes
  such as a 7420 input on pin 11. A chip pin wired on two sheets is an
  error too. Comment lines right above a `chip` line
  go into the Verilog above its instances.
- **A section drawn without pin numbers** is wired by its data-sheet pin
  names: `IC57.Q`, `IC74.CK`, `IC68.S_n` (`UNNUMBERED` in the generator:
  74107 J K CK_n CLR_n Q Qn; 7474 D CK CLR_n PR_n Q Qn; 74279 S_n R_n Q;
  7400 A B Y; 7404 A Y).
- **Bidirectional pins** (a 2111's data, an 8216's bus side) are `inout`
  ports of their cells. A wire that joins them may also take three-state
  outputs, and stays on its sheet.
- **net.** The label is the one on the drawing. A wire that crosses sheets
  is listed on each sheet under the same label, and the generator joins the
  lines by label. A wire's name is never written in the file: the generator
  makes it from the pins (next section).
- **Labels** are written as drawn, as identifiers: a bar is a trailing `_n`,
  punctuation becomes `_`, `&` is dropped (`/TUNNEL & BRIDGE` is
  `TUNNEL_BRIDGE_n`, `SP.A` is `SP_A`, `Vs/16` is `VS16`). No `_n` is added
  to a label drawn without a bar (`V-④` is `V_4`, though it is active low).
  A label that is not drawn may be made up; the comment says so.
- **Two nets with one drawn label** (the two 7MHz lines of sheet E) are kept
  apart by trailing primes: `7MHZ` and `7MHZ'`. The primes are not part of
  the wire name.
- **Off the sheet.** `(X)` records a circled sheet letter as drawn. When
  sheet X is on the same board and already transcribed, it must list the
  net; when it is not yet transcribed, the net is a port of the sheet.
  `BOARD:<pad>` is a connector or test pad, `BOARD` a pad whose name is not
  read. `EXT:<part>` is a part that is not modelled and drives the net from
  outside (the crystal X1). Pads and `EXT` parts are the ports of the board
  module.
- **bus.** Declared once, on the sheet of the chip that drives it. Every
  member must be driven by that chip. A sheet that uses any member gets the
  whole vector as a port.
- **part.** Resistors, capacitors and switches that take part in the logic,
  as MAME's `RES`, `CAP` and switch devices:

  ```
  part R9  R 47k                # values: 47k, 3.3k, 470u, 1000p, 0.1u, 0
  part C19 C 470u
  part SW1 SPDT                 # a two-way switch on the board: pins C, 1, 2
  net  -   IC38.15 C19.2 R9.1   # part pins are <ref>.1 and <ref>.2
  net  VCC R9.2                 # VCC and GND take part pins too
  ```

  Every declared part must be used by one of these; anything else (a pull-up,
  a capacitor that only slows an edge) stays in the comment of its net:
  - **Timing pins.** The R/C pins of a 74123 (14, 15; 6, 7) and of a 555
    (2, 5, 6, 7) are not wired in the Verilog. The generator reads the parts
    on them and gives the cell their values: a 74123 section gets R and C
    (`R1`, `C1` for section a), a 555 gets RA (the resistors in series from
    Vcc to pin 7), RB (7 to 6) and C (6 to GND). A wire that joins only
    timing pins and parts has no label and no name.
  - **RC shaper.** A resistor from a driven wire to a node with a capacitor
    to GND and gate inputs on it becomes a `ttl_rc` instance named after the
    resistor (`r14`): the level reaches the gates about 1.07 R C later.
  - **Switch.** An `SPDT` part becomes a `part_spdt` instance; its position
    is an input port of the sheet and of the board, named after it (`SW1`).
- **Timed parts** (74123, 555, RC shaper) count periods of a simulation time
  base. A sheet that has one gets the input port `SIM_TIMEBASE`, and so does
  its board: a bench drives it with the 7 MHz pixel clock. A bench may also
  override a length with `defparam` (`PIXELS1`, `FIRST`, `N`), as the
  sheet's reference bench does.
- **`EXT:<part>` on a driven wire** is an output to a part that is not
  modelled (a transistor, an LED): `net - IC44.6 EXT:R1`.

Not in the format, on purpose:

- Power-up states (`INIT` parameters) are for simulation only. Test benches
  set them with `defparam`. So is `CLR_AT_CQ` on a 74161 or a 7474, which
  orders a clear released in the same change as the clock edge the way a
  sheet's reference does (sheet N: IC132 and IC94).
- Resistors and capacitors that only shape an edge or pull a pin up are
  named in the comment of their net. The cells ignore pulses shorter than
  3 ns on clock and asynchronous inputs, which stands in for them.
- Input networks from the cabinet (CR filters, the tilt input's diode) and
  switch bounce.
- Supply pins (7/8/14/16) are not drawn and not listed.

## Wire names

A name shows where the wire starts and where it goes.

| Wire | Name | Example |
|---|---|---|
| Two ends on one sheet | driver pin, then load pin | `IC102_pin15_IC100_pin10` |
| More than two ends, including several pins of one IC | driver pin, then the label | `IC116_pin5_HB` |
| More than two ends on one sheet, no drawn label | the driver pin alone | `IC72_pin4` |
| Goes to another sheet, or leaves the board | driver pin, then the label, even with one load | `IC95_pin3_HS_n`, `IC1_pin8_14MHZ` |
| Leaves the board, no label | driver pin, then the pad or unmodelled part | `IC44_pin6_R1` |
| Output drawn as a stub | driver pin, then `NC` | `IC24_pin4_NC` |
| Input from a pad | the pad, then the label | `E19_VS16`, `E1_COIN_IN_n` |
| Input from a pad whose name is not read | the label | `S100_C` |
| Input from a sheet of this board not yet transcribed | the label; one that starts with a digit gets the sheet letter first | `K_1ST_1A` (sheet J before K) |
| Input from a pad or an unmodelled part, no label, one load | the pad or part, then the load pin | `X1_IC117_pin13` |
| Bus | the IC, its pins with bit 0 first, then the bus label | `IC108_pin14_13_12_11_H0_3` |
| Section without pin numbers | the data-sheet pin name in place of `pin<n>` | `IC57_Q_MH8`, `IC48_pin5_IC68_S_n` |
| Bidirectional wire | its pins, then the label if drawn | `IC10F_pin11_IC6E_pin3` |
| Bidirectional wire with a pad or an unmodelled part (an inout port; Monza's CPU board) | the first pad, then the label | `A9_DB0` |
| Node behind an RC shaper | the R and the C, then the load pins | `R14_C27_IC61_pin6` |
| From a switch's common | the switch pin, then the label | `SW1_C_PLAY` |
| Wired AND: several three-state PROM outputs | the load pins, then the label; declared `wand` | `IC76_pin6_D0` |
| Wired AND of open-collector outputs (7406, 7407) | the same; with no loads, the pad, then the label | `F5_MTR_F5` |

- A wire keeps one name in every module. A port has the name of its wire.
- Pin numbers are the physical ones. Data-sheet names (QA, /CLR) appear only
  in comments, and in the names of sections drawn without pin numbers.

## Instances

- A package drawn as one symbol is one instance: `ic108`.
- A package drawn as separate sections is one instance per section, with a
  letter in data-sheet order: `ic115a` (pins 1, 2, 13, 12), `ic115b`,
  `ic115c`; after a designator that is not a plain number, with an
  underscore (`ic12c_a`). Each connects only its own pins, so a package can be shared
  between sheets. Icarus reports the other pins as dangling; compile with
  `-Wall -Wno-portbind`.
- A section drawn without pin numbers is one instance of a half cell
  (`ttl_jk_n`, `ttl_dff`, `ttl_sr_n`) named after the chip: `ic57`.
- An RC shaper or a switch is named after its part: `r14`, `sw1`.

## Checks

`python scripts/run_tests.py` runs `scripts/netlist_gen.py --check`,
`scripts/ic_count.py --check` (the chip list is sorted, every IC in a wire name is
listed, every listed IC is used), `scripts/sync_gen.py --check`, a strict compile of
each board, and the benches `monza/tests/tb_board_<x>.v`. The boards read their ROMs
from the image given with `+ROM`; the benches use a generated one, with no ROM data.

## Monza GP

What Monza needs beyond the format above:

- **No IC numbers are printed.** A chip carries its trace's name after `IC`,
  with `_` for `-`: VT-7420-1 is `ICVT_7420_1`, ROAD-7432-a is
  `ICROAD_7432_a`. The drawing does not say which gate sections share a
  package, so a gate drawn on its own is its own chip (its pins still have
  to fit the data sheet's section), and a box drawn with several sections
  is one chip. The chip list counts drawn symbols, not packages.
- **Sheets are named by their trace prefix** (`sheet VT`), not by a letter.
- **Interconnection pads.** The sheets of one Monza board are joined by
  numbered squares (INTERCONNESSIONE), written `[18]`. Nets on different
  sheets that list the same `[n]` are one wire, whatever their labels; such
  a net is never joined by its label. A second net drawn with a number
  already used on the sheet gets a prime: `[27']`. In a wire name `[18]` is
  written like a pad, `L18`: `L25_ROSSO` is an input from `[25]` labelled
  ROSSO, `ICVT_7406_1_pin2_R220_ROSSO` an output to an unmodelled resistor.
- **`pending`** in a board file lists its sheets not transcribed yet. While
  any are pending, a net that enters through `[n]` may have no driver; it is
  a port of its sheet.
- A net may join **pads only** (`net SYNC BOARD:C45 BOARD:VIDEO5`): a signal
  passed across the board.
- A three-state net that leaves the board through a pad and has loads on
  the board (a data bus that the CPU board drives too) is an **inout** port
  of its sheet and board.
- Resistors in a colour mixer, and parts whose drawn pin numbers do not fit
  their type, are not modelled: they are `EXT:` parts, and the logic around
  them ends in board ports. The netlist file says why.
- Netlist files are ASCII: write a drawn `Ø` or `µ` in words in comments.
- The CPU board's trace names its chips by role (LATCH-ADR, BUF-A1, OR-a,
  74-B). After `IC` the `-` is written `_` where the rest fits a designator
  and dropped where it does not: `ICBUF_A1`, `ICOR_a`, `ICLATCHADR`, `IC74B`.
- Its 8035 and DP8350 are the cells `ttl_8035` and `ttl_8350` in
  `monza/board/monza_cells.v`, which the generator reads beside
  `ttl_cells.v`. They wrap the T48 core (`monza/mister/rtl/t48/t48_core.v`) and
  `monza/hdl/monza_dp8350.v`; compiling the CPU board needs both files.
- A bus wired to a part's bidirectional pins (the 8035's data bus, a 2114's
  I/O) may leave the board through pads or end in an unmodelled part; it is
  an inout port of its sheet and board, named by its first pad and label.
