#!/usr/bin/env python3
"""Find where a synthesizable Monza sheet first differs from its simulation
sheet, for debugging scripts/sync_gen.py and monza/sync/ttl_cells_sync.v.

Writes build/sync/diff_<x>.v: a module named like the sheet (monza_sheet_<x>)
that runs netlist_gen.py's sheet (renamed ..._A) and sync_gen.py's
simulation copy (renamed ..._S) on the same inputs, gives the simulation
sheet's outputs to the bench, and reports every chip output pin whose two
values (a floating pin read as high) differ for longer than HOLD ns, the first
LIMIT of them, with the time. Compile it with the sheet's bench, the simulation
cells and the synthesizable cells' file renamed (see --help for the command it
prints).
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOLD = 12
LIMIT = 25


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("sheet")
    args = p.parse_args()
    x = args.sheet
    out = ROOT / "build/sync"
    out.mkdir(parents=True, exist_ok=True)
    a = (ROOT / f"monza/board/monza_sheet_{x}.v").read_text()
    s = (ROOT / f"monza/sync/monza_sheet_{x}_sim.v").read_text()
    a = re.sub(rf"\bmodule monza_sheet_{x}\(", f"module monza_sheet_{x}_A(", a)
    s = re.sub(rf"\bmodule monza_sheet_{x}\(", f"module monza_sheet_{x}_S(", s)
    # the synthesizable cells, renamed so both libraries compile together
    cells = (ROOT / "monza/sync/ttl_cells_sync.v").read_text()
    names = re.findall(r"\bmodule\s+(\w+)\s*\(", cells)
    for n in names:
        cells = re.sub(rf"\b{n}\b", f"{n}_S", cells)
        s = re.sub(rf"\b{n}\b", f"{n}_S", s)
    (out / f"cells_S.v").write_text(cells)
    (out / f"monza_sheet_{x}_A.v").write_text(a)
    (out / f"monza_sheet_{x}_S.v").write_text(s)
    head = re.search(rf"module monza_sheet_{x}_S\((.*?)\);", s, re.S).group(1)
    ports = re.findall(r"(input|output|inout)\s+wire\s*(\[[^\]]*\])?\s*(\w+)", head)
    # every one-bit net the simulation sheet declares, compared by name
    body_a = a[a.index(");", a.index(f"module monza_sheet_{x}_A(")):]
    nets = re.findall(r"^\s*wire\s+(\w+)\s*;", body_a, re.M)
    s_names = set(re.findall(r"\bwire\s+(?:\[[^\]]*\]\s*)?(\w+)", s))
    pins = [n for n in nets if n in s_names]
    lines = ["`timescale 1ns/1ps", f"module monza_sheet_{x}("]
    lines.append(",\n".join(f"    {d} wire {w or ''} {n}" for d, w, n in ports))
    lines += [");"]
    conn = ", ".join(f".{n}({n})" for d, w, n in ports if d != "output")
    outs = [(w, n) for d, w, n in ports if d == "output"]
    for w, n in outs:
        lines.append(f"    wire {w or ''} {n}_S;")
    lines.append(f"    monza_sheet_{x}_A A({conn}{', ' if conn else ''}"
                 + ", ".join(f".{n}({n})" for w, n in outs) + ");")
    lines.append(f"    monza_sheet_{x}_S S({conn}{', ' if conn else ''}"
                 + ", ".join(f".{n}({n}_S)" for w, n in outs) + ");")
    lines += ["    integer reported = 0;",
              "    function h(input v); h = (v === 1'bz) ? 1'b1 : v; endfunction"]
    for i, net in enumerate(pins):
        lines += [f"    realtime t{i} = 0; reg d{i} = 0;",
                  f"    always @(posedge S.clk) begin",
                  f"        if (h(A.{net}) !== h(S.{net})) begin",
                  f"            if (!d{i}) begin d{i} = 1; t{i} = $realtime; end",
                  f"            else if ($realtime - t{i} > {HOLD} && t{i} >= 0 && reported < {LIMIT}) begin",
                  f"                reported = reported + 1; t{i} = -1;",
                  f"                $display(\"DIFF t=%0t {net}: sim %b, sync %b\", $realtime,",
                  f"                         A.{net}, S.{net});",
                  f"                if (reported == {LIMIT}) $finish;",
                  "            end",
                  "        end else begin",
                  f"            d{i} = 0; t{i} = 0;",
                  "        end",
                  "    end"]
    lines.append("endmodule")
    (out / f"diff_{x}.v").write_text("\n".join(lines) + "\n")
    # the bench, with its looks inside the sheet sent to the simulation copy;
    # its defparams go to both copies
    tb = (ROOT / f"monza/tests/tb_board_{x}.v").read_text()
    tb = re.sub(r"^(\s*defparam\s+)dut\.(\S+)\s*=\s*([^;]+);",
                lambda m: f"{m.group(1)}dut.A.{m.group(2)} = {m.group(3)}; "
                          f"{m.group(1).strip()} dut.S.{m.group(2)} = {m.group(3)};", tb, flags=re.M)
    tb = re.sub(r"\bdut\.(?![AS]\.)(\w+)\.", r"dut.A.\1.", tb)
    (out / f"tb_board_{x}_diff.v").write_text(tb)
    print(f"iverilog -g2005 -Wno-timescale -DSIMULATION -s tb_board_{x} -o build/sync/diff_{x}.vvp "
          f"build/sync/tb_board_{x}_diff.v cores/monacogp/board/ttl_cells.v build/sync/cells_S.v "
          f"build/sync/monza_sheet_{x}_A.v build/sync/monza_sheet_{x}_S.v build/sync/diff_{x}.v")


if __name__ == "__main__":
    main()
