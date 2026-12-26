#!/usr/bin/env python3
"""Check Monza GP's board transcription (monza/board).

The generated Verilog and the chip lists against the netlist files, a strict
compile of each board, then each sheet beside the behavioural reference in its
bench (monza/tests), which is written from the sheet's trace. Needs Icarus
Verilog (iverilog and vvp in PATH, or named by IVERILOG and VVP). No ROM is
needed: the benches read a generated pseudo-random image.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import os
import random
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SYNTHETIC_SEED = 0x4d4f4e41
SIM_TIMEOUT = 3600   # seconds per simulation

# Sheet VT (Video & Test): colour drives, attribute RAM, test latches.
# Sheet ROAD: counters, map and tile ROMs, pixel path, colour PROM, decoder.
# Sheet MC (My Car): position registers, ROMs, pixel path, colour, headlights.
# Sheet OC (Other Car): registers, FLAG, counter, PROMs, adders, oscillators.
# DISP, the display board: score RAM and LED scan.
# The CPU & I/O board: a program on the 8035 through the I/O map, then the
# video side (screen and character memories, decoder, video latch and gates).
SHEETS = ["vt", "road", "mc", "oc", "disp", "cpu"]


def write_synthetic(path):
    """Deterministic pseudo-random 8,800-byte image. NOT original ROM data."""
    rng = random.Random(SYNTHETIC_SEED)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(f"{rng.randrange(256):02x}\n" for _ in range(8800)))


def run(cmds):
    """Run commands one after another; (all succeeded, their output)."""
    out = ""
    for cmd in cmds:
        r = subprocess.run([str(c) for c in cmd], cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           text=True, timeout=SIM_TIMEOUT)
        out += r.stdout
        if r.returncode:
            return False, out
    return True, out


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--jobs", type=int, default=min(6, os.cpu_count() or 1), help="checks run side by side")
    args = p.parse_args()
    if args.jobs < 1:
        p.error("--jobs must be positive")
    iv, vvp = os.environ.get("IVERILOG", "iverilog"), os.environ.get("VVP", "vvp")
    for exe in (iv, vvp):
        if shutil.which(exe) is None:
            p.error(f"executable unavailable: {exe}")
    build = ROOT / "build/tests"
    build.mkdir(parents=True, exist_ok=True)
    rom = ROOT / "build/synthetic/proms.hex"
    write_synthetic(rom)
    board = ROOT / "monza/board"
    cells = ROOT / "cores/monacogp/board/ttl_cells.v"
    big = [board / "monza_cells.v", ROOT / "monza/hdl/monza_dp8350.v", ROOT / "monza/mister/rtl/t48/t48_core.v"]
    # the T48 core and the DP8350 model carry no timescale
    strict = [iv, "-g2005", "-Wall", "-Wno-portbind", "-Wno-timescale"]
    jobs = [[[sys.executable, ROOT / "scripts" / s, "--check"]] for s in ("netlist_gen.py", "ic_count.py", "sync_gen.py")]
    for top in sorted(board.glob("monza_board_*.v")):
        jobs.append([strict + ["-s", top.stem, "-o", build / (top.stem + ".vvp"), top, cells] + big
                     + sorted(board.glob("monza_sheet_*.v"))])
    for x in SHEETS:
        exe = build / f"tb_{x}.vvp"
        jobs.append([strict + ["-s", f"tb_board_{x}", "-o", exe, ROOT / f"monza/tests/tb_board_{x}.v", cells]
                     + (big if x == "cpu" else []) + [board / f"monza_sheet_{x}.v"],
                     [vvp, "-n", exe, f"+ROM={rom}"]])
    good = True
    with ThreadPoolExecutor(args.jobs) as pool:
        for ok, out in pool.map(run, jobs):
            print(out, end="", flush=True)
            good &= ok
    print("All checks passed." if good else "FAILED")
    return 0 if good else 1


if __name__ == "__main__":
    sys.exit(main())
