#!/usr/bin/env python3
"""Monza GP: which ROM file goes in which socket, and the ROM image the
synchronous core loads.

No Monza ROM file is matched to a socket by the drawings (the logic board
prints no IC numbers; see the traces' "not assigned" notes). SOCKETS below is
the working table: each row says how sure it is. "program" rows follow
monza/docs/CPU_PROGRAM_SOUND.md; "role" rows follow a role the netlist
names; "guess" rows are a first guess by function, with MAME's monzagp.cpp
roles as a comparison only, to be checked against the picture.

The image is the sockets in table order, 1024 bytes for a 2708 and 256 for a
PROM; an empty socket is 0xFF (an open bus reads high). scripts/sync_gen.py
reads OFFSETS to give each ROM instance its place in the image.

Usage: monza_roms.py [--zip monzagp.zip] [--set 1|2] [--out build/monza]
writes monza_roms.bin (for the MRA and the download) and monza_roms.hex
(for $readmemh, the benches' +ROM). Never commit either file.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import argparse
import sys
import zipfile
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# (instance in monza/sync/monza_board_<b>_sync.v, size, file or None, how sure)
SOCKETS = [
    ("cpu_icrom0", 1024, "12.6a", "program: 000-3FF"),
    ("cpu_icrom1", 1024, "13.7a", "program: 400-7FF"),
    ("cpu_icrom2", 1024, "14.8a", "program: 800-BFF"),
    ("cpu_icrom3", 1024, "15.9a", "program: C00-FFF"),
    ("cpu_icrom_v1", 1024, None, "guess: empty (74LS138 Y4 also selects RAM-V1/V2, U12)"),
    ("cpu_icrom_v2", 1024, "monzagpa/m10.7d", "guess: character generator. Set 2's file (MAME: dumped from an original PCB): it differs from set 1's 10.7d only in rows 10-14 of 64 characters, the title logo's pieces: OLYMPIA here, as in the recording, MONZA G.P. in set 1. Both are good; the garbled logo came from the CPU reading DB0 as 1 (monza_system_gen.py CPU_UNC_LV_D0)"),
    ("cpu_icrom_v3", 1024, "monzagpa/m11.8d", "guess: character generator. Set 2's file; differs from set 1's 11.8d in 7 bytes, rows 10-14 of 2 characters"),
    ("cpu_icrom_v4", 1024, None, "guess: empty"),
    ("road_icroad_2708_1", 1024, "5.9f", "guess: road graphics"),
    ("road_icroad_2708_2", 1024, "4.10f", "guess: road graphics"),
    ("road_icroad_2708_3", 1024, "3.12f", "guess: road graphics"),
    ("road_icroad_2708_4", 1024, "2.13f", "guess: road graphics"),
    ("road_icroad_2708_5", 1024, "1.9c", "role: the netlist's map ROM"),
    ("road_icroad_s287_1", 256, "74s287.2", "role: the netlist's tile-code PROM; file by guess"),
    ("road_icroad_s287_2", 256, "63s140.5", "guess: road colour PROM. With the tile code in order on A2..A5 (sync_gen.py PINSWAP) and low = colour on, it gives yellow sand, green trees and verge, a dark road, as in the recording; MAME's comparison driver uses it as the road palette. 63s140.1 and 74s287.7 here give pink or white roads"),
    ("mc_icmc_2708_a", 1024, "8.1f", "by contents: ROM-A shows the four pictures of the spinning car, and 8.1f holds four cars (MY_CAR_TRACE U7)"),
    ("mc_icmc_2708_b", 1024, "7.3f", "guess: car graphics"),
    ("mc_icmc_2708_c", 1024, "6.4f", "by contents: ROM-C gives the headlight edges, and 6.4f holds them: two lamps, a widening wedge, a round far end"),
    ("mc_icmc_287", 256, "63s140.4", "guess by contents: my car's colour PROM. The car is see-through where O3 and O4 (red and blue) are both off (MC-7411-3); this PROM is F in its first quarter and on pixel 3. As drawn it gives a red car, as in the recording. 63s140.1 here makes the whole screen blue: a disabled pixel mux reads as pixel 3, which is 7 (blue on) in every group"),
    ("oc_icoc_2708", 1024, "9.10j", "guess: other cars' graphics"),
    ("oc_icoc_6300_1", 256, "63s140.6", "guess: other cars' picture PROM; all F (no car) when A7 = /FLAG is high, never F when it is low"),
    ("oc_icoc_6300_2", 256, "74s287.7", "guess by contents: other cars' colour PROM. All F (no colour) when A7 = [53] is low (dark, outside the headlights); with A7 high and A2 (OC-6300-1 O1, the slot's empty flag) low, pixels 0 and 3 are F and pixels 1, 2 are coloured by OC-74174 bits; A2 = 1 is all F. As drawn the cars are blue, green and cyan, as in the recording. 63s140.4 here covered the screen in cyan and blue bands"),
    ("vt_icvt_74s287", 256, "63s140.3", "guess: test/collision PROM"),
]
UNUSED = ["63s140.1"]   # as my car's colour PROM it paints the screen blue (pixel 3 = 7 everywhere); board position not known

# Bytes changed on purpose: (instance, first byte, CRC32 of the bytes as dumped, used instead, why).
# --no-patch builds the image with the bytes as dumped.
PATCHES = [
    ("road_icroad_s287_1", 0x08, 0xc61ff87a, "060806080602",
     "STAND-IN, a suspected bad dump or bad chip: map code 0, right half of the road. The bytes used are "
     "the left half's; the dumped ones have extra 1 bits and draw brick blocks beside the rough "
     "road that the recording does not have. Needs a second 74s287.2 to confirm (set 2's 6300.2 is a copy of "
     "6300.6, so it is no second dump)"),
]

# Set 1 (title logo MONZA G.P.) has its own two character ROMs; SOCKETS names set 2's (OLYMPIA).
SET1 = {"monzagpa/m10.7d": "10.7d", "monzagpa/m11.8d": "11.8d"}

OFFSETS = {}
_o = 0
for _inst, _size, _f, _why in SOCKETS:
    OFFSETS[_inst] = _o
    _o += _size
IMAGE_SIZE = _o


def build(zpath, patch=True, romset=2):
    z = zipfile.ZipFile(zpath)
    names = {n if "/" in n else Path(n).name: n for n in z.namelist()}   # set 2 files keep their folder
    img = bytearray()
    for inst, size, f, why in SOCKETS:
        if f is None:
            img += b"\xff" * size
            continue
        f = SET1.get(f, f) if romset == 1 else f
        d = z.read(names[f])
        if len(d) != size:
            sys.exit(f"monza_roms: {f} is {len(d)} bytes, socket {inst} takes {size}")
        img += d
    for inst, first, old, new, why in PATCHES if patch else []:
        o = OFFSETS[inst] + first
        new = bytes.fromhex(new)
        if zlib.crc32(img[o:o + len(new)]) != old:
            sys.exit(f"monza_roms: {inst} +{first:02X} is not the known dump: patch not made")
        img[o:o + len(new)] = new
    return bytes(img)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--zip", default=str(ROOT / "build/roms/monzagp.zip"))
    p.add_argument("--out", default=str(ROOT / "build/monza"))
    p.add_argument("--set", type=int, choices=(1, 2), default=2, dest="romset", help="1: MONZA G.P. logo, 2: OLYMPIA logo")
    p.add_argument("--no-patch", action="store_true", help="leave the PATCHES bytes as dumped")
    a = p.parse_args()
    img = build(a.zip, not a.no_patch, a.romset)
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "monza_roms.bin").write_bytes(img)
    (out / "monza_roms.hex").write_text("".join(f"{b:02x}\n" for b in img))
    print(f"monza_roms: {len(img)} bytes in {out}")
    for inst, size, f, why in SOCKETS:
        print(f"  {OFFSETS[inst]:5d} {inst:20s} {f or '(empty)':9s} {why}")
    for inst, first, old, new, why in PATCHES:
        print(f"  {'NOT patched' if a.no_patch else 'patched'}: {inst} +{first:02X} -> {new}: {why}")


if __name__ == "__main__":
    main()
