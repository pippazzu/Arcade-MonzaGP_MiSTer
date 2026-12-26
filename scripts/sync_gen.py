#!/usr/bin/env python3
"""Write Monza GP's boards as synthesizable Verilog for the FPGA core.

The boards' netlist files (monza/board/netlist/) are read with
scripts/netlist_gen.py's own model, so every wire is the same wire as in the
simulation Verilog it writes. Each board becomes one flat module,

    monza/sync/monza_board_<n>_sync.v

built from the cells in monza/sync/ttl_cells_sync.v, with one fast clock clk
(and the ROM download bus prog) added. What changes against netlist_gen.py's
output (see the cell library's header for the cells):

- The sheets are flattened: an instance is named <sheet>_<chip name>.
- No high-impedance wires. Every output pin gets a wire of its own; a wire
  with several drivers (netlist_gen.py's wired AND: three-state or
  open-collector outputs) is the AND of them; a cell output that is off
  gives 1.
- A port that netlist_gen.py makes inout (a bus that leaves the board and is
  driven from off it too) becomes two: X, the bus as it is (an input), and
  X_o, what this board puts on it (the AND of its drivers, 1 when none
  drives). Whoever joins the boards ANDs the X_o of every board and what
  drives the bus from outside, and feeds that back as X.
- Open inputs (OPEN, or a pin no net names) are tied to 1.

For the existing board benches, it also writes simulation copies,

    monza/sync/monza_board_<n>_sim.v, monza_sheet_<x>_sim.v

a module named exactly like netlist_gen.py's board (monza_board_<n>), with
its ports, that runs the synthesizable board on a free-running clock. A
bench compiled with the wrapper instead of the simulation board tests the
synthesizable one unchanged (an inout port is driven low through the
wrapper when the board pulls it low).

With --check it writes nothing and exits 1 when a file is stale.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import netlist_gen as ng
import monza_roms  # noqa: E402

ROOT = ng.ROOT
OUT = ROOT / "monza/sync"
SYNC_CELLS = OUT / "ttl_cells_sync.v"
ROMS = {"ttl_2708", "ttl_6300", "ttl_74S287"}
NVRAM = {"ttl_5101"}
SIM_PERIOD = 2.0    # ns, the wrapper's clk


def sync_cells():
    """Port directions of the synthesizable cells: {cell: {port: direction}}."""
    text = re.sub(r"//[^\n]*", "", SYNC_CELLS.read_text())
    cells = {}
    for name, ports in re.findall(r"\bmodule\s+(\w+)\s*\((.*?)\);", text, re.S):
        direction, d = None, {}
        for tok in re.split(r"[,\s]+", re.sub(r"\[[^\]]*\]", "", ports)):
            if tok in ("input", "output", "inout"):
                direction = tok
            elif tok in ("wire", "reg", ""):
                continue
            else:
                d[tok] = direction
        cells[name] = d
    return cells


# Internal nets a board module also brings out as output ports ("taps"), for
# the stand-ins of monza/sync/monza_standins.v. Each is a wire the drawing
# has; a tap only reads it. Board number -> [(net, why)].
TAPS = {
    "cpu": [("ICLATCHADR_pin16_ICBUF_125B_pin9", "address latch Q6: the program ROMs' A6 (U1, no driver drawn)"),
            ("ICLATCHADR_pin19_ICBUF_125B_pin12", "address latch Q7: the program ROMs' A7 (U1, no driver drawn)"),
            ("ICCRTC_pin13_LRC", "DP8350 Line Rate Clock: the logic board's line clock stand-in"),
            ("ICCRTC_pin2_ICINV_10_pin11", "DP8350 Vertical Blanking: the logic board's BLN VERT stand-in"),
            ("ICCRTC_pin4_VSYNC", "DP8350 Vertical Sync: the video output's vertical sync")],
    "logic": [("ICROAD_107_pin3_HALF_V", "ROAD 1/2 V [44]: the VT 74S287's '1/2' input [49] stand-in"),
              ("ICROAD_42_pin6_L56", "ROAD-42 [56]: an Other Car strobe stand-in (OC_U8)"),
              ("ICROAD_42_pin7_L57", "ROAD-42 [57]: an Other Car strobe stand-in (OC_U8)"),
              ("ICMC_42_2_pin7_L58", "MC-42-2 [58]: an Other Car strobe stand-in (OC_U8)"),
              ("ICMC_42_2_pin6_L59", "MC-42-2 [59]: an Other Car strobe stand-in (OC_U8)"),
              ("ICOC_74161_4_pin14_CP_RUOTE", "OC [73] CP RUOTE: My Car's MC43 stand-in")],
}


# Readings of the drawing that the core build (not the bench copies, which
# stay as drawn) takes as parameters, not as drawn
# fact: instance name -> (cell parameters, why). Remove an entry to get the
# part exactly as drawn.
READINGS = {
    "mc_icmc_153_2": ((("OFF_HIGH", 1),),
                      "drawn as a 74153, but 1Y and 2Y each have a 1 kOhm pull-up (MY_CAR_TRACE MC-153-2) and "
                      "its enables come from MC-7474-2 Q; the pull-ups only act if the outputs are three-state "
                      "(74LS253), so a disabled mux reads pixel 3, which the colour PROM treats as no car. "
                      "As drawn (outputs 0) MC-7410-6 BLANK is high outside the car and switches the road off. "
                      "Uncertain: board check"),
    "oc_icoc_74153_1": ((("OFF_HIGH", 1),),
                        "the same arrangement: enables from OC-74174 5Q, resistors from 1Y and 2Y to an "
                        "unlabelled terminal (OTHER_CAR_TRACE U12). Uncertain: board check"),
    # Timing, not wiring: these are clocked by the counter edge that also changes
    # their inputs, through several gates, so they take the values from before the
    # edge, like the byte latches MC-374-3 and OC-74374-3. The recording agrees
    # (MY_CAR_TRACE, OTHER_CAR_TRACE, "Evidence from the MAME driver").
    "mc_icmc_107_b": ((("HOLD", 1),),
                      "timing: J, K and /CLR from before the edge of MC-161-5 QB. With the new values a dark line "
                      "crosses the headlight cone"),
    "mc_icmc_7474_1_a": ((("HOLD", 1),), "timing: D from before the edge, as mc_icmc_7474_2_b"),
    "mc_icmc_7474_2_b": ((("HOLD", 1),),
                         "timing: D from before the edge. With the new value my car loses its last four pixels"),
    "oc_icoc_74174": ((("HOLD", 1),),
                      "timing: D from before the edge. With the new values each car's nose tip is drawn behind its "
                      "tail"),
    "cpu_iccpu": ((("INT_GUARD", 1),),
                  "NOT ORIGINAL CIRCUITRY: keeps /INT from the program while it writes a title logo byte (8EC to "
                  "8F9). An interrupt there loses the byte, which left black lines in the logo in simulation. The "
                  "recording shows none, so the board's timing probably avoids it. 0 brings the lines back"),
}


def colour_ram():
    """STAND-IN contents of the 2101 colour RAM, read off the recording (see
    POWERUP), as the cell's CONTENTS. By screen code: (first, last, value)."""
    groups = [(0x00, 0xff, 0x7),    # all others: light grey, BLU VIDEO low
              (0x00, 0x20, 0xc),    # title logo: yellow on black
              (0x22, 0x23, 0x4),    # corner icons: yellow
              (0x40, 0x5f, 0x5),    # letters: green
              (0x60, 0x69, 0x2),    # digits: violet (red + blue)
              (0x6a, 0x6f, 0x6),    # bridge sign border: red over the road
              (0x70, 0x7c, 0xe),    # bridge sign panel: red on black
              (0x7d, 0x7e, 0x6),    # bridge sign border
              (0x80, 0x91, 0xe)]    # extra-car icons: red on black
    by_code = [0] * 256
    for first, last, value in groups:
        by_code[first:last + 1] = [value] * (last + 1 - first)
    word = 0
    for code, value in enumerate(by_code):
        # the 2101's A0 is SDB (screen bit 7), A1 SDA ... A7 VA4 (screen bit 0)
        word |= value << (4 * int(f"{code:08b}"[::-1], 2))
    return f"1024'h{word:0256x}"


# Power-up contents of RAMs the program may never write (core build only).
# Not circuitry: a real RAM powers up with undefined contents.
POWERUP = {
    "vt_icvt_2101": ((("TABLE", 1), ("CONTENTS", colour_ram())),
                     "STAND-IN contents of the colour RAM (address = screen code; DO1-DO3 = the text colour bits, "
                     "0 = red, green, blue on; DO4 = BLU VIDEO [55], which switches both car colour PROMs off when "
                     "high). The program never writes it: as drawn it is written only with P11 = 0 (see "
                     "VIDEO_TEST_TRACE.md), and no instruction drives P11 low. The recording "
                     "shows one steady colour per group of characters, which a RAM would not hold at power-up, so "
                     "there is a ROM in its place or a write path not found. The values are read off the recording "
                     "(colour_ram above). For plain light grey text put (('INIT', \"4'h7\"),) here"),
    "cpu_icram_v1": ((("INIT", "4'hf"),),
                     "STAND-IN power-up contents of the character RAM: blank (1 = background). It shows because of "
                     "the program's interrupt handler, seen in simulation: it puts port 2 back from R2, while the "
                     "logo routine keeps its write address in R4, so an interrupt between 8EC and 8FA loses a "
                     "logo byte until the next title pass. The cell then shows the RAM's first contents: with 0 a "
                     "bright line, with F a gap. Remove the six entries to get 0"),
    "cpu_icram_v2": ((("INIT", "4'hf"),),
                     "STAND-IN: as cpu_icram_v1"),
    "cpu_icram_v3": ((("INIT", "4'hf"),),
                     "STAND-IN: as cpu_icram_v1"),
    "cpu_icram_v4": ((("INIT", "4'hf"),),
                     "STAND-IN: as cpu_icram_v1"),
    "cpu_icram_v5": ((("INIT", "4'hf"),),
                     "STAND-IN: as cpu_icram_v1"),
    "cpu_icram_v6": ((("INIT", "4'hf"),),
                     "STAND-IN: as cpu_icram_v1"),
    "disp_ic0": ((("INIT", "4'hf"),),
                 "STAND-IN contents of the score RAM before its first use (battery backed, undefined when new): the "
                 "program writes it inverted, so F shows 0 in every digit. A saved NVRAM file replaces it"),
}

# Address-pin readings (core build only): instance name -> ({pin: pin whose
# drawn net it takes}, why). Remove an entry to get the pins as drawn.
PINSWAP = {
    "road_icroad_s287_2": ({"p7": "p3", "p3": "p2", "p2": "p7"},
                           "the road colour PROM as drawn has A2 = TC4', A3 = TC2', A4 = TC1', A5 = TC3' "
                           "(ROAD_TRACE, 'probable (seam)'). With 63s140.5 in the socket that order gives a "
                           "scrambled palette; TC1'..TC4' on A2..A5 (the tile code in order, as MAME's "
                           "comparison driver indexes it) gives yellow sand, green trees, a green verge and "
                           "a dark road, as in the gameplay recording. Uncertain: re-read pins 2, 3, 7 on the scan"),
    # mc_icmc_287 and oc_icoc_6300_2 stay as drawn: that gives a red player's car and
    # blue, green and cyan others, as in the recording (MY_CAR_TRACE and
    # OTHER_CAR_TRACE, "Evidence from the MAME driver").
}

# Undriven nets read as another pin's net (core build only): instance name ->
# ({pin: (instance, pin whose net it takes)}, why). Remove an entry to get the
# open net (which reads 1).
PINNET = {
    "road_icroad_191_2": ({"p5": ("road_icroad_191_1", "p5")},
                          "ROAD_TRACE U1: ROAD-191-2 D/U and ROAD-S287-1 A3 are wired only to each other, "
                          "with no driver. The trace's likely intent: both are 1/2V, like ROAD-191-1's D/U, so "
                          "the 8-bit counter turns as a whole and the tile table's other half is used after the "
                          "turn (the road's mirrored half). Not drawn: board check"),
    "road_icroad_s287_1": ({"p4": ("road_icroad_191_1", "p5")}, "the same net (U1)"),
    "oc_icoc_7427_2_a": ({"p13": ("mc_icmc_42_1", "p5")},
                         "OTHER_CAR_TRACE U8, settled by the program: pad [56] here is the My Car sheet's [56'], "
                         "MC-42-1 output 4 (line counts 80-9F), not the ROAD-42 strobe of the same number, which "
                         "still clocks OC-74374-1. FLAG is then low on counts 90-9F while OC-74173-3 3Q is set: the "
                         "truck's lane. With the strobe there is no truck"),
    "oc_icoc_74174": ({"p14": ("oc_icoc_6300_1", "p9")},
                      "STAND-IN, against the drawing (U6, pin numbers in doubt): 6D, which becomes the colour "
                      "PROM's A5, is drawn NAND(NOT count bit 3, count bit 4), which changes the colour along a car "
                      "and makes green cars partly black. The recording has one colour per car, and OC-6300-1 O4 "
                      "fits all four colours checked (codes 0, 2, 6 and A). Nothing else supports it"),
    "oc_icoc_74283_2": ({"p6": ("mc_icmc_161_1", "p14"), "p2": ("mc_icmc_161_1", "p13"),
                         "p15": ("mc_icmc_161_1", "p12")},
                        "OTHER_CAR_TRACE U8: [57], [58], [59] are drawn twice on the sheet, as register "
                        "strobes and as OC-74283-2 B1-B3, and the netlist joins the two. The adders' other B "
                        "inputs are [60]-[64], the My Car sheet's line counter bits 3-7; that sheet's "
                        "[57']-[59'] are the same counter's bits 0-2. Read here as the line counter, so the "
                        "adders add an 8-bit line count (a 16-line window with a 4-bit row). By function, "
                        "uncertain: board check"),
}
# Pins left open on the drawing that the circuit needs driven (core build
# only): instance -> ({pin: Verilog expression}, why).
PINEXPR = {
    "mc_icmc_161_4": ({"p7": "o_mc_icmc_161_3_p15", "p10": "o_mc_icmc_161_3_p15"},
                      "MY_CAR_TRACE U3: MC-161-3/-4 (the car's line counter) are not drawn cascaded; ENP, ENT "
                      "and RCO are open. Open, both halves count every line, so the ROM rows (A0-A4) and the "
                      "car band (MC-139-1 from bits 5-6) step together. Read as the usual cascade, RCO into "
                      "the high counter's ENP and ENT. Not drawn: board check"),
    "mc_icmc_161_6": ({"p7": "o_mc_icmc_161_5_p15", "p10": "o_mc_icmc_161_5_p15"},
                      "MY_CAR_TRACE U3: MC-161-5/-6 (the car's dot counter) likewise; simulated open, the "
                      "logged count went f2, 03, 14, 25 (both nibbles stepping). Read as cascaded. Not drawn"),
    "vt_icvt_7432_4_b": ({"p5": "ICOC_7432_3_pin11_L48"},
                       "AGAINST THE DRAWING, settled by the game: the collision PROM's H input (VT-7432-4 pin 5) "
                       "is drawn from [38] (clear on p11), which on the Other Car sheet is OC-74153-1 1Y, the raw "
                       "pixel bit (clear on p16). The OC 2708's address holds no slot code, so every slot whose "
                       "line window is open draws the same car; OC-6300-1 O1 (via OC-74174 1Q) is what hides the "
                       "empty ones, and only at the colour PROM. Fed from [38], my car collides with these hidden "
                       "cars the moment it appears (logged: about 100 latch sets in its first frame, no car on "
                       "screen near it). [48] = OC-7432-3 = O1 OR OC-7408-2 (the pixel's see-through test) is the "
                       "sheet's own 'visible other car here' signal, the one the road blank uses; fed from it, no "
                       "collision fires and the car races. Board check of [38]/[48] (OC U3, U4)"),
    "mc_icmc_193_2": ({"p9": "1'b1", "p10": "1'b0"},
                      "AGAINST THE DRAWING, settled by the recording: MY_CAR_TRACE U2. The CPU loads the car's "
                      "sideways position (MC-193-1/-2) at the start of a race (strobe MC-42-2 Y4, program 422/423); "
                      "only 193-2 pin 9 (D, bit 7) is drawn, to an open arrowhead read as ground (checked on the "
                      "scan, p14). Loaded 7F, the car starts at the edge of the screen. Pin 10 (C, "
                      "bit 6) grounded instead gives BF: the green strip right of the road, where the recording has "
                      "the car at 8.3 s. Board check"),
    "oc_icoc_7474_1_b": ({"p11": "~C26_CP_ENDRIGA"},
                         "OTHER_CAR_TRACE U5 (FLAG's clock pin has no number): taken on the falling edge of the line "
                         "clock [2], before the position counter loads. On the rising edge FLAG changes one line "
                         "late for the counter and the truck's band starts and ends with a dotted sliver the "
                         "recording does not have. Board check"),
    "oc_icoc_74161_3": ({"p3": "ICOC_74161_3_pin3_PH0 & (o_oc_icoc_7474_1_b_p9 | o_oc_icoc_74173_3_p3)"},
                        "OTHER_CAR_TRACE U1, AGAINST THE DRAWING, settled by the program: with FLAG low, counter bit "
                        "8 loads OC-74173-3 1Q. The program counts the truck's place in nine bits, 1Q on top of "
                        "OC-74374-2. OC-7408-3 as drawn (FLAG AND 1Q) would give 0 there, and the truck would jump "
                        "back before it reaches the top"),
    "oc_icoc_6300_1": ({"p14": "~o_oc_icoc_7474_1_b_p9 & ~o_oc_icoc_74173_3_p4"},
                       "STAND-IN, no support on the drawing (pin 14 is grounded, OC-74173-3 2Q not connected): no "
                       "picture while FLAG and 2Q are low. The program starts the truck's count with 2Q and 4Q off, "
                       "which puts debris pictures on the road for half a second, 1.8 s ahead of the truck; the "
                       "recording has nothing there"),
    "oc_icoc_7420_2_b": ({"p13": "o_mc_icmc_42_1_p3", "p12": "o_mc_icmc_42_1_p7"},
                         "STAND-IN: pads [70] and [71] have no source on any sheet. Read here as MC-42-1 outputs 2 "
                         "and 6 (not drawn; line counts 40-5F and C0-DF), the two bands at equal distance outside "
                         "the road's edges, where the other cars turn back. Open ([72] stays open), the cars drift "
                         "over the verges, which the recording does not show"),
    "mc_icmc_7410_6_c": ({"p9": "ICMC_7432_pin11_ICMC_7410_6_pin9 & ~MC47_BLU_VIDEO"},
                         "STAND-IN, no support on the drawing: BLU VIDEO [55] also switches the road off, as one "
                         "more input on MC-7410-6 (BLANK [4]). The recording hides the road behind the title logo, "
                         "the bridge sign's panel and the extra-car icons, in exactly their character cells"),
}

# Against the drawing, settled by the recording (core build only): the road
# ROMs' A7 (pin 1) is drawn on h4, the same row as ROAD-7404-c's input (on the
# scan the inverter's input dot is on the third of the h2-h4
# rows). With it, every 32-dot tile shows its two 16-dot halves swapped: the
# trees have the trunk above the crown, while the gameplay recording (and the
# tile ROM read in order) has the crown on top. /h4 (the inverter's output,
# the map latch clock) puts them the right way; MAME's comparison driver
# inverts this bit too. No timing in the drawn circuit gives a 16-dot offset,
# so this is the board disagreeing with the drawing or a dump/socket detail,
# not a reading. Remove these entries to get h4 as drawn.
for _n in (1, 2, 3, 4):
    PINNET[f"road_icroad_2708_{_n}"] = ({"p1": ("road_icroad_7404_c_e", "p10")},
                                        "A7 = /h4, not h4 as drawn: see the note above")

# FPGA only, not a reading: where two opposite three-state buffers make a ring
# of wires. On the board only one of them is on at a time; an FPGA has no
# three-state wires inside and its timing tool sees a loop. The named inputs
# are taken one clk late (core build only), which opens the ring.
# Instance -> (input pins, why).
LOOPCUT = {
    "cpu_icbufe": (("p2", "p4", "p6", "p8", "p12", "p14", "p16", "p18"),
                   "BUF-E puts the character bus VD on the CPU bus DB, BUF-D puts DB on VD. BUF-E is on only while "
                   "the CPU reads (strobe 17), many clk long, so the CPU still takes the same byte"),
}


def board_ports(model):
    """netlist_gen.write_board's port list: [(direction, width, name)]."""
    ports = []
    for net in model.nets.values():
        if net.pads and not net.bus:
            d = ("inout" if model.shared(net) else "output") if net.drivers else "input"
            ports.append((d, "", net.name))
    for label, (members, _, _, name) in model.buses.items():
        if any(model.nets[m].pads for m in members):
            ports.append(("output", f"[{len(members) - 1}:0]", name))
    for s in model.sheets:
        if model.switches(s) or model.timed(s):
            raise ng.NetlistError(f"sheet {s.letter}: switches and timed parts are not synthesizable here")
    return [p for p in ports if p[0] == "input"] + [p for p in ports if p[0] == "output"] + \
        [p for p in ports if p[0] == "inout"]


def sheet_port_list(model, s):
    return [(d, w, n) for d, w, n, _ in ng.sheet_ports(model, s)]


def write_sync(model, scope, ports, modname, source, sim=False):
    """One flat module of the sheets in scope with the given ports. With sim,
    netlist_gen.py's module itself for the benches: its name, its ports, a
    free-running clock inside, and instance names without the sheet."""
    scells = sync_cells()
    letters = {s.letter for s in scope}
    port_names = {p[2] for p in ports}
    shared = {p[2] for p in ports if p[0] == "inout"}
    inputs = {p[2] for p in ports if p[0] == "input"}
    insts = {k: i for k, i in model.inst.items() if k[0] in letters}
    has_nv = any(i["cell"] in NVRAM for i in insts.values())

    def iname(key, inst):
        return inst["name"] if sim else f"{key[0].lower()}_{inst['name']}"

    # in sim, the module's inputs and inouts are read through _s (z reads high)
    ren = {p[2]: p[2] + "_s" for p in ports if sim and p[0] in ("input", "inout")}

    def rd(e):
        if not e:
            return e
        base = e.split("[")[0]
        return ren[base] + e[len(base):] if base in ren else e

    drv = {}          # (inst key, port) -> wire name
    for key, inst in insts.items():
        cell = inst["cell"]
        if cell not in scells:
            raise ng.NetlistError(f"no synthesizable cell {cell} ({inst['name']})")
        if inst["params"]:
            raise ng.NetlistError(f"{inst['name']}: timed parameters are not synthesizable here")
        oswap = PINSWAP[iname(key, inst)][0] if not sim and iname(key, inst) in PINSWAP else {}
        for port, direction in model.cells[cell]:
            if direction in ("output", "inout"):   # keyed by the netlist pin a swapped output drives
                drv[(key, oswap.get(port, port))] = f"o_{iname(key, inst)}_{port}"

    def pin_key(p):
        cell, letter, port, _ = model.port_of(p.sheet, p.chip, p.pin, p.where)
        return (p.sheet.letter, ("chip", p.chip), letter), port

    by_name = {iname(k, i): i for k, i in insts.items()}
    if not sim and len(scope) == len(model.sheets):     # the whole board: every entry must name a part here
        mine = tuple(x.lower() + "_" for x in letters)
        for table in (READINGS, POWERUP, PINSWAP, PINNET, PINEXPR, LOOPCUT):
            for n in table:
                if n.startswith(mine) and n not in by_name:
                    raise ng.NetlistError(f"{modname}: no part {n} (an override names it)")
    body, decl, assigns, seen = [], [], [], set()
    for net in model.nets.values():
        if net.analog or not (letters & set(net.sheets)):
            continue
        for d in net.drivers:
            if not isinstance(d, ng.Pin):
                raise ng.NetlistError(f"net {net.name}: driver {d.name()} is not a chip pin")
        local = [drv[pin_key(d)] for d in net.drivers if d.sheet.letter in letters]
        elsewhere = [d for d in net.drivers if d.sheet.letter not in letters]
        expr = model.expr(net)
        if net.name not in port_names and net.name not in seen:
            if net.bus:
                decl.append(f"    wire [{len(model.buses[net.bus[0]][0]) - 1}:0] {net.name};")
            else:
                decl.append(f"    wire {net.name};")
        seen.add(net.name)
        anded = " & ".join(local) if local else "1'b1"
        if net.name in shared:
            assigns.append(f"    assign {net.name}_o = {anded};")
        elif net.name in inputs:
            if local:
                raise ng.NetlistError(f"{modname}: input port {net.name} has drivers here")
        elif local:
            if elsewhere:
                raise ng.NetlistError(f"{modname}: {net.name} is driven here and on another sheet")
            assigns.append(f"    assign {expr} = {anded};")
        else:
            assigns.append(f"    assign {expr} = 1'b1;   // no driver here")
    for sp, label, pins, _, _ in model.special:
        if label == "NC" and sp.letter in letters:
            for p in pins:
                decl.append(f"    wire {p.name()}_NC;")

    known = set(drv.values()) | seen | port_names     # what a PINEXPR may name (a one-sheet module may lack some)
    for key, inst in insts.items():
        cell = inst["cell"]
        s = inst["sheet"]
        cparams = list(s.chips[key[1][1]][1]) if key[1][0] == "chip" else []
        conn = [".clk(clk)"]
        if cell in ROMS:
            conn.append(".prog(prog)")
        if cell in NVRAM:
            conn += [".nv_addr(nv_addr)", ".nv_din(nv_din)", ".nv_we(nv_we)", ".nv_dout(nv_dout)"]
        swap = PINSWAP[iname(key, inst)][0] if not sim and iname(key, inst) in PINSWAP else {}
        tie = PINNET[iname(key, inst)][0] if not sim and iname(key, inst) in PINNET else {}
        for port, direction in model.cells[cell]:
            e = inst["conn"].get(swap.get(port, port))
            px = PINEXPR[iname(key, inst)][0].get(port) if not sim and iname(key, inst) in PINEXPR else None
            if px and all(w in known for w in re.findall(r"(?<!')\b[A-Za-z_]\w*", px)):
                e = px
            elif px and len(scope) == len(model.sheets):
                raise ng.NetlistError(f"{modname}: {iname(key, inst)} {port}: {px} names an unknown wire")
            elif port in tie and tie[port][0] in by_name:   # a one-sheet module without the other sheet keeps the drawing
                e = by_name[tie[port][0]]["conn"].get(tie[port][1])
            if direction == "input":
                if e is None or e == "VCC":
                    e = "1'b1"
                elif e == "GND":
                    e = "1'b0"
                if not sim and iname(key, inst) in LOOPCUT and port in LOOPCUT[iname(key, inst)][0]:
                    w = f"late_{iname(key, inst)}_{port}"     # see LOOPCUT
                    decl.append(f"    reg {w};")
                    assigns.append(f"    always @(posedge clk) {w} <= {rd(e)};")
                    e = w
                conn.append(f".{port}({rd(e)})")
            elif direction == "output":
                w = f"o_{iname(key, inst)}_{port}"
                decl.append(f"    wire {w};")
                conn.append(f".{port}({w})")
                if e and e.endswith("_NC"):
                    assigns.append(f"    assign {e} = {w};")
            else:   # inout: the wire as it is, and this pin's drive
                w = drv[(key, port)]
                decl.append(f"    wire {w};")
                conn += [f".{port}({rd(e) or "1'b1"})", f".{port}_o({w})"]
        if not sim and iname(key, inst) in READINGS:
            cparams += list(READINGS[iname(key, inst)][0])
        if not sim and iname(key, inst) in POWERUP:
            cparams += list(POWERUP[iname(key, inst)][0])
        if not sim and iname(key, inst) in monza_roms.OFFSETS:
            cparams.append(("OFFSET", monza_roms.OFFSETS[iname(key, inst)]))
        par = " #(" + ", ".join(f".{k}({v})" for k, v in cparams) + ")" if cparams else ""
        head = f"    {cell}{par} {iname(key, inst)}("
        body += ng.wrap(head, conn, len(head) if len(head) < 90 else 8)

    if sim:
        return sim_module(ports, modname, source, has_nv, decl, assigns, body), has_nv
    out = ["// SPDX-License-Identifier: GPL-3.0-or-later",
           f"// Generated by scripts/sync_gen.py from {source},",
           "// with the cells of monza/sync/ttl_cells_sync.v. Do not edit: change the netlist",
           "// and run scripts/netlist_gen.py, then scripts/sync_gen.py.",
           "`default_nettype none", "", f"module {modname}("]
    plist = ["    input  wire        clk", "    input  wire [32:0] prog"]
    if has_nv:
        plist += ["    input  wire  [7:0] nv_addr", "    input  wire  [3:0] nv_din",
                  "    input  wire        nv_we", "    output wire  [3:0] nv_dout"]
    for d, w, n in ports:
        if d == "inout":
            plist += [f"    input  wire {w:<5} {n}", f"    output wire {w:<5} {n}_o"]
        else:
            plist.append(f"    {d:<6} wire {w:<5} {n}")
    out += [",\n".join(plist), ");"]
    out += list(dict.fromkeys(decl)) + [""] + assigns + [""] + body + ["endmodule"]
    return out, has_nv


def sim_module(ports, modname, source, has_nv, decl, assigns, body):
    out = ["// SPDX-License-Identifier: GPL-3.0-or-later",
           f"// Generated by scripts/sync_gen.py from {source}. Simulation only: netlist_gen.py's",
           f"// module {modname} with its ports and instance names, built from the synthesizable",
           f"// cells on a free-running {SIM_PERIOD} ns clock, so the benches test them. A floating",
           "// input reads high; an inout is pulled low when the module drives it low.",
           "`timescale 1ns/1ps", "`default_nettype none", "", f"module {modname}("]
    out.append(",\n".join(f"    {d:<6} wire {w:<5} {n}" for d, w, n in ports))
    out += [");", "    reg clk = 1'b0;", f"    always #{SIM_PERIOD / 2} clk = ~clk;",
            "    wire [32:0] prog = 33'd0;"]
    if has_nv:
        out += ["    wire [7:0] nv_addr = 8'd0;", "    wire [3:0] nv_din = 4'd0;", "    wire [3:0] nv_dout;",
                "    wire nv_we = 1'b0;"]
    for d, w, n in ports:
        bits = int(w[1:w.index(":")]) + 1 if w else 1
        if d == "input":
            out.append(f"    wire {w} {n}_s;")
            for i in range(bits):
                b = f"[{i}]" if w else ""
                out.append(f"    assign {n}_s{b} = ({n}{b} === 1'bz) ? 1'b1 : {n}{b};")
        elif d == "inout":
            out.append(f"    wire {w} {n}_o, {n}_s;")
            for i in range(bits):
                b = f"[{i}]" if w else ""
                out += [f"    assign {n}{b} = {n}_o{b} ? 1'bz : 1'b0;",
                        f"    assign {n}_s{b} = ({n}{b} === 1'b0) ? 1'b0 : 1'b1;"]
    out += decl + [""] + assigns + [""] + body + ["endmodule"]
    return out


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--check", action="store_true", help="write nothing; exit 1 when a file is stale")
    args = p.parse_args()
    cells = ng.read_cells()
    stale = []
    project = next(pr for pr in ng.PROJECTS if pr.prefix == "monza")
    try:
        for bpath in ng.project_boards(project):
            board = ng.read_board(bpath)
            sheets = [ng.read_sheet(project.folder / "netlist" / f"sheet_{x.lower()}.net") for x in board.sheets]
            model = ng.Model(board, sheets, cells, project.one_net_pads)
            model.build()
            src = board.path.relative_to(ROOT).as_posix()
            name = f"monza_board_{board.number}"
            ports = board_ports(model)
            taps = []
            for net, why in TAPS.get(board.number, []):
                if net not in {n.name for n in model.nets.values()} or net in {p[2] for p in ports}:
                    raise ng.NetlistError(f"tap {net}: not an internal net of board {board.number}")
                taps.append(("output", "", net))
            text, nv = write_sync(model, sheets, ports + taps, name + "_sync", src + " and its sheets")
            ng.emit(OUT / f"{name}_sync.v", text, args.check, stale)
            ng.emit(OUT / f"{name}_sim.v", write_sync(model, sheets, ports, name, src, sim=True)[0],
                    args.check, stale)
            for s in sheets:
                name = f"monza_sheet_{s.letter.lower()}"
                ports = sheet_port_list(model, s)
                text, nv = write_sync(model, [s], ports, name + "_sync", s.path.relative_to(ROOT).as_posix())
                ng.emit(OUT / f"{name}_sync.v", text, args.check, stale)
                ng.emit(OUT / f"{name}_sim.v",
                        write_sync(model, [s], ports, name, s.path.relative_to(ROOT).as_posix(), sim=True)[0],
                        args.check, stale)
    except ng.NetlistError as e:
        sys.exit(f"sync_gen: {e}")
    if stale:
        for f in stale:
            print(f"sync_gen: {f} is stale; run scripts/sync_gen.py")
        sys.exit(1)
    if args.check:
        print("PASS sync_gen: synthesizable boards match the netlist files")


if __name__ == "__main__":
    main()
