// SPDX-License-Identifier: GPL-3.0-or-later
// TTL packages for the Monaco GP and Monza GP board transcriptions (docs/NET_NAMES.md).
// Ports are the physical pins. An open input reads high. Supply pins omitted.
//
// Timing is nominal, not measured: it only orders events.
//   gate 0.01 ns, latch 0.02 ns, clock to output 1 ns;
//   every clock and asynchronous input ignores pulses shorter than 3 ns.
// EPROM access 10 ns (2708; a real one takes up to 450 ns): longer than a
// counter's clock to output plus the clock filter, so a latch clocked from the
// counter that addresses the EPROM takes the byte from before the count.
// Timed parts (74123, 555, RC shaper) count periods of the simulation time
// base on their tb input (7 MHz). Their lengths come from the R and C values
// of the netlist's parts; a test bench may override them with defparam.
// They read their inputs at a rising tb and change their outputs 5 ns later.
`timescale 1ns/1ps
`default_nettype none

`define TTL(x)  ((x) === 1'bz ? 1'b1 : (x))
`define TTL_G   0.01
`define TTL_L   0.02
`define TTL_CQ  1.0
`define TTL_W   3.0
`define TTL_T   5.0
`define TTL_F   7.1525e6
`define TTL_A   10.0

module ttl_filt(input wire a, output wire y);
    assign #(`TTL_W) y = `TTL(a);
endmodule

// Quad 2-input NAND
module ttl_7400(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = ~(`TTL(p1)  & `TTL(p2));
    assign #(`TTL_G) p6  = ~(`TTL(p4)  & `TTL(p5));
    assign #(`TTL_G) p8  = ~(`TTL(p9)  & `TTL(p10));
    assign #(`TTL_G) p11 = ~(`TTL(p12) & `TTL(p13));
endmodule

// Quad 2-input NOR
module ttl_7402(input wire p2,p3,p5,p6,p8,p9,p11,p12, output wire p1,p4,p10,p13);
    assign #(`TTL_G) p1  = ~(`TTL(p2)  | `TTL(p3));
    assign #(`TTL_G) p4  = ~(`TTL(p5)  | `TTL(p6));
    assign #(`TTL_G) p10 = ~(`TTL(p8)  | `TTL(p9));
    assign #(`TTL_G) p13 = ~(`TTL(p11) | `TTL(p12));
endmodule

// Hex inverter
module ttl_7404(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = ~`TTL(p1);
    assign #(`TTL_G) p4  = ~`TTL(p3);
    assign #(`TTL_G) p6  = ~`TTL(p5);
    assign #(`TTL_G) p8  = ~`TTL(p9);
    assign #(`TTL_G) p10 = ~`TTL(p11);
    assign #(`TTL_G) p12 = ~`TTL(p13);
endmodule

// Hex inverter, open collector, 30 V. An output that is off is given as
// high: the pull-up taken as fitted, or the transistor base it drives off.
module ttl_7406(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = ~`TTL(p1);
    assign #(`TTL_G) p4  = ~`TTL(p3);
    assign #(`TTL_G) p6  = ~`TTL(p5);
    assign #(`TTL_G) p8  = ~`TTL(p9);
    assign #(`TTL_G) p10 = ~`TTL(p11);
    assign #(`TTL_G) p12 = ~`TTL(p13);
endmodule

// Hex buffer, open collector. The pull-up is taken as fitted.
module ttl_7407(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = `TTL(p1);
    assign #(`TTL_G) p4  = `TTL(p3);
    assign #(`TTL_G) p6  = `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9);
    assign #(`TTL_G) p10 = `TTL(p11);
    assign #(`TTL_G) p12 = `TTL(p13);
endmodule

// Quad 2-input AND
module ttl_7408(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = `TTL(p1)  & `TTL(p2);
    assign #(`TTL_G) p6  = `TTL(p4)  & `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9)  & `TTL(p10);
    assign #(`TTL_G) p11 = `TTL(p12) & `TTL(p13);
endmodule

// Triple 3-input NAND
module ttl_7410(input wire p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign #(`TTL_G) p12 = ~(`TTL(p1) & `TTL(p2)  & `TTL(p13));
    assign #(`TTL_G) p6  = ~(`TTL(p3) & `TTL(p4)  & `TTL(p5));
    assign #(`TTL_G) p8  = ~(`TTL(p9) & `TTL(p10) & `TTL(p11));
endmodule

// Triple 3-input AND
module ttl_7411(input wire p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign #(`TTL_G) p12 = `TTL(p1) & `TTL(p2)  & `TTL(p13);
    assign #(`TTL_G) p6  = `TTL(p3) & `TTL(p4)  & `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9) & `TTL(p10) & `TTL(p11);
endmodule

// Quad 2-input AND, open collector. The pull-up is taken as fitted.
module ttl_7409(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = `TTL(p1)  & `TTL(p2);
    assign #(`TTL_G) p6  = `TTL(p4)  & `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9)  & `TTL(p10);
    assign #(`TTL_G) p11 = `TTL(p12) & `TTL(p13);
endmodule

// Triple 3-input NAND, open collector. The pull-up is taken as fitted.
module ttl_7412(input wire p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign #(`TTL_G) p12 = ~(`TTL(p1) & `TTL(p2)  & `TTL(p13));
    assign #(`TTL_G) p6  = ~(`TTL(p3) & `TTL(p4)  & `TTL(p5));
    assign #(`TTL_G) p8  = ~(`TTL(p9) & `TTL(p10) & `TTL(p11));
endmodule

// Dual 4-input NAND
module ttl_7420(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p6,p8);
    assign #(`TTL_G) p6 = ~(`TTL(p1) & `TTL(p2)  & `TTL(p4)  & `TTL(p5));
    assign #(`TTL_G) p8 = ~(`TTL(p9) & `TTL(p10) & `TTL(p12) & `TTL(p13));
endmodule

// Dual 4-input AND
module ttl_7421(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p6,p8);
    assign #(`TTL_G) p6 = `TTL(p1) & `TTL(p2) & `TTL(p4)  & `TTL(p5);
    assign #(`TTL_G) p8 = `TTL(p9) & `TTL(p10) & `TTL(p12) & `TTL(p13);
endmodule

// Dual 4-input NOR with strobe (pins 3 and 11)
module ttl_7425(input wire p1,p2,p3,p4,p5,p9,p10,p11,p12,p13, output wire p6,p8);
    assign #(`TTL_G) p6 = ~(`TTL(p3)  & (`TTL(p1) | `TTL(p2)  | `TTL(p4)  | `TTL(p5)));
    assign #(`TTL_G) p8 = ~(`TTL(p11) & (`TTL(p9) | `TTL(p10) | `TTL(p12) | `TTL(p13)));
endmodule

// Triple 3-input NOR
module ttl_7427(input wire p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign #(`TTL_G) p12 = ~(`TTL(p1) | `TTL(p2)  | `TTL(p13));
    assign #(`TTL_G) p6  = ~(`TTL(p3) | `TTL(p4)  | `TTL(p5));
    assign #(`TTL_G) p8  = ~(`TTL(p9) | `TTL(p10) | `TTL(p11));
endmodule

// Quad 2-input OR
module ttl_7432(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = `TTL(p1)  | `TTL(p2);
    assign #(`TTL_G) p6  = `TTL(p4)  | `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9)  | `TTL(p10);
    assign #(`TTL_G) p11 = `TTL(p12) | `TTL(p13);
endmodule

// BCD to decimal decoder. A,B,C,D = 15,14,13,12; outputs 0..9 = 1..7, 9..11.
module ttl_7442(input wire p15,p14,p13,p12, output wire p1,p2,p3,p4,p5,p6,p7,p9,p10,p11);
    wire [3:0] n = {`TTL(p12),`TTL(p13),`TTL(p14),`TTL(p15)};
    assign #(`TTL_G) {p11,p10,p9,p7,p6,p5,p4,p3,p2,p1} = ~(10'd1 << n);
endmodule

// BCD to decimal decoder/driver, open collector, 30 V (7445). Pins as the
// 7442: A,B,C,D = 15,14,13,12; outputs 0..9 = 1..7, 9..11. An output that is
// off is given as high: the pull-up taken as fitted, or the transistor base
// it drives off.
module ttl_7445(input wire p15,p14,p13,p12, output wire p1,p2,p3,p4,p5,p6,p7,p9,p10,p11);
    wire [3:0] n = {`TTL(p12),`TTL(p13),`TTL(p14),`TTL(p15)};
    assign #(`TTL_G) {p11,p10,p9,p7,p6,p5,p4,p3,p2,p1} = ~(10'd1 << n);
endmodule

// BCD to seven-segment decoder, active-high outputs with pull-ups (7448).
// A,B,C,D = 7,1,2,6; /LT 3, /RBI 5, /BI 4 (BI/RBO; only its input side is
// modelled); a..g = 13,12,11,10,9,15,14. Codes 10..14 give the data sheet's
// glyphs, 15 is blank. /BI low blanks; else /LT low lights every segment;
// else /RBI low blanks a 0.
module ttl_7448(input wire p7,p1,p2,p6,p3,p5,p4, output wire p13,p12,p11,p10,p9,p15,p14);
    wire [3:0] n = {`TTL(p6),`TTL(p2),`TTL(p1),`TTL(p7)};
    reg [6:0] s;                       // {g,f,e,d,c,b,a}
    always @* case (n)
        4'd0:  s = 7'b0111111;  4'd1:  s = 7'b0000110;  4'd2:  s = 7'b1011011;
        4'd3:  s = 7'b1001111;  4'd4:  s = 7'b1100110;  4'd5:  s = 7'b1101101;
        4'd6:  s = 7'b1111100;  4'd7:  s = 7'b0000111;  4'd8:  s = 7'b1111111;
        4'd9:  s = 7'b1100111;  4'd10: s = 7'b1011000;  4'd11: s = 7'b1001100;
        4'd12: s = 7'b1100010;  4'd13: s = 7'b1101001;  4'd14: s = 7'b1111000;
        default: s = 7'b0000000;
    endcase
    wire [6:0] o = !`TTL(p4) ? 7'b0000000 : !`TTL(p3) ? 7'b1111111 :
                   (!`TTL(p5) && n == 4'd0) ? 7'b0000000 : s;
    assign #(`TTL_G) {p14,p15,p9,p10,p11,p12,p13} = o;
endmodule

// BCD to seven segments, open-collector active-low outputs (7447): the 7448's
// pins and function with every segment output inverted (low = segment on;
// the pull-up or display is taken as fitted).
module ttl_7447(input wire p7,p1,p2,p6,p3,p5,p4, output wire p13,p12,p11,p10,p9,p15,p14);
    wire [6:0] s;
    ttl_7448 dec(.p7(p7), .p1(p1), .p2(p2), .p6(p6), .p3(p3), .p5(p5), .p4(p4),
                 .p13(s[0]), .p12(s[1]), .p11(s[2]), .p10(s[3]), .p9(s[4]), .p15(s[5]), .p14(s[6]));
    assign {p14,p15,p9,p10,p11,p12,p13} = ~{s[6],s[5],s[4],s[3],s[2],s[1],s[0]};
endmodule

// Quad D flip-flop with true and inverted outputs (74175). /CLR 1, CLK 9;
// D1..D4 = 4, 5, 12, 13; Q1..Q4 = 2, 7, 10, 15; /Q1../Q4 = 3, 6, 11, 14.
// INIT = power-up Q4..Q1, simulation only.
module ttl_74175(input wire p1,p9,p4,p5,p12,p13, output wire p2,p3,p7,p6,p10,p11,p15,p14);
    parameter [3:0] INIT = 4'd0;
    wire ck, clr_n;
    ttl_filt fck(p9, ck), fclr(p1, clr_n);
    reg [3:0] q = INIT;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && clr_n)
            q <= #(`TTL_CQ) {`TTL(p13),`TTL(p12),`TTL(p5),`TTL(p4)};
        ck_l = ck;
    end
    always @(clr_n) if (!clr_n) q <= #(`TTL_L) 4'd0;
    assign {p15,p10,p7,p2} = q;
    assign #(`TTL_G) {p14,p11,p6,p3} = ~q;
endmodule

// Dual D flip-flop, rising clock. Preset and clear both low: Q and /Q high.
// INIT = power-up {2Q, 1Q}, simulation only. CLR_AT_CQ {2, 1}: see ttl_dff.
module ttl_7474(input wire p1,p2,p3,p4,p13,p12,p11,p10, output wire p5,p6,p9,p8);
    parameter [1:0] INIT = 2'b00;
    parameter [1:0] CLR_AT_CQ = 2'b00;
    ttl_dff #(INIT[0], CLR_AT_CQ[0]) ff1(.clr_in(p1),  .d(p2),  .ck_in(p3),  .pr_in(p4),  .q(p5), .q_n(p6));
    ttl_dff #(INIT[1], CLR_AT_CQ[1]) ff2(.clr_in(p13), .d(p12), .ck_in(p11), .pr_in(p10), .q(p9), .q_n(p8));
endmodule
// One half of a 7474. Used by name where no pin numbers are drawn.
// CLR_AT_CQ = 1 looks at /CLR and /PR when the clock acts (1 ns after the
// edge) instead of at the edge, so a clear released in the same change as
// the clock edge lets D through (the rule of tests/pro_sheet_n_reference.v);
// simulation only.
module ttl_dff(input wire clr_in, d, ck_in, pr_in, output reg q, output wire q_n);
    parameter INIT = 1'b0;
    parameter CLR_AT_CQ = 1'b0;
    reg dd;
    wire ck, clr_n, pr_n;
    ttl_filt fck(ck_in, ck), fclr(clr_in, clr_n), fpr(pr_in, pr_n);
    reg ck_l = 1'bx;
    initial q = INIT;
    assign #(`TTL_L) q_n = (!clr_n && !pr_n) ? 1'b1 : ~q;
    always @(clr_n or pr_n)
        if (!pr_n)       q <= #(`TTL_L) 1'b1;
        else if (!clr_n) q <= #(`TTL_L) 1'b0;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && CLR_AT_CQ) begin
            dd = `TTL(d);
            #(`TTL_CQ) if (clr_n && pr_n) q <= dd;
        end else if (ck_l === 1'b0 && ck === 1'b1 && clr_n && pr_n) q <= #(`TTL_CQ) `TTL(d);
        ck_l = ck;
    end
endmodule

// Hex inverter, open collector, 15 V. The pull-up is taken as fitted.
module ttl_7416(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = ~`TTL(p1);
    assign #(`TTL_G) p4  = ~`TTL(p3);
    assign #(`TTL_G) p6  = ~`TTL(p5);
    assign #(`TTL_G) p8  = ~`TTL(p9);
    assign #(`TTL_G) p10 = ~`TTL(p11);
    assign #(`TTL_G) p12 = ~`TTL(p13);
endmodule

// 8-input NAND. Inputs 1, 2, 3, 4, 5, 6, 11, 12; output 8.
module ttl_7430(input wire p1,p2,p3,p4,p5,p6,p11,p12, output wire p8);
    assign #(`TTL_G) p8 = ~(`TTL(p1) & `TTL(p2) & `TTL(p3) & `TTL(p4) &
                            `TTL(p5) & `TTL(p6) & `TTL(p11) & `TTL(p12));
endmodule

// Hex Schmitt-trigger inverter (drawn with the hysteresis mark).
module ttl_7414(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = ~`TTL(p1);
    assign #(`TTL_G) p4  = ~`TTL(p3);
    assign #(`TTL_G) p6  = ~`TTL(p5);
    assign #(`TTL_G) p8  = ~`TTL(p9);
    assign #(`TTL_G) p10 = ~`TTL(p11);
    assign #(`TTL_G) p12 = ~`TTL(p13);
endmodule

// Hex buffer, open collector, 15 V. The pull-up is taken as fitted.
module ttl_7417(input wire p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign #(`TTL_G) p2  = `TTL(p1);
    assign #(`TTL_G) p4  = `TTL(p3);
    assign #(`TTL_G) p6  = `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9);
    assign #(`TTL_G) p10 = `TTL(p11);
    assign #(`TTL_G) p12 = `TTL(p13);
endmodule

// Dual 2-wide 2-input AND-OR-invert: 8 = /(1.13 + 9.10), 6 = /(2.3 + 4.5).
// The expander pins 11 and 12 are not modelled (open: no expander).
module ttl_7450(input wire p1,p13,p9,p10,p2,p3,p4,p5, output wire p8,p6);
    assign #(`TTL_G) p8 = ~((`TTL(p1) & `TTL(p13)) | (`TTL(p9) & `TTL(p10)));
    assign #(`TTL_G) p6 = ~((`TTL(p2) & `TTL(p3))  | (`TTL(p4) & `TTL(p5)));
endmodule

// 4-bit magnitude comparator. A0..A3 = 10, 12, 13, 15; B0..B3 = 9, 11, 14, 1;
// cascade inputs A<B 2, A=B 3, A>B 4; outputs A>B 5, A=B 6, A<B 7. Equal
// words follow the data sheet's cascade table.
module ttl_7485(input wire p1,p2,p3,p4,p9,p10,p11,p12,p13,p14,p15, output wire p5,p6,p7);
    wire [3:0] a = {`TTL(p15),`TTL(p13),`TTL(p12),`TTL(p10)};
    wire [3:0] b = {`TTL(p1),`TTL(p14),`TTL(p11),`TTL(p9)};
    wire ilt = `TTL(p2), ieq = `TTL(p3), igt = `TTL(p4);
    reg [2:0] o;                      // {A>B, A=B, A<B}
    always @* begin
        if ((^{a, b, ilt, ieq, igt}) === 1'bx) o = 3'bxxx;    // unknown inputs decide nothing
        else if (a > b) o = 3'b100;
        else if (a < b) o = 3'b001;
        else if (ieq) o = 3'b010;
        else if (igt && !ilt) o = 3'b100;
        else if (!igt && ilt) o = 3'b001;
        else if (igt && ilt) o = 3'b000;
        else o = 3'b101;
    end
    assign #(`TTL_G) {p5,p6,p7} = o;
endmodule

// Quad 2-input XOR
module ttl_7486(input wire p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = `TTL(p1)  ^ `TTL(p2);
    assign #(`TTL_G) p6  = `TTL(p4)  ^ `TTL(p5);
    assign #(`TTL_G) p8  = `TTL(p9)  ^ `TTL(p10);
    assign #(`TTL_G) p11 = `TTL(p12) ^ `TTL(p13);
endmodule

// One J-K flip-flop, falling clock, asynchronous clear: half a 74107.
// Used by name where the drawing gives no pin numbers.
module ttl_jk_n(input wire j, k, ck_in, clr_in, output reg q, output wire q_n);
    parameter INIT = 1'b0;
    wire ck, clr_n;
    ttl_filt fck(ck_in, ck), fclr(clr_in, clr_n);
    reg ck_l = 1'bx;
    initial q = INIT;
    assign q_n = ~q;
    // A clocked change lands TTL_CQ later, and only if /CLR is still high then:
    // the clear dominates a clock that comes just before it.
    reg nxt = INIT, land = 1'b0;
    always @(ck) begin
        if (ck_l === 1'b1 && ck === 1'b0 && clr_n)
            case ({`TTL(j), `TTL(k)})
                2'b01: begin nxt <= #(`TTL_CQ) 1'b0; land <= #(`TTL_CQ) ~land; end
                2'b10: begin nxt <= #(`TTL_CQ) 1'b1; land <= #(`TTL_CQ) ~land; end
                2'b11: begin nxt <= #(`TTL_CQ) ~q;   land <= #(`TTL_CQ) ~land; end
                default: ;
            endcase
        ck_l = ck;
    end
    always @(land) if (clr_n) q = nxt;
    always @(clr_n) if (!clr_n) q <= #(`TTL_L) 1'b0;
endmodule

// Dual J-K flip-flop. INIT = power-up {2Q, 1Q}, simulation only.
module ttl_74107(input wire p1,p4,p12,p13,p8,p11,p9,p10, output wire p3,p2,p5,p6);
    parameter [1:0] INIT = 2'b00;
    ttl_jk_n #(INIT[0]) ff1(.j(p1), .k(p4),  .ck_in(p12), .clr_in(p13), .q(p3), .q_n(p2));
    ttl_jk_n #(INIT[1]) ff2(.j(p8), .k(p11), .ck_in(p9),  .clr_in(p10), .q(p5), .q_n(p6));
endmodule

// Synchronous 4-bit binary counter, asynchronous clear.
// INIT = power-up {QD,QC,QB,QA}, simulation only. CLR_AT_CQ = 1 looks at
// /CLR when the clock acts (1 ns after the edge) instead of at the edge, so
// a clear released in the same change as the clock edge lets the count
// through (the rule of tests/pro_sheet_n_reference.v); simulation only.
module ttl_74161(input wire p1,p2,p3,p4,p5,p6,p7,p9,p10, output wire p14,p13,p12,p11,p15);
    parameter [3:0] INIT = 4'd0;
    parameter CLR_AT_CQ = 1'b0;
    wire ck, clr_n;
    ttl_filt fck(p2, ck), fclr(p1, clr_n);
    reg [3:0] q = INIT, nq;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && CLR_AT_CQ) begin
            if (!`TTL(p9))                  nq = {`TTL(p6),`TTL(p5),`TTL(p4),`TTL(p3)};
            else if (`TTL(p7) && `TTL(p10)) nq = q + 4'd1;
            else                            nq = q;
            #(`TTL_CQ) if (clr_n) q <= nq;
        end else if (ck_l === 1'b0 && ck === 1'b1 && clr_n) begin
            if (!`TTL(p9))                  q <= #(`TTL_CQ) {`TTL(p6),`TTL(p5),`TTL(p4),`TTL(p3)};
            else if (`TTL(p7) && `TTL(p10)) q <= #(`TTL_CQ) q + 4'd1;
        end
        ck_l = ck;
    end
    always @(clr_n) if (!clr_n) q <= #(`TTL_L) 4'd0;
    assign {p11,p12,p13,p14} = q;
    assign #(`TTL_G) p15 = `TTL(p10) && q == 4'hf;
endmodule

// Synchronous 4-bit up/down binary counter (74191), asynchronous load.
// A 15, B 1, C 10, D 9; QA 3, QB 2, QC 6, QD 7; CLK 14, /CTEN 4, D/U 5
// (low up), /LOAD 11, MAX/MIN 12, /RCO 13. Counts on a rising CLK while
// /CTEN is low; takes A..D while /LOAD is low. MAX/MIN is high at 15 counting
// up or at 0 counting down; /RCO is low while MAX/MIN, CLK and /CTEN are low.
// INIT = power-up {QD,QC,QB,QA}, simulation only.
module ttl_74191(input wire p15,p1,p10,p9,p14,p4,p5,p11, output wire p3,p2,p6,p7,p12,p13);
    parameter [3:0] INIT = 4'd0;
    wire ck, ld_n;
    ttl_filt fck(p14, ck), fld(p11, ld_n);
    reg [3:0] q = INIT;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && ld_n && !`TTL(p4))
            q <= #(`TTL_CQ) `TTL(p5) ? q - 4'd1 : q + 4'd1;
        ck_l = ck;
    end
    always @(ld_n or p15 or p1 or p10 or p9)
        if (!ld_n) q <= #(`TTL_L) {`TTL(p9),`TTL(p10),`TTL(p1),`TTL(p15)};
    assign {p7,p6,p2,p3} = q;
    wire mm = `TTL(p5) ? (q == 4'h0) : (q == 4'hf);
    assign #(`TTL_G) p12 = mm;
    assign #(`TTL_G) p13 = ~(mm && !`TTL(p14) && !`TTL(p4));
endmodule

// Octal D flip-flop, rising clock, three-state outputs (74374). /OC 1, CLK 11;
// D1..D8 = 3, 4, 7, 8, 13, 14, 17, 18; Q1..Q8 = 2, 5, 6, 9, 12, 15, 16, 19.
// INIT = power-up Q8..Q1, simulation only.
module ttl_74374(input wire p1,p11,p3,p4,p7,p8,p13,p14,p17,p18,
                 output wire p2,p5,p6,p9,p12,p15,p16,p19);
    parameter [7:0] INIT = 8'd0;
    wire ck;
    ttl_filt fck(p11, ck);
    reg [7:0] q = INIT;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1)
            q <= #(`TTL_CQ) {`TTL(p18),`TTL(p17),`TTL(p14),`TTL(p13),`TTL(p8),`TTL(p7),`TTL(p4),`TTL(p3)};
        ck_l = ck;
    end
    assign #(`TTL_G) {p19,p16,p15,p12,p9,p6,p5,p2} = !`TTL(p1) ? q : 8'bz;
endmodule

// Dual 2-to-4 decoder (74139). 1: /G 1, A 2, B 3, Y0..Y3 = 4..7;
// 2: /G 15, A 14, B 13, Y0..Y3 = 12, 11, 10, 9. Outputs low when selected.
module ttl_74139(input wire p1,p2,p3,p15,p14,p13, output wire p4,p5,p6,p7,p12,p11,p10,p9);
    wire [1:0] s1 = {`TTL(p3),`TTL(p2)}, s2 = {`TTL(p13),`TTL(p14)};
    assign #(`TTL_G) {p7,p6,p5,p4}   = `TTL(p1)  ? 4'hf : ~(4'd1 << s1);
    assign #(`TTL_G) {p9,p10,p11,p12} = `TTL(p15) ? 4'hf : ~(4'd1 << s2);
endmodule

// 4-bit D register, three-state outputs (74173). M 1, N 2 (both low: outputs
// on); 1Q..4Q = 3..6; CLK 7; /G1 9, /G2 10 (both low: load on a rising CLK);
// 1D..4D = 14, 13, 12, 11; CLR 15 (high clears). INIT = power-up 4Q..1Q.
module ttl_74173(input wire p1,p2,p7,p9,p10,p14,p13,p12,p11,p15, output wire p3,p4,p5,p6);
    parameter [3:0] INIT = 4'd0;
    wire ck, clr;
    ttl_filt fck(p7, ck), fclr(p15, clr);
    reg [3:0] q = INIT;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && !clr && !`TTL(p9) && !`TTL(p10))
            q <= #(`TTL_CQ) {`TTL(p11),`TTL(p12),`TTL(p13),`TTL(p14)};
        ck_l = ck;
    end
    always @(clr) if (clr) q <= #(`TTL_L) 4'd0;
    assign #(`TTL_G) {p6,p5,p4,p3} = (!`TTL(p1) && !`TTL(p2)) ? q : 4'bz;
endmodule

// 4-bit binary full adder (74283). A1..A4 = 5, 3, 14, 12; B1..B4 = 6, 2, 15,
// 11; C0 7; S1..S4 = 4, 1, 13, 10; C4 9.
module ttl_74283(input wire p5,p3,p14,p12,p6,p2,p15,p11,p7, output wire p4,p1,p13,p10,p9);
    wire [4:0] s = {1'b0,`TTL(p12),`TTL(p14),`TTL(p3),`TTL(p5)} +
                   {1'b0,`TTL(p11),`TTL(p15),`TTL(p2),`TTL(p6)} + `TTL(p7);
    assign #(`TTL_G) {p9,p10,p13,p1,p4} = s;
endmodule

// Quad 2-to-1 multiplexer, three-state (74257). Select 1 (low: A), /G 15
// (high: outputs off). A, B, Y = 2, 3, 4; 5, 6, 7; 11, 10, 9; 14, 13, 12.
module ttl_74257(input wire p1,p2,p3,p5,p6,p10,p11,p13,p14,p15, output wire p4,p7,p9,p12);
    wire s = `TTL(p1), g = !`TTL(p15);
    assign #(`TTL_G) p4  = g ? (s ? `TTL(p3)  : `TTL(p2))  : 1'bz;
    assign #(`TTL_G) p7  = g ? (s ? `TTL(p6)  : `TTL(p5))  : 1'bz;
    assign #(`TTL_G) p9  = g ? (s ? `TTL(p10) : `TTL(p11)) : 1'bz;
    assign #(`TTL_G) p12 = g ? (s ? `TTL(p13) : `TTL(p14)) : 1'bz;
endmodule

// Quad buffer, three-state (74125). /G, A, Y = 1, 2, 3; 4, 5, 6; 10, 9, 8;
// 13, 12, 11. A low /G turns the output on.
module ttl_74125(input wire p1,p2,p4,p5,p10,p9,p13,p12, output wire p3,p6,p8,p11);
    assign #(`TTL_G) p3  = !`TTL(p1)  ? `TTL(p2)  : 1'bz;
    assign #(`TTL_G) p6  = !`TTL(p4)  ? `TTL(p5)  : 1'bz;
    assign #(`TTL_G) p8  = !`TTL(p10) ? `TTL(p9)  : 1'bz;
    assign #(`TTL_G) p11 = !`TTL(p13) ? `TTL(p12) : 1'bz;
endmodule

// 256 x 4 PROM, open collector (MMI 6300). A0..A7 = 5, 6, 7, 4, 3, 2, 1, 15;
// O1..O4 = 12, 11, 10, 9; /E1 13, /E2 14. The pull-up is taken as fitted: an
// output off reads high. Contents: the low nibbles of the +ROM image at OFFSET.
module ttl_6300(input wire p5,p6,p7,p4,p3,p2,p1,p15,p13,p14, output wire p12,p11,p10,p9);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 8800;
    reg [7:0] image [0:SIZE-1];
    reg [1023:0] path;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "ttl_6300: missing +ROM");
        $readmemh(path, image);
    end
    wire [7:0] a = {`TTL(p15),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4),`TTL(p7),`TTL(p6),`TTL(p5)};
    wire en = !`TTL(p13) && !`TTL(p14);
    wire [7:0] d = image[OFFSET+a];
    assign #(`TTL_G) {p9,p10,p11,p12} = en ? d[3:0] : 4'hf;
endmodule

// 1K x 8 EPROM (2708). A0..A9 = 8, 7, 6, 5, 4, 3, 2, 1, 23, 22; O1..O8 = 9,
// 10, 11, 13..17; /CS 20. Supply and program pins (18, 19, 21) are not
// ports. The contents are read from the image given with +ROM; OFFSET is
// this EPROM's place in it, SIZE the image's length in bytes.
module ttl_2708(input wire p8,p7,p6,p5,p4,p3,p2,p1,p23,p22,p20,
                output wire p9,p10,p11,p13,p14,p15,p16,p17);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 8800;
    reg [7:0] image [0:SIZE-1];
    reg [1023:0] path;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "ttl_2708: missing +ROM");
        $readmemh(path, image);
    end
    wire [9:0] a = {`TTL(p22),`TTL(p23),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4),`TTL(p5),`TTL(p6),`TTL(p7),`TTL(p8)};
    assign #(`TTL_A) {p17,p16,p15,p14,p13,p11,p10,p9} = !`TTL(p20) ? image[OFFSET+a] : 8'bz;
endmodule

// Hex D flip-flop, rising clock, asynchronous clear. CP 9, /MR 1;
// D1..D6 = 3, 4, 6, 11, 13, 14; Q1..Q6 = 2, 5, 7, 10, 12, 15.
// INIT = power-up Q6..Q1, simulation only.
module ttl_74174(input wire p1,p3,p4,p6,p9,p11,p13,p14, output wire p2,p5,p7,p10,p12,p15);
    parameter [5:0] INIT = 6'd0;
    wire ck, mr_n;
    ttl_filt fck(p9, ck), fmr(p1, mr_n);
    reg [5:0] q = INIT;
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && mr_n)
            q <= #(`TTL_CQ) {`TTL(p14),`TTL(p13),`TTL(p11),`TTL(p6),`TTL(p4),`TTL(p3)};
        ck_l = ck;
    end
    always @(mr_n) if (!mr_n) q <= #(`TTL_L) 6'd0;
    assign {p15,p12,p10,p7,p5,p2} = q;
endmodule

// 10-line to 4-line priority encoder. Inputs 1..9 = 11, 12, 13, 1, 2, 3,
// 4, 5, 10, active low, 9 highest; outputs A 9, B 7, C 6, D 14, active low.
module ttl_74147(input wire p1,p2,p3,p4,p5,p10,p11,p12,p13, output wire p6,p7,p9,p14);
    wire [9:1] in_n = {`TTL(p10),`TTL(p5),`TTL(p4),`TTL(p3),`TTL(p2),`TTL(p1),`TTL(p13),`TTL(p12),`TTL(p11)};
    reg [3:0] n;
    integer k;
    always @* begin
        n = 4'd0;
        for (k = 1; k <= 9; k = k + 1) if (!in_n[k]) n = k;
    end
    assign #(`TTL_G) {p14,p6,p7,p9} = ~n;
endmodule

// Hex inverting three-state buffer. /G1 1 enables A1..A4 (2, 4, 6, 10) to
// Y1..Y4 (3, 5, 7, 9); /G2 15 enables A5, A6 (12, 14) to Y5, Y6 (11, 13).
module ttl_74368(input wire p1,p2,p4,p6,p10,p12,p14,p15, output wire p3,p5,p7,p9,p11,p13);
    wire g1 = !`TTL(p1), g2 = !`TTL(p15);
    assign #(`TTL_G) {p9,p7,p5,p3} = g1 ? ~{`TTL(p10),`TTL(p6),`TTL(p4),`TTL(p2)} : 4'bzzzz;
    assign #(`TTL_G) {p13,p11}     = g2 ? ~{`TTL(p14),`TTL(p12)} : 2'bzz;
endmodule

// 8-to-1 multiplexer. D0..D7 = 4,3,2,1,15,14,13,12; A,B,C = 11,10,9;
// strobe 7 (low enables); Y 5, W 6.
module ttl_74151(input wire p1,p2,p3,p4,p7,p9,p10,p11,p12,p13,p14,p15, output wire p5,p6);
    wire [7:0] d = {`TTL(p12),`TTL(p13),`TTL(p14),`TTL(p15),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4)};
    wire [2:0] s = {`TTL(p9),`TTL(p10),`TTL(p11)};
    wire y = !`TTL(p7) && d[s];
    assign #(`TTL_G) p5 = y;
    assign #(`TTL_G) p6 = !y;
endmodule

// Dual 4-to-1 multiplexer. A 14, B 2; strobes 1 and 15 (low enables);
// 1C0..1C3 = 6,5,4,3, 1Y 7; 2C0..2C3 = 10,11,12,13, 2Y 9.
module ttl_74153(input wire p1,p2,p3,p4,p5,p6,p10,p11,p12,p13,p14,p15, output wire p7,p9);
    wire [1:0] s  = {`TTL(p2),`TTL(p14)};
    wire [3:0] c1 = {`TTL(p3),`TTL(p4),`TTL(p5),`TTL(p6)};
    wire [3:0] c2 = {`TTL(p13),`TTL(p12),`TTL(p11),`TTL(p10)};
    assign #(`TTL_G) p7 = !`TTL(p1)  && c1[s];
    assign #(`TTL_G) p9 = !`TTL(p15) && c2[s];
endmodule

// Quad 2-to-1 multiplexer. Select 1 (low: A), strobe 15 (low enables).
// A,B,Y = 2,3,4; 5,6,7; 11,10,9; 14,13,12.
module ttl_74157(input wire p1,p2,p3,p5,p6,p10,p11,p13,p14,p15, output wire p4,p7,p9,p12);
    wire s = `TTL(p1), g = !`TTL(p15);
    assign #(`TTL_G) p4  = g && (s ? `TTL(p3)  : `TTL(p2));
    assign #(`TTL_G) p7  = g && (s ? `TTL(p6)  : `TTL(p5));
    assign #(`TTL_G) p9  = g && (s ? `TTL(p10) : `TTL(p11));
    assign #(`TTL_G) p12 = g && (s ? `TTL(p13) : `TTL(p14));
endmodule

// Dual 4-bit binary counter, falling clock, clear high.
// 1: CLK 1, CLR 2, QA..QD = 3,4,5,6. 2: CLK 13, CLR 12, QA..QD = 11,10,9,8.
// INIT = power-up {2QD..2QA, 1QD..1QA}, simulation only.
module ttl_74393(input wire p1,p2,p13,p12, output wire p3,p4,p5,p6,p11,p10,p9,p8);
    parameter [7:0] INIT = 8'd0;
    ttl_cnt4_n #(INIT[3:0]) c1(.ck_in(p1),  .mr_in(p2),  .q({p6,p5,p4,p3}));
    ttl_cnt4_n #(INIT[7:4]) c2(.ck_in(p13), .mr_in(p12), .q({p8,p9,p10,p11}));
endmodule
module ttl_cnt4_n(input wire ck_in, mr_in, output reg [3:0] q);
    parameter [3:0] INIT = 4'd0;
    wire ck, mr;
    ttl_filt fck(ck_in, ck), fmr(mr_in, mr);
    reg ck_l = 1'bx;
    initial q = INIT;
    always @(mr) if (mr) q <= #(`TTL_L) 4'd0;
    always @(ck) begin
        if (ck_l === 1'b1 && ck === 1'b0 && !mr) q <= #(`TTL_CQ) q + 4'd1;
        ck_l = ck;
    end
endmodule

// Quad /S-/R latch. /R,/S,Q = 1,(2,3),4; 5,6,7; 10,(11,12),9; 14,15,13.
// INIT = power-up {4Q,3Q,2Q,1Q}, simulation only. FILT = 0 takes /S and /R
// without the 3 ns filter: a simulation choice for the hazard rule of a
// sheet's reference, set by its bench like INIT.
module ttl_74279(input wire p1,p2,p3,p5,p6,p10,p11,p12,p14,p15, output wire p4,p7,p9,p13);
    parameter [3:0] INIT = 4'd0;
    parameter FILT = 1'b1;
    ttl_sr_n #(INIT[0], FILT) l1(.s_in(`TTL(p2) & `TTL(p3)),   .r_in(p1),  .q(p4));
    ttl_sr_n #(INIT[1], FILT) l2(.s_in(p6),                    .r_in(p5),  .q(p7));
    ttl_sr_n #(INIT[2], FILT) l3(.s_in(`TTL(p11) & `TTL(p12)), .r_in(p10), .q(p9));
    ttl_sr_n #(INIT[3], FILT) l4(.s_in(p15),                   .r_in(p14), .q(p13));
endmodule
// One latch. It looks at /S and /R a moment after either changes, so that
// both released together hold it. Used by name where no pin numbers are drawn.
module ttl_sr_n(input wire s_in, r_in, output reg q);
    parameter INIT = 1'b0;
    parameter FILT = 1'b1;
    wire s_n, r_n, s_f, r_f;
    ttl_filt fs(s_in, s_f), fr(r_in, r_f);
    assign s_n = FILT ? s_f : `TTL(s_in);
    assign r_n = FILT ? r_f : `TTL(r_in);
    initial q = INIT;
    always @(s_n or r_n) begin
        #(`TTL_L);
        if (!s_n)      q = 1'b1;
        else if (!r_n) q = 1'b0;
    end
endmodule

// 8-bit addressable latch. A0..A2 = 1, 2, 3; D 13, /E 14, /CLR 15;
// Q0..Q3 = 4..7, Q4..Q7 = 9..12. /CLR low: with /E high every output is
// low, with /E low the addressed output follows D and the others are low.
// /CLR high: the addressed output follows D while /E is low; all hold
// while /E is high. INIT = power-up Q7..Q0, simulation only.
module ttl_74259(input wire p1,p2,p3,p13,p14,p15, output wire p4,p5,p6,p7,p9,p10,p11,p12);
    parameter [7:0] INIT = 8'd0;
    reg [7:0] q = INIT;
    wire [2:0] a = {`TTL(p3),`TTL(p2),`TTL(p1)};
    wire d = `TTL(p13), e_n = `TTL(p14), clr_n = `TTL(p15);
    always @* begin
        if (!clr_n) q = e_n ? 8'd0 : ({7'd0, d} << a);
        else if (!e_n) q[a] = d;
    end
    assign #(`TTL_G) {p12,p11,p10,p9,p7,p6,p5,p4} = q;
endmodule

// Hex three-state buffer. /G1 1 enables A1..A4 (2, 4, 6, 10) to Y1..Y4
// (3, 5, 7, 9); /G2 15 enables A5, A6 (12, 14) to Y5, Y6 (11, 13).
module ttl_74367(input wire p1,p2,p4,p6,p10,p12,p14,p15, output wire p3,p5,p7,p9,p11,p13);
    wire g1 = !`TTL(p1), g2 = !`TTL(p15);
    assign #(`TTL_G) {p9,p7,p5,p3} = g1 ? {`TTL(p10),`TTL(p6),`TTL(p4),`TTL(p2)} : 4'bzzzz;
    assign #(`TTL_G) {p13,p11}     = g2 ? {`TTL(p14),`TTL(p12)} : 2'bzz;
endmodule

// 32 x 8 PROM (74S288). A0..A4 = 10..14, /CE 15; O1..O8 = 1..7, 9.
// The contents are read from the combined image given with +ROM; OFFSET is
// this PROM's place in it. GIVEN = 1 takes them from CONTENTS instead
// (address n in bits 8n+7..8n, O1 = bit 0): simulation only, set by a bench
// with defparam, for a PROM that has no place in the image (Pro PR-54, which
// has no dump). The netlist never gives contents.
module ttl_74S288(input wire p10,p11,p12,p13,p14,p15, output wire p1,p2,p3,p4,p5,p6,p7,p9);
    parameter integer OFFSET = 0;
    parameter integer GIVEN = 0;
    parameter [255:0] CONTENTS = 256'd0;
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "ttl_74S288: missing +ROM");
        $readmemh(path, image);
    end
    wire [4:0] a = {`TTL(p14),`TTL(p13),`TTL(p12),`TTL(p11),`TTL(p10)};
    assign #(`TTL_G) {p9,p7,p6,p5,p4,p3,p2,p1} = !`TTL(p15) ? (GIVEN ? CONTENTS[a*8 +: 8] : image[OFFSET+a]) : 8'bz;
endmodule

// 32 x 8 PROM, open collector (3188, 74S188 family; Pro lamp PROMs PR-01,
// PR-02 on board 96824). A0..A4 = 10..14, /CE 15; O1..O8 = 1..7, 9, as the
// Pro drawing numbers them. No dump is known and the PROMs have no place in
// the +ROM image: the outputs are unknown (x) while /CE is low, unless a
// bench sets GIVEN = 1 and CONTENTS (address n in bits 8n+7..8n, O1 = bit 0;
// simulation only, never in the netlist). /CE high turns every output off,
// given as high (the pull-ups are outside).
module ttl_3188(input wire p10,p11,p12,p13,p14,p15, output wire p1,p2,p3,p4,p5,p6,p7,p9);
    parameter integer GIVEN = 0;
    parameter [255:0] CONTENTS = 256'd0;
    wire [4:0] a = {`TTL(p14),`TTL(p13),`TTL(p12),`TTL(p11),`TTL(p10)};
    assign #(`TTL_G) {p9,p7,p6,p5,p4,p3,p2,p1} = `TTL(p15) ? 8'hff : (GIVEN ? CONTENTS[a*8 +: 8] : 8'bx);
endmodule

// 512 x 8 PROM, 7641 pin-out. A0..A7 = 8..1, A8 = 23; O1..O8 = 9,10,11,13..17;
// enabled while 20 and 21 are low and 18 and 19 high.
// The contents are read from the combined image given with +ROM
// (scripts/prepare_roms.py); OFFSET is this PROM's place in it.
module ttl_7641(input wire p1,p2,p3,p4,p5,p6,p7,p8,p18,p19,p20,p21,p23,
                output wire p9,p10,p11,p13,p14,p15,p16,p17);
    parameter integer OFFSET = 0;
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "ttl_7641: missing +ROM");
        $readmemh(path, image);
    end
    wire [8:0] a = {`TTL(p23),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4),`TTL(p5),`TTL(p6),`TTL(p7),`TTL(p8)};
    wire en = !`TTL(p20) && !`TTL(p21) && `TTL(p19) && `TTL(p18);
    assign #(`TTL_G) {p17,p16,p15,p14,p13,p11,p10,p9} = en ? image[OFFSET+a] : 8'bz;
endmodule

// Synchronous BCD up/down counter. B 1, QB 2, QA 3, CPD 4, CPU 5, QC 6, QD 7,
// D 9, C 10, /LOAD 11, /CO 12, /BO 13, CLR 14, A 15. CLR (high) and /LOAD
// (low) are asynchronous, CLR first. Counts down at a rising CPD while CPU is
// high; /BO is low while CPD is low at 0. (Up counting is not used and not
// modelled.) INIT = power-up {QD,QC,QB,QA}, simulation only.
module ttl_74192(input wire p1,p4,p5,p9,p10,p11,p14,p15, output wire p2,p3,p6,p7,p12,p13);
    parameter [3:0] INIT = 4'd0;
    wire cpd, ld_n, clr;
    ttl_filt fcp(p4, cpd), fld(p11, ld_n), fcl(p14, clr);
    reg [3:0] q = INIT;
    reg cpd_l = 1'bx;
    always @(clr or ld_n or p15 or p1 or p10 or p9)
        if (clr) q <= #(`TTL_L) 4'd0;
        else if (!ld_n) q <= #(`TTL_L) {`TTL(p9),`TTL(p10),`TTL(p1),`TTL(p15)};
    always @(cpd) begin
        if (cpd_l === 1'b0 && cpd === 1'b1 && !clr && ld_n && `TTL(p5))
            q <= #(`TTL_CQ) q == 4'd0 ? 4'd9 : q - 4'd1;
        cpd_l = cpd;
    end
    assign {p7,p6,p2,p3} = q;
    assign #(`TTL_G) p13 = ~(q == 4'd0 && !`TTL(p4));
    assign #(`TTL_G) p12 = ~(q == 4'd9 && !`TTL(p5));
endmodule

// Synchronous 4-bit binary up/down counter. A, B, C, D = 15, 1, 10, 9;
// QA, QB, QC, QD = 3, 2, 6, 7; DOWN 4, UP 5, /LOAD 11, CLR 14 (high), /CO
// 12, /BO 13. Counts up at a rising UP while DOWN is high, down at a rising
// DOWN while UP is high. CLR and /LOAD are asynchronous, CLR first.
// INIT = power-up {QD,QC,QB,QA}, simulation only.
module ttl_74193(input wire p15,p1,p10,p9,p4,p5,p11,p14, output wire p3,p2,p6,p7,p12,p13);
    parameter [3:0] INIT = 4'd0;
    wire up, dn;
    ttl_filt fup(p5, up), fdn(p4, dn);
    reg [3:0] q = INIT;
    reg up_l = 1'bx, dn_l = 1'bx;
    wire clr = `TTL(p14), ld_n = `TTL(p11);
    always @(up) begin
        if (up_l === 1'b0 && up === 1'b1 && !clr && ld_n && `TTL(p4)) q <= #(`TTL_CQ) q + 4'd1;
        up_l = up;
    end
    always @(dn) begin
        if (dn_l === 1'b0 && dn === 1'b1 && !clr && ld_n && `TTL(p5)) q <= #(`TTL_CQ) q - 4'd1;
        dn_l = dn;
    end
    always @(clr or ld_n or p15 or p1 or p10 or p9)
        if (clr) q <= #(`TTL_L) 4'd0;
        else if (!ld_n) q <= #(`TTL_L) {`TTL(p9),`TTL(p10),`TTL(p1),`TTL(p15)};
    assign {p7,p6,p2,p3} = q;
    assign #(`TTL_G) p12 = ~((&q) & ~`TTL(p5));
    assign #(`TTL_G) p13 = ~((~|q) & ~`TTL(p4));
endmodule

// Dual retriggerable monostable. 1: A 1, B 2, /CLR 3, Q 13, /Q 4, Cext 14,
// Rext/Cext 15. 2: A 9, B 10, /CLR 11, Q 5, /Q 12, Cext 6, Rext/Cext 7.
// The timing pins are not ports: R1, C1 (R2, C2) are the parts on them.
// tw = 0.28 R C (1 + 0.7/R in kohm), the data sheet's for C above 1000 pF.
// RUN = power-up {2, 1} with the pulse running, simulation only. PREV1
// (PREV2) = the levels {/CLR, B, A} taken as before power-up, so that the
// first change out of x can be an edge; 3'bxxx counts no edge from x. Both
// are simulation choices, set by a bench to its reference's rule.
module ttl_74123(input wire p1,p2,p3,p9,p10,p11,tb, output wire p13,p4,p5,p12);
    parameter real R1 = 0.0, C1 = 0.0, R2 = 0.0, C2 = 0.0;
    parameter integer PIXELS1 = R1 > 0.0 ? $rtoi(0.28*R1*C1*(1.0 + 700.0/R1)*`TTL_F + 0.5) : 1;
    parameter integer PIXELS2 = R2 > 0.0 ? $rtoi(0.28*R2*C2*(1.0 + 700.0/R2)*`TTL_F + 0.5) : 1;
    parameter [1:0] RUN = 2'b00;
    parameter [2:0] PREV1 = 3'b111, PREV2 = 3'b111;
    ttl_123_half #(PIXELS1, RUN[0], PREV1) m1(.a(p1),  .b(p2),  .clr_in(p3),  .tb(tb), .q(p13), .q_n(p4));
    ttl_123_half #(PIXELS2, RUN[1], PREV2) m2(.a(p9),  .b(p10), .clr_in(p11), .tb(tb), .q(p5),  .q_n(p12));
endmodule
// One half. Triggers: A falling while B is high, B rising while A is low,
// /CLR rising while A is low and B high; the filtered inputs are looked at
// together 0.5 ns after the first of them changes. /CLR low ends the pulse.
module ttl_123_half(input wire a, b, clr_in, tb, output reg q, output wire q_n);
    parameter integer PIXELS = 1;
    parameter RUN = 1'b0;
    parameter [2:0] PREV = 3'b111;
    integer left = RUN ? PIXELS : 0;
    wire fa, fb, clr_n;
    ttl_filt f1(a, fa), f2(b, fb), f3(clr_in, clr_n);
    reg fa_l = PREV[0], fb_l = PREV[1], clr_l = PREV[2];
    initial q = RUN;
    assign q_n = ~q;
    always @(fa or fb or clr_n) begin
        #0.5;
        if (clr_n === 1'b0) begin
            left = 0;
            q <= #(`TTL_L) 1'b0;
        end else if ((fa_l && !fa && fb) || (!fb_l && fb && !fa) || (clr_l === 1'b0 && clr_n && !fa && fb)) begin
            left = PIXELS;
            q <= #0.5 1'b1;
        end
        fa_l = fa; fb_l = fb; clr_l = clr_n;
    end
    always @(posedge tb) if (left > 0) begin
        left = left - 1;
        if (left == 0) q <= #(`TTL_T) 1'b0;
    end
endmodule

// 555 timer, astable: RESET 4, OUT 3. The timing pins (2, 6, 7, 5) are not
// ports: RA is the resistance from Vcc to 7, RB from 7 to 6 and 2, C from 6
// to GND. Output low while RESET is low; when it is released, high for FIRST
// periods (C charging from 0 V: ln 3 (RA + RB) C), then low for ln 2 RB C
// and high for ln 2 (RA + RB) C in turn. A RESET change acts at the next tb.
module ttl_555(input wire p4, tb, output reg p3);
    parameter real RA = 0.0, RB = 0.0, C = 0.0;
    parameter integer FIRST = $rtoi(1.0986123*(RA + RB)*C*`TTL_F + 0.5);
    parameter integer HIGH  = $rtoi(0.6931472*(RA + RB)*C*`TTL_F + 0.5);
    parameter integer LOW   = $rtoi(0.6931472*RB*C*`TTL_F + 0.5);
    integer left = 0;
    reg armed = 1'b1;
    initial p3 = 1'b0;
    always @(posedge tb) begin
        if (!`TTL(p4)) begin
            p3 <= #(`TTL_T) 1'b0;
            armed = 1'b1;
        end else if (armed) begin
            p3 <= #(`TTL_T) 1'b1;
            armed = 1'b0;
            left = FIRST;
        end else if (left > 1) left = left - 1;
        else begin
            left = p3 ? LOW : HIGH;
            p3 <= #(`TTL_T) ~p3;
        end
    end
endmodule

// A gate input behind a series R with C to ground: the level reaches the
// gate N periods later. N: the gate threshold is reached about 1.07 R C after
// an edge (R14/C27 on sheet A: 235 ns), rounded up. INIT = power-up level.
module ttl_rc(input wire a, tb, output reg y);
    parameter real R = 0.0, C = 0.0;
    parameter integer N = $rtoi(1.07*R*C*`TTL_F) + 1;
    parameter INIT = 1'b0;
    reg [N-1:0] sr = {N{INIT}};
    initial y = INIT;
    always @(posedge tb) begin
        sr = {sr, `TTL(a)};
        y <= #(`TTL_T) sr[N-1];
    end
endmodule

// A two-way switch on the board: common c is p1 when sel is 0, p2 when 1.
// sel is the switch's position, a port of the board.
module part_spdt(input wire p1, p2, sel, output wire c);
    assign c = sel ? `TTL(p2) : `TTL(p1);
endmodule

// One 2-input NAND: a quarter 7400. Used by name where the drawing gives no
// pin numbers (A, B, Y).
module ttl_nand2(input wire a, b, output wire y);
    assign #(`TTL_G) y = ~(`TTL(a) & `TTL(b));
endmodule

// One inverter: a sixth of a 7404. Used by name where the drawing gives no
// pin numbers (A, Y).
module ttl_inv(input wire a, output wire y);
    assign #(`TTL_G) y = ~`TTL(a);
endmodule

// Dual decade counter. 1: CKA 1, CLR 2, QA 3, CKB 4, QB 5, QC 6, QD 7.
// 2: CKA 15, CLR 14, QA 13, CKB 12, QB 11, QC 10, QD 9. QA toggles at a
// falling CKA; QB..QD count 0..4 at a falling CKB (divide by 5); CLR high
// clears. INIT = power-up {2QD..2QA, 1QD..1QA}, simulation only.
module ttl_74390(input wire p1,p2,p4,p15,p14,p12, output wire p3,p5,p6,p7,p13,p11,p10,p9);
    parameter [7:0] INIT = 8'd0;
    ttl_390_half #(INIT[3:0]) c1(.cka_in(p1),  .ckb_in(p4),  .mr_in(p2),  .q({p7,p6,p5,p3}));
    ttl_390_half #(INIT[7:4]) c2(.cka_in(p15), .ckb_in(p12), .mr_in(p14), .q({p9,p10,p11,p13}));
endmodule
module ttl_390_half(input wire cka_in, ckb_in, mr_in, output wire [3:0] q);
    parameter [3:0] INIT = 4'd0;
    wire cka, ckb, mr;
    ttl_filt fa(cka_in, cka), fb(ckb_in, ckb), fmr(mr_in, mr);
    reg qa = INIT[0];
    reg [2:0] q5 = INIT[3:1];
    reg cka_l = 1'bx, ckb_l = 1'bx;
    always @(mr) if (mr) begin qa <= #(`TTL_L) 1'b0; q5 <= #(`TTL_L) 3'd0; end
    always @(cka) begin
        if (cka_l === 1'b1 && cka === 1'b0 && !mr) qa <= #(`TTL_CQ) ~qa;
        cka_l = cka;
    end
    always @(ckb) begin
        if (ckb_l === 1'b1 && ckb === 1'b0 && !mr) q5 <= #(`TTL_CQ) q5 >= 3'd4 ? 3'd0 : q5 + 3'd1;
        ckb_l = ckb;
    end
    assign q = {q5, qa};
endmodule

// 256 x 4 static RAM with common data lines (2111). A0..A3 = 4, 3, 2, 1;
// A4..A7 = 17, 5, 6, 7; OD 9, /CE1 10, I/O1..I/O4 = 11..14, /CE2 15, R/W 16.
// Selected while /CE1 and /CE2 are low: written while R/W is low; drives the
// I/O lines while R/W is high and OD low. The contents start at 0 (the
// pin-wired reference's choice; a real RAM powers up at random), simulation
// only.
module ttl_2111(input wire p4,p3,p2,p1,p17,p5,p6,p7,p9,p10,p15,p16, inout wire p11,p12,p13,p14);
    reg [3:0] mem [0:255];
    integer k;
    initial for (k = 0; k < 256; k = k + 1) mem[k] = 4'd0;
    wire [7:0] a = {`TTL(p7),`TTL(p6),`TTL(p5),`TTL(p17),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4)};
    wire sel = !`TTL(p10) && !`TTL(p15);
    wire rw = `TTL(p16), od = `TTL(p9);
    wire [3:0] io = {`TTL(p14),`TTL(p13),`TTL(p12),`TTL(p11)};
    always @(a or sel or rw or io)
        if (sel && rw === 1'b0 && (^a) !== 1'bx) mem[a] = io;
    wire [3:0] rd = ((^a) === 1'bx) ? 4'bxxxx : mem[a];
    assign #(`TTL_G) {p14,p13,p12,p11} = (sel && rw === 1'b1 && od === 1'b0) ? rd : 4'bzzzz;
endmodule

// 256 x 4 static RAM with separate data in and out (2101; Intel 2101A pin-out).
// A0..A7 = 4, 3, 2, 1, 21, 5, 6, 7; DI1..DI4 = 9, 11, 13, 15; DO1..DO4 = 10,
// 12, 14, 16; /CE1 19, CE2 17, /WE 20, OD (output disable) 18. Written while
// selected with /WE low. The outputs show the cell while selected and OD is
// low (during a write, the data being written). Starts at 0, simulation only.
module ttl_2101(input wire p4,p3,p2,p1,p21,p5,p6,p7,p9,p11,p13,p15,p17,p18,p19,p20,
                output wire p10,p12,p14,p16);
    reg [3:0] mem [0:255];
    integer k;
    initial for (k = 0; k < 256; k = k + 1) mem[k] = 4'd0;
    wire [7:0] a = {`TTL(p7),`TTL(p6),`TTL(p5),`TTL(p21),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4)};
    wire sel = !`TTL(p19) && `TTL(p17);
    wire we = !`TTL(p20), od = `TTL(p18);
    wire [3:0] di = {`TTL(p15),`TTL(p13),`TTL(p11),`TTL(p9)};
    always @(a or sel or we or di)
        if (sel && we === 1'b1 && (^a) !== 1'bx) mem[a] = di;
    wire [3:0] rd = ((^a) === 1'bx) ? 4'bxxxx : mem[a];
    assign #(`TTL_G) {p16,p14,p12,p10} = (sel && od === 1'b0) ? rd : 4'bzzzz;
endmodule

// 256 x 4 CMOS static RAM (5101): the 2101's pin-out and function, written
// out on its own (a bench can read its cells as .mem). Used on
// Monza's display board and Pro board 96824. A0..A3 = 4, 3, 2, 1; A4 = 21;
// A5..A7 = 5, 6, 7; DI1..DI4 = 9, 11, 13, 15; DO1..DO4 = 10, 12, 14, 16;
// CE2 17, OD 18, /CE1 19, R/W 20 (Intel 5101 data sheet pin-out). The Pro
// drawing (PDF page 18) prints all these numerals at the RAMs' pins (checked
// at 3x on 95 and 74), with GND on 8 and the battery rail on 22 (supply pins,
// not ports); which pin is CE2, OD, /CE1 or R/W is the data sheet's, the
// drawing gives numerals only. Selected while /CE1 is low and CE2 high:
// written while R/W is low; DO is driven while selected with OD low and
// floats otherwise. The battery backing is not modelled: the contents start
// at 0 (the Pro pin-wired reference's choice), simulation only.
module ttl_5101(input wire p4,p3,p2,p1,p21,p5,p6,p7,p9,p11,p13,p15,p17,p18,p19,p20,
                output wire p10,p12,p14,p16);
    reg [3:0] mem [0:255];
    integer k;
    initial for (k = 0; k < 256; k = k + 1) mem[k] = 4'd0;
    wire [7:0] a = {`TTL(p7),`TTL(p6),`TTL(p5),`TTL(p21),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4)};
    wire sel = !`TTL(p19) && `TTL(p17);
    wire rw = `TTL(p20), od = `TTL(p18);
    wire [3:0] di = {`TTL(p15),`TTL(p13),`TTL(p11),`TTL(p9)};
    always @(a or sel or rw or di)
        if (sel && rw === 1'b0 && (^a) !== 1'bx) mem[a] = di;
    wire [3:0] rd = ((^a) === 1'bx) ? 4'bxxxx : mem[a];
    assign #(`TTL_G) {p16,p14,p12,p10} = (sel && od === 1'b0) ? rd : 4'bzzzz;
endmodule

// 256 x 4 PROM (74S287, three-state). A..H = 5, 6, 7, 4, 3, 2, 1, 15 (A the
// least significant); O1..O4 = 12, 11, 10, 9; /S1 13, /S2 14. The contents
// are the low nibbles of the combined image given with +ROM; OFFSET is this
// PROM's place in it, SIZE the image's length in bytes.
module ttl_74S287(input wire p5,p6,p7,p4,p3,p2,p1,p15,p13,p14, output wire p12,p11,p10,p9);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 8800;
    reg [7:0] image [0:SIZE-1];
    reg [1023:0] path;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "ttl_74S287: missing +ROM");
        $readmemh(path, image);
    end
    wire [7:0] a = {`TTL(p15),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4),`TTL(p7),`TTL(p6),`TTL(p5)};
    wire en = !`TTL(p13) && !`TTL(p14);
    wire [7:0] d = image[OFFSET+a];
    assign #(`TTL_G) {p9,p10,p11,p12} = en ? d[3:0] : 4'bz;
endmodule

// 4-bit bidirectional bus driver (8216, non-inverting). /CS 1, /DIEN 15;
// DI0..DI3 = 4, 7, 9, 12; DB0..DB3 = 3, 6, 10, 13; DO0..DO3 = 2, 5, 11, 14.
// /DIEN low drives DB from DI; high drives DO from DB. /CS high turns both
// off. An undriven DB line reads high.
module ttl_8216(input wire p1,p15,p4,p7,p9,p12, inout wire p3,p6,p10,p13, output wire p2,p5,p11,p14);
    wire on = !`TTL(p1), dien_n = `TTL(p15);
    assign #(`TTL_G) {p13,p10,p6,p3} = (on && !dien_n) ? {`TTL(p12),`TTL(p9),`TTL(p7),`TTL(p4)} : 4'bzzzz;
    assign #(`TTL_G) {p14,p11,p5,p2} = (on && dien_n) ? {`TTL(p13),`TTL(p10),`TTL(p6),`TTL(p3)} : 4'bzzzz;
endmodule

// 7-segment decoder/driver with latch (9374; Pro board 96824, sheet K, IC41).
// Only what the drawing supports is modelled: it numbers the inputs 7, 1, 2,
// 6 (from the 74153s), pin 3 (with a bubble) on LAMP RET., pin 8 on LAMP
// RET. and the outputs 13, 12, 11, 10, 9, 15, 14 to the display's a..g. Pin 8
// is GND and 16 Vcc in the Fairchild DM9374 data sheet (supply pins, not
// ports). The function of each signal pin (which input is A0..A3, pin 3 a
// latch enable, the output polarity and the glyphs) was not read from a data
// sheet: the outputs are unknown (x) in simulation and nothing compares
// them. Pins 4 and 5 are not drawn.
module ttl_9374(input wire p7,p1,p2,p6,p3, output wire p13,p12,p11,p10,p9,p15,p14);
    assign {p13,p12,p11,p10,p9,p15,p14} = 7'bxxxxxxx;
endmodule

// Seven Darlington drivers, open collector (75468): inputs 1..7, outputs
// 16..10; an input high sinks its output. An output that is off is given as
// high. Pin 8 (the common emitters) and pin 9 (the clamp diodes) are supply
// pins, not ports.
module ttl_75468(input wire p1,p2,p3,p4,p5,p6,p7, output wire p16,p15,p14,p13,p12,p11,p10);
    assign #(`TTL_G) {p10,p11,p12,p13,p14,p15,p16} =
        ~{`TTL(p7),`TTL(p6),`TTL(p5),`TTL(p4),`TTL(p3),`TTL(p2),`TTL(p1)};
endmodule

// 1024 x 4 static RAM (2114). A0..A9 = 5, 6, 7, 4, 3, 2, 1, 17, 16, 15;
// /CS 8, /WE 10, I/O1..I/O4 = 14, 13, 12, 11. Selected while /CS is low:
// written while /WE is low, drives the I/O lines while /WE is high. The
// contents start at 0 (a real RAM powers up at random), simulation only.
module ttl_2114(input wire p5,p6,p7,p4,p3,p2,p1,p17,p16,p15,p8,p10, inout wire p14,p13,p12,p11);
    reg [3:0] mem [0:1023];
    integer k;
    initial for (k = 0; k < 1024; k = k + 1) mem[k] = 4'd0;
    wire [9:0] a = {`TTL(p15),`TTL(p16),`TTL(p17),`TTL(p1),`TTL(p2),`TTL(p3),`TTL(p4),`TTL(p7),`TTL(p6),`TTL(p5)};
    wire sel = !`TTL(p8), we = !`TTL(p10);
    wire [3:0] io = {`TTL(p11),`TTL(p12),`TTL(p13),`TTL(p14)};
    always @(a or sel or we or io)
        if (sel && we === 1'b1 && (^a) !== 1'bx) mem[a] = io;
    wire [3:0] rd = ((^a) === 1'bx) ? 4'bxxxx : mem[a];
    assign #(`TTL_G) {p11,p12,p13,p14} = (sel && we === 1'b0) ? rd : 4'bzzzz;
endmodule

// 1024 x 1 static RAM (2102A; Intel pin-out). A0..A9 = 8, 4, 5, 6, 7, 2, 1,
// 16, 15, 14; R/W 3, DATA IN 11, DATA OUT 12 (three-state), /CE 13. Written
// while selected with R/W low. DATA OUT shows the cell while selected
// (during a write, the bit being written). Starts at 0, simulation only.
module ttl_2102(input wire p8,p4,p5,p6,p7,p2,p1,p16,p15,p14,p3,p11,p13, output wire p12);
    reg mem [0:1023];
    integer k;
    initial for (k = 0; k < 1024; k = k + 1) mem[k] = 1'b0;
    wire [9:0] a = {`TTL(p14),`TTL(p15),`TTL(p16),`TTL(p1),`TTL(p2),`TTL(p7),`TTL(p6),`TTL(p5),`TTL(p4),`TTL(p8)};
    wire sel = !`TTL(p13), we = !`TTL(p3), di = `TTL(p11);
    always @(a or sel or we or di)
        if (sel && we === 1'b1 && (^a) !== 1'bx) mem[a] = di;
    wire rd = ((^a) === 1'bx) ? 1'bx : mem[a];
    assign #(`TTL_G) p12 = sel ? rd : 1'bz;
endmodule

// Octal buffer, three-state, non-inverting (81LS95; National/Fairchild
// DM81LS95A pin-out). /G1 1, /G2 19, both low to drive; A1..A8 = 2, 4, 6,
// 8, 12, 14, 16, 18 -> Y1..Y8 = 3, 5, 7, 9, 11, 13, 15, 17.
module ttl_81LS95(input wire p1,p19,p2,p4,p6,p8,p12,p14,p16,p18, output wire p3,p5,p7,p9,p11,p13,p15,p17);
    wire on = !`TTL(p1) && !`TTL(p19);
    assign #(`TTL_G) {p17,p15,p13,p11,p9,p7,p5,p3} = on ?
        {`TTL(p18),`TTL(p16),`TTL(p14),`TTL(p12),`TTL(p8),`TTL(p6),`TTL(p4),`TTL(p2)} : 8'bz;
endmodule

// 8-bit parallel-in, serial-out shift register (74166). SER 1, A..H = 2, 3,
// 4, 5, 10, 11, 12, 14; CLK INH 6, CLK 7, /CLR 9 (asynchronous), QH 13,
// SH/LD 15. The clock is CLK OR CLK INH; at its rising edge SH/LD low loads
// A..H, high shifts SER -> A ... G -> H. INIT = power-up H..A, simulation only.
module ttl_74166(input wire p1,p2,p3,p4,p5,p10,p11,p12,p14,p6,p7,p9,p15, output wire p13);
    parameter [7:0] INIT = 8'd0;
    wire ck, clr_n;
    ttl_filt fck(`TTL(p7) | `TTL(p6), ck), fclr(p9, clr_n);
    reg [7:0] q = INIT;   // q[0] = A ... q[7] = H
    reg ck_l = 1'bx;
    always @(ck) begin
        if (ck_l === 1'b0 && ck === 1'b1 && clr_n) begin
            if (!`TTL(p15)) q <= #(`TTL_CQ) {`TTL(p14),`TTL(p12),`TTL(p11),`TTL(p10),`TTL(p5),`TTL(p4),`TTL(p3),`TTL(p2)};
            else            q <= #(`TTL_CQ) {q[6:0], `TTL(p1)};
        end
        ck_l = ck;
    end
    always @(clr_n) if (!clr_n) q <= #(`TTL_L) 8'd0;
    assign p13 = q[7];
endmodule

// 3-line to 8-line decoder (74138). A, B, C = 1, 2, 3; /G2A 4, /G2B 5, G1 6;
// Y0..Y7 = 15, 14, 13, 12, 11, 10, 9, 7, active low.
module ttl_74138(input wire p1,p2,p3,p4,p5,p6, output wire p15,p14,p13,p12,p11,p10,p9,p7);
    wire on = `TTL(p6) && !`TTL(p4) && !`TTL(p5);
    wire [2:0] n = {`TTL(p3),`TTL(p2),`TTL(p1)};
    assign #(`TTL_G) {p7,p9,p10,p11,p12,p13,p14,p15} = on ? ~(8'd1 << n) : 8'hff;
endmodule
