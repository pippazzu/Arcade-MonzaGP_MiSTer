#!/usr/bin/env python3
"""Check that MiSTer measures the picture again after a Refresh rate change.

Builds the whole shell, Arcade-MonzaGP.sv with sys/, in Verilator and changes
the rate in both directions at several moments of the picture, with and without
the scandoubler. Needs Verilator and g++; MSYS2's in C:/msys64/ucrt64 are found
by themselves. No ROM is needed. About a minute.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SHELL = ROOT / "monza/mister"
OUT = ROOT / "build/refresh"
UCRT = Path("C:/msys64/ucrt64")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    if UCRT.is_dir():
        env["PATH"] = f"{UCRT / 'bin'};C:/msys64/usr/bin;" + env["PATH"]
        env["VERILATOR_ROOT"] = (UCRT / "share/verilator").as_posix()
        env["TMP"] = env["TEMP"] = env["TMPDIR"] = str(OUT)
    root = Path(env.get("VERILATOR_ROOT") or subprocess.check_output(
        ["verilator", "--getenv", "VERILATOR_ROOT"], text=True, env=env).strip())
    exe = ".exe" if os.name == "nt" else ""
    verilator = (UCRT / "bin/verilator_bin.exe") if UCRT.is_dir() else "verilator"
    gxx = (UCRT / "bin/g++.exe") if UCRT.is_dir() else "g++"

    def run(*cmd, cwd=SHELL):
        r = subprocess.run([str(c) for c in cmd], cwd=cwd, env=env, text=True,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if r.returncode:
            sys.exit(r.stdout[-6000:])

    # Quartus sees R_in, G_in and B_in outside video_mixer's unnamed generate
    # branches; Verilator does not. The copy declares them first, no more.
    mixer = (SHELL / "sys/video_mixer.sv").read_text(encoding="utf-8")
    mixer, n = re.subn(r"\t\twire \[(?:7|DWIDTH):0\] ([RGB]_in)\s*=", r"\t\tassign \1 =", mixer)
    mixer, m = re.subn(r"generate\n(\tif\(GAMMA && HALF_DEPTH\))",
                       r"wire [DWIDTH_SD:0] R_in,G_in,B_in;\ngenerate\n\1", mixer)
    if (n, m) != (6, 1):
        sys.exit("sys/video_mixer.sv has changed: update this script")
    (OUT / "video_mixer.sv").write_text(mixer, encoding="utf-8")
    sync = re.search(r"module sync_fix\n.*?endmodule\n", (SHELL / "sys/sys_top.v").read_text(encoding="utf-8"), re.S)
    (OUT / "sync_fix.v").write_text(sync[0], encoding="utf-8")   # arcade_video uses it
    (OUT / "build_id.v").write_text('`define BUILD_DATE "000000"\n')
    for old in OUT.glob("Vvl_refresh*"):
        old.unlink()

    qip = (SHELL / "files.qip").read_text()
    rtl = [f for f in re.findall(r"VERILOG_FILE (\S+)", qip)
           if "/hdl/jtmonacogp_s" not in f and not f.endswith(("monza_sound.v", "spinner.sv", "Arcade-MonzaGP.sv"))]
    sys_ = [f"sys/{f}" for f in ("hps_io.sv", "arcade_video.v", "gamma_corr.sv", "scandoubler.v", "hq2x.sv",
                                 "video_freezer.sv")]
    tests = ROOT / "monza/tests"
    run(verilator, "--cc", "-O3", "--x-assign", "fast", "--x-initial", "fast", "--output-split", "4000",
        "-Wno-fatal", "-Wno-lint", "-Wno-TIMESCALEMOD", "-Wno-style", "-Wno-PROCASSWIRE", "-Wno-PINMISSING", "-DMISTER_FB=1",
        "-I" + OUT.as_posix(), "-I.", "--top-module", "vl_refresh", "-Mdir", OUT.as_posix(),
        *rtl, (tests / "vl_refresh.sv").as_posix(), "Arcade-MonzaGP.sv", *sys_, (OUT / "video_mixer.sv").as_posix())
    inc = root / "include"
    flags = ["-O3", "-w", "-faligned-new", "-I", OUT, "-I", inc, "-I", inc / "vltstd"]
    parts = [*sorted(OUT.glob("Vvl_refresh*.cpp")), tests / "vl_refresh.cpp", inc / "verilated.cpp",
             inc / "verilated_threads.cpp"]
    jobs = max(2, (os.cpu_count() or 4) // 2)

    def build(p):
        run(gxx, *flags, "-c", p, "-o", OUT / (p.stem + ".o"), cwd=OUT)
        return OUT / (p.stem + ".o")

    with ThreadPoolExecutor(jobs) as pool:
        objs = list(pool.map(build, parts))
        run(gxx, "-static", *objs, "-o", OUT / f"vl_refresh{exe}", cwd=OUT)
        # moments: just after the picture sync, in the picture, near its end, just before the next sync
        cases = [(r, p, fx) for r in (0, 1) for p, fx in ((3000, 0), (250000, 0), (610000, 2), (868000, 0))]

        def play(case):
            r = subprocess.run([str(OUT / f"vl_refresh{exe}"), *map(str, case)], capture_output=True, text=True)
            print(f"from {('48.5', '50')[case[0]]} Hz, {case[1]} clocks into a picture, scandoubler {case[2]}\n"
                  + r.stdout + r.stderr, end="", flush=True)
            return r.returncode == 0

        good = all(list(pool.map(play, cases)))
    print("All checks passed." if good else "FAILED")
    return 0 if good else 1


if __name__ == "__main__":
    sys.exit(main())
