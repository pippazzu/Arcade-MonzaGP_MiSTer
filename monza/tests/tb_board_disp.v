// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP display board, sheet DISP, generated from
// monza/board/netlist/sheet_disp.net, beside a behavioural reference written
// in this bench from the trace's pin tables, net names and behaviour summary
// (monza/docs/trace/DISPLAY_TRACE.md), not from the netlist. Monza has no
// pin-wired reference, so this checks that the netlist does what the trace
// says the wiring does; it cannot find a reading the trace got wrong.
//
// Inputs the netlist leaves to the outside are bench inputs: the scan
// oscillator's and the blink oscillator's timing nodes, the power-good node,
// and BLANK, the net where two gate outputs meet (D1; both outputs are
// compared). As drawn: the 74175 4D bus of IC1-IC3 and IC10 floats high
// (D2); the 5101's /CE1 is 08-a's output (the pencil note N2 is not applied).
//
// STEPS steps of 50 ns. A step toggles the scan oscillator every other time,
// and may make a CPU write or read (address, data, then the strobes), toggle
// BLANK or the blink oscillator, or drop power-good. Every output is
// compared at the end of each step.
`timescale 1ns/1ps
`default_nettype none
module tb_board_disp;
    parameter integer STEPS = 200000;
    parameter integer SEED = 20261130;

    reg r_n = 1, cs6_n = 1, w_n = 1, rc1 = 0, rc2 = 0, pwr = 1, blank = 1;
    reg [7:0] a = 0;
    reg [4:0] din = 0;

    wire [5:0] dout;
    wire [6:0] pos;
    wire y0o, b08o;
    wire [27:0] seg;               // {IC8 g..a, IC7 g..a, IC6 g..a, IC5 g..a}

    monza_sheet_disp dut(
        .R_n(r_n), .CS6_n(cs6_n), .W_n(w_n), .D4(din[4]),
        .A0(a[0]), .A1(a[1]), .A2(a[2]), .A3(a[3]), .A4(a[4]), .A5(a[5]), .A6(a[6]), .A7(a[7]),
        .D0(din[0]), .D1(din[1]), .D2(din[2]), .D3(din[3]),
        .DISP_RC1_ICLS14_a_pin1(rc1), .DISP_D1_BLANK(blank), .DISP_RC2_ICLS14_d_pin9(rc2),
        .DISP_PWR_ICLS14_b_pin3(pwr),
        .IC13_pin3_D0(dout[0]), .IC13_pin5_D1(dout[1]), .IC13_pin7_D2(dout[2]),
        .IC13_pin9_D3(dout[3]), .IC13_pin11_D4(dout[4]), .IC13_pin13_D5(dout[5]),
        .IC12_pin1_POS0(pos[0]), .IC12_pin2_POS1(pos[1]), .IC12_pin3_POS2(pos[2]),
        .IC12_pin4_POS3(pos[3]), .IC12_pin5_POS4(pos[4]), .IC12_pin6_POS5(pos[5]),
        .IC12_pin7_POS6(pos[6]), .IC9_pin1_DISP_D1(y0o), .ICLS08_b_pin6_DISP_D1(b08o),
        .IC5_pin13_SEG5_a(seg[0]),  .IC5_pin12_SEG5_b(seg[1]),  .IC5_pin11_SEG5_c(seg[2]),
        .IC5_pin10_SEG5_d(seg[3]),  .IC5_pin9_SEG5_e(seg[4]),   .IC5_pin15_SEG5_f(seg[5]),
        .IC5_pin14_SEG5_g(seg[6]),
        .IC6_pin13_SEG6_a(seg[7]),  .IC6_pin12_SEG6_b(seg[8]),  .IC6_pin11_SEG6_c(seg[9]),
        .IC6_pin10_SEG6_d(seg[10]), .IC6_pin9_SEG6_e(seg[11]),  .IC6_pin15_SEG6_f(seg[12]),
        .IC6_pin14_SEG6_g(seg[13]),
        .IC7_pin13_SEG7_a(seg[14]), .IC7_pin12_SEG7_b(seg[15]), .IC7_pin11_SEG7_c(seg[16]),
        .IC7_pin10_SEG7_d(seg[17]), .IC7_pin9_SEG7_e(seg[18]),  .IC7_pin15_SEG7_f(seg[19]),
        .IC7_pin14_SEG7_g(seg[20]),
        .IC8_pin13_SEG8_a(seg[21]), .IC8_pin12_SEG8_b(seg[22]), .IC8_pin11_SEG8_c(seg[23]),
        .IC8_pin10_SEG8_d(seg[24]), .IC8_pin9_SEG8_e(seg[25]),  .IC8_pin15_SEG8_f(seg[26]),
        .IC8_pin14_SEG8_g(seg[27]));

    // ---- reference state (power-up 0, as the cells)
    reg [3:0] mem [0:255];
    reg [3:0] q14 = 0, q15 = 0;    // scan counters
    reg wq = 0, bq = 0;            // IC17 first half Q, second half Q
    reg [3:0] dig [0:3];           // IC1-IC4 {Q4, Q3, Q2, Q1}
    reg [3:0] cmp = 0;             // IC10

    wire osc = ~rc1, blink = ~rc2, pwrok = pwr;          // two inversions for power-good
    wire rds = r_n | cs6_n, wrs = w_n | cs6_n, acc = rds & wrs;
    wire wen = ~wq;
    wire s = acc | wen, rw = wrs | wen;
    wire m = q14[2] & q14[3], k = ~m;
    wire stb = ~(osc & m);
    wire rco15 = &q15;
    wire [3:0] dec = {stb, rco15, q14[1], q14[0]};       // IC9 D, C, B, A
    // RAM address: the CPU's A0..A7 reach RAM A7..A0; the scan gives
    // {IC15 QC, QB, IC14 QB, QA, 0, 0, 0, IC15 QD} on RAM A7..A0
    wire [7:0] ram_a = s ? {q15[2], q15[1], q14[1], q14[0], 3'b000, q15[3]}
                         : {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]};
    wire sel = pwrok & ~(s & k);                         // CE2 and /CE1
    wire [3:0] dob = sel ? ~mem[ram_a] : 4'b0000;        // /DO1../DO4 (an unselected RAM floats: /DO = 0)
`ifdef SYNC_CELLS
    // The synthesizable cells sample on a 2 ns clock and miss the cells'
    // zero-time write at the start of a CPU write (R/W falls one gate before
    // the address select moves: 0.02 ns at the scan address; on the board
    // about 25 ns, far below the 5101's minimum write pulse). Here a write
    // lands only when address, data and the strobes have held 3 ns, the
    // cells' filter for clocks.
    reg [11:0] wkey = 0;
    realtime tkey = 0;
    always @(sel or rw or ram_a or din) begin wkey = {ram_a, din[3:0]}; tkey = $realtime; end
    always #0.5 if (sel && !rw && $realtime - tkey >= 3) mem[ram_a] = din[3:0];
`else
    always @* if (sel && !rw) mem[ram_a] = din[3:0];
`endif
    // the counters and flip-flops answer 4 ns after their clock, as the cells
    always @(posedge osc) if ($time > 0) q14 <= #4 q14 + 4'd1;
    always @(posedge k)   if ($time > 0) q15 <= #4 q15 + 4'd1;
    always @(posedge wrs) if ($time > 0 && pwrok) wq <= #4 din[4];
    always @* if (!pwrok) wq <= #3 1'b0;
    always @(posedge blink) if ($time > 0) bq <= #4 ~bq;
    // Digit latches on the rising end of Y4..Y7; 4D floats high except on IC4.
    // A strobe often ends when the scan counter steps, which also moves the RAM
    // address: the cells' clock filter (3 ns) makes the latch take the data
    // from after the step, so the reference samples 3 ns after the edge.
    // Like the cells, a strobe shorter than 3 ns does not count (the reference's
    // decoder passes through other codes for zero time when the counter steps).
    wire y4n = dec != 4, y5n = dec != 5, y6n = dec != 6, y7n = dec != 7;
    realtime t4 = 0, t5 = 0, t6 = 0, t7 = 0;
    always @(negedge y4n) t4 = $realtime;
    always @(negedge y5n) t5 = $realtime;
    always @(negedge y6n) t6 = $realtime;
    always @(negedge y7n) t7 = $realtime;
    always @(posedge y4n) if ($time > 0 && $realtime - t4 >= 3) begin #3 dig[0] <= #1 {1'b1,   dob[1], dob[2], dob[3]}; end
    always @(posedge y5n) if ($time > 0 && $realtime - t5 >= 3) begin #3 dig[1] <= #1 {1'b1,   dob[1], dob[2], dob[3]}; end
    always @(posedge y6n) if ($time > 0 && $realtime - t6 >= 3) begin #3 dig[2] <= #1 {1'b1,   dob[1], dob[2], dob[3]}; end
    always @(posedge y7n) if ($time > 0 && $realtime - t7 >= 3) begin #3 dig[3] <= #1 {dob[0], dob[1], dob[2], dob[3]}; end
    always @(posedge blank) if ($time > 0) begin #3 cmp <= #1 {1'b1, dob[1], dob[2], dob[3]}; end

    function [6:0] seg7(input [3:0] q, input rbi);      // 7447: {g..a}, low = on
        reg [3:0] n;
        reg [6:0] sg;
        begin
            n = {q[0], q[1], q[2], q[3]};               // D = Q1, C = Q2, B = Q3, A = Q4
            case (n)
                4'd0:  sg = 7'b0111111;  4'd1:  sg = 7'b0000110;  4'd2:  sg = 7'b1011011;
                4'd3:  sg = 7'b1001111;  4'd4:  sg = 7'b1100110;  4'd5:  sg = 7'b1101101;
                4'd6:  sg = 7'b1111100;  4'd7:  sg = 7'b0000111;  4'd8:  sg = 7'b1111111;
                4'd9:  sg = 7'b1100111;  4'd10: sg = 7'b1011000;  4'd11: sg = 7'b1001100;
                4'd12: sg = 7'b1100010;  4'd13: sg = 7'b1101001;  4'd14: sg = 7'b1111000;
                default: sg = 7'b0000000;
            endcase
            if (!rbi && n == 0) sg = 7'b0000000;
            seg7 = ~sg;
        end
    endfunction

    // ---- comparison
    integer errors = 0, checks = 0, step, k_, seed, kind;
    integer n_w = 0, n_r = 0, n_dig = 0, n_lock = 0, n_pwr = 0, n_match = 0;
    task check1(input got, input want, input [8*20-1:0] what);
        reg g;
        begin
            g = (got === 1'bz) ? 1'b1 : got;
            checks = checks + 1;
            if (g !== want) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL step %0d: %0s = %b, reference %b", step, what, got, want);
            end
        end
    endtask
    task compare;
        reg [6:0] sg;
        reg matchn;
        begin
            if (!rds) begin
                for (k_ = 0; k_ < 4; k_ = k_ + 1) check1(dout[k_], dob[k_], "D0-D3 read");
                check1(dout[4], k, "D4 read (K)");
                check1(dout[5], 1'b1, "D5 read (open)");
            end else
                for (k_ = 0; k_ < 6; k_ = k_ + 1)
`ifdef SYNC_CELLS
                    begin checks = checks + 1; if (dout[k_] !== 1'b1) begin errors = errors + 1;
`else
                    begin checks = checks + 1; if (dout[k_] !== 1'bz) begin errors = errors + 1;
`endif
                        if (errors <= 20) $display("FAIL step %0d: D%0d out drives while not read", step, k_); end end
            for (k_ = 0; k_ < 7; k_ = k_ + 1) check1(pos[k_], {1'b0, q15[3:1]} != k_, "POS");
            check1(y0o, dec != 0, "IC9 Y0 (D1)");
            matchn = ~((cmp[1] ^ q15[1]) & (cmp[2] ^ q15[2]) & (cmp[3] ^ q15[3]) & ~bq);
            check1(b08o, k & matchn, "08-b (D1)");
            for (k_ = 0; k_ < 4; k_ = k_ + 1) begin
                sg = seg7(dig[k_], blank);
                check1(seg[7*k_+0], sg[0], "seg a"); check1(seg[7*k_+1], sg[1], "seg b");
                check1(seg[7*k_+2], sg[2], "seg c"); check1(seg[7*k_+3], sg[3], "seg d");
                check1(seg[7*k_+4], sg[4], "seg e"); check1(seg[7*k_+5], sg[5], "seg f");
                check1(seg[7*k_+6], sg[6], "seg g");
            end
            if (!matchn) n_match = n_match + 1;
        end
    endtask

    initial begin
        seed = SEED;
        for (k_ = 0; k_ < 256; k_ = k_ + 1) mem[k_] = 4'd0;
        for (k_ = 0; k_ < 4; k_ = k_ + 1) dig[k_] = 4'd0;
        #50;
        for (step = 0; step < STEPS; step = step + 1) begin
            if (step % 2 == 0) rc1 = ~rc1;
            #5;
            kind = $unsigned($random(seed)) % 16;
            case (kind)
            0, 1, 2: begin      // a CPU write: address and data, then /CS6 and /W
                a = $random(seed); din = $random(seed);
                if ($unsigned($random(seed)) % 3 == 0) din[4] = 1'b1;   // unlock often
                #3 cs6_n = 0; #3 w_n = 0; #6 w_n = 1; #3 cs6_n = 1;
                n_w = n_w + 1;
            end
            3, 4: begin         // a CPU read, compared while the strobes are low
                a = $random(seed);
                #3 cs6_n = 0; #3 r_n = 0; #6 compare; r_n = 1; #3 cs6_n = 1;
                n_r = n_r + 1;
            end
            5: blank = ~blank;
            6: rc2 = ~rc2;
            7: if ($unsigned($random(seed)) % 32 == 0) begin pwr = 0; #10 pwr = 1; n_pwr = n_pwr + 1; end
            default: ;
            endcase
            #(40 - 5 - ((kind <= 2) ? 15 : (kind <= 4) ? 15 : (kind == 7 && n_pwr > 0) ? 0 : 0));
            if (dec == 4 || dec == 5 || dec == 6 || dec == 7) n_dig = n_dig + 1;
            if (wen) n_lock = n_lock + 1;
            compare;
            #5;
        end
        if (n_w < 1000 || n_r < 1000 || n_dig < 1000 || n_lock < 1000 || n_pwr < 20 || n_match < 100) begin
            $display("FAIL tb_board_disp: weak coverage: %0d writes, %0d reads, %0d digit strobes, locked at %0d checks, %0d power drops, %0d matches",
                     n_w, n_r, n_dig, n_lock, n_pwr, n_match);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_disp: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_disp: %0d checks over %0d steps (%0d writes, %0d reads, %0d digit strobes, %0d power drops, %0d position matches)",
                      checks, STEPS, n_w, n_r, n_dig, n_pwr, n_match);
        $finish;
    end
endmodule
