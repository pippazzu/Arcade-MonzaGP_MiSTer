// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP C.P.U. & I/O board, sheet CPU, generated from
// monza/board/netlist/sheet_cpu.net, beside a behavioural reference written
// in this bench from the trace (monza/docs/trace/CPU_IO_TRACE.md: its I/O map,
// memory map and pin tables), from the readings recorded in the netlist's
// header and from monza/docs/CPU_VIDEO_NT_READING.md, not from the netlist.
// Monza has no pin-wired reference, so this checks that the netlist does what
// the readings say the wiring does; it cannot find a reading that is wrong.
//
// Part A runs a program on the 8035 (JTFRAME's T48 core). It is put in the
// first program ROM; the CPU fetches it through the board's address latch,
// 74LS42 and ROM wiring, and its results reach the pads only through the
// board's I/O wiring. At reset R0 = 80. One loop of the program:
//   1  P13 (and P11) low, MOVX read of connector A1, MOVX write of it to the A2 latch;
//   2  P14 low, read of DIP 1-5 and the three coin latches, written to A2;
//   3  T0 (DIP 6) and T1 (DIP 7) as bits 0 and 1, written to A2;
//      MOVD P4,A (a PROG pulse, which clears the coin latches);
//   4  the switches and coin latches again, written to A2;
//   5  the count of interrupts (/INT is the DP8350's Vertical Sync; the
//      interrupt routine counts and waits for /INT to go high), written to A2;
//   6  P2 = the A1 byte of step 1, P12 low, INC R0, MOVX read of the character
//      generator through BUF-E (address: R0 through MUX-VA, BUF-VA and
//      BUF-125B; P2 through BUF-VA), written to A2.
// The reference predicts each byte written to the A2 pads from the bench's
// inputs: A1 pads, DIP lines, coin pulses, the character ROMs' image.
// Between writes the gates on the CPU's pins are compared continuously.
//
// Part B holds the CPU in reset and plays its pins with force: P10-P12, P2,
// /RD, /WR and ALE (an address is put in LATCH-ADR from the DB pads). Steps of
// 80 ns. The 74-B flip-flop (clocked by the bench as Q4-B 13, cleared by the
// DP8350's /Clear Line Counter) picks the phase:
// - Q high (display): MUX-ROW S low selects the four screen RAMs, WE_V is
//   high, the 74LS138 is enabled by RAM-B2's DATA OUT. The RAMs are read at
//   the DP8350's address: RAM Address Enable (DP8350 37) is on 74-B Q (the
//   2026-12-12 reading, monza/docs/CPU_LEFTOVERS_READING.md).
// - Q low (CPU): the screen RAMs are selected while P10 is low and written on
//   /WR (WE_V = Q OR /WR), at the latched address and P20-P24 through BUF-TL
//   and BUF-125A, with data from DB through BUF-B; with P12 low BUF-VA puts
//   the address on the SD lines, BUF-125B puts A6/A7 on the 74LS138's C and
//   G1, and the character RAMs are written from DB through BUF-D or read
//   onto DB through BUF-E.
// Every output, and the address pins of the four screen RAMs, is compared at
// the end of each step.
//
// Bench choices, not readings of the board:
// - U1: the program ROMs' A6/A7 nets have no driver drawn. In part A the
//   bench drives their pads (A2, A1) from the address latch's Q6/Q7, the link
//   the trace says is missing; the program runs past 64-byte blocks only
//   with it. In part B they are the 2102s' data in, driven at random.
// - The "1/4" parts (U3) are not modelled: the bench holds the CPU clock
//   divider's /LOAD high (a free-running count: XTAL1 = Dot Rate Clock / 4),
//   drives strobe 18 with /WR and strobe 17 with /RD, and pulses the video
//   latch, shift register and 74-B clocks itself.
// - The DP8350 runs a short frame (defparam below), so that Vertical Sync
//   comes every 105 us; the X1 clock is 50 MHz. Bench events keep 3 ns from
//   the DP8350's output changes.
// - No two parts drive one line at once. 74LS138 output Y4 is never selected
//   (U12: RAM-V1/V2 and ROM-V1 would both drive): in the CPU phase by the
//   address, in the display phase by never writing a screen word that would
//   select it (RAM-B2 1, RAM-B1 1, RAM-C1 pins 14 and 13 low).
// - When the DP8350 addresses the selected screen RAMs and its address has
//   changed less than 10.5 ns before the comparison, the data side (SD, C,
//   G1, the 74LS138, VD, DB) is not compared in that step (a ROM shows its
//   address 10 ns late); the count of such steps is printed.
// - Every CPU write strobe reaches the screen RAMs' /WE (OR-g) before it
//   enables their address (OR-a/OR-b, AND-a, BUF-TL): the drawn wiring
//   gives the address two gate delays after /WE. The cell models write at
//   once, so they write glitches of a few ns: at the undriven address (3FF)
//   and, as BUF-125A drives SA9/SA10 before BUF-TL drives SA1-SA8, at
//   {SA10, SA9, FF}. A real 2114 or 2102 needs a far longer write pulse.
//   The reference does not model the glitches: it marks those cells
//   unknown until written properly, and
//   likewise the cell at SA when the DP8350 clears 74-B while /WR is low
//   (WE_V, from Q, falls a gate before MUX-ROW, from /Q, deselects), and
//   when the screen RAMs are read at such a cell the data side is not
//   compared (the count is printed as "at a glitched cell").
// - When the DP8350 clears 74-B in the middle of a step (after the bench
//   picked the phase), the phase, RAM Address Enable and the screen RAMs'
//   address all change mid-step; the reference does not follow that, and the
//   data side of that step is not compared (the count is printed).
`timescale 1ns/1ps
`default_nettype none
module tb_board_cpu;
    parameter integer LOOPS = 100;
    parameter integer STEPS = 20000;
    parameter integer SEED = 20261126;
    localparam integer V1OFF = 4096, V2OFF = 5120, V3OFF = 6144, V4OFF = 7168;

    // ---- bench-driven inputs
    reg x1 = 0, cpu_rst_n = 0, crtc_rst_n = 0, part_b = 0;
    // CNT (74161) /LOAD comes from Q4-C, an unidentified "1/4" part (U3), so
    // part A holds it high. In part B the 8035's pins are forced and its clock
    // does not matter, so /LOAD is driven low at random and CNT is checked
    // against the drawn data inputs: A and D open (high), B and C grounded,
    // so a load gives 9. This checks the drawn wiring only, not a clock ratio.
    reg cnt_ld_n = 1, cnt_on = 0;
    reg [3:0] rcnt = 0;
    wire cnt_rco;
    integer ncnt_ld = 0, ncnt_rco = 0;
    reg [7:0] a1 = 8'h00;                 // connector A1, pads 1, 3, 5, 6, 7, 8, 9, 10 (bits 0..7)
    reg [6:0] dip = 7'h7f;                // DIP 1..7 lines (a closed switch reads 0)
    reg cf6 = 1, cf7 = 1, cf2 = 1;        // coin inputs F6, F7, F2 (a coin pulls low)
    reg lv_d0 = 1;
    reg a6p = 0, a7p = 0;                 // part B: pads A2, A1 (2102 data in)
    reg q4b13 = 0, q4b14 = 0, q4a16 = 0;  // 74-B, LATCH-V and SHIFT-V clocks
    // part B: the CPU's pins, forced
    reg [2:0] f_p1 = 3'b111;              // P12, P11, P10
    reg [7:0] f_p2 = 8'hff;
    reg f_rd = 1, f_wr = 1, f_ale = 0;
    // the forced pins, as whole wires (Icarus evaluates a forced bit-select once)
    wire fp10 = f_p1[0], fp11 = f_p1[1], fp12 = f_p1[2], fp2_0 = f_p2[0], fp2_1 = f_p2[1], fp2_2 = f_p2[2], fp2_3 = f_p2[3], fp2_4 = f_p2[4], fp2_5 = f_p2[5], fp2_6 = f_p2[6], fp2_7 = f_p2[7];
    // bus drives from the pads: SD bits 0..7 = VA4, VA5, VA6, VA7, VA8, VA9,
    // SDA (74LS138 A), SDB (74LS138 B)
    reg [7:0] sd_oe = 0, sd_val = 0;
    reg [7:0] vd_oe = 0, vd_val = 0;      // VD0..VD7 (VD7 on pad C23)
    reg db_oe = 0, cv_oe = 0, cv_val = 1, g1v_oe = 0, g1v_val = 1;
    reg [7:0] db_val = 0;

    wire rd_n, wr_n, ale, psen_n;
    wire [7:0] a2;
    wire f5, f4, f3, c16, sel_d, c41, g2a, video, sync;
    wire q74b_o, t74c, sh_ld, we_v_pad;
    wire [3:0] va03;
    wire [7:0] sd;
    wire [7:0] vd;
    wire cv, g1v;
    wire rom_a6, rom_a7;
    wire [7:0] db;

    genvar gi;
    generate for (gi = 0; gi < 8; gi = gi + 1) begin : g_sd
        assign sd[gi] = sd_oe[gi] ? sd_val[gi] : 1'bz;
    end endgenerate
    assign vd = vd_oe[0] ? vd_val : 8'bz;
    assign db = db_oe ? db_val : 8'bz;
    assign cv = cv_oe ? cv_val : 1'bz;
    assign g1v = g1v_oe ? g1v_val : 1'bz;
    always #10 x1 = ~x1;

    monza_sheet_cpu dut(
        .CPU_PWR_ICCPU_pin4(cpu_rst_n), .CPU_Q4_ICCNT_pin9(cnt_ld_n), .ICCNT_pin15_CPU_Q4(cnt_rco),
        .A2_ROM_A6(rom_a6), .A1_ROM_A7(rom_a7),
        .A1_1_ICBUF_A1_pin2(a1[0]), .A1_3_ICBUF_A1_pin4(a1[1]), .A1_5_ICBUF_A1_pin6(a1[2]),
        .A1_6_ICBUF_A1_pin8(a1[3]), .A1_7_ICBUF_A1_pin12(a1[4]), .A1_8_ICBUF_A1_pin14(a1[5]),
        .A1_9_ICBUF_A1_pin16(a1[6]), .A1_10_ICBUF_A1_pin18(a1[7]),
        .CPU_SW1_DIP1(dip[0]), .CPU_SW1_DIP2(dip[1]), .CPU_SW1_DIP3(dip[2]), .CPU_SW1_DIP4(dip[3]),
        .CPU_SW1_DIP5(dip[4]), .CPU_SW1_DIP6(dip[5]), .CPU_SW1_DIP7(dip[6]),
        .F6_COIN_F6(cf6), .F7_COIN_F7(cf7), .F2_COIN_F2(cf2),
        .CPU_Q4_STB17(rd_n), .CPU_Q4_STB18(wr_n),
        .CPU_PWR_ICCRTC_pin15(crtc_rst_n), .CPU_XTAL_ICCRTC_pin22(x1),
        .CPU_Q4_IC74B_pin11(q4b13), .CPU_Q4_ICSHIFTV_pin7(q4a16), .CPU_Q4_ICLATCHV_pin11(q4b14),
        .CPU_UNC_LV_D0(lv_d0),
        .ICCPU_pin11_ALE(ale), .ICCPU_pin9_PSEN_n(psen_n), .ICCPU_pin8_RD_n(rd_n), .ICCPU_pin10_WR_n(wr_n),
        .ICLATCH_A2_pin2_A2_1(a2[0]), .ICLATCH_A2_pin5_A2_3(a2[1]), .ICLATCH_A2_pin6_A2_5(a2[2]),
        .ICLATCH_A2_pin9_A2_7(a2[3]), .ICLATCH_A2_pin12_A2_9(a2[4]), .ICLATCH_A2_pin15_A2_11(a2[5]),
        .ICLATCH_A2_pin16_A2_13(a2[6]), .ICLATCH_A2_pin19_A2_14(a2[7]),
        .F5_MTR_F5(f5), .F4_MTR_F4(f4), .F3_MTR_F3(f3),
        .ICOR_b_pin11_C16(c16), .ICOR_d_pin6_SEL_D(sel_d),
        .ICMUXROW_pin7_C41(c41), .ICMUXROW_pin9_G2A_V(g2a),
        .IC74B_pin9_Q74B(q74b_o), .IC74C_pin8_T74C(t74c), .ICOR_f_pin6_SH_LD(sh_ld),
        .ICAND3_a_pin6_VIDEO(video), .ICAND3_b_pin8_SYNC(sync),
        .ICMUXVA_pin4_VA0(va03[0]), .ICMUXVA_pin7_VA1(va03[1]), .ICMUXVA_pin9_VA2(va03[2]),
        .ICMUXVA_pin12_VA3(va03[3]),
        .A9_DB0(db[0]), .A10_DB1(db[1]), .A11_DB2(db[2]), .A18_DB3(db[3]),
        .A17_DB4(db[4]), .A16_DB5(db[5]), .A15_DB6(db[6]), .A14_DB7(db[7]),
        .ICDECV_pin6_G1V(g1v), .ICDECV_pin3_CV(cv),
        .C22_VA4(sd[0]), .C21_VA5(sd[1]), .C20_VA6(sd[2]), .C33_VA7(sd[3]), .C34_VA8(sd[4]),
        .C35_VA9(sd[5]), .C40_SDA(sd[6]), .C36_SDB(sd[7]),
        .C10_VD0(vd[0]), .C17_VD1(vd[1]), .C12_VD2(vd[2]), .C_NN_VD3(vd[3]), .C15_VD4(vd[4]),
        .C14_VD5(vd[5]), .C24_VD6(vd[6]), .C23_VD7(vd[7]), .ICOR_g_pin3_WE_V(we_v_pad));

    defparam dut.icrom0.OFFSET = 0;
    defparam dut.icrom1.OFFSET = 1024;
    defparam dut.icrom2.OFFSET = 2048;
    defparam dut.icrom3.OFFSET = 3072;
    defparam dut.icrom_v1.OFFSET = V1OFF;
    defparam dut.icrom_v2.OFFSET = V2OFF;
    defparam dut.icrom_v3.OFFSET = V3OFF;
    defparam dut.icrom_v4.OFFSET = V4OFF;
    // a short frame: 25 characters of 7 dots, 2 rows of 10 lines, 10 blanking lines
    defparam dut.iccrtc.crtc.CHARS_TOTAL = 25;
    defparam dut.iccrtc.crtc.CHARS_VIDEO = 20;
    defparam dut.iccrtc.crtc.ROWS = 2;
    defparam dut.iccrtc.crtc.F0_VBLANK = 10;
    defparam dut.iccrtc.crtc.F0_VS_DELAY = 2;
    defparam dut.iccrtc.crtc.F0_VS_WIDTH = 3;
    defparam dut.iccrtc.crtc.LRC_WIDTH = 5;
    defparam dut.iccrtc.crtc.HS_WIDTH = 10;

    // U1 (bench choice, part A): the missing link from the latch's Q6/Q7
    assign rom_a6 = part_b ? a6p : dut.iclatchadr.p16;
    assign rom_a7 = part_b ? a7p : dut.iclatchadr.p19;

    // ---- the program, put in ROM0 (assembled by hand; see the header)
    reg [7:0] prog [0:1023];
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    integer k;
    initial begin
        for (k = 0; k < 1024; k = k + 1) prog[k] = 8'h00;
        // 000 JMP 009; 003 JMP 04A (interrupt); 009 MOV R0,#80; JMP 010
        prog[0] = 8'h04; prog[1] = 8'h09; prog[3] = 8'h04; prog[4] = 8'h4A; prog[7] = 8'h93;
        prog[9] = 8'hB8; prog[10] = 8'h80; prog[11] = 8'h04; prog[12] = 8'h10;
        prog[16] = 8'h23; prog[17] = 8'hF5; prog[18] = 8'h39;
        prog[19] = 8'h80; prog[20] = 8'hAF; prog[21] = 8'h90; prog[22] = 8'h23; prog[23] = 8'hEF; prog[24] = 8'h39; prog[25] = 8'h80; prog[26] = 8'hA9;
        prog[27] = 8'h23; prog[28] = 8'hF7; prog[29] = 8'h39; prog[30] = 8'hF9; prog[31] = 8'h90; prog[32] = 8'h27; prog[33] = 8'h26; prog[34] = 8'h25;
        prog[35] = 8'h43; prog[36] = 8'h01; prog[37] = 8'h46; prog[38] = 8'h29; prog[39] = 8'h43; prog[40] = 8'h02; prog[41] = 8'h90; prog[42] = 8'h3C;
        prog[43] = 8'h23; prog[44] = 8'hEF; prog[45] = 8'h39; prog[46] = 8'h80; prog[47] = 8'hA9; prog[48] = 8'h23; prog[49] = 8'hF7; prog[50] = 8'h39;
        // 03A MOV A,#FB (P12 low); OUTL P1,A
        prog[51] = 8'hF9; prog[52] = 8'h90; prog[53] = 8'hFE; prog[54] = 8'h90; prog[55] = 8'h05; prog[56] = 8'hFF; prog[57] = 8'h3A; prog[58] = 8'h23;
        prog[59] = 8'hFB; prog[60] = 8'h39; prog[61] = 8'h18; prog[62] = 8'h80; prog[63] = 8'hA9; prog[64] = 8'h23; prog[65] = 8'hF7; prog[66] = 8'h39;
        prog[67] = 8'hF9; prog[68] = 8'h90; prog[69] = 8'h23; prog[70] = 8'hFF; prog[71] = 8'h39; prog[72] = 8'h04; prog[73] = 8'h10; prog[74] = 8'h1E;
        prog[75] = 8'h86; prog[76] = 8'h4B; prog[77] = 8'h93;
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "tb_board_cpu: missing +ROM");
        $readmemh(path, image);
        #1;
        for (k = 0; k < 1024; k = k + 1) dut.icrom0.image[k] = prog[k];
    end

    function [7:0] rev(input [7:0] v);
        integer i;
        begin for (i = 0; i < 8; i = i + 1) rev[i] = v[7 - i]; end
    endfunction

    // ---- 74-B (/CLR = /Clear Line Counter) and 74-C, clocked by 74-B's /Q
    wire [3:0] lc = {dut.iccrtc.p6, dut.iccrtc.p7, dut.iccrtc.p8, dut.iccrtc.p9};
    wire lrc = dut.iccrtc.p13, vs = dut.iccrtc.p4, vb = dut.iccrtc.p2, lvsr_n = dut.iccrtc.p18,
         clc_n = dut.iccrtc.p10, qh = dut.icshiftv.p13;
    reg rq74b = 0, rq74c = 0;
    wire rae = rq74b;                     // DP8350 37 is on 74-B Q
    realtime t_q74 = 0, t_step0 = 0;      // last 74-B change; start of the part B step
    task set74b(input v);
        begin
            if (rq74b && !v) rq74c = ~rq74c;   // /Q rises
            // Q falling with /WR low: WE_V falls a gate before MUX-ROW
            // deselects the screen RAMs, a glitch write at SA (see the header)
            if (part_b && rq74b && !v && !f_wr) begin eval_ref; tnt[r_sa] = 1; end
            if (rq74b != v) t_q74 = $realtime;
            rq74b = v;
        end
    endtask
    always @(clc_n) if (clc_n === 1'b0) begin #3.5; set74b(1'b0); end
    always @(posedge q4b13) if (clc_n === 1'b1) begin #3.5; set74b(~rq74b); end

    // ================================================================ part A
    // ---- reference: coin latches (preset by a coin, cleared at PROG's rise)
    reg q6 = 0, q7 = 0, q2 = 0;
    always @(cf6) if (!cf6) q6 <= #4 1'b1;
    always @(cf7) if (!cf7) q7 <= #4 1'b1;
    always @(cf2) if (!cf2) q2 <= #4 1'b1;
    always @(posedge dut.iccpu.p25) begin
        if (cf6) q6 <= #4 1'b0;
        if (cf7) q7 <= #4 1'b0;
        if (cf2) q2 <= #4 1'b0;
    end

    // ---- reference: Vertical Sync falls (/INT), with their times
    integer falls = 0;
    realtime fall_t [0:4095];
    always @(negedge dut.iccrtc.p4) if ($realtime > 0 && falls < 4096) begin fall_t[falls] = $realtime; falls = falls + 1; end
    function integer falls_by(input realtime t);
        integer i;
        begin falls_by = 0; for (i = 0; i < falls; i = i + 1) if (fall_t[i] <= t) falls_by = i + 1; end
    endfunction

    // ---- reference: the character generator as step 6 reads it
    function [7:0] chargen(input [7:0] p2, input [7:0] r, input d0);
        reg [9:0] va;
        reg [2:0] y;
        reg [7:0] v;
        begin
            va = {p2[4:0], r[4:0]};           // VA9 = P24 ... VA5 = P20, VA4..VA0 = latched R0
            y = {r[6], p2[6], p2[5]};         // 74LS138 C (A6 by BUF-125B), B (P26), A (P25)
            if (!r[7]) v = 8'hff;             // G1 (A7 by BUF-125B) low: nothing drives, the bus reads high
            else case (y)
                3'd5: v = rev(image[V2OFF + va]);
                3'd6: v = rev(image[V3OFF + va]);
                3'd7: v = rev(image[V4OFF + va]);
                3'd0, 3'd1: v = 8'h00;        // RAM-V3/V4, V5/V6: never written
                default: v = 8'hff;           // Y2, Y3: nothing drives, the bus reads high
            endcase
            chargen = {v[7:1], d0};           // DB0 comes from LATCH-V D0's net only
        end
    endfunction

    // ---- the A2 writes
    integer errors = 0, checks = 0, writes = 0, loops = 0, step = 0, seed, ints_seen = 0;
    integer lo_n, hi_n, dv;
    reg [7:0] got, v5_prev, a1_used, r0 = 8'h80, rnext;
    realtime t5_prev = 0;
    reg d0_used;
    task check8(input [255:0] what, input [7:0] g_in, input [7:0] w_in);
        reg [7:0] w, g;
        integer b;
        begin
            w = w_in;
            g = g_in;
`ifdef SYNC_CELLS
            for (b = 0; b < 8; b = b + 1) if (w[b] === 1'bz) w[b] = 1'b1;
            for (b = 0; b < 8; b = b + 1) if (g[b] === 1'bz) g[b] = 1'b1;
`endif
            checks = checks + 1;
            if (g !== w) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL loop %0d t=%0t: %0s = %h, reference %h", loops, $realtime, what, g, w);
            end
        end
    endtask
    always @(posedge dut.iclatch_a2.p11) if (cpu_rst_n && !part_b) begin   // not the edge at power-up
        #10;
        got = a2;
        step = step + 1;
        writes = writes + 1;
        case (step)
            1: begin a1_used = a1; check8("A2 after step 1 (A1 echo)", got, a1); end
            2: check8("A2 after step 2 (switches, coins)", got, {q2, q7, q6, dip[4:0]});
            3: check8("A2 after step 3 (T1, T0)", got, {6'd0, dip[6], dip[5]});
            4: check8("A2 after step 4 (coins after PROG)", got, {q2, q7, q6, dip[4:0]});
            5: begin
                // interrupts counted since the last step 5: each Vertical Sync
                // fall is counted within 20 us
                if (loops >= 2) begin
                    lo_n = falls_by($realtime - 20000) - falls_by(t5_prev);
                    hi_n = falls_by($realtime) - falls_by(t5_prev - 20000);
                    dv = (got - v5_prev) & 8'hff;
                    checks = checks + 1;
                    if (dv < lo_n || dv > hi_n) begin
                        errors = errors + 1;
                        if (errors <= 20) $display("FAIL loop %0d: interrupt count went up by %0d, reference %0d..%0d",
                                                    loops, dv, lo_n, hi_n);
                    end
                    ints_seen = ints_seen + dv;
                end
                v5_prev = got; t5_prev = $realtime;
                d0_used = lv_d0;
            end
            6: begin
                r0 = r0 + 8'd1;               // INC R0 before the read
                check8("A2 after step 6 (character data)", got, chargen(a1_used, r0, d0_used));
                step = 0;
                loops = loops + 1;
                // new inputs for the next loop, and coin pulses
                a1 = $random(seed);
                rnext = r0 + 8'd1;
                if (rnext[6] && a1[6:5] == 2'b00) a1[5] = 1'b1;    // never Y4 (U12)
                dip = $random(seed);
                lv_d0 = $random(seed);
                if ($random(seed) & 1) begin cf6 = 0; #100 cf6 = 1; end
                if ($random(seed) & 1) begin cf7 = 0; #100 cf7 = 1; end
                if ($random(seed) & 1) begin cf2 = 0; #100 cf2 = 1; end
            end
        endcase
    end

    // ---- gates on the CPU's pins, compared whenever their inputs have settled
    wire p10 = dut.iccpu.p27, p11 = dut.iccpu.p28, p12 = dut.iccpu.p29;
    wire [7:0] p2 = {dut.iccpu.p38, dut.iccpu.p37, dut.iccpu.p36, dut.iccpu.p35,
                     dut.iccpu.p24, dut.iccpu.p23, dut.iccpu.p22, dut.iccpu.p21};
    wire [7:0] lq = {dut.iclatchadr.p19, dut.iclatchadr.p16, dut.iclatchadr.p15, dut.iclatchadr.p12,
                     dut.iclatchadr.p9, dut.iclatchadr.p6, dut.iclatchadr.p5, dut.iclatchadr.p2};
    // probes on nets that have no pad
    wire sel_sr = dut.icmuxrow.p4, we_v = dut.icor_g_a.p3, stl = dut.icand_a_c.p8,
         sva = dut.icand_b_d.p11, sel_c = dut.icor_c_a.p3, bufb_g1 = dut.icor_a_c.p8,
         bufva_g2 = dut.icbufva.p19, t74b = dut.ic74b_b.p8;
    wire [32:0] srcs = {p10, p11, p12, p2, lq, lc, lrc, vs, vb, qh, rd_n, wr_n, cf6, cf7, cf2, rq74b};
    realtime t_src = 0;
    always @(srcs) t_src = $realtime;
    always @(posedge dut.ICCRTC_pin23_DRC) if (cnt_on) begin
        if (!cnt_ld_n) begin rcnt = 4'd9; ncnt_ld = ncnt_ld + 1; end
        else rcnt = rcnt + 4'd1;
    end
    always @(negedge dut.ICCRTC_pin23_DRC) if (cnt_on) begin
        check1("CNT QB at INV-CLK 13", dut.ICCNT_pin13_ICINVCLK_pin13, rcnt[1]);
        check1("8035 XTAL1 (INV-CLK 12)", dut.ICINVCLK_pin12_ICCPU_pin2, ~rcnt[1]);
        check1("CNT RCO", cnt_rco, rcnt == 4'hf);
        if (rcnt == 4'hf) ncnt_rco = ncnt_rco + 1;
        cnt_ld_n = ({$random(seed)} % 8) != 0;
    end

    task check1(input [255:0] what, input g_in, input w_in);
        reg w, g;
        begin
            w = w_in;
            g = g_in;
`ifdef SYNC_CELLS
            if (w === 1'bz) w = 1'b1;
            if (g === 1'bz) g = 1'b1;
`endif
            checks = checks + 1;
            if (g !== w) begin
                errors = errors + 1;
                if (errors <= 60) $display("FAIL t=%0t: %0s = %b, reference %b", $realtime, what, g, w);
            end
        end
    endtask
    // the gates of the I/O map, from the CPU's pins and the 74-B phase
    reg e_stl, e_sva, e_s;
    task check_gates;
        begin
            e_stl = (p10 | wr_n) & (p10 | rd_n);
            e_sva = (p12 | wr_n) & (p12 | rd_n);
            e_s = ~rq74b;                     // MUX-ROW S = 74-B /Q
            check1("C16 (P11 or strobe 18)", c16, p11 | wr_n);
            check1("C43 (P10 or strobe 17)", sel_d, p10 | rd_n);
            check1("OR-c, BUF-D /G1 (P12 or strobe 18)", sel_c, p12 | wr_n);
            check1("OR-a, BUF-B /G1 (P10 or strobe 18)", bufb_g1, p10 | wr_n);
            check1("AND-a (STL: BUF-TL, BUF-125A enables)", stl, e_stl);
            check1("AND-b (SVA: MUX-VA S, BUF-125B enables)", sva, e_sva);
            check1("BUF-VA /G2 (on SVA)", bufva_g2, e_sva);
            check1("74-B /Q (MUX-ROW S)", t74b, e_s);
            check1("MUX-ROW 1Y (screen RAM select)", sel_sr, e_s ? p10 : 1'b0);
            check1("C41 (MUX-ROW 2Y)", c41, e_s ? p11 : 1'b0);
            check1("74LS138 /G2A, C39 (MUX-ROW 3Y)", g2a, e_s ? p12 : 1'b0);
            check1("WE_V (OR-g: 74-B Q or /WR)", we_v, rq74b | wr_n);
            check1("C27 (WE_V)", we_v_pad, rq74b | wr_n);
            check1("VA0", va03[0], e_sva ? lc[0] : lq[0]);
            check1("VA1", va03[1], e_sva ? lc[1] : lq[1]);
            check1("VA2", va03[2], e_sva ? lc[2] : lq[2]);
            check1("VA3", va03[3], e_sva ? lc[3] : lq[3]);
            check1("74-B Q", q74b_o, rq74b);
            check1("74-C /Q (to Q4-C 1)", t74c, ~rq74c);
            check1("SYNC (C45)", sync, lrc & vs);
        end
    endtask
    always #29.3 if (cpu_rst_n && !part_b && $realtime - t_src > 2.0) begin
        check1("F5 (meter, coin F6)", f5, cf6);
        check1("F4 (meter, coin F7)", f4, cf7);
        check1("F3 (meter, coin F2)", f3, cf2);
        check_gates;
        if (!e_sva) begin                     // BUF-VA, and BUF-125B onto C and G1
            check1("VA4 (BUF-VA, A4)", sd[0], lq[4]);
            check1("VA5 (BUF-VA, P20)", sd[1], p2[0]);
            check1("VA6 (BUF-VA, P21)", sd[2], p2[1]);
            check1("VA7 (BUF-VA, P22)", sd[3], p2[2]);
            check1("VA8 (BUF-VA, P23)", sd[4], p2[3]);
            check1("VA9 (BUF-VA, P24)", sd[5], p2[4]);
            check1("SDA (BUF-VA, P25)", sd[6], p2[5]);
            check1("SDB (BUF-VA, P26)", sd[7], p2[6]);
        end
        check1("C (BUF-125B 3Y, A6)", cv, e_sva ? 1'bz : lq[6]);
        check1("G1 (BUF-125B 4Y, A7)", g1v, e_sva ? 1'bz : lq[7]);
        check1("VIDEO (C44)", video, ~qh & lrc & ~vb);
    end

    // ================================================================ part B
    // ---- reference state
    reg [3:0] mc1 [0:1023];               // RAM-C1 {pin 11, 12, 13, 14}
    reg [3:0] mc2 [0:1023];               // RAM-C2 {pin 11, 12, 13, 14}
    reg mb1 [0:1023];
    reg mb2 [0:1023];
    reg tnt [0:1023];                     // a screen-RAM cell the glitch writes may have changed
    reg [3:0] mvl [0:3071];               // RAM-V1, V3, V5: VD3..VD0
    reg [3:0] mvh [0:3071];               // RAM-V2, V4, V6: VD7..VD4
    reg [7:0] lv = 0, sh = 0;             // LATCH-V Q7..Q0; SHIFT-V H..A
    initial for (k = 0; k < 1024; k = k + 1) begin mc1[k] = 0; mc2[k] = 0; mb1[k] = 0; mb2[k] = 0; tnt[k] = 0; end
    initial for (k = 0; k < 3072; k = k + 1) begin mvl[k] = 0; mvh[k] = 0; end

    // the DP8350's address outputs A1..A10 (pins 35..26), and when they last changed
    wire [9:0] crtc_a = {dut.iccrtc.p26, dut.iccrtc.p27, dut.iccrtc.p28, dut.iccrtc.p29, dut.iccrtc.p30,
                         dut.iccrtc.p31, dut.iccrtc.p32, dut.iccrtc.p33, dut.iccrtc.p34, dut.iccrtc.p35};
    realtime t_ca = 0;
    always @(crtc_a) t_ca = $realtime;
    // a ROM shows its address of 10 ns before: the line counter as it was
    reg [3:0] lc_old = 0, lc_now = 0;
    realtime t_lc = 0;
    always @(lc) begin lc_old = lc_now; lc_now = lc; t_lc = $realtime; end

    // ---- reference buses, from the forced pins, the bench's drives and the memories
    reg r_stl, r_sva, r_s, r_sel, r_we, r_selc, r_ora, r_ore, r_g2a, r_yen, r_sd_by_ram;
    reg [9:0] r_sa;                       // screen-RAM address SA1..SA10 (an undriven line reads high)
    reg r_sa_on;                          // SA driven
    reg [7:0] r_sd, r_sdz, r_vd, r_vdz, r_db, r_dbz;
    reg [9:0] r_va;
    reg r_cv, r_cvz, r_g1, r_g1z;
    reg [2:0] r_y;
    reg [3:0] r_c1, r_c2;
    integer r_pair;
    task eval_ref;
        integer j;
        reg [7:0] rom;
        begin
            r_stl = (f_p1[0] | f_wr) & (f_p1[0] | f_rd);
            r_sva = (f_p1[2] | f_wr) & (f_p1[2] | f_rd);
            r_s = ~rq74b;
            r_sel = r_s ? f_p1[0] : 1'b0;      // low: the four screen RAMs selected
            r_we = rq74b | f_wr;               // low: write
            r_selc = f_p1[2] | f_wr;           // BUF-D /G1
            r_ora = f_p1[0] | f_wr;            // BUF-B /G1
            r_ore = f_p1[2] | f_rd;            // BUF-E /G1
            r_g2a = r_s ? f_p1[2] : 1'b0;
            // SA: BUF-TL (A0-A4, P20-P22) and BUF-125A (P23, P24), or the DP8350
            r_sa_on = 0; r_sa = 10'h3ff;
            if (!r_stl) begin r_sa = {f_p2[4:0], lq[4:0]}; r_sa_on = 1; end
            if (rae) begin r_sa = crtc_a; r_sa_on = 1; end
            r_c1 = mc1[r_sa]; r_c2 = mc2[r_sa];
            // SD: pads, the screen RAMs (read), BUF-VA, BUF-B
            for (j = 0; j < 8; j = j + 1) begin r_sdz[j] = sd_oe[j]; r_sd[j] = sd_oe[j] ? sd_val[j] : 1'b1; end
            r_sd_by_ram = !r_sel && r_we;
            if (r_sd_by_ram) begin            // RAM-C1 14, 13, 12, 11 on SDB, SDA, VA9, VA8; RAM-C2 on VA7, VA6, VA5, VA4
                r_sd = {r_c1[0], r_c1[1], r_c1[2], r_c1[3], r_c2[0], r_c2[1], r_c2[2], r_c2[3]};
                r_sdz = 8'hff;
            end
            if (!r_sva) begin r_sd = {f_p2[6:0], lq[4]}; r_sdz = 8'hff; end
            r_db = db_oe ? db_val : 8'hff; r_dbz = db_oe ? 8'hff : 8'h00;
            if (!r_ora) begin r_sd = r_db; r_sdz = 8'hff; end
            // C and G1: pads, the 2102s' DATA OUT, BUF-125B
            r_cvz = cv_oe; r_cv = cv_oe ? cv_val : 1'b1;
            r_g1z = g1v_oe; r_g1 = g1v_oe ? g1v_val : 1'b1;
            if (!r_sel) begin
                r_cv = r_we ? mb1[r_sa] : a6p; r_cvz = 1;
                r_g1 = r_we ? mb2[r_sa] : a7p; r_g1z = 1;
            end
            if (!r_sva) begin r_cv = lq[6]; r_cvz = 1; r_g1 = lq[7]; r_g1z = 1; end
            r_yen = r_g1 && !r_g2a;
            r_y = {r_cv, r_sd[7], r_sd[6]};
            r_va = {r_sd[5], r_sd[4], r_sd[3], r_sd[2], r_sd[1], r_sd[0], r_sva ? lc : lq[3:0]};
            // VD: pads, BUF-D, the character RAMs (read), the ROMs
            r_vdz = vd_oe; r_vd = vd_oe[0] ? vd_val : 8'hff;
            if (!r_selc) begin r_vd = r_db; r_vdz = 8'hff; end
            r_pair = !r_yen ? -1 : r_y == 3'd4 ? 0 : r_y == 3'd0 ? 1 : r_y == 3'd1 ? 2 : -1;
            if (r_pair >= 0 && r_we) begin
                r_vd = {mvh[r_pair * 1024 + r_va], mvl[r_pair * 1024 + r_va]}; r_vdz = 8'hff;
            end
            if (r_yen && r_y >= 3'd5) begin
`ifdef SYNC_CELLS
                // the synthesizable ROMs answer on the clock (2 ns) after their address
                j = (r_sva && $realtime - t_lc < 4) ? {r_va[9:4], lc_old} : r_va;
`else
                j = (r_sva && $realtime - t_lc < 10.5) ? {r_va[9:4], lc_old} : r_va;
`endif
                rom = r_y == 3'd5 ? image[V2OFF + j] : r_y == 3'd6 ? image[V3OFF + j] : image[V4OFF + j];
                r_vd = rev(rom); r_vdz = 8'hff;
            end
            // DB: pads, BUF-E (VD7..VD1 and LATCH-V D0's net)
            if (!r_ore) begin r_db = {r_vd[7:1], lv_d0}; r_dbz = 8'hff; end
        end
    endtask
    task write_ref;
        begin
            eval_ref;
            if (!r_sel && !r_we) begin
                // the glitches at the start of the strobe: SA undriven, or
                // SA9/SA10 (BUF-125A) driven before SA1-SA8 (BUF-TL)
                tnt[10'h3ff] = 1; tnt[{r_sa[9:8], 8'hff}] = 1;
                tnt[r_sa] = 0;
                mc1[r_sa] = {r_sd[4], r_sd[5], r_sd[6], r_sd[7]};
                mc2[r_sa] = {r_sd[0], r_sd[1], r_sd[2], r_sd[3]};
                mb1[r_sa] = a6p;
                mb2[r_sa] = a7p;
            end
            if (r_pair >= 0 && !r_we) begin mvl[r_pair * 1024 + r_va] = r_vd[3:0]; mvh[r_pair * 1024 + r_va] = r_vd[7:4]; end
        end
    endtask
    // is the reference sure of the data side at time t (the DP8350 has not
    // just moved the address of RAMs that drive it)?
    reg data_ok, float_rd;
    task data_ok_at(input realtime t);
        begin
            eval_ref;
            data_ok = !(rae && r_sd_by_ram && t - t_ca < 10.5);
            float_rd = !r_sel && r_we && tnt[r_sa];
            if (float_rd) data_ok = 0;
        end
    endtask

    integer bsteps = 0, nsw = 0, ncw = 0, nsr = 0, ncr = 0, ndisp = 0, ncrtc = 0, nrom = 0, nmem = 0;
    integer nlatch = 0, nshift = 0, nload = 0, nskip = 0, nfloat = 0, nphase = 0, mode = -1, i, e0;
    task compare_b;
        reg [7:0] y_out, want_y;
        reg [9:0] want_a;
        begin
            data_ok_at($realtime);
            check_gates;
            // the screen RAMs' address pins, against SA
            want_a = r_sa_on ? r_sa : 10'bz;
            check8("RAM-C1 A0-A7 (pins 5 6 7 4 3 2 1 17)",
                   {dut.icram_c1.p17, dut.icram_c1.p1, dut.icram_c1.p2, dut.icram_c1.p3,
                    dut.icram_c1.p4, dut.icram_c1.p7, dut.icram_c1.p6, dut.icram_c1.p5}, want_a[7:0]);
            check1("RAM-C1 A8 (16)", dut.icram_c1.p16, want_a[8]);
            check1("RAM-C1 A9 (15)", dut.icram_c1.p15, want_a[9]);
            check8("RAM-C2 A0-A7",
                   {dut.icram_c2.p17, dut.icram_c2.p1, dut.icram_c2.p2, dut.icram_c2.p3,
                    dut.icram_c2.p4, dut.icram_c2.p7, dut.icram_c2.p6, dut.icram_c2.p5}, want_a[7:0]);
            check1("RAM-C2 A8", dut.icram_c2.p16, want_a[8]);
            check1("RAM-C2 A9", dut.icram_c2.p15, want_a[9]);
            check8("RAM-B1 A0-A7 (pins 8 4 5 6 7 2 1 16)",
                   {dut.icram_b1.p16, dut.icram_b1.p1, dut.icram_b1.p2, dut.icram_b1.p7,
                    dut.icram_b1.p6, dut.icram_b1.p5, dut.icram_b1.p4, dut.icram_b1.p8}, want_a[7:0]);
            check1("RAM-B1 A8 (15)", dut.icram_b1.p15, want_a[8]);
            check1("RAM-B1 A9 (14)", dut.icram_b1.p14, want_a[9]);
            check8("RAM-B2 A0-A7",
                   {dut.icram_b2.p16, dut.icram_b2.p1, dut.icram_b2.p2, dut.icram_b2.p7,
                    dut.icram_b2.p6, dut.icram_b2.p5, dut.icram_b2.p4, dut.icram_b2.p8}, want_a[7:0]);
            check1("RAM-B2 A8", dut.icram_b2.p15, want_a[8]);
            check1("RAM-B2 A9", dut.icram_b2.p14, want_a[9]);
            check1("RAM-B2 /CE (on 1Y)", dut.icram_b2.p13, r_sel);
            check1("RAM-C1 /CS (on 1Y)", dut.icram_c1.p8, r_sel);
            check1("RAM-V1 /WE (on WE_V)", dut.icram_v1.p10, r_we);
            check1("RAM-V6 /WE (on WE_V)", dut.icram_v6.p10, r_we);
            check1("RAM-B1 R/W (on WE_V)", dut.icram_b1.p3, r_we);
            // the data side, unless the DP8350 has just moved the selected RAMs' address
            if (t_q74 > t_step0 + 7.5) begin data_ok = 0; nphase = nphase + 1; end
            else if (float_rd) nfloat = nfloat + 1;
            else if (!data_ok) nskip = nskip + 1;
            else begin
                for (i = 0; i < 8; i = i + 1) check1("SD/VA pad", sd[i], r_sdz[i] ? r_sd[i] : 1'bz);
                check1("C (C37: RAM-B1 DATA OUT, BUF-125B 3Y)", cv, r_cvz ? r_cv : 1'bz);
                check1("G1 (C38: RAM-B2 DATA OUT, BUF-125B 4Y)", g1v, r_g1z ? r_g1 : 1'bz);
                want_y = r_yen ? ~(8'd1 << r_y) : 8'hff;
                y_out = {dut.icdecv.p7, dut.icdecv.p9, dut.icdecv.p10, dut.icdecv.p11,
                         dut.icdecv.p12, dut.icdecv.p13, dut.icdecv.p14, dut.icdecv.p15};
                check8("74LS138 Y7..Y0", y_out, want_y);
                for (i = 0; i < 8; i = i + 1) check1("VD pad", vd[i], r_vdz[i] ? r_vd[i] : 1'bz);
                check1("VD7 (at BUF-E A1)", dut.icbufe.p2, r_vdz[7] ? r_vd[7] : 1'bz);
                for (i = 0; i < 8; i = i + 1) check1("DB pad", db[i], r_dbz[i] ? r_db[i] : 1'bz);
            end
            check1("SH/LD (OR-f)", sh_ld, lvsr_n | ~rq74b);
            check1("VIDEO (C44)", video, ~sh[7] & lrc & ~vb);
        end
    endtask

    // latch an address into LATCH-ADR from the DB pads (ALE falls): 10 ns
    task load_addr(input [7:0] a);
        begin
            db_oe = 1; db_val = a;
            f_ale = 1; #4 f_ale = 0;
            #6;
        end
    endtask

    // the LATCH-V and SHIFT-V clocks of a read step: 37 ns, from 20k + 3
    task latch_shift;
        begin
            data_ok_at($realtime + 3);
            if (($random(seed) & 1) && data_ok) begin
                // the reference takes the bus 3 ns after the edge
                q4b14 = 1; #3 eval_ref; lv = {r_vd[7:1], lv_d0}; nlatch = nlatch + 1;
                #2 q4b14 = 0; #15;
            end else #20;
            // load {H..A} = {Q1, Q2, Q3, Q4, Q5, Q6, Q7, Q0} or shift
            if (({$random(seed)} % 5) < 3) begin
                q4a16 = 1; #3;
                if (!(lvsr_n | ~rq74b)) begin sh = {lv[1], lv[2], lv[3], lv[4], lv[5], lv[6], lv[7], lv[0]}; nload = nload + 1; end
                else sh = {sh[6:0], 1'b1};
                nshift = nshift + 1;
                #2 q4a16 = 0; #12;
            end else #17;
        end
    endtask

    // one random bit (a 1-bit term inside a concatenation)
    function rbit(input dummy);
        begin rbit = $random(seed); end
    endfunction

    // one step of part B (80 ns, from 20k + 1 to 20k + 0)
    task b_step;
        reg [7:0] a, d;
        begin
            t_step0 = $realtime;
            f_p1 = 3'b111; f_rd = 1; f_wr = 1;
            sd_oe = 0; vd_oe = 0; db_oe = 0; cv_oe = 0; g1v_oe = 0;
            a6p = $random(seed); a7p = $random(seed); lv_d0 = $random(seed);
            if ($random(seed) & 1) begin q4b13 = 1; #4 q4b13 = 0; #3; end else #7;   // the 74-B phase
            if (!rq74b) begin
                // ---- the CPU phase
                mode = {$random(seed)} % 5;
                a = $random(seed); f_p2 = $random(seed);
                if (mode == 1) a[6] = 1'b0;   // a character write: never Y4, never a ROM
                if (mode == 3 && a[6] && f_p2[6:5] == 2'b00) f_p2[5] = 1'b1;   // a read: never Y4
                load_addr(a);                 // to 20k + 17
                d = $random(seed);
                case (mode)
                0: begin                      // write the screen RAMs: P10 low, data from DB through BUF-B
                    if (a7p && a6p && !d[7] && !d[6]) a7p = 1'b0;      // never a word that selects Y4
                    f_p1 = {1'b1, rbit(0), 1'b0}; db_val = d;
                    #6 f_wr = 0; #10 write_ref; nsw = nsw + 1; #10 f_wr = 1;
                    #5 f_p1 = 3'b111; #5 db_oe = 0; #26;
                end
                1: begin                      // write a character RAM: P12 low, data from DB through BUF-D
                    f_p1 = {1'b0, rbit(0), 1'b1}; db_val = d;
                    #6 f_wr = 0; #10 write_ref; ncw = ncw + 1; #10 f_wr = 1;
                    #5 f_p1 = 3'b111; #5 db_oe = 0; #26;
                end
                2: begin                      // read the screen RAMs: P10 low, /RD
                    f_p1 = {1'b1, rbit(0), 1'b0};
                    if ($random(seed) & 1) db_oe = 0;
                    if ($random(seed) & 1) begin vd_oe = 8'hff; vd_val = $random(seed); end
                    #6 f_rd = 0; nsr = nsr + 1; #19;
                    latch_shift;
                end
                3: begin                      // read the character side onto DB: P12 low, /RD
                    f_p1 = {1'b0, rbit(0), 1'b1}; db_oe = 0;
                    f_rd = 0; eval_ref; f_rd = 1;
                    if (!(r_pair >= 0 || (r_yen && r_y >= 3'd5))) begin vd_oe = 8'hff; vd_val = $random(seed); end
                    else begin nmem = nmem + 1; if (r_yen && r_y >= 3'd5) nrom = nrom + 1; end
                    #6 f_rd = 0; ncr = ncr + 1; #19;
                    latch_shift;
                end
                default: begin                // idle: the pads and the DP8350's address
                    db_oe = $random(seed) & 1;
                    sd_oe = $random(seed); sd_val = $random(seed);
                    cv_oe = $random(seed); cv_val = $random(seed);
                    g1v_oe = $random(seed); g1v_val = $random(seed);
                    eval_ref;
                    if (!(r_pair >= 0 || (r_yen && r_y >= 3'd5)) && ($random(seed) & 1)) begin vd_oe = 8'hff; vd_val = $random(seed); end
                    #25;
                    latch_shift;
                end
                endcase
            end else begin
                // ---- the display phase: the screen RAMs are read, the 74LS138 follows them
                ndisp = ndisp + 1;
                f_p2 = $random(seed); f_rd = $random(seed); f_wr = ({$random(seed)} % 4) != 0;
                if (rae) ncrtc = ncrtc + 1;
                if ($random(seed) & 1) begin db_oe = 1; db_val = $random(seed); end
                eval_ref;
                // the DP8350's address moves within the step, so what the screen RAMs
                // select can change: the bench never drives the VD pads here
                if (r_pair >= 0 || (r_yen && r_y >= 3'd5)) nmem = nmem + 1;
                #35;
                latch_shift;
            end
            // compared at 20k + 0, when the DP8350's changes (at 20k + 11) and
            // what they ripple through (the dividers, a ROM's 10 ns access)
            // have settled
            e0 = errors;
            compare_b;
            if (errors != e0 && e0 < 60)
                $display("  step %0d: phase Q=%b mode %0d P1=%b P2=%h /RD=%b /WR=%b rae=%b LQ=%h SA=%h sd_oe=%h sel=%b we=%b sva=%b B-/G1=%b",
                         bsteps, rq74b, mode, f_p1, f_p2, f_rd, f_wr, rae, lq, r_sa, sd_oe, r_sel, r_we, r_sva, r_ora);
            #1;
            bsteps = bsteps + 1;
        end
    endtask

    initial begin
        seed = SEED;
        a1 = $random(seed); dip = $random(seed);
        #1000 crtc_rst_n = 1;
        #2000 cpu_rst_n = 1;
        wait (loops >= LOOPS);
        #100;
        if (ints_seen < LOOPS / 4) begin
            $display("FAIL tb_board_cpu: weak coverage: %0d interrupts in %0d loops", ints_seen, loops);
            errors = errors + 1;
        end
        // ---- part B, on the 20 ns grid of the DP8350's X1 (changes at +11)
        cpu_rst_n = 0;
        #5000;
        part_b = 1;
        force dut.iccpu.p27 = fp10;
        force dut.iccpu.p28 = fp11;
        force dut.iccpu.p29 = fp12;
        force dut.iccpu.p21 = fp2_0;
        force dut.iccpu.p22 = fp2_1;
        force dut.iccpu.p23 = fp2_2;
        force dut.iccpu.p24 = fp2_3;
        force dut.iccpu.p35 = fp2_4;
        force dut.iccpu.p36 = fp2_5;
        force dut.iccpu.p37 = fp2_6;
        force dut.iccpu.p38 = fp2_7;
        force dut.iccpu.p8 = f_rd;
        force dut.iccpu.p10 = f_wr;
        force dut.iccpu.p11 = f_ale;
        @(negedge dut.ICCRTC_pin23_DRC); rcnt = dut.iccnt.q; cnt_on = 1;
        @(posedge x1); #11;                   // now at 20k + 1
        while (bsteps < STEPS) b_step;
        cnt_on = 0; cnt_ld_n = 1;
        if (nsw < STEPS / 40 || ncw < STEPS / 40 || nsr < STEPS / 40 || ncr < STEPS / 40 || ndisp < STEPS / 10 ||
            nmem < STEPS / 40 || nrom < STEPS / 80 || ncrtc < STEPS / 20 || nload < STEPS / 200 || nlatch < STEPS / 10 ||
            nskip > STEPS / 10 || nfloat > STEPS / 10 || nphase > STEPS / 20 || ncnt_ld < STEPS / 4 || ncnt_rco < STEPS / 4) begin
            $display("FAIL tb_board_cpu: weak coverage in part B: %0d/%0d screen and %0d/%0d character writes/reads, %0d display, %0d memory reads (%0d ROM), %0d DP8350-addressed, %0d latch, %0d loads, %0d data sides not compared, %0d at a glitched cell, %0d with 74-B changing mid-step, CNT %0d loads, %0d RCO",
                     nsw, nsr, ncw, ncr, ndisp, nmem, nrom, ncrtc, nlatch, nload, nskip, nfloat, nphase, ncnt_ld, ncnt_rco);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_cpu: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_cpu: %0d checks: part A %0d program loops (%0d A2 writes, %0d interrupts); part B %0d steps (screen RAM %0d writes, %0d reads; character side %0d writes, %0d reads; %0d display-phase steps; %0d memory reads, %0d from ROM; %0d with the DP8350 addressing; %0d latch, %0d shift, %0d loads; data side not compared in %0d, in %0d at a glitched cell and in %0d with 74-B changing mid-step; CNT %0d loads, %0d RCO)",
                      checks, loops, writes, ints_seen, bsteps, nsw, nsr, ncw, ncr, ndisp, nmem, nrom, ncrtc, nlatch, nshift, nload, nskip, nfloat, nphase, ncnt_ld, ncnt_rco);
        $finish;
    end
endmodule
