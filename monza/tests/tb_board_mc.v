// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP logic board, sheet MC (My Car), generated from
// monza/board/netlist/sheet_mc.net, beside a behavioural reference written in
// this bench from the trace's "What the wiring settles" section and gate
// tables (monza/docs/trace/MY_CAR_TRACE.md), not from the netlist. Monza has
// no pin-wired reference, so this checks that the netlist does what the
// trace says the wiring does; it cannot find a reading the trace got wrong.
//
// Readings the reference follows as drawn: MC-161-1's data and MC-193's
// data float high (U1, U2: loads of 0x0F and 0x7F, see below); MC-161-3/-4 and
// MC-161-5/-6 are not cascaded, so each nibble counts on every clock (U3);
// MC-85-1's cascade inputs float high (U5); MC-107 is clocked by MC-161-5 QB
// and cleared by MC-157 4Y, by its pin numbers (U6, see below). The pins
// the trace did not follow were read on the scan on 12 December 2026
// (monza/docs/LOGIC_OPEN_READING.md), and the reference follows that reading:
// MC-139-1 /1G is MC-7410-5's output (U8); MC-157's A inputs are MC-161-4 QB,
// QC and MC-7411-2's output, its B inputs MC-161-5 QC, QD and MC-161-6 QA
// (U11; the trace had the B inputs shifted by one); MC-7410-5 pin 13 is
// MC-7404-5's output; MC-7411-3 pins 9 and 10 are on BLU and ROSSO.
//
// Timing as the cells give it: gates settle before a flip-flop's clock
// (every clock input ignores pulses under 3 ns, which delays it), and the
// 2708s answer 10 ns after their address. So a latch clocked from the dot
// counter takes ROM bytes from before the count but gate outputs from after
// it (MC-7474-1's D, MC-107's J). Real gate delays could order these
// differently; the trace does not settle it (U7).
//
// The bench runs FRAMES frames of LINES lines of DOTS dots. Between lines
// (ENDRIGA high) it makes CPU writes through MC-42-2 and steering pulses,
// and changes the other inputs; half way through each dot it compares every
// output with the reference.
`timescale 1ns/1ps
`default_nettype none
module tb_board_mc;
    parameter integer FRAMES = 60;
    parameter integer LINES = 40;
    parameter integer DOTS = 64;
    parameter integer SEED = 20261128;
    localparam integer T = 100;

    reg cp_dot = 0, endriga = 1, syn_q = 1;
    reg [7:0] dbn = 8'hff;
    reg [2:0] cpa = 3'd7;          // CPU A3, A4, A5 (pads A5, A4, A3)
    reg en15 = 1;                  // [15]
    reg w_n = 1, vol = 1, vol2 = 1;    // [47] W uP; VOLANTE (circle 40), circle 41
    reg buio = 0, fari = 0, l48 = 1, ruote = 0, bluv = 0;

    wire verde, blu, rosso, grigio, luci, mycar, cs_n, blank, l53;
    wire [7:0] lc;                 // [57'] .. [64]
    wire l56, l58, l59;

    monza_sheet_mc dut(
        .ICVT_7404_1_pin2_DB0_n(dbn[0]), .ICVT_7404_1_pin4_DB1_n(dbn[1]),
        .ICVT_7404_1_pin6_DB2_n(dbn[2]), .ICVT_7404_1_pin8_DB3_n(dbn[3]),
        .ICVT_7404_2_pin2_DB4_n(dbn[4]), .ICVT_7404_2_pin4_DB5_n(dbn[5]),
        .ICVT_7404_2_pin6_DB6_n(dbn[6]), .ICVT_7404_2_pin8_DB7_n(dbn[7]),
        .A5_CPU_A3(cpa[0]), .A4_CPU_A4(cpa[1]), .A3_CPU_A5(cpa[2]),
        .ICVT_7404_3_pin10_CP_DOT(cp_dot), .C26_CP_ENDRIGA(endriga),
        .ICROAD_7404_a_pin12_SYN_Q(syn_q), .ICROAD_374_1_pin12_BUIO(buio),
        .ICROAD_374_1_pin15_ACCENDE_FARI(fari), .L47_W_UP_n(w_n), .ICROAD_7432_e_pin8_L15(en15),
        .MC40_VOLANTE(vol), .MC41_ICMC_153_1_pin11(vol2),
        .MC43_CP_RUOTE(ruote), .MC47_BLU_VIDEO(bluv), .ICOC_7432_3_pin11_L48(l48),
        .ICMC_287_pin11_VERDE(verde), .ICMC_287_pin9_BLU(blu), .ICMC_287_pin10_ROSSO(rosso),
        .ICMC_287_pin12_GRIGIO_CHIARO(grigio), .ICMC_7408_7_pin8_LUCI(luci),
        .ICMC_153_2_pin7_MYCAR(mycar), .ICMC_7408_5_pin6_CS_MYCAR_n(cs_n),
        .ICMC_7410_6_pin8_BLANK(blank),
        .ICMC_161_1_pin14_L57(lc[0]), .ICMC_161_1_pin13_L58(lc[1]), .ICMC_161_1_pin12_L59(lc[2]),
        .ICMC_161_1_pin11_L60(lc[3]), .ICMC_161_2_pin14_L61(lc[4]), .ICMC_161_2_pin13_L62(lc[5]),
        .ICMC_161_2_pin12_L63(lc[6]), .ICMC_161_2_pin11_L64(lc[7]),
        .ICMC_42_1_pin5_L56(l56), .ICMC_42_2_pin6_L59(l59), .ICMC_42_2_pin7_L58(l58),
        .ICMC_7400_4_pin6_L53(l53));
    wire nt8 = dut.icmc_7404_5_d.p8;   // MC-7404-5 out (MC-7410-5 13): no pad

    localparam integer ROMA = 0, ROMB = 1024, ROMC = 2048, COLOUR = 3072;
    defparam dut.icmc_2708_a.OFFSET = ROMA;
    defparam dut.icmc_2708_b.OFFSET = ROMB;
    defparam dut.icmc_2708_c.OFFSET = ROMC;
    defparam dut.icmc_287.OFFSET = COLOUR;

    // ---- reference state (power-up 0, as the cells)
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    reg [7:0] lcr = 0;             // MC-161-1/-2
    reg [7:0] pos = 0;             // MC-193-1/-2
    reg [3:0] r3 = 0, r4 = 0;      // MC-161-3, -4
    reg [7:0] dpos = 0, ctl = 0;   // MC-374-1, -2
    reg [3:0] d5 = 0, d6 = 0;      // MC-161-5, -6
    reg [7:0] p = 0;               // MC-374-3
    reg f1 = 0, f2 = 0, hq = 0;    // MC-7474-1, -2; MC-107

    // CPU write decoder MC-42-2: {D, C, B, A} = {[15], A5, A4, A3}
    wire [3:0] dec = {en15, cpa[2], cpa[1], cpa[0]};
    wire y0 = dec != 0, y1 = dec != 1, y2 = dec != 2, y3 = dec != 3, y4 = dec != 4;
    // MC-153-1: select {B, A} = {Q0, W uP}
    wire [1:0] s153 = {ctl[0], w_n};
    wire dn = (s153 == 1) ? vol  : (s153 == 3) ? 1'b1 : y0;     // 1Y: C0, C2 = Y0, C1 VOLANTE, C3 +5
    wire up = (s153 == 1) ? vol2 : (s153 == 3) ? 1'b1 : y1;     // 2Y
    always @(posedge up) if (dn && y4) pos = pos + 8'd1;
    always @(posedge dn) if (up && y4) pos = pos - 8'd1;
    // U2: the data pins float high except 193-2 pin 9, grounded. Pin 9 is D on the
    // 74193 data sheet (the trace's table calls it C), so a load gives 0x7F.
    always @* if (!y4) pos = 8'h7f;
    always @(posedge y2) dpos = dbn;
    always @(posedge y3) ctl = dbn;

    // combinational logic of the sheet, from the gate tables
    function [15:0] mc_logic(input [3:0] r4_, input [3:0] d5_, input [3:0] d6_);
        reg x2, x3, j, win, sel, n608, s1729, a5, a6, n7410_5, y3_139, y0_139, y1_139, y2_139, csn, ya, yb, yc, csc;
        reg [3:0] a789;
        reg [2:0] y123;
        begin
            x2 = r4_[2] ^ r4_[3];                                  // MC-7486-2
            x3 = ~(r4_[2] ^ r4_[1]);                               // MC-7486-1 then -3 (an inverter)
            y123 = {d6_[3:1] != 3, d6_[3:1] != 2, d6_[3:1] != 1}; // MC-42-3 Y3..Y1
            j = &y123;                                             // MC-7411-2
            win = ~(j & (d6_[3:1] != 4));                          // MC-7400-3, Y4
            sel = ~(win & x2 & ctl[2] & ctl[3]);                   // MC-7410-1
            n7410_5 = ~(x2 & x3 & (d6_[3:1] == 0));                // MC-7410-5, pin 13 from MC-7404-5
            {y3_139, y2_139, y1_139, y0_139} = n7410_5 ? 4'hf : ~(4'd1 << {~r4_[1], r4_[0]});   // /1G
            n608 = ~(ctl[5] & ~(y3_139 & y0_139));                 // MC-7400-2 of MC-7400-1
            s1729 = ~(sel & n608);                                 // MC-7408-6, MC-7404-3
            a5 = ~(~(ctl[1] | (ctl[2] & ctl[3])) | s1729 | (ctl[2] & ctl[3] & ruote));
            a6 = sel & (ctl[2] | s1729);
            a789 = sel ? {d6_[0], d5_[3], d5_[2]} : {j, r4_[2], r4_[1]};   // 3Y..1Y
            csn = y1_139 & y2_139;                                 // CS MYCAR
            {yc, yb, ya} = csn ? 3'b111 : ~(3'd1 << {ctl[4], ctl[3]});   // MC-139-2 2Y2..2Y0
            csc = yc & n608 & sel;                                 // MC-7411-1: ROM-C /CS
            // [15] J, [14] W window, [13] SEL, [12] N608, [11] CS MYCAR, [10] ROM-C /CS,
            // [9] ROM-B /CS, [8] ROM-A /CS, [7:5] A9..A7, [4] A6, [3] A5, [2] MC-7410-5
            mc_logic = {j, win, sel, n608, csn, csc, yb, ya, a789[2:0], a6, a5, n7410_5, 2'b00};
        end
    endfunction
    function [7:0] rom_data(input [3:0] r3_, input [3:0] r4_, input [3:0] d5_, input [3:0] d6_);
        reg [15:0] l;
        reg [9:0] a;
        begin
            l = mc_logic(r4_, d5_, d6_);
            a = {l[7:5], l[4], l[3], r4_[0], r3_};                // A9..A7, A6, A5, A4, A3..A0
            rom_data = 8'hff;                                       // three-state bus: undriven reads high
            if (!l[8]) rom_data = rom_data & image[ROMA + a];
            if (!l[9]) rom_data = rom_data & image[ROMB + a];
            if (!l[10]) rom_data = rom_data & image[ROMC + a];
        end
    endfunction

    // the line clock: MC-161-1..4 load on SYN Q or count
    always @(posedge endriga) begin
        if (!syn_q) {lcr, r3, r4} = {8'h0f, pos[3:0], pos[7:4]};                  // U1: 161-1 loads 0xF
        else {lcr, r3, r4} = {lcr + 8'd1, r3 + 4'd1, r4 + 4'd1};                  // U3: 161-3, -4 apart
    end
    // the dot clock: MC-161-5/-6 load on ENDRIGA or count; the byte latches on NOT QB
    always @(posedge cp_dot) begin : dot_edge
        reg [3:0] n5, n6;
        reg [15:0] l;
        n5 = endriga ? d5 + 4'd1 : dpos[3:0];
        n6 = endriga ? d6 + 4'd1 : dpos[7:4];
        if (d5[1] && !n5[1]) begin
            p = rom_data(r3, r4, d5, d6);              // the ROM byte from before the count
            l = mc_logic(r4, n5, n6);
            f1 = l[10];                                 // ROM-C /CS from after it
            f2 = l[2];                                  // MC-7410-5
        end
        {d5, d6} = {n5, n6};                            // one update: no half-counted state
    end
    // MC-107 (second half): pin 9 is 2CLK and pin 10 /2CLR on the 74107 data sheet
    // (the trace names them the other way round, U6). So it copies J (K = NOT J)
    // when MC-161-5 QB falls, and is cleared while MC-157 4Y (= NOT SEL) is low.
    wire [15:0] lnow = mc_logic(r4, d5, d6);
    reg qb_l = 0;
    always @(lnow or d5) begin
        if (lnow[13]) hq = 1'b0;
        else if (qb_l && !d5[1]) hq = lnow[15];
        qb_l = d5[1];
    end

    // ---- comparison
    integer errors = 0, checks = 0, frame, line, dot, k, seed, w;
    integer n_steer = 0, n_cpu = 0, n_luci = 0, n_hq = 0, n_romc = 0, n_colour = 0, n_l48 = 0;
    reg [15:0] col_seen = 0;
    task check1(input got, input want, input [8*20-1:0] what);
        reg g;
        begin
            g = (got === 1'bz) ? 1'b1 : got;
            checks = checks + 1;
            if (g !== want) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL frame %0d line %0d dot %0d: %0s = %b, reference %b",
                                           frame, line, dot, what, got, want);
            end
        end
    endtask
    task compare;
        reg [15:0] l;
        reg y1, y2, gt, lt, w_, n1, n2, lu, b53, o32;
        reg [1:0] sel2;
        reg [7:0] ca;
        reg [3:0] o;
        begin
            l = mc_logic(r4, d5, d6);
            sel2 = d5[1:0];
            y1 = f2 ? 1'b0 : p[3 - sel2];               // MC-153-2, enabled by MC-7474-2 Q low
            y2 = f2 ? 1'b0 : p[7 - sel2];
            gt = {d6, d5} > p; lt = {d6, d5} < p;       // MC-85-1/-2
            w_ = l[14] & fari;                          // MC-7408-8
            n1 = ~(gt & w_ & ~hq);                      // MC-7410-2
            n2 = ~(w_ & hq & lt);                       // MC-7410-3
            lu = n1 & n2;
            b53 = ~(lu & buio);
            o32 = y1 | y2;
            ca = {f1, ctl[5], ctl[4], r4[3], ctl[7], ctl[6], y2, y1};   // A7..A0
            o = bluv ? 4'hf : image[COLOUR + ca][3:0];
            check1(grigio, o[0], "GRIGIO CHIARO [16]");
            check1(verde,  o[1], "VERDE [17]");
            check1(rosso,  o[2], "ROSSO [18]");
            check1(blu,    o[3], "BLU [19]");
            check1(mycar,  y1, "MYCAR [37]");
            check1(cs_n,   l[11], "CS MYCAR [45]");
            check1(luci,   lu, "LUCI [27']");
            check1(l53,    b53, "[53]");
            check1(blank,  ~(o32 & b53 & (o[3] & o[2] & l48)), "BLANK [4]");   // MC-7411-3 9, 10 on BLU, ROSSO
            for (k = 0; k < 8; k = k + 1) check1(lc[k], lcr[k], "line counter [57'-64]");
            check1(l56,    lcr[7:5] != 3'd4, "[56']");
            check1(l58,    dec != 6, "[58]");
            check1(l59,    dec != 5, "[59]");
            check1(nt8,    d6[3:1] == 0, "MC-7404-5 out");
            if (!lu) n_luci = n_luci + 1;
            if (!l48) n_l48 = n_l48 + 1;
            if (hq) n_hq = n_hq + 1;
            if (!bluv && !f2) col_seen[{o[2:0], y1}] = 1'b1;
            if (!l[10]) n_romc = n_romc + 1;
        end
    endtask

    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "tb_board_mc: missing +ROM");
        $readmemh(path, image);
        seed = SEED;
        #(T);
        for (frame = 0; frame < FRAMES; frame = frame + 1)
            for (line = 0; line < LINES; line = line + 1) begin
                dot = -1;
                // between lines: CPU writes, then steering pulses, then the other inputs
                for (w = 0; w < 3; w = w + 1) begin
                    if ($unsigned($random(seed)) % 3 == 0) begin
                        dbn = $random(seed); cpa = $random(seed); #5;
                        w_n = $unsigned($random(seed)) % 4 != 0 ? 1'b0 : 1'b1; #5;
                        en15 = $unsigned($random(seed)) % 5 == 0; #5;
                        compare;
                        en15 = 1'b1; #5;
                        w_n = 1'b1; #5;
                        n_cpu = n_cpu + 1;
                    end
                end
                if ($unsigned($random(seed)) % 2) begin
                    if ($random(seed) & 1) begin vol = 1'b0; #5 compare; vol = 1'b1; end
                    else begin vol2 = 1'b0; #5 compare; vol2 = 1'b1; end
                    #5 n_steer = n_steer + 1;
                end
                {buio, fari, ruote} = $random(seed);
                bluv = ($unsigned($random(seed)) % 16 == 0) ? $random(seed) : 1'b0;
                l48 = ($unsigned($random(seed)) % 4) != 0;   // [48] from sheet OC, low on a quarter of lines
                syn_q = (line != 0);
                #5;
                for (dot = 0; dot < DOTS; dot = dot + 1) begin
                    if (dot == 0) endriga = 1'b0;
                    if (dot == 2) endriga = 1'b1;
                    #(T/4) cp_dot = 1'b1;
                    #(T/4) compare;
                    #(T/4) cp_dot = 1'b0;
                    #(T/4);
                end
            end
        for (k = 0; k < 16; k = k + 1) n_colour = n_colour + col_seen[k];
        if (n_cpu < 500 || n_steer < 500 || n_luci < 100 || n_hq < 100 || n_romc < 1000 || n_colour < 12 || n_l48 < 1000) begin
            $display("FAIL tb_board_mc: weak coverage: %0d writes, %0d steering pulses, %0d LUCI low, %0d MC-107 set, %0d ROM-C selected, %0d of 16 colour cases, [48] low at %0d checks",
                     n_cpu, n_steer, n_luci, n_hq, n_romc, n_colour, n_l48);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_mc: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_mc: %0d checks over %0d lines (%0d CPU writes, %0d steering pulses, LUCI low at %0d checks, %0d of 16 colour cases, [48] low at %0d checks)",
                      checks, FRAMES * LINES, n_cpu, n_steer, n_luci, n_colour, n_l48);
        $finish;
    end
endmodule
