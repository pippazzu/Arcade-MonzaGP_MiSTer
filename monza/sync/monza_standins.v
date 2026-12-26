// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP: STAND-INS. NOT ORIGINAL CIRCUITRY.
//
// The netlists leave some parts unmodelled (EXT parts in monza/board/netlist)
// because the drawing does not say what they are. To run the game, these
// modules put something in their place. Each output says what it does and
// why; none is a reading of the schematic. Synchronous: one clk, as
// monza/sync/ttl_cells_sync.v; every input is a board wire sampled on clk.
`default_nettype none

// The CPU board's four boxes marked "1/4" (Q4-A..Q4-D, EXT:CPU_Q4; trace U3:
// no type printed, probably a 16L8-type logic array whose equations are not
// on the drawing and not in the ROM set) and the half 74LS74 "74-A"
// (EXT:CPU_74A, U7: one pin drawn "7").
//
// What the wiring implies, and what this module does:
// - Q4-A takes the Dot Rate Clock (7) and 74-A's Q (8); it clocks 74-A (15)
//   and the video shift register SHIFT-V (16). The DP8350's standard format
//   is 80 characters of 7 dots per row, and the screen RAMs see only its
//   A1-A10, so 40 characters are shown, 14 dots each: each pixel lasts two
//   dots. Here 74-A divides the dot clock by two and is put in step by SH/LD
//   (taken as 74-A's pin drawn "7" being a set/clear on the SH/LD net), and
//   SHIFT-V clocks on the dot clock rises where 74-A's Q is 0. So the load
//   (SH/LD low at a SHIFT-V clock) always lands, and the shifts follow every
//   other dot.
// - Q4-B takes Latch Character Generator Address (9) and clocks 74-B (13)
//   and LATCH-V (14). 74-B halves the character rate: its Q is RAM Address
//   Enable, the display/CPU slot. Here 74-B clocks on LCGA, and LATCH-V
//   clocks on LCGA in display slots only (74-B Q high), so it holds the
//   character-generator byte of the shown character.
// - Q4-C takes 74-C's toggle (1), ALE (2) and the CPU clock divider's RCO (3)
//   and drives the divider's /LOAD (19). The divider's data inputs load 9 as
//   drawn; here /LOAD = NOT RCO, so it counts 9..15: seven dots, one
//   character time, with two rising XTAL1 edges, about 3.12 MHz at the
//   standard 10.92 MHz dot clock. An 8035 machine cycle is 15 XTAL1
//   edges, 7.5 character times, so without more the display/CPU slot
//   parity flips from one machine cycle to the next and about half of the
//   CPU's character-generator reads end in a display slot, with the
//   display's address on VA4-VA9 (seen in the simulation: the OLYMPIA logo
//   routine read the wrong rows). Q4-C's inputs (ALE, 74-C's toggle, which
//   turns once every two character times) fit a wait that puts each machine
//   cycle in step with the slots, and that is what this does: from ALE's
//   fall, /LOAD is held low (the divider stays at 9, XTAL1 stops) until the
//   next edge of 74-C's /Q selected by T74C_EDGE (1 = rise, 0 = fall). A
//   machine cycle then lasts 56 dots. WAIT = 0 gives the plain RCO reload.
// - Q4-D takes /WR (4), /RD (6) and 74-B Q (5) and drives strobes 17 and 18.
//   As in tb_board_cpu: strobe 18 = /WR (it gates BUF-B, CPU data onto the
//   screen RAMs), strobe 17 = /RD (it gates BUF-E, the character generator
//   onto the CPU bus). Both only in CPU slots (74-B Q low): that is what the
//   drawn 74-B input can be for. /RD and /WR last 25 dots, over several
//   7-dot slots, and without the gate the CPU's address and data buffers stay
//   on in display slots and leave short marks on the text, which the
//   recording does not show. SLOT_GATE = 0 gives the plain /RD and /WR.
module monza_cpu_q4 #(parameter integer WAIT = 1, parameter integer T74C_EDGE = 1,
                     parameter integer SLOT_GATE = 1)(
    input  wire clk,
    input  wire ale,        // 8035 ALE (Q4-C 2)
    input  wire t74c,       // 74-C /Q, the toggle (Q4-C 1)
    input  wire drc,        // DP8350 23, Dot Rate Clock
    input  wire lcga,       // DP8350 24, Latch Character Generator Address
    input  wire q74b,       // 74-B Q (RAM Address Enable)
    input  wire sh_ld,      // OR-f 6, SHIFT-V SH/LD
    input  wire rco,        // CNT 15
    input  wire rd_n,
    input  wire wr_n,
    output wire shift_clk,  // Q4-A 16 -> SHIFT-V 7
    output wire b_clk,      // Q4-B 13 -> 74-B 11
    output wire latch_clk,  // Q4-B 14 -> LATCH-V 11
    output wire cnt_load_n, // Q4-C 19 -> CNT 9
    output wire stb17,      // Q4-D 17
    output wire stb18,      // Q4-D 18
    output wire dot_half    // 74-A Q: the dot clock halved (the logic board's CP DOT stand-in)
);
    // 74-A: toggles on each Dot Rate Clock rise; set by the rise that loads
    // SHIFT-V, and cleared while SH/LD is low with the dot clock low, so the
    // loading rise is always a SHIFT-V clock and the next shift is two dots
    // later.
    reg drc_l = 1'b0, q74a = 1'b0;
    always @(posedge clk) begin
        drc_l <= drc;
        if (drc && !drc_l)     q74a <= sh_ld ? ~q74a : 1'b1;
        else if (!sh_ld && !drc) q74a <= 1'b0;
    end
    assign shift_clk  = drc | q74a;
    assign b_clk      = lcga;
    // Q4-B 14: LCGA gated by 74-B as it was when LCGA rose (the end of a
    // display slot). 74-B toggles on that same LCGA rise, so a plain
    // LCGA AND Q74B would give a second rising edge when 74-B goes high
    // part-way through the pulse, latching the CPU slot's byte.
    reg lcga_l = 1'b0, qb_at_rise = 1'b0;
    always @(posedge clk) begin
        lcga_l <= lcga;
        if (lcga && !lcga_l) qb_at_rise <= q74b;
    end
    assign latch_clk  = lcga & ((lcga && !lcga_l) ? q74b : qb_at_rise);
    reg ale_l = 1'b0, t74c_l = 1'b0, hold = 1'b0;
    always @(posedge clk) begin
        ale_l <= ale; t74c_l <= t74c;
        if (WAIT != 0 && ale_l && !ale) hold <= 1'b1;
        else if (t74c != t74c_l && t74c == (T74C_EDGE != 0)) hold <= 1'b0;
    end
    assign cnt_load_n = ~rco & ~hold;
    assign stb17      = rd_n | (SLOT_GATE != 0 && q74b);
    assign stb18      = wr_n | (SLOT_GATE != 0 && q74b);
    assign dot_half   = q74a;
endmodule

// An RC oscillator (a 74LS14 with its resistor and capacitor) stands in as
// a square wave at HZ on the timing node, from the clock at CLK_HZ. The
// drawings print R and C but no frequency; each caller says how it chose HZ.
// HALF_CLK, if not 0, gives the half period in clk directly (for a rate that is
// not a whole number of Hz). It counts only while run is high.
module monza_rc_osc #(parameter integer CLK_HZ = 43_680_000, parameter integer HZ = 1000,
                      parameter integer HALF_CLK = 0)(
    input wire clk, input wire run, output reg node = 1'b0);
    localparam integer HALF = HALF_CLK != 0 ? HALF_CLK : CLK_HZ / (2 * HZ);
    reg [31:0] n = 0;
    always @(posedge clk)
        if (run) begin
            if (n >= HALF - 1) begin n <= 0; node <= ~node; end
            else n <= n + 1;
        end
endmodule

// The logic board's colour lines (sheet VT): each line is pulled up by 1k
// (to N-PU) and pulled down by open-collector gates through the printed
// resistors. The level here is the divider with the monitor taken as a high
// impedance, on a 0-255 scale. ROW3A and ROW3B are drawn crossing BLU
// without dots (V1); the trace says they are almost certainly BLU with the
// dots missing, and here they are joined to BLU, with BLU given ROSSO's and
// VERDE's 1k pull-up: STAND-IN, not a reading.
// An input is a gate output: 0 = that pull-down is on.
// The outputs are 255 minus the level: a line pulled lower shows more of that
// colour. VIDEO_TEST_TRACE V7 infers this from the labels (light grey pulls
// harder than dark grey, ROSSO SCURO less than ROSSO), and it fits every
// scene of the recording. monza_monitor below turns these into brightness.
module monza_colour_dac(
    input wire [5:0] rosso_n,   // R100, R220, R1K, R3K3, R3K3_B, R680
    input wire [3:0] verde_n,   // R100, R470, R1K5, R3K3
    input wire [4:0] blu_n,     // R100 (ROW3A), R470 (ROW3B), R1K5 (ROW3B), R470, R3K3
    output wire [7:0] r, g, b);
    // rosso: 1k pull-up; pull-downs [100, 220, 1000, 3300, 3300, 680] ohm, bit i = pull-down i active
    function [7:0] dac_rosso(input [5:0] on);
        case (on)
        6'd0: dac_rosso = 8'd255;
        6'd1: dac_rosso = 8'd23;
        6'd2: dac_rosso = 8'd46;
        6'd3: dac_rosso = 8'd16;
        6'd4: dac_rosso = 8'd128;
        6'd5: dac_rosso = 8'd21;
        6'd6: dac_rosso = 8'd39;
        6'd7: dac_rosso = 8'd15;
        6'd8: dac_rosso = 8'd196;
        6'd9: dac_rosso = 8'd23;
        6'd10: dac_rosso = 8'd44;
        6'd11: dac_rosso = 8'd16;
        6'd12: dac_rosso = 8'd111;
        6'd13: dac_rosso = 8'd21;
        6'd14: dac_rosso = 8'd37;
        6'd15: dac_rosso = 8'd15;
        6'd16: dac_rosso = 8'd196;
        6'd17: dac_rosso = 8'd23;
        6'd18: dac_rosso = 8'd44;
        6'd19: dac_rosso = 8'd16;
        6'd20: dac_rosso = 8'd111;
        6'd21: dac_rosso = 8'd21;
        6'd22: dac_rosso = 8'd37;
        6'd23: dac_rosso = 8'd15;
        6'd24: dac_rosso = 8'd159;
        6'd25: dac_rosso = 8'd22;
        6'd26: dac_rosso = 8'd41;
        6'd27: dac_rosso = 8'd16;
        6'd28: dac_rosso = 8'd98;
        6'd29: dac_rosso = 8'd20;
        6'd30: dac_rosso = 8'd36;
        6'd31: dac_rosso = 8'd15;
        6'd32: dac_rosso = 8'd103;
        6'd33: dac_rosso = 8'd20;
        6'd34: dac_rosso = 8'd36;
        6'd35: dac_rosso = 8'd15;
        6'd36: dac_rosso = 8'd73;
        6'd37: dac_rosso = 8'd19;
        6'd38: dac_rosso = 8'd32;
        6'd39: dac_rosso = 8'd14;
        6'd40: dac_rosso = 8'd92;
        6'd41: dac_rosso = 8'd20;
        6'd42: dac_rosso = 8'd35;
        6'd43: dac_rosso = 8'd15;
        6'd44: dac_rosso = 8'd68;
        6'd45: dac_rosso = 8'd19;
        6'd46: dac_rosso = 8'd31;
        6'd47: dac_rosso = 8'd14;
        6'd48: dac_rosso = 8'd92;
        6'd49: dac_rosso = 8'd20;
        6'd50: dac_rosso = 8'd35;
        6'd51: dac_rosso = 8'd15;
        6'd52: dac_rosso = 8'd68;
        6'd53: dac_rosso = 8'd19;
        6'd54: dac_rosso = 8'd31;
        6'd55: dac_rosso = 8'd14;
        6'd56: dac_rosso = 8'd83;
        6'd57: dac_rosso = 8'd20;
        6'd58: dac_rosso = 8'd33;
        6'd59: dac_rosso = 8'd14;
        6'd60: dac_rosso = 8'd63;
        6'd61: dac_rosso = 8'd18;
        6'd62: dac_rosso = 8'd30;
        6'd63: dac_rosso = 8'd14;
        endcase
    endfunction
    // verde: 1k pull-up; pull-downs [100, 470, 1500, 3300] ohm, bit i = pull-down i active
    function [7:0] dac_verde(input [3:0] on);
        case (on)
        4'd0: dac_verde = 8'd255;
        4'd1: dac_verde = 8'd23;
        4'd2: dac_verde = 8'd82;
        4'd3: dac_verde = 8'd19;
        4'd4: dac_verde = 8'd153;
        4'd5: dac_verde = 8'd22;
        4'd6: dac_verde = 8'd67;
        4'd7: dac_verde = 8'd18;
        4'd8: dac_verde = 8'd196;
        4'd9: dac_verde = 8'd23;
        4'd10: dac_verde = 8'd74;
        4'd11: dac_verde = 8'd19;
        4'd12: dac_verde = 8'd129;
        4'd13: dac_verde = 8'd21;
        4'd14: dac_verde = 8'd62;
        4'd15: dac_verde = 8'd18;
        endcase
    endfunction
    // blu: 1k pull-up; pull-downs [100, 470, 1500, 470, 3300] ohm, bit i = pull-down i active
    function [7:0] dac_blu(input [4:0] on);
        case (on)
        5'd0: dac_blu = 8'd255;
        5'd1: dac_blu = 8'd23;
        5'd2: dac_blu = 8'd82;
        5'd3: dac_blu = 8'd19;
        5'd4: dac_blu = 8'd153;
        5'd5: dac_blu = 8'd22;
        5'd6: dac_blu = 8'd67;
        5'd7: dac_blu = 8'd18;
        5'd8: dac_blu = 8'd82;
        5'd9: dac_blu = 8'd19;
        5'd10: dac_blu = 8'd49;
        5'd11: dac_blu = 8'd17;
        5'd12: dac_blu = 8'd67;
        5'd13: dac_blu = 8'd18;
        5'd14: dac_blu = 8'd43;
        5'd15: dac_blu = 8'd16;
        5'd16: dac_blu = 8'd196;
        5'd17: dac_blu = 8'd23;
        5'd18: dac_blu = 8'd74;
        5'd19: dac_blu = 8'd19;
        5'd20: dac_blu = 8'd129;
        5'd21: dac_blu = 8'd21;
        5'd22: dac_blu = 8'd62;
        5'd23: dac_blu = 8'd18;
        5'd24: dac_blu = 8'd74;
        5'd25: dac_blu = 8'd19;
        5'd26: dac_blu = 8'd46;
        5'd27: dac_blu = 8'd16;
        5'd28: dac_blu = 8'd62;
        5'd29: dac_blu = 8'd18;
        5'd30: dac_blu = 8'd41;
        5'd31: dac_blu = 8'd16;
        endcase
    endfunction

    wire [7:0] lr = dac_rosso(~rosso_n), lg = dac_verde(~verde_n), lb = dac_blu(~blu_n);
    assign {r, g, b} = ~{lr, lg, lb};
endmodule

// The monitor. STAND-IN: it is not on the drawings, and nothing but the
// recording supports this. The recording shows AC-coupled inputs: when the
// blue road starts, the whole picture turns blue within a frame and then
// sinks back over about half a second, and in the dark section the dim road
// shows up green. So each gun's level is taken against its own average:
//     avg  = sum of the visible pixels' levels over a frame / 65536
//     lag += (avg - lag) / 16                            once a frame
//     u    = level - 7/16 * lag
//     out  = TOE * u / T below T, TOE + GAIN * (u - T) above; blue flattens to
//            3/2 per step above KNEE; limited to 0-255
// T, TOE and GAIN were fitted by eye to eight scenes of the
// recording; the camera overexposes too, so they are approximate.
// Pixels are two dots, so every second dot is summed. The level is taken on
// dot_ce and the curve is a clocked table (block RAM), so r, g, b come one dot
// after the board's own colour lines; monza_system delays the syncs the same. AC = 0 keeps a fixed
// daytime average (STEADY) instead.
module monza_monitor_gun #(parameter integer T = 76, TOE = 40, GAIN = 7, KNEE = 255, STEADY = 66, AC = 1)(
    input wire clk, input wire dot_ce, input wire add, input wire frame, input wire [7:0] level,
    output reg [7:0] out = 8'd0);
    reg [24:0] sum = 25'd0;
    reg signed [17:0] lag = 18'sd0;                      // 8 fraction bits
    wire signed [17:0] step = $signed({1'b0, sum[24:8]}) - lag;
    always @(posedge clk) begin
        if (frame) begin
            lag <= lag + (step >>> 4);
            sum <= 25'd0;
        end
        else if (add) sum <= sum + {17'd0, level};
    end
    wire [8:0] avg  = AC != 0 ? lag[16:8] : STEADY[8:0];
    wire [11:0] a7  = {avg, 3'd0} - {3'd0, avg};         // 7 x avg
    wire signed [9:0] u = $signed({2'd0, level}) - $signed({2'd0, a7[11:4]});
    reg [7:0] curve [0:255];
    integer k, o;
    initial for (k = 0; k < 256; k = k + 1) begin
        o = k < T ? TOE * k / T : TOE + GAIN * (k - T);
        if (o > KNEE) o = KNEE + (k - T - (KNEE - TOE) / GAIN) * 3 / 2;
        curve[k] = o > 255 ? 8'd255 : o[7:0];
    end
    reg [7:0] u_r = 8'd0;
    always @(posedge clk) begin
        if (dot_ce) u_r <= u < 0 ? 8'd0 : u[7:0];
        out <= curve[u_r];
    end
endmodule

module monza_monitor #(parameter integer AC = 1)(
    input wire clk, input wire dot_ce, input wire lrc, input wire vblank,
    input wire [7:0] pull_r, pull_g, pull_b, output wire [7:0] r, g, b);
    // the dot count within a line, from the Line Rate Clock's rise at dot 105.
    // VBLANK ends on line 71 and the picture starts on 72, so the line before
    // must have been free of VBLANK too.
    reg [9:0] x_l = 10'd0;
    reg lrc_l = 1'b1, vb_l = 1'b1, vb_line = 1'b1, vb_before = 1'b1;
    wire [9:0] x = (lrc && !lrc_l) ? 10'd105 : x_l + 10'd1;
    always @(posedge clk) if (dot_ce) begin
        x_l <= x; lrc_l <= lrc; vb_l <= vblank;
        if (lrc && !lrc_l) begin vb_line <= vblank; vb_before <= vb_line; end
    end
    wire add   = dot_ce && !vblank && !vb_before && !x[0] && x >= 10'd140 && x < 10'd700;
    wire frame = dot_ce && vblank && !vb_l;
    monza_monitor_gun #(.T(76), .TOE(40), .GAIN(7), .KNEE(255), .STEADY(66),  .AC(AC)) gr(clk, dot_ce, add, frame, pull_r, r);
    monza_monitor_gun #(.T(70), .TOE(28), .GAIN(3), .KNEE(255), .STEADY(129), .AC(AC)) gg(clk, dot_ce, add, frame, pull_g, g);
    monza_monitor_gun #(.T(92), .TOE(20), .GAIN(9), .KNEE(180), .STEADY(48),  .AC(AC)) gb(clk, dot_ce, add, frame, pull_b, b);
endmodule

// VT-74367-1 (logic board, sheet VT): drawn with outputs on pins 2, 7, 10,
// 15 and its only control-like pin on 9, which do not fit a 74367 (V3) but
// are exactly a 74175's Q1-Q4 and CLK. Here it is a 74175 taking the colour
// RAM's DO1-DO4 on the rising edge of cp. Its clock is drawn from pad C31,
// which the CPU board's trace reads as VA0 (V4); the stand-in clocks it with
// LATCH-V's clock instead, so the colour attribute is taken with the
// character byte. The byte then waits in LATCH-V until SHIFT-V loads it, so
// a second register here does the same for the attribute (shift_clk and
// sh_ld are SHIFT-V's clock and SH/LD); without it every character has the
// colour of its neighbour. STAND-IN, not a reading.
module monza_vt_latch(input wire clk, input wire cp, input wire shift_clk, input wire sh_ld,
                      input wire [3:0] d, output reg [3:0] q = 4'hf);
    reg cp_l = 1'b0, sc_l = 1'b1;
    reg [3:0] q1 = 4'hf;
    always @(posedge clk) begin
        cp_l <= cp;
        sc_l <= shift_clk;
        if (cp && !cp_l) q1 <= d;
        if (shift_clk && !sc_l && !sh_ld) q <= q1;
    end
endmodule
