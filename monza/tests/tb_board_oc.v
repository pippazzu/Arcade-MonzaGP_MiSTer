// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP logic board, sheet OC (Other Car), generated from
// monza/board/netlist/sheet_oc.net, beside a behavioural reference written in
// this bench from the trace's pin tables, gate table and "What the wiring
// settles" (monza/docs/trace/OTHER_CAR_TRACE.md), not from the netlist. Monza
// has no pin-wired reference, so this checks that the netlist does what the
// trace says the wiring does; it cannot find a reading the trace got wrong.
//
// The parts the netlist does not model are bench inputs: the strobes
// [56]-[59] (OC_U8), OC-7408-2's output (OC_U3), the four RC oscillator
// nodes, and [70]-[72], [74]. Undrawn inputs float high; the drawn-open
// data of OC-74191-5 load 15 while FLAG is low (U17); the high-nibble
// preload bus reads high when no 74173 drives it (OC-7408-3's output on it,
// U1, is not modelled). Timing as the cells give it: latches clocked from the
// counter take gate and PROM outputs from after the count and the 2708's
// byte from before it.
//
// The bench runs LINES lines of DOTS dots of the clock [3]; [2] is low for
// the first two dots. Between lines it writes the registers, changes the
// adder inputs [60]-[64] and the other inputs; the oscillators and [74]
// step inside each dot (see osc_tick). Every output is compared half way through each dot.
`timescale 1ns/1ps
`default_nettype none
module tb_board_oc;
    parameter integer LINES = 2000;
    parameter integer DOTS = 128;
    parameter integer SEED = 20261129;
    localparam integer T = 100;

    reg cp = 0, l2 = 1;
    reg [7:0] dbn = 8'hff;
    reg p56 = 0, p57 = 0, p58 = 0, p59 = 0;
    reg [4:0] bh = 0;              // [60] .. [64]
    reg l53 = 0, bluv = 0, u3 = 1, l70 = 1, l71 = 1, l72 = 1;
    reg rc1 = 0, rc2 = 0, rc3 = 0, rc4 = 0, l74 = 0;

    wire rosso49, rosso50, verde, blu, y1o, y2o, l54, l48, u1o, ruote;

    monza_sheet_oc dut(
        .VT_74367_1_PIN15(bluv),
        .ICVT_7404_1_pin2_DB0_n(dbn[0]), .ICVT_7404_1_pin4_DB1_n(dbn[1]),
        .ICVT_7404_1_pin6_DB2_n(dbn[2]), .ICVT_7404_1_pin8_DB3_n(dbn[3]),
        .ICVT_7404_2_pin2_DB4_n(dbn[4]), .ICVT_7404_2_pin4_DB5_n(dbn[5]),
        .ICVT_7404_2_pin6_DB6_n(dbn[6]), .ICVT_7404_2_pin8_DB7_n(dbn[7]),
        .ICVT_7404_3_pin10_CP_DOT(cp), .C26_CP_ENDRIGA(l2),
        .ICMC_161_1_pin11_L60(bh[0]), .ICMC_161_2_pin14_L61(bh[1]), .ICMC_161_2_pin13_L62(bh[2]),
        .ICMC_161_2_pin12_L63(bh[3]), .ICMC_161_2_pin11_L64(bh[4]), .ICMC_7400_4_pin6_L53(l53),
        .OC_U8_P56(p56), .OC_U8_P57(p57), .OC_U8_P58(p58), .OC_U8_P59(p59),
        .OC_U3_ICOC_7432_3_pin12(u3), .L74_ICOC_74161_4_pin2(l74),
        .OC_RC1_ICOC_LS14_1_pin9(rc1), .OC_RC2_ICOC_LS14_2_pin1(rc2),
        .OC_RC3_ICOC_LS14_3_pin3(rc3), .OC_RC4_ICOC_LS14_4_pin5(rc4),
        .L72_ICOC_7420_2_pin10(l72), .L71_ICOC_7420_2_pin12(l71), .L70_ICOC_7420_2_pin13(l70),
        .ICOC_6300_2_pin12_ROSSO(rosso49), .ICOC_7432_2_pin3_ROSSO(rosso50),
        .ICOC_6300_2_pin11_VERDE(verde), .ICOC_6300_2_pin10_BLU(blu),
        .ICOC_74153_1_pin7_OC_U3(y1o), .ICOC_LS14_1_pin8_L54(l54), .ICOC_7432_3_pin11_L48(l48),
        .ICOC_7408_3_pin6_OC_U1(u1o), .ICOC_74153_1_pin9_OC_BIT_1(y2o),
        .ICOC_74161_4_pin14_CP_RUOTE(ruote));

    localparam integer PIC = 0, ROM = 1024, COLOUR = 2048;
    defparam dut.icoc_6300_1.OFFSET = PIC;
    defparam dut.icoc_2708.OFFSET = ROM;
    defparam dut.icoc_6300_2.OFFSET = COLOUR;

    // ---- reference state (power-up 0)
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    reg [7:0] ra = 0, rb = 0;          // OC-74374-1, -2
    reg [3:0] r1 = 0, r2 = 0, r3 = 0;  // OC-74173-1, -2, -3
    reg flag = 0;
    reg [11:0] cnt = 0;
    reg [5:0] l174 = 0;                // 6Q..1Q
    reg [7:0] p = 0;                   // OC-74374-3
    reg [3:0] c4 = 0;                  // OC-74161-4
    reg [3:0] q1 = 0, q2 = 0, q3 = 0, q4 = 0, q5 = 0;   // OC-74191-1..5
    reg j1 = 0, j2 = 0, t5 = 0;        // OC-74107 1Q, 2Q; OC-7474-2 Q

    always @(posedge p56) ra = dbn;
    always @(posedge p57) begin r1 = dbn[3:0]; r2 = dbn[7:4]; end
    always @(posedge p58) rb = dbn;
    always @(posedge p59) r3 = dbn[3:0];

    // everything combinational, from the state and the inputs
    function [3:0] pic(input [11:0] c, input f);       // OC-6300-1 O4..O1
        pic = image[PIC + {~f, c[11:8], c[7:5]}][3:0];
    endfunction
    wire [3:0] o = pic(cnt, flag);
    wire nor427 = ~(o[1] | o[2] | o[3]);                // OC-7427-1
    wire g = nor427 | ~flag;                             // OC-7432-4: high = the 74125s drive
    wire [3:0] al = g ? q5 : (o[3] ? q1 : q2);           // OC-74257-1 (S = O4) or OC-74125-1
    wire [3:0] ah = g ? {1'b0, 1'b1, flag, 1'b1} : (o[3] ? q3 : q4);   // AH1 pulled up; 3A open; 4A ground
    wire [4:0] slo = al + {bh[0], p59, p58, p57};
    wire [4:0] shi = ah + bh[4:1] + slo[4];
    wire d7420 = ~&shi[3:0];                              // OC-7420-1
    wire [3:0] dec = {d7420, o[3], o[2], o[1]};          // OC-7442 D, C, B, A
    wire y7 = 1'b1;
    wire n2 = ~(1'b1 & (dec != 2) & (dec != 3));         // OC-7410-1 (pin 1 open)
    wire n4 = ~((dec != 4) & (dec != 5) & (dec != 6));   // OC-7410-2
    wire dflag = ~(((bh[1] & ~p56)) & r3[2]);            // OC-7400-3: NAND(NOR(NOT [61], 0, [56]), 3Q)
    wire g20 = ~(dflag & l72 & l71 & l70);               // OC-7420-2
    wire a4 = n4 & g20, a5 = n2 & g20;                   // OC-7408-4, -5
    wire [3:0] jk = bh[4] ? {a5, 1'b0, a4, 1'b0} : {1'b0, a5, 1'b0, a4};   // OC-74157 4Y..1Y
    wire a6 = ~(flag | r3[3]);                           // OC-7427-3
    wire [1:0] s2 = {a6, ~flag};
    wire y153a = (s2 == 0) ? c4[0] : (s2 == 1) ? c4[1] : cnt[5];          // OC-74153-2 1Y
    wire y153b = (s2 == 0) ? 1'b0 : (s2 == 1) ? 1'b1 : c4[1];             // 2Y
    wire [9:0] ra708 = {cnt[4], cnt[3], cnt[2], a6, y153b, y153a, slo[3:0]};
    wire rco8 = &cnt[7:0];
    wire [3:0] ph = (flag && !rco8) ? r1 : (flag && rco8) ? r2 : 4'hf;   // undriven reads high
    wire [7:0] pl = flag ? ra : rb;
    wire load3 = ~l2 | (flag & rco8);                   // OC-7408-1 low: OC-74161-3 loads
    wire d6 = ~(~cnt[3] & cnt[4]);                       // OC-7400-2

    // the dot clock [3]: counter, then the latches on NOT bit 1
    always @(posedge cp) begin : dot_edge
        reg [11:0] n;
        reg [7:0] byte_old;
        byte_old = image[ROM + ra708];                   // the 2708 answers from before the count
        n[7:0] = l2 ? cnt[7:0] + 8'd1 : pl;
        n[11:8] = load3 ? ph : (rco8 ? cnt[11:8] + 4'd1 : cnt[11:8]);
        if (cnt[1] && !n[1]) begin
            cnt = n;                                     // gates and PROMs from after the count
            #0.1 l174 = {d6, d7420, o[3], o[2], o[1], o[0]};
            p = byte_old;
        end else cnt = n;
    end
    // FLAG on the rising edge of [2]
    always @(posedge l2) if ($time > 0) flag = dflag;   // the cells ignore the step out of x at time 0
    // OC-74107: J/K from the 74157, on the falling edge of [3]
    always @(negedge cp) begin
        case ({jk[0], jk[1]}) 2'b10: j1 <= #4 1; 2'b01: j1 <= #4 0; 2'b11: j1 <= #4 ~j1; default: ; endcase
        case ({jk[2], jk[3]}) 2'b10: j2 <= #4 1; 2'b01: j2 <= #4 0; 2'b11: j2 <= #4 ~j2; default: ; endcase
    end
    // the free-running counters (74191: count on a rising clock, D/U low = up)
    wire k1 = ~rc2, k2 = ~rc3, k5 = ~rc4;               // the 74LS14 outputs
    wire mm1 = j1 ? q1 == 0 : q1 == 15, mm2 = j2 ? q2 == 0 : q2 == 15;
    wire rco1 = ~(mm1 & ~k1), rco2 = ~(mm2 & ~k2);
    wire mm5 = t5 ? q5 == 0 : q5 == 15;
    // these parts answer 4 ns after their clock in the cells (3 ns filter, 1 ns to output)
    always @(posedge k1) if ($time > 0) q1 <= #4 j1 ? q1 - 4'd1 : q1 + 4'd1;
    always @(posedge k2) if ($time > 0) q2 <= #4 j2 ? q2 - 4'd1 : q2 + 4'd1;
    always @(posedge rco1) if ($time > 0) q3 <= #4 j1 ? q3 - 4'd1 : q3 + 4'd1;
    always @(posedge rco2) if ($time > 0) q4 <= #4 j2 ? q4 - 4'd1 : q4 + 4'd1;
    always @(posedge k5) if ($time > 0 && flag) q5 <= #4 t5 ? q5 - 4'd1 : q5 + 4'd1;
    always @* if (!flag) q5 <= #3 4'hf;                 // U17: /LOAD = FLAG, data open; 3 ns filter
    always @(posedge mm5) if ($time > 0) t5 <= #4 ~t5;                      // OC-7474-2 toggles on MAX/MIN
    always @(posedge l74) c4 <= #4 c4 + 4'd1;

    // ---- comparison
    integer errors = 0, checks = 0, line, dot, k, seed, w;
    integer n_flag = 0, n_rco8 = 0, n_colour = 0, n_dir = 0;
    reg [15:0] col_seen = 0;
    reg j1_l = 0;
    task check1(input got, input want, input [8*20-1:0] what);
        reg gg;
        begin
            gg = (got === 1'bz) ? 1'b1 : got;
            checks = checks + 1;
            if (gg !== want) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL line %0d dot %0d: %0s = %b, reference %b", line, dot, what, got, want);
            end
        end
    endtask
    task compare;
        reg y1, y2;
        reg [1:0] sel;
        reg [3:0] c;
        begin
            sel = cnt[1:0];
            y1 = l174[4] ? 1'b0 : p[3 - sel];
            y2 = l174[4] ? 1'b0 : p[7 - sel];
            c = bluv ? 4'hf : image[COLOUR + {l53, l174[3], l174[5], l174[2], l174[1], l174[0], y2, y1}][3:0];
            check1(rosso49, c[0], "ROSSO [49]");
            check1(verde,   c[1], "VERDE [51]");
            check1(blu,     c[2], "BLU [52]");
            check1(rosso50, c[3] | ~rc1, "ROSSO [50]");
            check1(y1o,     y1, "1Y [38]");
            check1(y2o,     y2, "2Y");
            check1(l54,     ~rc1, "[54]");
            check1(l48,     u3 | l174[0], "[48]");
            check1(u1o,     flag & r3[0], "OC-7408-3 (U1)");
            check1(ruote,   c4[0], "CP RUOTE [73]");
            if (flag) n_flag = n_flag + 1;
            if (rco8) n_rco8 = n_rco8 + 1;
            if (!bluv && !l174[4]) col_seen[{c[2:0], y1}] = 1'b1;
            if (j1 != j1_l) n_dir = n_dir + 1;
            j1_l = j1;
        end
    endtask

    // The oscillators and [74] step 15 ns after a falling edge of [3], each at its
    // own rate (every 3, 5, 7, 11 and 13 dots): far from the edges that latch the
    // 2708's byte. Free-running ones could step inside its 10 ns access, where
    // the byte latched is undefined in both models; and 15 ns leaves the 74107's
    // change (4 ns) well before them, so no /RCO pulse is shorter than a clock filter.
    integer tick = 0;
    task osc_tick;
        begin
            tick = tick + 1;
            if (tick % 3 == 0)  rc1 = ~rc1;
            if (tick % 5 == 0)  rc2 = ~rc2;
            if (tick % 7 == 0)  rc3 = ~rc3;
            if (tick % 11 == 0) rc4 = ~rc4;
            if (tick % 13 == 0) l74 = ~l74;
        end
    endtask

    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "tb_board_oc: missing +ROM");
        $readmemh(path, image);
        seed = SEED;
        #(T);
        for (line = 0; line < LINES; line = line + 1) begin
            dot = -1;
            for (w = 0; w < 2; w = w + 1)
                if ($unsigned($random(seed)) % 2) begin
                    dbn = $random(seed); #2;
                    case ($unsigned($random(seed)) % 4)
                        0: begin p56 = 1; #10 p56 = 0; end
                        1: begin p57 = 1; #10 p57 = 0; end
                        2: begin p58 = 1; #10 p58 = 0; end
                        3: begin p59 = 1; #10 p59 = 0; end
                    endcase
                    #2;
                end
            bh = $random(seed);
            // [57]-[59] are adder inputs too (U8): random levels through the line
            dbn = $random(seed); #2 {p57, p58, p59} = $random(seed); #10;
            {l53, u3} = $random(seed);
            {l70, l71, l72} = $random(seed) | $random(seed);   // mostly high
            bluv = ($unsigned($random(seed)) % 8 == 0);
            #2;
            for (dot = 0; dot < DOTS; dot = dot + 1) begin
                if (dot == 0) l2 = 1'b0;
                if (dot == 2) l2 = 1'b1;
                #(T/4) cp = 1'b1;
                #(T/4) compare;
                #(T/4) cp = 1'b0;
                #15 osc_tick;
                #(T/4 - 15);
            end
        end
        for (k = 0; k < 16; k = k + 1) n_colour = n_colour + col_seen[k];
        if (n_flag < 10000 || n_flag > checks - 10000 || n_rco8 < 500 || n_colour < 12 || n_dir < 30) begin
            $display("FAIL tb_board_oc: weak coverage: FLAG high at %0d of %0d checks, RCO8 at %0d, %0d of 16 colour cases, %0d direction changes",
                     n_flag, checks, n_rco8, n_colour, n_dir);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_oc: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_oc: %0d checks over %0d lines (FLAG high at %0d checks, RCO8 at %0d, %0d of 16 colour cases, %0d direction changes)",
                      checks, LINES, n_flag, n_rco8, n_colour, n_dir);
        $finish;
    end
endmodule
