// SPDX-License-Identifier: GPL-3.0-or-later
// Cells for the two large parts of Monza GP's C.P.U. & I/O board, in the
// form of cores/monacogp/board/ttl_cells.v: ports are the physical pins, an
// open input reads high, supply pins are omitted. They wrap existing models:
//
//   ttl_8035  Intel 8035 (MCS-48 without ROM), on JTFRAME's T48 core,
//             modules/jtframe/hdl/cpu/t48/t48_core.v at the pinned revision
//             (UPSTREAM_REVISION). Compile it with this file.
//   ttl_8350  National DP8350 CRT controller, on monza/hdl/monza_dp8350.v.
//
// Pin functions are the data sheets' (Intel MCS-48 family; National DP8350,
// 1986 Interface Databook section 4), as listed in
// monza/docs/trace/CPU_IO_TRACE.md. Outputs change 1 ns after the clock
// edge that makes them, like the TTL cells.
`timescale 1ns/1ps
`default_nettype none

`ifndef TTL
`define TTL(x)  ((x) === 1'bz ? 1'b1 : (x))
`define TTL_CQ  1.0
`endif

// 8035: T0 1, XTAL1 2, /RESET 4, /SS 5, /INT 6, EA 7, /RD 8, /PSEN 9, /WR 10,
// ALE 11, DB0..DB7 = 12..19, P20..P23 = 21..24, PROG 25, P10..P17 = 27..34,
// P24..P27 = 35..38, T1 39. XTAL2 (3) is not a port: XTAL1 is the clock.
// The 64-byte data memory is inside; its contents start at 0 (simulation only).
// Not modelled: /SS (single step: the board ties it high), T0 as a clock
// output (ENT0 CLK), and the ports' weak pull-ups: P1 and P2 are driven
// outputs here and read back what they drive.
module ttl_8035(input wire p1,p2,p4,p5,p6,p7,p39,
                output wire p8,p9,p10,p11,p21,p22,p23,p24,p25,
                output wire p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37,p38,
                inout wire p12,p13,p14,p15,p16,p17,p18,p19);
    wire xtal = `TTL(p2);
    wire xtal3, rd_n, psen_n, wr_n, ale, db_dir, prog_n, dmem_we;
    wire [7:0] db_o, p1_o, p2_o, dmem_a, dmem_d;
    wire [7:0] db_i = {`TTL(p19),`TTL(p18),`TTL(p17),`TTL(p16),`TTL(p15),`TTL(p14),`TTL(p13),`TTL(p12)};
    reg  [7:0] ram [0:63];
    reg  [5:0] ram_a = 6'd0;
    integer k;
    initial for (k = 0; k < 64; k = k + 1) ram[k] = 8'd0;
    always @(posedge xtal) begin
        if (dmem_we) ram[dmem_a[5:0]] <= dmem_d;
        ram_a <= dmem_a[5:0];
    end
    t48_core cpu(
        .xtal_i(xtal), .xtal_en_i(1'b1), .reset_i(`TTL(p4)),
        .t0_i(`TTL(p1)), .int_n_i(`TTL(p6)), .ea_i(`TTL(p7)), .t1_i(`TTL(p39)),
        .db_i(db_i), .p1_i(p1_o), .p2_i(p2_o),
        .clk_i(xtal), .en_clk_i(xtal3), .xtal3_o(xtal3),
        .dmem_data_i(ram[ram_a]), .pmem_data_i(8'h00),
        .t0_o(), .t0_dir_o(), .rd_n_o(rd_n), .psen_n_o(psen_n), .wr_n_o(wr_n), .ale_o(ale),
        .db_o(db_o), .db_dir_o(db_dir), .p2_o(p2_o), .p2l_low_imp_o(), .p2h_low_imp_o(),
        .p1_o(p1_o), .p1_low_imp_o(), .prog_n_o(prog_n),
        .dmem_addr_o(dmem_a), .dmem_we_o(dmem_we), .dmem_data_o(dmem_d), .pmem_addr_o());
    assign #(`TTL_CQ) {p8, p9, p10, p11, p25} = {rd_n, psen_n, wr_n, ale, prog_n};
    assign #(`TTL_CQ) {p34,p33,p32,p31,p30,p29,p28,p27} = p1_o;
    assign #(`TTL_CQ) {p38,p37,p36,p35,p24,p23,p22,p21} = p2_o;
    assign #(`TTL_CQ) {p19,p18,p17,p16,p15,p14,p13,p12} = db_dir ? db_o : 8'bz;
endmodule

// DP8350: Vertical Blanking 2, Refresh Control 3, Vertical Sync 4, Full/Half
// Row 5, LC3..LC0 = 6..9, /Clear Line Counter 10, Line Rate Clock 13,
// Horizontal Sync 14, /Reset 15, /Load Video Shift Register 18, X1 22, Dot
// Rate Clock 23, Latch Character Generator Address 24, A11..A0 = 25..36
// (three-state), RAM Address Enable 37.
// X1 is taken as the oscillator: the crystal (X1-X2, not modelled) is outside,
// a clock on X1 is the dot clock. The Dot Rate Clock is X1 delayed; the other
// outputs change 1 ns after a rising X1.
// Not ports: X2 (21), Register Select A/B, /Register Load (39, 1, 38) and
// External Char/Line Clock (17), which the board does not draw, and Line
// Buffer Recirculate Enable, Line Buffer Clock, Cursor Enable (12, 16, 19),
// which the model does not make. Address Mode (11) is not drawn: the model's
// parameter ADDR_MODE (1, uncertain) stands for it. Full/Half Row (5) is a
// port but half-row mode is not modelled. The format is the standard mask's
// (the model's parameters; a bench may override them with defparam on crtc).
module ttl_8350(input wire p3,p5,p15,p22,p37,
                output wire p2,p4,p6,p7,p8,p9,p10,p13,p14,p18,p23,p24,
                output wire p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36);
    wire x1 = `TTL(p22);
    wire lcga, lvsr_n, lrc, clc_n, hsync, vsync, vblank, a_oe;
    wire [3:0] lc;
    wire [11:0] a;
    monza_dp8350 crtc(
        .clk(x1), .cen(1'b1), .rst_n(`TTL(p15)), .refresh(`TTL(p3)), .ram_addr_en(`TTL(p37)),
        .dot_ce(), .lcga(lcga), .lvsr_n(lvsr_n), .lrc(lrc), .clc_n(clc_n), .lc(lc),
        .hsync(hsync), .vsync(vsync), .vblank(vblank), .a(a), .a_oe(a_oe),
        .hblank(), .vvideo(), .hcnt(), .vcnt());
    assign #(`TTL_CQ) p23 = x1;
    assign #(`TTL_CQ) {p2, p4, p10, p13, p14, p18, p24} = {vblank, vsync, clc_n, lrc, hsync, lvsr_n, lcga};
    assign #(`TTL_CQ) {p6, p7, p8, p9} = lc;
    assign #(`TTL_CQ) {p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36} = a_oe ? a : 12'bz;
endmodule
