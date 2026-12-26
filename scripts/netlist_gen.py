#!/usr/bin/env python3
"""Generate the board transcription's Verilog from its netlist files.

The trace of each board lives in monza/board/netlist/: one file per schematic
sheet (sheet_<x>.net) and one per board (board_<name>.net). They are written the way MAME writes its TTL netlists: every chip and part by its
board location, every wire as a drawing label and the pins it joins. This
script makes the wire names from the pins (docs/NET_NAMES.md), splits gate
packages into sections by their DIP pin-out, turns the drawn resistors and
capacitors into the timing of the parts they serve, and writes

    monza/board/monza_sheet_<x>.v     one module per sheet
    monza/board/monza_board_<n>.v     the board, with its chip list

With --check it writes nothing and exits 1 when a generated file is stale.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import os
import re
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BOARD = ROOT / "cores/monacogp/board"
NETDIR = BOARD / "netlist"
CELLS = BOARD / "ttl_cells.v"
# Cells too large for the TTL library: Monza's 8035 CPU and DP8350 CRT
# controller, built on JTFRAME's T48 core and monza/hdl/monza_dp8350.v.
BIG_CELLS = ROOT / "monza/board/monza_cells.v"
# Each game, the one place that says where its files are and how they are
# named (scripts/ic_count.py reads it too):
#   folder         the folder of the generated Verilog; the netlist files are in folder/netlist
#   prefix         the prefix of the generated file and module names
#   sheets         what the sheet names start with: "" (sheet_<x>.net -> <prefix>_sheet_<x>.v)
#                  or "pro_" (pro_sheet_<x>.net -> <prefix>_pro_sheet_<x>.v)
#   boards         the board numbers (board_<number>.net) of this game; every board file in a
#                  folder must belong to exactly one game
#   one_net_pads   whether a named pad may be on one net only (Monza; Monaco's board 96577
#                  has pad AJ on two)
# All use the one cell library, CELLS (and BIG_CELLS).
class Project:
    def __init__(self, folder, prefix, sheets, boards, one_net_pads):
        self.folder, self.prefix, self.sheets = folder, prefix, sheets
        self.boards, self.one_net_pads = boards, one_net_pads

    def module_prefix(self):
        """The sheet modules' prefix: monacogp, monacogp_pro, monza."""
        return self.prefix + ("_" + self.sheets.rstrip("_") if self.sheets else "")


PROJECTS = [
    Project(ROOT / "monza/board", "monza", "", ["cpu", "display", "logic"], True),
]


def project_boards(project):
    """The board files of a game, after checking that each board file in its folder has one game."""
    for folder in {p.folder for p in PROJECTS}:
        for bpath in (folder / "netlist").glob("board_*.net"):
            owners = [p for p in PROJECTS if p.folder == folder and bpath.stem[6:] in p.boards]
            if len(owners) != 1:
                raise NetlistError(f"{bpath.relative_to(ROOT).as_posix()}: belongs to {len(owners)} games in PROJECTS")
    paths = [project.folder / "netlist" / f"board_{n}.net" for n in project.boards]
    for path in paths:
        if not path.exists():
            raise NetlistError(f"PROJECTS names {path.relative_to(ROOT).as_posix()}, which does not exist")
    return paths


def project_of_sheet(path):
    """The game a sheet file belongs to, by its folder and name (for --lint)."""
    path = path.resolve()
    for p in sorted(PROJECTS, key=lambda p: -len(p.sheets)):
        if path.parent == (p.folder / "netlist").resolve() and path.name.startswith(p.sheets + "sheet_"):
            return p
    return PROJECTS[0]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from ic_count import LIST, COUNT, count_block  # noqa: E402

# Gate packages and dual parts: the pins of each section, in data-sheet order
# (section a first). A pin on no section of its package is an error.
GATE4 = [(1, 2, 3), (4, 5, 6), (9, 10, 8), (12, 13, 11)]
HEX = [(1, 2), (3, 4), (5, 6), (9, 8), (11, 10), (13, 12)]
TRIPLE3 = [(1, 2, 13, 12), (3, 4, 5, 6), (9, 10, 11, 8)]
DUAL7 = [(1, 2, 3, 4, 5, 6), (13, 12, 11, 10, 9, 8)]
SECTIONS = {
    "7400": GATE4, "7408": GATE4, "7409": GATE4, "7432": GATE4, "7486": GATE4,
    "7402": [(2, 3, 1), (5, 6, 4), (8, 9, 10), (11, 12, 13)],
    "7404": HEX, "7406": HEX, "7407": HEX, "7414": HEX, "7416": HEX, "7417": HEX,
    "7450": [(1, 13, 9, 10, 8), (2, 3, 4, 5, 6)],
    "7410": TRIPLE3, "7411": TRIPLE3, "7412": TRIPLE3, "7427": TRIPLE3,
    "7420": [(1, 2, 4, 5, 6), (9, 10, 12, 13, 8)],
    "7421": [(1, 2, 4, 5, 6), (9, 10, 12, 13, 8)],
    "7425": [(1, 2, 3, 4, 5, 6), (9, 10, 11, 12, 13, 8)],
    "7474": DUAL7, "74393": DUAL7,
    "74107": [(1, 4, 12, 13, 3, 2), (8, 11, 9, 10, 5, 6)],
    "74123": [(1, 2, 3, 13, 4, 14, 15), (9, 10, 11, 5, 12, 6, 7)],
    "74139": [(1, 2, 3, 4, 5, 6, 7), (15, 14, 13, 12, 11, 10, 9)],
    "74125": [(1, 2, 3), (4, 5, 6), (10, 9, 8), (13, 12, 11)],
    "74279": [(1, 2, 3, 4), (5, 6, 7), (10, 11, 12, 9), (14, 15, 13)],
}
# A section drawn without pin numbers is wired by its data-sheet pin names.
UNNUMBERED = {
    "7400": ("ttl_nand2", {"A": "a", "B": "b", "Y": "y"}),
    "7404": ("ttl_inv", {"A": "a", "Y": "y"}),
    "74107": ("ttl_jk_n", {"J": "j", "K": "k", "CK_n": "ck_in", "CLR_n": "clr_in", "Q": "q", "Qn": "q_n"}),
    "7474": ("ttl_dff", {"D": "d", "CK": "ck_in", "CLR_n": "clr_in", "PR_n": "pr_in", "Q": "q", "Qn": "q_n"}),
    "74279": ("ttl_sr_n", {"S_n": "s_in", "R_n": "r_in", "Q": "q"}),
}
# Timing pins: wired to resistors and capacitors only. They are not ports of
# the cell; the parts on them become its parameters.
ANALOG = {"74123": {14, 15, 6, 7}, "555": {1, 2, 5, 6, 7, 8}}
TIMED = {"ttl_74123", "ttl_555"}
# Three-state outputs: several on one wire make a wired AND (low wins); an
# undriven wire reads high, like a pulled-up bus.
TRISTATE = {"ttl_7641", "ttl_74367", "ttl_74368", "ttl_74S288", "ttl_8216", "ttl_74S287", "ttl_2101",
            "ttl_74374", "ttl_2708", "ttl_74173", "ttl_74257", "ttl_74125",
            "ttl_5101", "ttl_2102", "ttl_81LS95", "ttl_8350"}
# Open-collector outputs (an output that is off is given as high): several
# on one wire make a wired AND too, but they are not three-state.
OPENCOL = {"ttl_7406", "ttl_7407"}
SPECIAL = {"VCC", "GND", "NC", "OPEN"}
# A chip's designator as written after "IC": a board number (IC108), a grid
# position (IC12C), a printed name (ICJ2; IC2E_1 for "2E-1"), or one of these
# with _2nd for a second package drawn under the same designator (IC12F_2nd).
# Monza GP prints no designators: its traces' names are written after "IC"
# with "_" for "-" (VT-7420-1 is ICVT_7420_1, ROAD-7432-a is ICROAD_7432_a).
DESIG = r"[0-9A-Z]+(?:_(?:[0-9][0-9A-Za-z]*|[a-z]|[A-Z]+[0-9]+)(?![A-Za-z0-9]))*"
# An interconnection pad between sheets of one board, drawn as a numbered
# square (Monza GP): [18]. A second net drawn with the same number: [27'].
LINK = r"\[(\d+'*)\]"
TIMEBASE = "SIM_TIMEBASE"
# Parts: R resistor (a trimmer too, at its setting), C capacitor, SPDT a
# two-way switch on the board (pins C, 1, 2; its position is a board port).
PART_PINS = {"R": ("1", "2"), "C": ("1", "2"), "SPDT": ("C", "1", "2")}
UNITS = {"p": 1e-12, "n": 1e-9, "u": 1e-6, "m": 1e-3, "k": 1e3, "M": 1e6}


def desig_key(d):
    """Sort key of a designator: numbers by value (IC9 before IC10)."""
    return [(0, int(c), "") if c.isdigit() else (1, 0, c) for c in re.findall(r"\d+|\D+", str(d))]


def inst_name(chip, letter):
    """ic115a; ic12c_a where the designator is not a plain number."""
    sep = "_" if letter and not str(chip).isdigit() else ""
    return f"ic{str(chip).lower()}{sep}{letter}"


class NetlistError(Exception):
    pass


def fail(where, msg):
    raise NetlistError(f"{where}: {msg}")


def value(text, where):
    m = re.fullmatch(r"(\d+(?:\.\d+)?)([pnumkM]?)", text)
    if not m:
        fail(where, f"cannot read the value {text!r} (examples: 47k, 3.3k, 470u, 1000p, 0)")
    return float(m.group(1)) * UNITS.get(m.group(2), 1.0)


def read_cells():
    """Port directions of every cell in ttl_cells.v, in declaration order."""
    cells = {}
    text = re.sub(r"//[^\n]*", "", "\n".join(f.read_text() for f in (CELLS, BIG_CELLS) if f.exists()))
    for name, ports in re.findall(r"\bmodule\s+(\w+)\s*\((.*?)\);", text, re.S):
        order, direction = [], None
        for tok in re.split(r"[,\s]+", ports):
            if tok in ("input", "output", "inout"):
                direction = tok
            elif tok in ("wire", "reg", "") or tok.startswith("["):
                continue
            else:
                order.append((tok, direction))
        cells[name] = order
    return cells


# ---------------------------------------------------------------- parsing

class Sheet:
    def __init__(self, path):
        self.path = path
        self.letter = None
        self.header = []          # comment lines before the first statement
        self.chips = OrderedDict()  # number -> (type, params, comments, heading)
        self.parts = OrderedDict()  # ref -> (type, value, comments, heading, where)
        self.items = []           # ("chip", number) / ("part", ref), in file order
        self.buses = OrderedDict()  # label -> (members, comment)
        self.nets = []            # (where, label, tokens, comment)


class Board:
    def __init__(self, path):
        self.path = path
        self.number = None
        self.header = []
        self.sheets = []
        self.pending = []         # sheets of the board not transcribed yet
        self.notes = {}


def split_comment(line):
    i = line.find("#")
    return (line, "") if i < 0 else (line[:i], line[i + 1:].strip())


def read_sheet(path):
    s = Sheet(path)
    pending, heading, started = [], None, False
    for n, raw in enumerate(path.read_text().splitlines(), 1):
        where = f"{path.name}:{n}"
        line = raw.strip()
        if line.startswith("##"):
            heading, pending, started = line[2:].strip(), [], True
            continue
        if line.startswith("#") or not line:
            if not started:
                if line.startswith("#"):
                    s.header.append(line[1:].strip() if line != "#" else "")
            elif line.startswith("#"):
                pending.append(line[1:].strip())
            else:
                pending = []
            continue
        started = True
        body, comment = split_comment(line)
        tok = body.split()
        if tok[0] == "sheet":
            s.letter = tok[1].upper()
        elif tok[0] == "chip":
            m = re.fullmatch(rf"IC({DESIG})", tok[1])
            if not m or len(tok) < 3:
                fail(where, "expected: chip IC<designator> <type> [NAME=value ...]")
            num = m.group(1)
            if num in s.chips:
                fail(where, f"IC{num} declared twice")
            params = []
            for p in tok[3:]:
                if not re.fullmatch(r"\w+=\w+", p):
                    fail(where, f"bad parameter {p!r}")
                params.append(tuple(p.split("=", 1)))
            notes = pending + ([comment] if comment else [])
            s.chips[num] = (tok[2], params, notes, heading)
            s.items.append(("chip", num))
            heading = None
        elif tok[0] == "part":
            if len(tok) not in (3, 4) or tok[2] not in PART_PINS or not re.fullmatch(r"[A-Z]+\d+", tok[1]):
                fail(where, "expected: part <ref> R|C <value>, or part <ref> SPDT")
            if tok[1] in s.parts or tok[1] in s.chips:
                fail(where, f"{tok[1]} declared twice, or is also a chip designator")
            if (tok[2] == "SPDT") != (len(tok) == 3):
                fail(where, "R and C take a value; SPDT takes none")
            val = value(tok[3], where) if len(tok) == 4 else None
            notes = pending + ([comment] if comment else [])
            s.parts[tok[1]] = (tok[2], val, notes, heading, where)
            s.items.append(("part", tok[1]))
            heading = None
        elif tok[0] == "bus":
            if len(tok) < 3:
                fail(where, "expected: bus <label> <member> ...")
            s.buses[tok[1]] = (tok[2:], comment, where)
        elif tok[0] == "net":
            if len(tok) < 3:
                fail(where, "a net joins at least one pin")
            s.nets.append((where, tok[1], tok[2:], comment))
        else:
            fail(where, f"unknown statement {tok[0]!r}")
        pending = []
    if not s.letter:
        fail(path.name, "no sheet statement")
    return s


def read_board(path):
    b = Board(path)
    started = False
    for n, raw in enumerate(path.read_text().splitlines(), 1):
        where = f"{path.name}:{n}"
        line = raw.strip()
        if line.startswith("#") or not line:
            if not started and line.startswith("#"):
                b.header.append(line[1:].strip() if line != "#" else "")
            continue
        started = True
        body, comment = split_comment(line)
        tok = body.split()
        if tok[0] == "board":
            b.number = tok[1]
        elif tok[0] == "sheets":
            b.sheets = [t.upper() for t in tok[1:]]
        elif tok[0] == "pending":
            b.pending = [t.upper() for t in tok[1:]]
        elif tok[0] == "note":
            m = re.fullmatch(rf"IC({DESIG})", tok[1])
            if not m:
                fail(where, "expected: note IC<designator> text")
            b.notes[m.group(1)] = body.split(None, 2)[2].strip()
        else:
            fail(where, f"unknown statement {tok[0]!r}")
    if not b.number or not b.sheets:
        fail(path.name, "needs a board and a sheets statement")
    return b


# ---------------------------------------------------------------- the model

class Pin:
    """One chip pin as wired on one sheet."""
    def __init__(self, sheet, chip, pin, where):
        self.sheet, self.chip, self.pin, self.where = sheet, chip, pin, where

    def name(self):
        return f"IC{self.chip}_pin{self.pin}" if isinstance(self.pin, int) else f"IC{self.chip}_{self.pin}"


class PartPin:
    """One pin of a resistor, capacitor or switch."""
    def __init__(self, sheet, ref, pin, where):
        self.sheet, self.ref, self.pin, self.where = sheet, ref, pin, where
        self.kind = sheet.parts[ref][0]
        self.as_load = False      # an RC shaper's R, seen from the wire that feeds it

    def name(self):
        return self.ref if self.as_load else f"{self.ref}_{self.pin}"


class Shaper:
    """An RC-fed gate input: R from a driven wire to a node, C from the node
    to GND. It drives the node."""
    def __init__(self, sheet, r, c, where):
        self.sheet, self.r, self.c, self.where = sheet, r, c, where

    def name(self):
        return f"{self.r}_{self.c}"


class Net:
    def __init__(self, key, label):
        self.key = key
        self.label = label        # None for an unlabelled wire
        self.pins = []            # chip pins
        self.parts = []           # part pins
        self.pads = []            # BOARD / BOARD:<pad> / EXT:<part>
        self.refs = set()         # sheet letters drawn as (X)
        self.links = []           # interconnection pads drawn as [n]
        self.labels = {}          # sheet letter -> the label drawn there
        self.sheet_refs = {}      # sheet letter -> the (X) drawn on it
        self.comments = {}        # sheet letter -> comment
        self.sheets = []          # sheets that list it, in board order
        self.drivers = []
        self.loads = []
        self.analog = False       # timing pins and parts only: no wire
        self.wired = False        # several three-state drivers: a wired AND
        self.bidir = False        # joins bidirectional pins (a RAM's data, a bus driver's bus side)
        self.name = None
        self.bus = None           # (bus label, bit)

    def where(self):
        for e in self.pins + self.parts:
            return e.where
        return str(self.key)


class Model:
    def __init__(self, board, sheets, cells, one_net_pads=False):
        self.board, self.sheets, self.cells = board, sheets, cells
        self.one_net_pads = one_net_pads
        self.chiptype = {}        # number -> (type, where)
        self.nets = OrderedDict()
        self.buses = OrderedDict()  # label -> (members, sheet, comment[, name])
        self.member = {}          # member label -> (bus, bit)
        self.linknet = {}         # interconnection [n] -> net
        self.inst = OrderedDict()  # (sheet, item, letter) -> instance dict
        self.special = []         # (sheet, label, chip pins, part pins, comment)
        self.at = {}              # (sheet, chip or ref, pin) -> net, or "VCC" / "GND"
        self.used = set()         # (sheet, ref) of the parts the model takes up
        self.shapers = []
        self.timing = {}          # (sheet, chip, letter) -> [(name, value)]

    # -- the cell and port a chip pin is wired to; port None for a timing pin
    def port_of(self, sheet, chip, pin, where):
        kind, params, _, _ = sheet.chips[chip]
        if isinstance(pin, str):
            if kind not in UNNUMBERED:
                fail(where, f"IC{chip}.{pin}: a {kind} is wired by pin number")
            cell, names = UNNUMBERED[kind]
            if pin not in names:
                fail(where, f"IC{chip}.{pin}: a {kind} section without pin numbers has {sorted(names)}")
            letter, port = "", names[pin]
        else:
            cell = f"ttl_{kind}"
            if cell not in self.cells:
                fail(where, f"IC{chip}: no cell {cell} in ttl_cells.v")
            letter, port = "", f"p{pin}"
            if kind in SECTIONS:
                found = [i for i, sec in enumerate(SECTIONS[kind]) if pin in sec]
                if not found:
                    fail(where, f"IC{chip}.{pin}: pin {pin} is on no section of a {kind}")
                letter = "abcdef"[found[0]]
            if pin in ANALOG.get(kind, ()):
                return cell, letter, None, "analog"
            if port not in dict(self.cells[cell]):
                fail(where, f"IC{chip}.{pin}: a {kind} has no signal pin {pin}")
        direction = dict(self.cells[cell])[port]
        return cell, letter, port, direction

    def build(self):
        for s in self.sheets:
            for num, (kind, _, _, _) in s.chips.items():
                if num in self.chiptype and self.chiptype[num][0] != kind:
                    fail(s.path.name, f"IC{num} is a {kind} here and a {self.chiptype[num][0]} on "
                                      f"{self.chiptype[num][1]}")
                self.chiptype.setdefault(num, (kind, s.path.name))
            for label, (members, comment, where) in s.buses.items():
                if label in self.buses:
                    fail(where, f"bus {label} declared twice")
                self.buses[label] = (members, s, comment)
                for bit, m in enumerate(members):
                    if m in self.member:
                        fail(where, f"{m} is in two buses")
                    self.member[m] = (label, bit)
        for s in self.sheets:
            for where, label, tokens, comment in s.nets:
                self.add_net(s, where, label, tokens, comment)
        for s in self.sheets:
            for label in s.buses:
                for m in self.buses[label][0]:
                    if m not in self.nets:
                        fail(s.path.name, f"bus {label}: no net {m}")
        seen = {}
        for (s, ref, pin) in list(self.at):
            if ref in s.chips:
                if (ref, pin) in seen and seen[(ref, pin)] is not s:
                    fail(s.path.name, f"IC{ref}.{pin} is wired on sheet {seen[(ref, pin)].letter} too")
                seen[(ref, pin)] = s
        for s, label, pins, parts, _ in self.special:
            for p in pins:
                if (p.chip, p.pin) in seen and seen[(p.chip, p.pin)] is not s:
                    fail(p.where, f"IC{p.chip}.{p.pin} is wired on sheet {seen[(p.chip, p.pin)].letter} too")
                seen[(p.chip, p.pin)] = s
        owner = {}
        for net in self.nets.values():
            for pad in net.pads:
                if pad.startswith("BOARD:") and self.one_net_pads:
                    if owner.get(pad, net) is not net:
                        fail(net.where(), f"pad {pad[6:]} is on two nets ({owner[pad].label or '-'} and "
                                          f"{net.label or '-'}): give them one label")
                    owner[pad] = net
        for net in self.nets.values():
            self.classify(net)
        self.find_shapers()
        self.find_timing()
        for s in self.sheets:
            for ref, (kind, _, _, _, where) in s.parts.items():
                if (s, ref) not in self.used:
                    fail(where, f"{ref} is not part of a timing network, an RC shaper or a switch")
        for net in self.nets.values():
            if not net.analog:
                self.check_driver(net)
        self.check_refs()
        for net in self.nets.values():
            if not net.analog:
                self.name_net(net)
        self.name_buses()
        names = {}
        for net in self.nets.values():
            if net.bus or net.analog:
                continue
            if net.name in names:
                fail(net.where(), f"two wires named {net.name} ({names[net.name]} and {net.key})")
            names[net.name] = net.key
        self.wire_instances()

    def add_net(self, s, where, label, tokens, comment):
        if label in SPECIAL:
            pins, parts = [], []
            for t in tokens:
                e = self.end(s, t, where)
                if e is None:
                    fail(where, f"{label} joins pins only, not {t!r}")
                (parts if isinstance(e, PartPin) else pins).append(e)
            for e in pins + parts:
                key = (s, e.ref if isinstance(e, PartPin) else e.chip, e.pin)
                if label in ("VCC", "GND"):
                    self.at[key] = label
            if label not in ("VCC", "GND") and parts:
                fail(where, f"{label} joins chip pins only")
            self.special.append((s, label, pins, parts, comment))
            return
        links = [m.group(1) for m in (re.fullmatch(LINK, t) for t in tokens) if m]
        if label == "-":
            key, lab = (s.letter, where), None
        else:
            if not re.fullmatch(r"[A-Za-z0-9_]+'*", label):
                fail(where, f"bad label {label!r}")
            key, lab = label, label
        if links:
            # joined across sheets by its interconnection pads, not by its label
            known = {id(self.linknet[n]): self.linknet[n] for n in links if n in self.linknet}
            if len(known) > 1:
                fail(where, f"pads {' '.join(links)} belong to different nets")
            net = next(iter(known.values()), None)
            if net is None:
                key = ("link", links[0])
                net = self.nets[key] = Net(key, lab)
            for n in links:
                if n not in net.links:
                    net.links.append(n)
                self.linknet[n] = net
            if net.label is None:
                net.label = lab
        else:
            net = self.nets.get(key)
            if net is None:
                net = self.nets[key] = Net(key, lab)
            elif net.links:
                fail(where, f"net {label} is joined by its pads [n] on another sheet; list them here too")
        if lab:
            net.labels[s.letter] = lab
        if s.letter in net.sheets:
            fail(where, f"net {label} listed twice on sheet {s.letter}")
        net.sheets.append(s.letter)
        if comment:
            net.comments[s.letter] = comment
        for t in tokens:
            e = self.end(s, t, where)
            if isinstance(e, Pin):
                net.pins.append(e)
                self.at[(s, e.chip, e.pin)] = net
            elif isinstance(e, PartPin):
                net.parts.append(e)
                self.at[(s, e.ref, e.pin)] = net
            elif re.fullmatch(r"BOARD(:\w+)?|EXT:\w+", t):
                net.pads.append(t)
            elif re.fullmatch(LINK, t):
                pass
            elif re.fullmatch(r"\([A-Z]\)", t):
                net.refs.add(t[1])
                net.sheet_refs.setdefault(s.letter, []).append(t[1])
            else:
                fail(where, f"cannot read {t!r}")
        if not net.pins and not net.parts and not net.pads:
            fail(where, "no pin on this line")

    def end(self, s, t, where):
        """The chip or part pin a token names, or None."""
        m = re.fullmatch(rf"(IC{DESIG}|[A-Z]+\d+)\.(\w+)", t)
        if not m:
            return None
        ref, pin = m.groups()
        if ref in s.parts:
            if pin not in PART_PINS[s.parts[ref][0]]:
                fail(where, f"{t}: a {s.parts[ref][0]} has pins {', '.join(PART_PINS[s.parts[ref][0]])}")
            return PartPin(s, ref, pin, where)
        m = re.fullmatch(rf"IC({DESIG})", ref)
        if not m:
            fail(where, f"{ref} is not declared on sheet {s.letter}")
        chip = m.group(1)
        if chip not in s.chips:
            fail(where, f"IC{chip} is not declared on sheet {s.letter}")
        return Pin(s, chip, int(pin) if pin.isdigit() else pin, where)

    def classify(self, net):
        # a wire that only joins pads passes a signal across the board
        logic = not net.pins and not net.parts
        for p in net.pins:
            _, _, _, direction = self.port_of(p.sheet, p.chip, p.pin, p.where)
            if direction == "output":
                net.drivers.append(p)
            elif direction == "inout":
                net.drivers.append(p)
                net.bidir = True
            elif direction == "input":
                net.loads.append(p)
            if direction != "analog":
                logic = True
        for p in net.parts:
            if p.kind == "SPDT":
                (net.drivers if p.pin == "C" else net.loads).append(p)
                self.used.add((p.sheet, p.ref))
                logic = True
        if not logic:
            if net.pads or net.label:
                fail(net.where(), f"net {net.label or '-'} joins timing pins and parts only: "
                                  "it can have no label and no pad")
            net.analog = True
        for p in net.pins:
            if self.port_of(p.sheet, p.chip, p.pin, p.where)[3] == "analog" and logic:
                fail(p.where, f"{p.name()} is a timing pin, on a wire with logic")
        if net.bidir:
            for d in net.drivers:
                cell, _, _, direction = self.port_of(d.sheet, d.chip, d.pin, d.where)
                if direction == "output" and cell not in TRISTATE:
                    fail(net.where(), f"net {net.label or '-'}: {d.name()} drives a bidirectional wire "
                                      "and is not three-state")
            # it may leave the board through pads or end in an unmodelled part
            # (Monza's CPU board: the data buses go out on its connectors), but
            # not go to another sheet
            if len(net.sheets) > 1 or net.refs or net.links:
                fail(net.where(), f"net {net.label or '-'}: a bidirectional wire stays on its sheet")
            if net.pads and not net.label:
                fail(net.where(), "a bidirectional wire with a pad needs a label")
        elif len(net.drivers) > 1:
            if all(isinstance(d, Pin) and self.port_of(d.sheet, d.chip, d.pin, d.where)[0] in TRISTATE
                   for d in net.drivers) or \
               all(isinstance(d, Pin) and self.port_of(d.sheet, d.chip, d.pin, d.where)[0] in OPENCOL
                   for d in net.drivers):
                net.wired = True
            else:
                fail(net.where(), f"net {net.label or '-'} has {len(net.drivers)} drivers: "
                                  + ", ".join(d.name() for d in net.drivers))

    def check_driver(self, net):
        if not net.drivers and not net.pads and not (net.refs - set(self.board.sheets)) and \
           not (net.links and self.board.pending):
            fail(net.where(), f"net {net.label or '-'} has no driver")

    def other(self, p):
        """The net (or VCC / GND) on the other pin of a two-pin part."""
        a, b = PART_PINS[p.kind][:2]
        return self.at.get((p.sheet, p.ref, b if p.pin == a else a))

    def find_shapers(self):
        """R from a driven wire to a node with C to GND and logic loads."""
        for net in list(self.nets.values()):
            if net.analog or net.drivers or not net.loads:
                continue
            rs = [p for p in net.parts if p.kind == "R"]
            cs = [p for p in net.parts if p.kind == "C"]
            if not rs and not cs:
                continue
            if len(rs) != 1 or len(cs) != 1 or len(net.parts) != 2:
                fail(net.where(), "a node behind an R/C takes one R from a driven wire and one C to GND")
            r, c = rs[0], cs[0]
            src = self.other(r)
            if self.other(c) != "GND" or not isinstance(src, Net) or not src.drivers:
                fail(r.where, f"{r.ref}/{c.ref}: R must come from a driven wire and C go to GND")
            sh = Shaper(net.pins[0].sheet if net.pins else r.sheet, r.ref, c.ref, r.where)
            net.drivers.append(sh)
            feed = next(p for p in src.parts if p.ref == r.ref)
            feed.as_load = True
            src.loads.append(feed)
            self.used.update({(r.sheet, r.ref), (c.sheet, c.ref)})
            self.shapers.append((sh, src, net))
        for net in self.nets.values():
            if not net.analog:
                for p in net.parts:
                    if p.kind in ("R", "C") and (p.sheet, p.ref) not in self.used:
                        fail(p.where, f"{p.ref} is on a logic wire but is not an RC shaper "
                                      "(a pull-up or an edge capacitor stays in the comment)")

    def value_of(self, s, ref):
        return s.parts[ref][1]

    def parts_between(self, s, a, b, kind):
        """Parts of a kind with one pin on a and the other on b."""
        out = []
        for ref, (k, _, _, _, _) in s.parts.items():
            if k != kind:
                continue
            ends = [self.at.get((s, ref, "1")), self.at.get((s, ref, "2"))]
            if (ends[0] is a and ends[1] is b) or (ends[0] is b and ends[1] is a) or \
               (ends == [a, b] or ends == [b, a]):
                out.append(ref)
        return out

    def series(self, s, start, end, where):
        """Resistance of a chain of resistors from net start to end (VCC)."""
        total, net, seen = 0.0, start, set()
        while net != end:
            rs = [ref for ref, (k, _, _, _, _) in s.parts.items() if k == "R" and ref not in seen and
                  net in (self.at.get((s, ref, "1")), self.at.get((s, ref, "2")))]
            rs = [r for r in rs if (s, r) not in self.used or r in seen]
            if len(rs) != 1:
                fail(where, "cannot follow the resistor chain to Vcc")
            ref = rs[0]
            seen.add(ref)
            self.used.add((s, ref))
            total += self.value_of(s, ref)
            a, b = self.at.get((s, ref, "1")), self.at.get((s, ref, "2"))
            net = b if a == net else a
        return total

    def find_timing(self):
        for s in self.sheets:
            for num, (kind, _, _, _) in s.chips.items():
                if kind == "74123":
                    for i, (cx, rcx) in enumerate([(14, 15), (6, 7)]):
                        n_c, n_rc = self.at.get((s, num, cx)), self.at.get((s, num, rcx))
                        if n_c is None and n_rc is None:
                            continue
                        where = f"{s.path.name}: IC{num}"
                        c = self.parts_between(s, n_c, n_rc, "C")
                        r = self.parts_between(s, n_rc, "VCC", "R")
                        if len(c) != 1 or len(r) != 1:
                            fail(where, f"pins {cx}/{rcx} need one C between them and one R to Vcc")
                        self.used.update({(s, c[0]), (s, r[0])})
                        self.timing[(s.letter, num, "ab"[i])] = [
                            (f"R{i + 1}", self.value_of(s, r[0])), (f"C{i + 1}", self.value_of(s, c[0]))]
                elif kind == "555":
                    where = f"{s.path.name}: IC{num}"
                    n7, n6, n2, n5 = (self.at.get((s, num, p)) for p in (7, 6, 2, 5))
                    if n6 is None or n6 is not n2 or n7 is None:
                        fail(where, "pins 6 and 2 must be one node, and pin 7 drawn")
                    c = self.parts_between(s, n6, "GND", "C")
                    rb = self.parts_between(s, n7, n6, "R")
                    if len(c) != 1 or len(rb) != 1:
                        fail(where, "needs one C from 6 to GND and one R from 7 to 6")
                    self.used.update({(s, c[0]), (s, rb[0])})
                    ra = self.series(s, n7, "VCC", where)
                    if isinstance(n5, Net):
                        self.used.update((s, r) for r in self.parts_between(s, n5, "GND", "C"))
                    self.timing[(s.letter, num, "")] = [("RA", ra), ("RB", self.value_of(s, rb[0])),
                                                        ("C", self.value_of(s, c[0]))]

    def check_refs(self):
        present = {s.letter for s in self.sheets}
        for net in self.nets.values():
            for r in sorted(net.refs & present):
                if r not in net.sheets:
                    fail(net.where(), f"net {net.label} is drawn going to ({r}), but sheet {r} does not list it")

    def shared(self, net):
        """A three-state wire that leaves the board and has loads on it: it is
        driven from off the board too (a data bus), so it is an inout port.
        So is a bidirectional wire with a pad or an unmodelled part."""
        if net.bidir:
            return bool(net.pads)
        return any(p.startswith("BOARD") for p in net.pads) and bool(net.drivers) and bool(net.loads) and all(
            isinstance(d, Pin) and self.port_of(d.sheet, d.chip, d.pin, d.where)[0] in TRISTATE
            for d in net.drivers)

    def leaves_sheet(self, net):
        absent = net.refs - {s.letter for s in self.sheets}
        return bool(net.pads) or bool(absent) or len(net.sheets) > 1 or bool(net.links)

    def name_net(self, net):
        if net.label in self.member:
            return  # named with its bus
        label = net.label
        if net.drivers and getattr(net.drivers[0], "sheet", None) and net.drivers[0].sheet.letter in net.labels:
            label = net.labels[net.drivers[0].sheet.letter]   # as drawn on the driver's sheet
        label = label.rstrip("'") if label else None
        where = net.where()
        # an interconnection pad names a wire as a board pad does: [18] is L18
        pads = [p.split(":", 1)[1] for p in net.pads if ":" in p] + \
               [f"L{n.rstrip(chr(39))}" for n in net.links]
        if net.bidir and pads:
            net.name = f"{pads[0]}_{label}"     # a data bus at its first pad: A9_DB0
        elif net.bidir:
            net.name = "_".join(p.name() for p in net.pins) + (f"_{label}" if label else "")
        elif net.wired:
            if not label:
                fail(where, "a wired AND needs a label")
            # named by its loads; by its pad when it has none (Monza's coin meters)
            net.name = ("_".join(l.name() for l in net.loads) or (pads[0] if pads else "")) + f"_{label}"
            if net.name.startswith("_"):
                fail(where, "a wired AND with no loads needs a pad")
        elif net.drivers and isinstance(net.drivers[0], Shaper):
            net.name = f"{net.drivers[0].name()}_" + "_".join(l.name() for l in net.loads)
        elif net.drivers:
            d = net.drivers[0].name()
            if len(net.loads) == 1 and not self.leaves_sheet(net):
                net.name = f"{d}_{net.loads[0].name()}"
            elif label:
                net.name = f"{d}_{label}"
            elif pads and (not net.loads or net.links):
                net.name = f"{d}_{pads[0]}"
            elif not self.leaves_sheet(net):
                net.name = d        # several ends on one sheet, no drawn label
            else:
                fail(where, f"the wire from {d} leaves the sheet: give it its drawn label")
        else:
            if label:
                net.name = f"{pads[0]}_{label}" if pads else label
                if not pads and label[0].isdigit():
                    # from a sheet of this board not yet transcribed: 1ST_1A from (K) is K_1ST_1A
                    absent = sorted(net.refs - {s.letter for s in self.sheets})
                    if not absent:
                        fail(where, f"net {label}: a wire name cannot start with a digit")
                    net.name = f"{absent[0]}_{label}"
            elif pads and len(net.loads) == 1:
                net.name = f"{pads[0]}_{net.loads[0].name()}"
            else:
                fail(where, "an input from outside with several loads needs a label")

    def name_buses(self):
        for label, (members, s, _) in self.buses.items():
            pins, chip = [], None
            for bit, m in enumerate(members):
                net = self.nets[m]
                net.bus = (label, bit)
                if len(net.drivers) != 1 or not isinstance(net.drivers[0], Pin) or \
                   not isinstance(net.drivers[0].pin, int):
                    fail(s.path.name, f"bus {label}: {m} needs one numbered driver pin")
                d = net.drivers[0]
                if chip not in (None, d.chip):
                    fail(s.path.name, f"bus {label}: driven by more than one IC")
                chip = d.chip
                pins.append(str(d.pin))
            name = f"IC{chip}_pin{'_'.join(pins)}_{label}"
            for bit, m in enumerate(members):
                self.nets[m].name = name
            self.buses[label] = (members, s, self.buses[label][2], name)

    def expr(self, net):
        if net.bus:
            return f"{net.name}[{net.bus[1]}]"
        return net.name

    def instance(self, key, cell, name, sheet):
        inst = self.inst.get(key)
        if inst is None:
            inst = self.inst[key] = {"cell": cell, "conn": {}, "sheet": sheet, "name": name, "params": []}
        return inst

    def connect(self, p, expr):
        cell, letter, port, _ = self.port_of(p.sheet, p.chip, p.pin, p.where)
        inst = self.instance((p.sheet.letter, ("chip", p.chip), letter), cell, inst_name(p.chip, letter), p.sheet)
        if port is None:
            return
        if port in inst["conn"]:
            fail(p.where, f"IC{p.chip}.{p.pin} is wired twice")
        inst["conn"][port] = expr

    def connect_part(self, p, expr):
        port = {"C": "c", "1": "p1", "2": "p2"}[p.pin]
        inst = self.instance((p.sheet.letter, ("part", p.ref), ""), "part_spdt", p.ref.lower(), p.sheet)
        inst["conn"][port] = expr
        inst["conn"]["sel"] = p.ref

    def wire_instances(self):
        for net in self.nets.values():
            for p in net.pins:
                self.connect(p, None if net.analog else self.expr(net))
            for p in net.parts:
                if p.kind == "SPDT":
                    self.connect_part(p, self.expr(net))
        for s, label, pins, parts, _ in self.special:
            for p in parts:
                if p.kind == "SPDT":
                    self.connect_part(p, label)
            for p in pins:
                _, _, port, direction = self.port_of(s, p.chip, p.pin, p.where)
                if label in ("VCC", "GND"):
                    self.connect(p, None if port is None else label)
                elif label == "OPEN":
                    if direction != "input":
                        fail(p.where, f"{p.name()} is an output: use NC, not OPEN")
                    self.connect(p, None)
                else:
                    if direction != "output":
                        fail(p.where, f"{p.name()} is an input: use OPEN, not NC")
                    self.connect(p, f"{p.name()}_NC")
        for (sh, src, node) in self.shapers:
            s = sh.sheet
            inst = self.instance((s.letter, ("part", sh.r), ""), "ttl_rc", sh.r.lower(), s)
            inst["params"] = [("R", s.parts[sh.r][1]), ("C", s.parts[sh.c][1])]
            inst["conn"] = {"a": self.expr(src), "tb": TIMEBASE, "y": self.expr(node)}
        for key, inst in self.inst.items():
            if inst["cell"] in TIMED:
                inst["conn"]["tb"] = TIMEBASE
                inst["params"] = self.timing.get((key[0], key[1][1], key[2]), [])

    def timed(self, s):
        return any(i["sheet"] is s and (i["cell"] in TIMED or i["cell"] == "ttl_rc") for i in self.inst.values())

    def switches(self, s):
        return [(ref, s.parts[ref][2]) for ref, v in s.parts.items() if v[0] == "SPDT"]


# ---------------------------------------------------------------- writing

def wrap(head, items, indent, width=100):
    """head(item, item, ...); wrapped under the first item."""
    out, line = [], head
    for i, item in enumerate(items):
        piece = item + (", " if i < len(items) - 1 else ");")
        if len(line) + len(piece.rstrip()) > width and line.strip() != head.strip():
            out.append(line.rstrip())
            line = " " * indent
        line += piece
    out.append(line.rstrip())
    return out


def real(v):
    text = f"{float(v):.6g}"
    return text if any(c in text for c in ".e") else text + ".0"


def sheet_ports(model, s):
    """[(direction, width, name, comment)] of one sheet, inputs first."""
    ports, seen = [], set()
    if model.timed(s):
        ports.append(("input", "", TIMEBASE, "simulation time base, 7 MHz: the timing of the R/C parts"))
    for ref, notes in model.switches(s):
        ports.append(("input", "", ref, f"position of the switch {ref}, 0 or 1"))
    for net in model.nets.values():
        if net.analog or s.letter not in net.sheets or not model.leaves_sheet(net):
            continue
        name = net.name
        if name in seen:
            continue
        if net.bus:
            members, bs, bcomment, _ = model.buses[net.bus[0]]
            nets = [model.nets[m] for m in members]
            out = any(n.drivers and n.drivers[0].sheet is s for n in nets)
            comment = bcomment if bs is s else next((n.comments[s.letter] for n in nets
                                                     if s.letter in n.comments), "")
            width = f"[{len(members) - 1}:0]"
        else:
            nets = [net]
            out = bool(net.drivers) and net.drivers[0].sheet is s
            comment = net.comments.get(s.letter, "")
            width = ""
        links = "".join(f"[{l}]" for n in nets for l in n.links)
        if out:
            refs = [r for n in nets for r in n.sheet_refs.get(s.letter, [])]
            where = "".join(f"({r})" for r in dict.fromkeys(refs)) + links
        else:
            src = [n.drivers[0].sheet.letter for n in nets if n.drivers]
            where = f"from ({src[0]})" if src else links
        comment = "; ".join(c for c in (where, comment) if c)
        seen.add(name)
        d = ("inout" if model.shared(net) else "output") if out else "input"
        ports.append((d, width, name, comment))
    return [p for p in ports if p[0] == "input"] + [p for p in ports if p[0] == "output"] + \
        [p for p in ports if p[0] == "inout"]


def sheet_wires(model, s):
    wires, seen = [], set()
    for net in model.nets.values():
        if net.analog or s.letter not in net.sheets or model.leaves_sheet(net) or net.name in seen:
            continue
        seen.add(net.name)
        if net.bus:
            members, _, bcomment, _ = model.buses[net.bus[0]]
            wires.append((f"[{len(members) - 1}:0]", net.name, bcomment))
        else:
            wires.append(("wand" if net.wired else "", net.name, net.comments.get(s.letter, "")))
    for sp, label, pins, _, comment in model.special:
        if sp is s and label == "NC":
            for p in pins:
                wires.append(("", f"{p.name()}_NC", ""))
    return wires


def comment_lines(texts, indent="    "):
    return [f"{indent}// {t}".rstrip() for t in texts]


def generated_note(src):
    return [f"// Generated by scripts/netlist_gen.py from {src}.",
            "// Do not edit: change the netlist and run the script (docs/NET_NAMES.md)."]


def write_sheet(model, s, prefix="monacogp"):
    rel = s.path.relative_to(ROOT).as_posix()
    out = ["// SPDX-License-Identifier: GPL-3.0-or-later"] + generated_note(rel)
    out += comment_lines(s.header, "")
    out += ["`timescale 1ns/1ps", "`default_nettype none", "", f"module {prefix}_sheet_{s.letter.lower()}("]
    ports = sheet_ports(model, s)
    for i, (d, w, n, c) in enumerate(ports):
        text = f"{d:<6} wire {w:<5} {n}" + ("" if i == len(ports) - 1 else ",")
        out.append(f"    {text:<46} // {c}".rstrip() if c else f"    {text}")
    out += [");", "    supply1 VCC;", "    supply0 GND;", ""]
    for w, n, c in sheet_wires(model, s):
        text = f"wand       {n};" if w == "wand" else f"wire {w:<5} {n};"
        out.append(f"    {text:<46} // {c}".rstrip() if c else f"    {text}")
    for kind, item in s.items:
        if kind == "chip":
            _, cparams, notes, heading = s.chips[item]
        else:
            _, _, notes, heading, _ = s.parts[item]
            cparams = []
        insts = [i for k, i in model.inst.items() if k[0] == s.letter and k[1] == (kind, item)]
        if heading:
            out += ["", f"    // ---- {heading} ----"]
        if not insts:
            continue
        if notes and not heading:
            out.append("")
        out += comment_lines(notes)
        for inst in sorted(insts, key=lambda i: i["name"]):
            order = [p for p, _ in model.cells[inst["cell"]]]
            conn = [f".{p}({inst['conn'][p] or ''})" for p in order if p in inst["conn"]]
            params = list(cparams) + [(k, real(v)) for k, v in inst["params"]]
            par = " #(" + ", ".join(f".{k}({v})" for k, v in params) + ")" if params else ""
            head = f"    {inst['cell']:<9}{par} {inst['name']}("
            out += wrap(head, conn, len(head))
    out.append("endmodule")
    return out


def write_board(model, prefix="monacogp", sheet_prefix=None):
    """prefix names the board module; sheet_prefix (default: prefix) the sheet modules."""
    sheet_prefix = sheet_prefix or prefix
    b = model.board
    rel = b.path.relative_to(ROOT).as_posix()
    out = ["// SPDX-License-Identifier: GPL-3.0-or-later"] + generated_note(rel + " and its sheets")
    out += comment_lines(b.header, "")
    chips = sorted(((n, t) for n, (t, _) in model.chiptype.items()), key=lambda c: desig_key(c[0]))
    out.append(LIST[0])
    for n, t in chips:
        out.append(f"// {'IC' + str(n):<6} {t:<9} {b.notes.get(n, '')}".rstrip())
    out.append(LIST[1])
    out += [COUNT[0]] + count_block(chips) + [COUNT[1]]
    for n in b.notes:
        if n not in model.chiptype:
            raise NetlistError(f"{b.path.name}: note for IC{n}, which no sheet declares")
    out += ["`timescale 1ns/1ps", "`default_nettype none", "", f"module {prefix}_board_{b.number}("]

    def where(pads):
        def one(p):
            if p.startswith("EXT:"):
                return f"{p[4:]}, not modelled"
            return f"pad {p[6:]}" if ":" in p else "pad name unread"
        return ", ".join(dict.fromkeys(one(p) for p in pads))
    ports, wires = [], []
    if any(model.timed(s) for s in model.sheets):
        ports.append(("input", "", TIMEBASE, "simulation time base, 7 MHz"))
    for s in model.sheets:
        for ref, notes in model.switches(s):
            ports.append(("input", "", ref, f"position of the switch {ref}, 0 or 1"))
    for net in model.nets.values():
        if net.pads and not net.bus:
            d = ("inout" if model.shared(net) else "output") if net.drivers else "input"
            ports.append((d, "", net.name, where(net.pads)))
    for label, (members, _, _, name) in model.buses.items():
        pads = [(i, model.nets[m].pads) for i, m in enumerate(members) if model.nets[m].pads]
        if pads:
            text = ", ".join(f"[{i}] {where(p)}" for i, p in pads)
            ports.append(("output", f"[{len(members) - 1}:0]", name, text))
    seen = {p[2] for p in ports}
    for net in model.nets.values():
        if net.analog or net.name in seen or not (len(net.sheets) > 1 or (net.refs - set(b.sheets))
                                                   or net.links):
            continue
        seen.add(net.name)
        width = f"[{len(model.buses[net.bus[0]][0]) - 1}:0]" if net.bus else ""
        wires.append((width, net.name))
    ports = [p for p in ports if p[0] == "input"] + [p for p in ports if p[0] == "output"] + \
        [p for p in ports if p[0] == "inout"]
    for i, (d, w, n, c) in enumerate(ports):
        text = f"{d:<6} wire {w:<5} {n}" + ("" if i == len(ports) - 1 else ",")
        out.append(f"    {text:<46} // {c}".rstrip())
    out.append(");")
    for w, n in wires:
        text = f"wire {w:<5} {n};"
        out.append(f"    {text}")
    for s in model.sheets:
        names = [p[2] for p in sheet_ports(model, s)]
        width = max(len(n) for n in names)
        out += ["", f"    {sheet_prefix}_sheet_{s.letter.lower()} sheet_{s.letter.lower()}("]
        for i, n in enumerate(names):
            out.append(f"        .{n:<{width}} ({n})" + ("," if i < len(names) - 1 else ""))
        out.append("    );")
    out.append("endmodule")
    return out


def emit(path, lines, check, stale):
    """Keeps the line ending the file already has; a new file gets the platform's."""
    text = "\n".join(lines) + "\n"
    old = path.read_bytes().decode() if path.exists() else None
    if old is not None and old.replace("\r\n", "\n") == text:
        return
    if check:
        stale.append(path.relative_to(ROOT).as_posix())
        return
    eol = ("\r\n" if "\r\n" in old else "\n") if old is not None else os.linesep
    path.write_bytes(text.replace("\n", eol).encode())
    print(f"wrote {path.relative_to(ROOT).as_posix()}")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--check", action="store_true", help="write nothing; exit 1 when a file is stale")
    p.add_argument("--lint", nargs="+", type=Path, metavar="SHEET",
                   help="check sheet files on their own (as a board of one sheet), write nothing")
    args = p.parse_args()
    cells = read_cells()
    stale = []
    if args.lint:
        try:
            for path in args.lint:
                s = read_sheet(path.resolve())
                board = Board(path)
                board.number, board.sheets = "lint", [s.letter]
                project = project_of_sheet(path)
                model = Model(board, [s], cells, project.one_net_pads)
                model.build()
                write_sheet(model, s, project.module_prefix())
                print(f"PASS netlist_gen --lint: {path.name}")
        except NetlistError as e:
            sys.exit(f"netlist_gen: {e}")
        return
    try:
        for project in PROJECTS:
            for bpath in project_boards(project):
                board = read_board(bpath)
                sheets = [read_sheet(project.folder / "netlist" / f"{project.sheets}sheet_{x.lower()}.net")
                          for x in board.sheets]
                for x, s in zip(board.sheets, sheets):
                    if s.letter != x:
                        raise NetlistError(f"{s.path.name}: says sheet {s.letter}")
                model = Model(board, sheets, cells, project.one_net_pads)
                model.build()
                for s in sheets:
                    emit(project.folder / f"{project.prefix}_{project.sheets}sheet_{s.letter.lower()}.v",
                         write_sheet(model, s, project.module_prefix()), args.check, stale)
                emit(project.folder / f"{project.prefix}_board_{board.number}.v",
                     write_board(model, project.prefix, project.module_prefix()), args.check, stale)
    except NetlistError as e:
        sys.exit(f"netlist_gen: {e}")
    if stale:
        for f in stale:
            print(f"netlist_gen: {f} is stale; run scripts/netlist_gen.py")
        sys.exit(1)
    if args.check:
        print("PASS netlist_gen: generated Verilog matches the netlist files")


if __name__ == "__main__":
    main()
