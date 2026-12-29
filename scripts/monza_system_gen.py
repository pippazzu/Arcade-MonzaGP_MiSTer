#!/usr/bin/env python3
"""Write monza/sync/monza_system.v: the three Monza GP boards (CPU & I/O,
logic, display) as one synchronous system, with the stand-ins of
monza/sync/monza_standins.v where the drawings leave a part unmodelled.

The boards are scripts/sync_gen.py's monza_board_<b>_sync modules. Every
board input must be named in WIRING below (an unnamed one is an error), so
each joint is a decision written down. A source is "<b>.<port>" for another
board's output (b = c, l, d), "bus.<name>" for a shared line, or a Verilog
expression of the system's own signals. A shared line (BUSES) is the AND of
every board's drive on it, as the boards' wired lines are.

Where a joint is a reading, the comment says "pad": the same connector pad
and signal on both boards (monza/docs/trace). Everything else is marked
STAND-IN with the reason.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SYNC = ROOT / "monza/sync"
BOARDS = {"c": "cpu", "l": "logic", "d": "display"}

# Shared lines: name -> [(board, port)] of every board that drives or reads
# it as an inout (port and port_o), or ("d", output) for a part that only
# drives it.
BUSES = {
    "db0": [("c", "A9_DB0"), ("l", "ICVT_74367_2_pin3_DB0"), ("d", "IC13_pin3_D0")],
    "db1": [("c", "A10_DB1"), ("l", "ICVT_74367_2_pin5_DB1"), ("d", "IC13_pin5_D1")],
    "db2": [("c", "A11_DB2"), ("l", "ICVT_74367_2_pin7_DB2"), ("d", "IC13_pin7_D2")],
    "db3": [("c", "A18_DB3"), ("l", "ICVT_74367_2_pin11_DB3"), ("d", "IC13_pin9_D3")],
    "db4": [("c", "A17_DB4"), ("l", "ICVT_74367_2_pin13_DB4"), ("d", "IC13_pin11_D4")],
    "db5": [("c", "A16_DB5"), ("l", "ICVT_74367_2_pin9_DB5"), ("d", "IC13_pin13_D5")],
    "db6": [("c", "A15_DB6")],
    "db7": [("c", "A14_DB7")],
    "a0": [("c", "ICLATCHADR_pin2_A0")], "a1": [("c", "ICLATCHADR_pin5_A1")],
    "a2": [("c", "ICLATCHADR_pin6_A2")], "a3": [("c", "ICLATCHADR_pin9_A3")],
    "a4": [("c", "ICLATCHADR_pin12_A4")], "a5": [("c", "ICLATCHADR_pin15_A5")],
    "g1v": [("c", "ICDECV_pin6_G1V")], "cv": [("c", "ICDECV_pin3_CV")],
    "sdb": [("c", "C36_SDB")], "sda": [("c", "C40_SDA")],
    "va9": [("c", "C35_VA9")], "va8": [("c", "C34_VA8")], "va7": [("c", "C33_VA7")],
    "va6": [("c", "C20_VA6")], "va5": [("c", "C21_VA5")], "va4": [("c", "C22_VA4")],
    "vd0": [("c", "C10_VD0")], "vd1": [("c", "C17_VD1")], "vd2": [("c", "C12_VD2")],
    "vd3": [("c", "C_NN_VD3")], "vd4": [("c", "C15_VD4")], "vd5": [("c", "C14_VD5")],
    "vd6": [("c", "C24_VD6")], "vd7": [("c", "C23_VD7")],
}

LAT_Q6 = "c.ICLATCHADR_pin16_ICBUF_125B_pin9"
LAT_Q7 = "c.ICLATCHADR_pin19_ICBUF_125B_pin12"

# board input -> source; the comment is the reason
WIRING = {
    "c": {
        "CPU_PWR_ICCPU_pin4": "rst_n",                  # STAND-IN: power-on RC (CPU_PWR)
        "CPU_PWR_ICCRTC_pin15": "rst_n",                # STAND-IN: power-on RC (CPU_PWR)
        "CPU_XTAL_ICCRTC_pin22": "x1",                  # STAND-IN: crystal, 10.604 MHz on the board (U4; see HEAD below)
        "CPU_Q4_ICCNT_pin9": "q4_cnt_load_n",           # STAND-IN: monza_cpu_q4
        "CPU_Q4_STB17": "q4_stb17",                     # STAND-IN: monza_cpu_q4
        "CPU_Q4_STB18": "q4_stb18",                     # STAND-IN: monza_cpu_q4
        "CPU_Q4_IC74B_pin11": "q4_b_clk",               # STAND-IN: monza_cpu_q4
        "CPU_Q4_ICSHIFTV_pin7": "q4_shift_clk",         # STAND-IN: monza_cpu_q4
        "CPU_Q4_ICLATCHV_pin11": "q4_latch_clk",        # STAND-IN: monza_cpu_q4
        "CPU_UNC_LV_D0": "bus.vd0",                     # AGAINST THE DRAWING (no dot there), settled by the program: BUF-E 18 / LATCH-V D0 joined to VD0; with DB0 stuck at 1 the title logo is garbled (CPU_IO_TRACE)
        "A2_ROM_A6": LAT_Q6,                            # STAND-IN: U1, no driver drawn; the address latch's Q6
        "A1_ROM_A7": LAT_Q7,                            # STAND-IN: U1, as A6
        "A1_1_ICBUF_A1_pin2": "in_a1_n[0]",             # cabinet inputs (connector A1)
        "A1_3_ICBUF_A1_pin4": "in_a1_n[1]",
        "A1_5_ICBUF_A1_pin6": "in_a1_n[2]",
        "A1_6_ICBUF_A1_pin8": "in_a1_n[3]",
        "A1_7_ICBUF_A1_pin12": "in_a1_n[4]",
        "A1_8_ICBUF_A1_pin14": "in_a1_n[5]",
        "A1_9_ICBUF_A1_pin16": "in_a1_n[6]",
        "A1_10_ICBUF_A1_pin18": "in_a1_n[7]",
        "A2_12_BF": "1'b1",                             # audio pass-through: no load on the board
        "CPU_SW1_DIP1": "dip_n[0]", "CPU_SW1_DIP2": "dip_n[1]", "CPU_SW1_DIP3": "dip_n[2]",
        "CPU_SW1_DIP4": "dip_n[3]", "CPU_SW1_DIP5": "dip_n[4]", "CPU_SW1_DIP6": "dip_n[5]",
        "CPU_SW1_DIP7": "dip_n[6]",                     # DIP switch: a closed switch reads 0
        "F6_COIN_F6": "coin_n[0]", "F7_COIN_F7": "coin_n[1]", "F2_COIN_F2": "coin_n[2]",
    },
    "l": {
        "C36_A0": "bus.sdb",                            # pad C36
        "C40_ICVT_2101_pin3": "bus.sda",                # pad C40
        "C35_ICVT_2101_pin2": "bus.va9",                # pad C35
        "C34_ICVT_2101_pin1": "bus.va8",                # pad C34
        "C33_ICVT_2101_pin21": "bus.va7",               # pad C33
        "C20_ICVT_2101_pin5": "bus.va6",                # pad C20
        "C21_ICVT_2101_pin6": "bus.va5",                # pad C21
        "C22_A7": "bus.va4",                            # pad C22
        "C41_ICVT_2101_pin19": "c.ICMUXROW_pin7_C41",   # pad C41
        "C27_ICVT_2101_pin20": "c.ICOR_g_pin3_WE_V",    # pad C27
        "C44_VIDEO": "c.ICAND3_a_pin6_VIDEO",           # pad C44
        "C45_SYNC": "c.ICAND3_b_pin8_SYNC",             # pad C45
        "A15_DB6": "bus.db6", "A14_DB7": "bus.db7",     # pads A15, A14
        "A8_CPU_A0": "bus.a0", "A7_CPU_A1": "bus.a1", "A6_CPU_A2": "bus.a2",
        "A5_CPU_A3": "bus.a3", "A4_CPU_A4": "bus.a4", "A3_CPU_A5": "bus.a5",   # pads A8..A3
        "A2_CPU_A6": LAT_Q6, "A1_CPU_A7": LAT_Q7,       # STAND-IN: pads A2/A1 have no driver (U1)
        "A24_CPU_P16": "c.ICCPU_pin33_P16",             # pad A24
        "A27_CPU_WR_n": "c.ICCPU_pin10_WR_n",           # pad A27
        "A25_R_UP_n": "c.ICCPU_pin8_RD_n",              # pad A25
        "L46_CS7_n": "c.ICCPU_pin34_P17",               # STAND-IN: /CS7 is P17 by name and by the program
        "L47_W_UP_n": "c.ICCPU_pin10_WR_n",             # STAND-IN: "W uP" is /WR by name
        "C25_CP_DOT": "q4_dot_half",                    # STAND-IN: V4; the CPU board has VA1 here. The dot clock halved
        "C26_CP_ENDRIGA": "c.ICCRTC_pin13_LRC",         # STAND-IN: U7; the CPU board has VA2 here. DP8350 Line Rate Clock
        "C30_BLN_VERT": "c.ICCRTC_pin2_ICINV_10_pin11", # STAND-IN: U7; the CPU board has VA3 here. DP8350 Vertical Blanking
        "C31_PIN9": "1'b1",                             # VT-74367-1's pin "9": no load in the model (V4)
        "VT_74367_1_PIN2": "vt_q[0]",                   # STAND-IN: VT-74367-1 as a 74175 (V3), monza_vt_latch
        "VT_74367_1_PIN7": "vt_q[1]",
        "VT_74367_1_PIN10": "vt_q[2]",
        "VT_74367_1_PIN15": "vt_q[3]",
        "L49_1_2": "l.ICROAD_107_pin3_HALF_V",          # STAND-IN: U11; Road's 1/2 V on [44]
        "ROAD_U3_A": "bus.a0", "ROAD_U3_B": "bus.a1", "ROAD_U3_C": "bus.a2",   # STAND-IN: U3; CPU A0-A2 (MAME's bank)
        "MC40_VOLANTE": "steer_dn_n",                   # STAND-IN: steering pulses (cabinet)
        "MC41_ICMC_153_1_pin11": "steer_up_n",          # STAND-IN: steering pulses (cabinet)
        "MC43_CP_RUOTE": "l.ICOC_74161_4_pin14_CP_RUOTE",    # STAND-IN: U13; OC's [73] CP RUOTE
        "MC47_BLU_VIDEO": "vt_q[3]",                    # STAND-IN: [55] BLU VIDEO, VT-74367-1's pin 15
        "OC_U8_P56": "l.ICROAD_42_pin6_L56",            # STAND-IN: U8; Road-42 [56]
        "OC_U8_P57": "l.ICROAD_42_pin7_L57",            # STAND-IN: U8; Road-42 [57]
        "OC_U8_P58": "l.ICMC_42_2_pin7_L58",            # STAND-IN: U8; MC-42-2 [58]
        "OC_U8_P59": "l.ICMC_42_2_pin6_L59",            # STAND-IN: U8; MC-42-2 [59]
        "OC_U3_ICOC_7432_3_pin12": "l.ICOC_74153_1_pin7_OC_U3 & l.ICOC_74153_1_pin9_OC_BIT_1",  # STAND-IN: U3, OC-7408-2 as an AND
        "L74_ICOC_74161_4_pin2": "c.ICCRTC_pin2_ICINV_10_pin11",   # STAND-IN: no driver; once a frame
        "L70_ICOC_7420_2_pin13": "1'b1", "L71_ICOC_7420_2_pin12": "1'b1",
        "L72_ICOC_7420_2_pin10": "1'b1",                # no driver on the logic board: open inputs read high
        "OC_RC1_ICOC_LS14_1_pin9": "osc_oc1",           # STAND-IN: RC oscillators (frequencies below)
        "OC_RC2_ICOC_LS14_2_pin1": "osc_oc2",
        "OC_RC3_ICOC_LS14_3_pin3": "osc_oc3",
        "OC_RC4_ICOC_LS14_4_pin5": "osc_oc4",
    },
    "d": {
        "R_n": "c.ICCPU_pin8_RD_n",                     # STAND-IN by name: /R (via A25, D27)
        "W_n": "c.ICCPU_pin10_WR_n",                    # STAND-IN by name: /W (via A27, D26)
        "CS6_n": "c.ICCPU_pin33_P16",                   # STAND-IN by name: P16 (via A24, D25; D5)
        # /DB, not DB: the logic board's display connector carries both (D1-D8 and D9-D16), and only /DB
        # makes the program's scores, time and high scores come out right (DISPLAY_TRACE, settled by the program)
        "D0": "l.ICVT_7404_1_pin2_DB0_n", "D1": "l.ICVT_7404_1_pin4_DB1_n",
        "D2": "l.ICVT_7404_1_pin6_DB2_n", "D3": "l.ICVT_7404_1_pin8_DB3_n",
        "D4": "l.ICVT_7404_2_pin2_DB4_n",
        "A0": "bus.a0", "A1": "bus.a1", "A2": "bus.a2", "A3": "bus.a3", "A4": "bus.a4", "A5": "bus.a5",
        "A6": LAT_Q6, "A7": LAT_Q7,                     # STAND-IN: no driver drawn (U1, D9)
        "DISP_RC1_ICLS14_a_pin1": "osc_scan",           # STAND-IN: RC oscillators
        "DISP_RC2_ICLS14_d_pin9": "osc_blink",
        "DISP_PWR_ICLS14_b_pin3": "rst_n",              # STAND-IN: power-good after reset
        "DISP_D1_BLANK": "d.IC9_pin1_DISP_D1 & d.ICLS08_b_pin6_DISP_D1",   # D1: two outputs on one net, wired
    },
}


def ports_of(board):
    src = (SYNC / f"monza_board_{board}_sync.v").read_text()
    head = src[src.index(f"module monza_board_{board}_sync("):]
    head = head[:head.index(");")]
    return re.findall(r"(input|output|inout)\s+wire\s*(\[[^\]]*\])?\s*(\w+)", head)


def src_expr(s):
    def sub(m):
        b, port = m.group(1), m.group(2)
        return f"bus_{port}" if b == "bus" else f"{b}_{port}"
    return re.sub(r"\b(c|l|d|bus)\.(\w+)", sub, s)


def main():
    ports = {b: ports_of(n) for b, n in BOARDS.items()}
    errors = []
    out = []
    inst = {}
    shared_in = {}            # (board, port) -> bus name
    shared_drv = {}           # bus -> [wire]
    for bus, members in BUSES.items():
        for b, p in members:
            names = {n for _, _, n in ports[b]}
            if p + "_o" in names:
                shared_in[(b, p)] = bus
                shared_drv.setdefault(bus, []).append(f"{b}_{p}_o")
            elif p in names:
                shared_drv.setdefault(bus, []).append(f"{b}_{p}")
            else:
                errors.append(f"bus {bus}: {b}.{p} is not a port")
    for b, plist in ports.items():
        names = {n for _, _, n in plist}
        conn = [".clk(clk)", ".prog(prog)"]
        for d, w, n in plist:
            if n in ("clk", "prog"):
                continue
            if d == "output":
                if n.endswith("_o") and n[:-2] in names:
                    conn.append(f".{n}({b}_{n})")
                    out.append(f"    wire {w or ''} {b}_{n};")
                else:
                    conn.append(f".{n}({b}_{n})")
                    out.append(f"    wire {w or ''} {b}_{n};")
            elif d == "input" and n + "_o" in names:
                if (b, n) not in shared_in:
                    errors.append(f"{b}.{n}: a shared line in no BUS")
                conn.append(f".{n}(bus_{shared_in.get((b, n), 'x')})")
            elif d == "input" and n in ("nv_addr", "nv_din", "nv_we"):
                conn.append(f".{n}({n})")
            elif d == "input":
                s = WIRING[b].get(n)
                if s is None:
                    errors.append(f"{b}.{n}: no source in WIRING")
                    continue
                conn.append(f".{n}({src_expr(s)})")
        unused = set(WIRING[b]) - names
        errors += [f"{b}.{n}: in WIRING but not a port" for n in unused]
        inst[b] = conn
    if errors:
        sys.exit("monza_system_gen:\n  " + "\n  ".join(errors))
    for bus, drv in shared_drv.items():
        out.append(f"    wire bus_{bus} = {' & '.join(drv)};")
    lines = HEAD.splitlines()
    lines += out
    lines += BODY.splitlines()
    for b, conn in inst.items():
        head = f"    monza_board_{BOARDS[b]}_sync {b}("
        lines.append(head + ("\n" + " " * len(head)).join(c + "," for c in conn)[:-1] + ");")
    lines.append("endmodule")
    (SYNC / "monza_system.v").write_text("\n".join(lines) + "\n")
    print("wrote monza/sync/monza_system.v")


HEAD = '''// SPDX-License-Identifier: GPL-3.0-or-later
// Generated by scripts/monza_system_gen.py: the three Monza GP boards as one
// synchronous system. The joints and stand-ins are listed in that script.
// clk is 4 x the board's dot clock; every board signal is sampled on it (monza/sync/ttl_cells_sync.v).
// The drawing prints no crystal. The screen flicker in the gameplay recording gives 48.55 pictures a second, which
// is 10.604 MHz for the standard DP8350 picture of 700 x 312 dots. Its standard 10.92 MHz would give 50. (A board
// note lists "oscillator 10535"; 10.535 MHz gives 48.55 with 310 lines.) The MiSTer core runs clk at 43.684211 MHz
// (10.921 MHz dots) and reaches 48.55 by holding the boards still between pictures.
`default_nettype none
module monza_system #(parameter integer MONITOR_AC = 1)(   // STAND-IN monitor: 1 = brightness follows the picture
    input  wire        clk,
    input  wire        reset,         // high: the power-on reset
    input  wire        hold,          // the boards stand still (whole dots); dot_ce goes on
    input  wire        stall,         // everything stands still, dot_ce too (single clk)
    input  wire [32:0] prog,          // ROM download: {write, address[23:0], data}
    input  wire [7:0]  in_a1_n,       // connector A1, pads 1, 3, 5, 6, 7, 8, 9, 10 (low = active)
    input  wire [6:0]  dip_n,         // SELECTOR switches 1-7 (0 = closed)
    input  wire [2:0]  coin_n,        // coin lines F6, F7, F2 (low = coin)
    input  wire        steer_dn_n,    // steering pulses (MC40 VOLANTE)
    input  wire        steer_up_n,    // steering pulses (MC41)
    input  wire [7:0]  nv_addr,       // display board 5101 (score RAM), second port
    input  wire [3:0]  nv_din,
    input  wire        nv_we,
    output wire [3:0]  nv_dout,
    output wire [7:0]  red, green, blue,
    output reg         lrc = 1'b0,    // DP8350 Line Rate Clock (low 15 characters in horizontal blanking)
    output reg         vblank = 1'b1, // DP8350 Vertical Blanking (high)
    output reg         vsync = 1'b1,  // DP8350 Vertical Sync (low)
    output wire        dot_ce,        // one clk per dot
    output wire [7:0]  sound_latch,   // LATCH-A2 (the sound board's byte)
    output wire [27:0] segments,      // display board: four digits a-g (IC5-IC8)
    output wire [6:0]  digit_pos      // display board: IC12 POS0-6
);
// Digits: the display RAM's address is {CPU A7, A3-A0}. High scores 1-5 start at digit base 17, 0, 2, 1, 3,
// the score at 16, the time at 18; their digits, high to low, are at +12, +4, +8, +0 (the time at +8, +0).
// Found by playing five games in the MAME driver; which LED module sits where is not on the drawing.
// Read them through the nv_* port (it gives the value inverted). The segments outputs do not show them as
// drawn: IC9's C is IC15's RCO (checked on the scan), so IC1-IC4 load at one position only, and
// IC1-IC3's fourth bit has no source (DISPLAY_TRACE D2).'''

BODY = '''    // the dot crystal: x1 toggles every two clk
    reg [1:0] div = 2'd0;
    reg x1 = 1'b0, held = 1'b0;
    always @(posedge clk) if (!stall) begin
        div <= div + 2'd1;
        if (div[0] && !held) x1 <= ~x1;
        if (div == 2'd3) held <= hold;
    end
    assign dot_ce = div == 2'd3 && !stall;
    wire run = !stall && !held;
    reg [7:0] rst_cnt = 8'd0;
    always @(posedge clk) rst_cnt <= reset ? 8'd0 : (rst_cnt == 8'hff ? rst_cnt : rst_cnt + 8'd1);
    wire rst_n = rst_cnt == 8'hff;

    wire q4_shift_clk, q4_b_clk, q4_latch_clk, q4_cnt_load_n, q4_stb17, q4_stb18, q4_dot_half;
    monza_cpu_q4 q4(.clk(clk), .ale(c_ICCPU_pin11_ALE), .t74c(c_IC74C_pin8_T74C), .drc(c_ICCRTC_pin23_DRC), .lcga(c_ICCRTC_pin24_CPU_Q4),
        .q74b(c_IC74B_pin9_Q74B), .sh_ld(c_ICOR_f_pin6_SH_LD), .rco(c_ICCNT_pin15_CPU_Q4),
        .rd_n(c_ICCPU_pin8_RD_n), .wr_n(c_ICCPU_pin10_WR_n), .shift_clk(q4_shift_clk), .b_clk(q4_b_clk),
        .latch_clk(q4_latch_clk), .cnt_load_n(q4_cnt_load_n), .stb17(q4_stb17), .stb18(q4_stb18),
        .dot_half(q4_dot_half));

    wire [3:0] vt_q;
    monza_vt_latch vt_latch(.clk(clk), .cp(q4_latch_clk), .shift_clk(q4_shift_clk), .sh_ld(c_ICOR_f_pin6_SH_LD),
        .d({l_ICVT_2101_pin16_VT_74367_1, l_ICVT_2101_pin14_VT_74367_1, l_ICVT_2101_pin12_VT_74367_1,
            l_ICVT_2101_pin10_VT_74367_1}), .q(vt_q));

    // RC oscillators: STAND-INS at frequencies chosen from the printed parts
    // (a 74LS14 with R and C runs at very roughly 1 / (R C)):
    // OC_RC1: 100 uF, 470 ohm + 1k trimmer "TIME": the game's time tick (the
    //   program steps the time once every two periods). SET FROM THE RECORDING:
    //   the time steps every 1.124 s there, so the node toggles every 2,978,000
    //   dots = 11,912,000 clk (1.78 Hz). The MAME driver uses the same length.
    // OC_RC2: 1k, 20 uF; OC_RC3, OC_RC4: 1k, 10 uF (other cars): 25, 50, 50 Hz.
    // Display: 1k, 1 nF scan oscillator: 500 kHz; 1k, 470 uF blink: 2 Hz.
    wire osc_oc1, osc_oc2, osc_oc3, osc_oc4, osc_scan, osc_blink;
    // Their lengths are counted in clk as chosen for 43.68 MHz, so the 50 Hz ones make one step per picture
    // at both refresh rates, and they stand still with the boards. Not a claim about the R and C: those only give a rough value.
    localparam integer RC_HZ = 43_680_000;
    monza_rc_osc #(RC_HZ, 2, 11_912_000) o1(clk, run, osc_oc1);
    monza_rc_osc #(RC_HZ, 25)     o2(clk, run, osc_oc2);
    monza_rc_osc #(RC_HZ, 50)     o3(clk, run, osc_oc3);
    monza_rc_osc #(RC_HZ, 50)     o4(clk, run, osc_oc4);
    monza_rc_osc #(RC_HZ, 500000) o5(clk, run, osc_scan);
    monza_rc_osc #(RC_HZ, 2)      o6(clk, run, osc_blink);

    wire [7:0] pull_r, pull_g, pull_b;
    monza_colour_dac dac(
        .rosso_n({l_ICVT_7407_8_pin10_R680_ROSSO, l_ICVT_7407_10_pin4_R3K3_ROSSO_B, l_ICVT_7407_5_pin8_R3K3_ROSSO,
                  l_ICVT_7407_2_pin2_R1K_ROSSO, l_ICVT_7406_1_pin2_R220_ROSSO, l_ICVT_7407_1_pin2_R100_ROSSO}),
        .verde_n({l_ICVT_7407_11_pin6_R3K3_VERDE, l_ICVT_7407_6_pin10_R1K5_VERDE, l_ICVT_7407_3_pin4_R470_VERDE,
                  l_ICVT_7406_2_pin4_R100_VERDE}),
        // LUCI's 3.3k is left off BLU (V2: a tee without a dot): with it the headlight cone is
        // cyan, and in the recording it is green. Joined, the 1'b1 is l_ICVT_7407_12_pin8_R3K3_BLU.
        .blu_n({1'b1, l_ICVT_7407_9_pin12_R470_BLU, l_ICVT_7407_7_pin12_R1K5_ROW3B,
                l_ICVT_7407_4_pin6_R470_ROW3B, l_ICVT_7406_3_pin6_R100_ROW3A}),
        .r(pull_r), .g(pull_g), .b(pull_b));
    monza_monitor #(.AC(MONITOR_AC)) monitor(.clk(clk), .dot_ce(dot_ce), .lrc(c_ICCRTC_pin13_LRC),
        .vblank(c_ICCRTC_pin2_ICINV_10_pin11),
        .pull_r(pull_r), .pull_g(pull_g), .pull_b(pull_b), .r(red), .g(green), .b(blue));
    // the video outputs: all one dot after the boards' own signals (monza_monitor)
    always @(posedge clk) if (dot_ce) begin
        lrc    <= c_ICCRTC_pin13_LRC;
        vblank <= c_ICCRTC_pin2_ICINV_10_pin11;
        vsync  <= c_ICCRTC_pin4_VSYNC;
    end
    assign sound_latch = {c_ICLATCH_A2_pin19_A2_14, c_ICLATCH_A2_pin16_A2_13, c_ICLATCH_A2_pin15_A2_11,
                          c_ICLATCH_A2_pin12_A2_9, c_ICLATCH_A2_pin9_A2_7, c_ICLATCH_A2_pin6_A2_5,
                          c_ICLATCH_A2_pin5_A2_3, c_ICLATCH_A2_pin2_A2_1};
    assign segments = {d_IC8_pin14_SEG8_g, d_IC8_pin15_SEG8_f, d_IC8_pin9_SEG8_e, d_IC8_pin10_SEG8_d,
                       d_IC8_pin11_SEG8_c, d_IC8_pin12_SEG8_b, d_IC8_pin13_SEG8_a,
                       d_IC7_pin14_SEG7_g, d_IC7_pin15_SEG7_f, d_IC7_pin9_SEG7_e, d_IC7_pin10_SEG7_d,
                       d_IC7_pin11_SEG7_c, d_IC7_pin12_SEG7_b, d_IC7_pin13_SEG7_a,
                       d_IC6_pin14_SEG6_g, d_IC6_pin15_SEG6_f, d_IC6_pin9_SEG6_e, d_IC6_pin10_SEG6_d,
                       d_IC6_pin11_SEG6_c, d_IC6_pin12_SEG6_b, d_IC6_pin13_SEG6_a,
                       d_IC5_pin14_SEG5_g, d_IC5_pin15_SEG5_f, d_IC5_pin9_SEG5_e, d_IC5_pin10_SEG5_d,
                       d_IC5_pin11_SEG5_c, d_IC5_pin12_SEG5_b, d_IC5_pin13_SEG5_a};
    assign digit_pos = {d_IC12_pin7_POS6, d_IC12_pin6_POS5, d_IC12_pin5_POS4, d_IC12_pin4_POS3,
                        d_IC12_pin3_POS2, d_IC12_pin2_POS1, d_IC12_pin1_POS0};
    assign nv_dout = d_nv_dout;
'''

if __name__ == "__main__":
    main()
