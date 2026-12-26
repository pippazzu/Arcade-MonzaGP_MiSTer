// SPDX-License-Identifier: GPL-3.0-or-later
// Synthesizable versions of the TTL cells (cores/monacogp/board/ttl_cells.v)
// that Monza GP's boards use, for the FPGA core. Not a new reading of any
// part: each cell does what its simulation cell does, with these changes.
//
// - One fast clock, clk, for everything. A flip-flop, counter or register
//   acts on the clk after its own clock pin has gone from low to high (or
//   high to low where the part counts on the falling edge): it keeps the
//   pin's last value and compares. Its asynchronous inputs (clear, preset,
//   load) act on the next clk. So a part's output changes one clk after the
//   cause, where the simulation cell takes about a nanosecond.
// - No high-impedance state. A three-state or open-collector output that is
//   off gives 1; scripts/sync_gen.py joins the outputs on one wire with an
//   AND, as the simulation's wired AND (low wins; an undriven wire reads
//   high). A RAM's data pins and the 8035's bus are split: pN is the wire as
//   it is (an input), pN_o what the part puts on it (1 when not driving).
// - Open inputs: sync_gen.py ties them to 1, as an open TTL input reads.
// - ROMs and PROMs are written from the download bus prog ({write, byte
//   address[23:0], data[7:0]}) at OFFSET + their address. The 2708s are
//   block RAM and answer address and /CS one clk late (the simulation cells
//   take 10 ns: in both, a latch clocked with the change takes the old
//   byte); the PROMs answer without a clock, as the simulation cells. In
//   simulation they also load +ROM, as the simulation cells do.
// - RAMs write on clk while selected and write-enabled. The 2114, 2102 and
//   2101 read on clk (the data one clk after the address); the 5101 reads
//   without a clock, as the simulation cells. See the RAMs' own notes.
`default_nettype none

// ---------------------------------------------------------------- gates
module ttl_7400(input wire clk, p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign p3 = ~(p1 & p2);   assign p6 = ~(p4 & p5);
    assign p8 = ~(p9 & p10);  assign p11 = ~(p12 & p13);
endmodule
module ttl_7404(input wire clk, p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign {p2,p4,p6,p8,p10,p12} = ~{p1,p3,p5,p9,p11,p13};
endmodule
module ttl_7406(input wire clk, p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign {p2,p4,p6,p8,p10,p12} = ~{p1,p3,p5,p9,p11,p13};
endmodule
module ttl_7407(input wire clk, p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign {p2,p4,p6,p8,p10,p12} = {p1,p3,p5,p9,p11,p13};
endmodule
module ttl_7408(input wire clk, p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign p3 = p1 & p2;   assign p6 = p4 & p5;
    assign p8 = p9 & p10;  assign p11 = p12 & p13;
endmodule
module ttl_7410(input wire clk, p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign p12 = ~(p1 & p2 & p13); assign p6 = ~(p3 & p4 & p5); assign p8 = ~(p9 & p10 & p11);
endmodule
module ttl_7411(input wire clk, p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign p12 = p1 & p2 & p13; assign p6 = p3 & p4 & p5; assign p8 = p9 & p10 & p11;
endmodule
module ttl_7414(input wire clk, p1,p3,p5,p9,p11,p13, output wire p2,p4,p6,p8,p10,p12);
    assign {p2,p4,p6,p8,p10,p12} = ~{p1,p3,p5,p9,p11,p13};
endmodule
module ttl_7420(input wire clk, p1,p2,p4,p5,p9,p10,p12,p13, output wire p6,p8);
    assign p6 = ~(p1 & p2 & p4 & p5); assign p8 = ~(p9 & p10 & p12 & p13);
endmodule
module ttl_7427(input wire clk, p1,p2,p13,p3,p4,p5,p9,p10,p11, output wire p12,p6,p8);
    assign p12 = ~(p1 | p2 | p13); assign p6 = ~(p3 | p4 | p5); assign p8 = ~(p9 | p10 | p11);
endmodule
module ttl_7432(input wire clk, p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign p3 = p1 | p2;   assign p6 = p4 | p5;
    assign p8 = p9 | p10;  assign p11 = p12 | p13;
endmodule
module ttl_7486(input wire clk, p1,p2,p4,p5,p9,p10,p12,p13, output wire p3,p6,p8,p11);
    assign p3 = p1 ^ p2;   assign p6 = p4 ^ p5;
    assign p8 = p9 ^ p10;  assign p11 = p12 ^ p13;
endmodule

// ---------------------------------------------------------------- MSI logic
module ttl_7442(input wire clk, p15,p14,p13,p12, output wire p1,p2,p3,p4,p5,p6,p7,p9,p10,p11);
    wire [3:0] n = {p12,p13,p14,p15};
    assign {p11,p10,p9,p7,p6,p5,p4,p3,p2,p1} = ~(10'd1 << n);
endmodule
module ttl_7445(input wire clk, p15,p14,p13,p12, output wire p1,p2,p3,p4,p5,p6,p7,p9,p10,p11);
    wire [3:0] n = {p12,p13,p14,p15};
    assign {p11,p10,p9,p7,p6,p5,p4,p3,p2,p1} = ~(10'd1 << n);
endmodule
module ttl_7447(input wire clk, p7,p1,p2,p6,p3,p5,p4, output wire p13,p12,p11,p10,p9,p15,p14);
    wire [3:0] n = {p6,p2,p1,p7};
    reg [6:0] s;                       // {g,f,e,d,c,b,a}, active high as a 7448
    always @* case (n)
        4'd0:  s = 7'b0111111;  4'd1:  s = 7'b0000110;  4'd2:  s = 7'b1011011;
        4'd3:  s = 7'b1001111;  4'd4:  s = 7'b1100110;  4'd5:  s = 7'b1101101;
        4'd6:  s = 7'b1111100;  4'd7:  s = 7'b0000111;  4'd8:  s = 7'b1111111;
        4'd9:  s = 7'b1100111;  4'd10: s = 7'b1011000;  4'd11: s = 7'b1001100;
        4'd12: s = 7'b1100010;  4'd13: s = 7'b1101001;  4'd14: s = 7'b1111000;
        default: s = 7'b0000000;
    endcase
    wire [6:0] o = !p4 ? 7'b0000000 : !p3 ? 7'b1111111 : (!p5 && n == 4'd0) ? 7'b0000000 : s;
    assign {p14,p15,p9,p10,p11,p12,p13} = ~o;
endmodule
module ttl_7485(input wire clk, p1,p2,p3,p4,p9,p10,p11,p12,p13,p14,p15, output wire p5,p6,p7);
    wire [3:0] a = {p15,p13,p12,p10};
    wire [3:0] b = {p1,p14,p11,p9};
    reg [2:0] o;                      // {A>B, A=B, A<B}
    always @* begin
        if (a > b) o = 3'b100;
        else if (a < b) o = 3'b001;
        else if (p3) o = 3'b010;
        else if (p4 && !p2) o = 3'b100;
        else if (!p4 && p2) o = 3'b001;
        else if (p4 && p2) o = 3'b000;
        else o = 3'b101;
    end
    assign {p5,p6,p7} = o;
endmodule
module ttl_74138(input wire clk, p1,p2,p3,p4,p5,p6, output wire p15,p14,p13,p12,p11,p10,p9,p7);
    wire on = p6 && !p4 && !p5;
    wire [2:0] n = {p3,p2,p1};
    assign {p7,p9,p10,p11,p12,p13,p14,p15} = on ? ~(8'd1 << n) : 8'hff;
endmodule
module ttl_74139(input wire clk, p1,p2,p3,p15,p14,p13, output wire p4,p5,p6,p7,p12,p11,p10,p9);
    wire [1:0] s1 = {p3,p2}, s2 = {p13,p14};
    assign {p7,p6,p5,p4}    = p1  ? 4'hf : ~(4'd1 << s1);
    assign {p9,p10,p11,p12} = p15 ? 4'hf : ~(4'd1 << s2);
endmodule
// OFF_HIGH = 1 is a reading, not the drawn part: a disabled section gives 1
// instead of 0, as a three-state 74LS253 with a pull-up on its output would
// (scripts/sync_gen.py READINGS says where and why).
module ttl_74153(input wire clk, p1,p2,p3,p4,p5,p6,p10,p11,p12,p13,p14,p15, output wire p7,p9);
    parameter integer OFF_HIGH = 0;
    wire [1:0] s  = {p2,p14};
    wire [3:0] c1 = {p3,p4,p5,p6};
    wire [3:0] c2 = {p13,p12,p11,p10};
    assign p7 = p1  ? (OFF_HIGH != 0) : c1[s];
    assign p9 = p15 ? (OFF_HIGH != 0) : c2[s];
endmodule
module ttl_74157(input wire clk, p1,p2,p3,p5,p6,p10,p11,p13,p14,p15, output wire p4,p7,p9,p12);
    wire s = p1, g = !p15;
    assign p4  = g && (s ? p3  : p2);
    assign p7  = g && (s ? p6  : p5);
    assign p9  = g && (s ? p10 : p11);
    assign p12 = g && (s ? p13 : p14);
endmodule
module ttl_74283(input wire clk, p5,p3,p14,p12,p6,p2,p15,p11,p7, output wire p4,p1,p13,p10,p9);
    wire [4:0] s = {1'b0,p12,p14,p3,p5} + {1'b0,p11,p15,p2,p6} + {4'd0,p7};
    assign {p9,p10,p13,p1,p4} = s;
endmodule

// ---------------------------------------------------------------- three-state
module ttl_74125(input wire clk, p1,p2,p4,p5,p10,p9,p13,p12, output wire p3,p6,p8,p11);
    assign p3  = p1  | p2;      // off (high /G) gives 1
    assign p6  = p4  | p5;
    assign p8  = p10 | p9;
    assign p11 = p13 | p12;
endmodule
module ttl_74367(input wire clk, p1,p2,p4,p6,p10,p12,p14,p15, output wire p3,p5,p7,p9,p11,p13);
    assign {p9,p7,p5,p3} = {p10,p6,p4,p2} | {4{p1}};
    assign {p13,p11}     = {p14,p12} | {2{p15}};
endmodule
module ttl_74257(input wire clk, p1,p2,p3,p5,p6,p10,p11,p13,p14,p15, output wire p4,p7,p9,p12);
    wire s = p1;
    assign p4  = p15 | (s ? p3  : p2);
    assign p7  = p15 | (s ? p6  : p5);
    assign p9  = p15 | (s ? p10 : p11);
    assign p12 = p15 | (s ? p13 : p14);
endmodule
module ttl_81LS95(input wire clk, p1,p19,p2,p4,p6,p8,p12,p14,p16,p18, output wire p3,p5,p7,p9,p11,p13,p15,p17);
    wire off = p1 | p19;
    assign {p17,p15,p13,p11,p9,p7,p5,p3} = {p18,p16,p14,p12,p8,p6,p4,p2} | {8{off}};
endmodule

// ---------------------------------------------------------------- flip-flops
// One D flip-flop with clear and preset (a 7474 half)
// HOLD = 1: D is taken as it was one clk before the clock edge. For a part
// whose clock edge comes from the counter that also changes its D: on the
// board D arrives some gate delays after the edge, so the part takes the old
// value; here both would change on the same clk (scripts/sync_gen.py READINGS
// says where). The same for HOLD in the J-K flip-flop and the 74174.
module ttl_dff_s(input wire clk, clr_n, d, ck, pr_n, output reg q, output wire q_n);
    parameter INIT = 1'b0;
    parameter integer HOLD = 0;
    reg ck_l = 1'b1, d_l = 1'b0;
    wire dv = HOLD != 0 ? d_l : d;
    initial q = INIT;
    always @(posedge clk) begin
        ck_l <= ck;
        d_l  <= d;
        if (!pr_n)            q <= 1'b1;
        else if (!clr_n)      q <= 1'b0;
        else if (ck && !ck_l) q <= dv;
    end
    assign q_n = (!clr_n && !pr_n) ? 1'b1 : ~q;
endmodule
module ttl_7474(input wire clk, p1,p2,p3,p4,p13,p12,p11,p10, output wire p5,p6,p9,p8);
    parameter [1:0] INIT = 2'b00;
    parameter [1:0] CLR_AT_CQ = 2'b00;   // simulation timing only
    parameter integer HOLD = 0;
    ttl_dff_s #(INIT[0], HOLD) ff1(.clk(clk), .clr_n(p1),  .d(p2),  .ck(p3),  .pr_n(p4),  .q(p5), .q_n(p6));
    ttl_dff_s #(INIT[1], HOLD) ff2(.clk(clk), .clr_n(p13), .d(p12), .ck(p11), .pr_n(p10), .q(p9), .q_n(p8));
endmodule
// One J-K flip-flop with clear, clocked on the falling edge (a 74107 half)
module ttl_jk_s(input wire clk, j, k, ck, clr_n, output reg q, output wire q_n);
    parameter INIT = 1'b0;
    parameter integer HOLD = 0;         // J, K and /CLR as they were one clk before the edge
    reg ck_l = 1'b0, j_l = 1'b0, k_l = 1'b0, clr_l = 1'b1;
    wire jv = HOLD != 0 ? j_l : j, kv = HOLD != 0 ? k_l : k;
    initial q = INIT;
    always @(posedge clk) begin
        ck_l <= ck;
        j_l <= j; k_l <= k; clr_l <= clr_n;
        if (!clr_n || (HOLD != 0 && !clr_l)) q <= 1'b0;
        else if (!ck && ck_l)
            case ({jv, kv})
                2'b01: q <= 1'b0;
                2'b10: q <= 1'b1;
                2'b11: q <= ~q;
                default: ;
            endcase
    end
    assign q_n = ~q;
endmodule
module ttl_74107(input wire clk, p1,p4,p12,p13,p8,p11,p9,p10, output wire p3,p2,p5,p6);
    parameter [1:0] INIT = 2'b00;
    parameter integer HOLD = 0;
    ttl_jk_s #(INIT[0], HOLD) ff1(.clk(clk), .j(p1), .k(p4),  .ck(p12), .clr_n(p13), .q(p3), .q_n(p2));
    ttl_jk_s #(INIT[1], HOLD) ff2(.clk(clk), .j(p8), .k(p11), .ck(p9),  .clr_n(p10), .q(p5), .q_n(p6));
endmodule

// ---------------------------------------------------------------- counters
module ttl_74161(input wire clk, p1,p2,p3,p4,p5,p6,p7,p9,p10, output wire p14,p13,p12,p11,p15);
    parameter [3:0] INIT = 4'd0;
    parameter CLR_AT_CQ = 1'b0;          // simulation timing only
    reg [3:0] q = INIT;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= p2;
        if (!p1) q <= 4'd0;
        else if (p2 && !ck_l) begin
            if (!p9)           q <= {p6,p5,p4,p3};
            else if (p7 && p10) q <= q + 4'd1;
        end
    end
    assign {p11,p12,p13,p14} = q;
    assign p15 = p10 && q == 4'hf;
endmodule
module ttl_74191(input wire clk, p15,p1,p10,p9,p14,p4,p5,p11, output wire p3,p2,p6,p7,p12,p13);
    parameter [3:0] INIT = 4'd0;
    reg [3:0] q = INIT;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= p14;
        if (!p11) q <= {p9,p10,p1,p15};
        else if (p14 && !ck_l && !p4) q <= p5 ? q - 4'd1 : q + 4'd1;
    end
    assign {p7,p6,p2,p3} = q;
    wire mm = p5 ? (q == 4'h0) : (q == 4'hf);
    assign p12 = mm;
    assign p13 = ~(mm && !p14 && !p4);
endmodule
module ttl_74193(input wire clk, p15,p1,p10,p9,p4,p5,p11,p14, output wire p3,p2,p6,p7,p12,p13);
    parameter [3:0] INIT = 4'd0;
    reg [3:0] q = INIT;
    reg up_l = 1'b1, dn_l = 1'b1;
    always @(posedge clk) begin
        up_l <= p5;
        dn_l <= p4;
        if (p14)                     q <= 4'd0;
        else if (!p11)               q <= {p9,p10,p1,p15};
        else if (p5 && !up_l && p4)  q <= q + 4'd1;
        else if (p4 && !dn_l && p5)  q <= q - 4'd1;
    end
    assign {p7,p6,p2,p3} = q;
    assign p12 = ~((&q) & ~p5);
    assign p13 = ~((~|q) & ~p4);
endmodule

// ---------------------------------------------------------------- registers
module ttl_74173(input wire clk, p1,p2,p7,p9,p10,p14,p13,p12,p11,p15, output wire p3,p4,p5,p6);
    parameter [3:0] INIT = 4'd0;
    reg [3:0] q = INIT;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= p7;
        if (p15) q <= 4'd0;
        else if (p7 && !ck_l && !p9 && !p10) q <= {p11,p12,p13,p14};
    end
    assign {p6,p5,p4,p3} = q | {4{p1 | p2}};
endmodule
module ttl_74174(input wire clk, p1,p3,p4,p6,p9,p11,p13,p14, output wire p2,p5,p7,p10,p12,p15);
    parameter [5:0] INIT = 6'd0;
    parameter integer HOLD = 0;          // see ttl_dff_s
    reg [5:0] q = INIT;
    reg ck_l = 1'b1;
    wire [5:0] d = {p14,p13,p11,p6,p4,p3};
    reg [5:0] d_l = 6'd0;
    always @(posedge clk) begin
        ck_l <= p9;
        d_l  <= d;
        if (!p1) q <= 6'd0;
        else if (p9 && !ck_l) q <= HOLD != 0 ? d_l : d;
    end
    assign {p15,p12,p10,p7,p5,p2} = q;
endmodule
module ttl_74175(input wire clk, p1,p9,p4,p5,p12,p13, output wire p2,p3,p7,p6,p10,p11,p15,p14);
    parameter [3:0] INIT = 4'd0;
    reg [3:0] q = INIT;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= p9;
        if (!p1) q <= 4'd0;
        else if (p9 && !ck_l) q <= {p13,p12,p5,p4};
    end
    assign {p15,p10,p7,p2} = q;
    assign {p14,p11,p6,p3} = ~q;
endmodule
module ttl_74374(input wire clk, p1,p11,p3,p4,p7,p8,p13,p14,p17,p18,
                 output wire p2,p5,p6,p9,p12,p15,p16,p19);
    parameter [7:0] INIT = 8'd0;
    reg [7:0] q = INIT;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= p11;
        if (p11 && !ck_l) q <= {p18,p17,p14,p13,p8,p7,p4,p3};
    end
    assign {p19,p16,p15,p12,p9,p6,p5,p2} = q | {8{p1}};
endmodule
module ttl_74166(input wire clk, p1,p2,p3,p4,p5,p10,p11,p12,p14,p6,p7,p9,p15, output wire p13);
    parameter [7:0] INIT = 8'd0;
    reg [7:0] q = INIT;   // q[0] = A ... q[7] = H
    wire ck = p7 | p6;
    reg ck_l = 1'b1;
    always @(posedge clk) begin
        ck_l <= ck;
        if (!p9) q <= 8'd0;
        else if (ck && !ck_l) begin
            if (!p15) q <= {p14,p12,p11,p10,p5,p4,p3,p2};
            else      q <= {q[6:0], p1};
        end
    end
    assign p13 = q[7];
endmodule

// ---------------------------------------------------------------- ROMs
// The image is the downloaded file; OFFSET is where this part's bytes start.
// rom_sync (2708): a memory block (M10K); the byte comes one clk after the
// address. prom_sync (256 x 4 PROM): MLAB memory read without a clock, the
// logic cells' own 32-word memories, eight of them.
module rom_sync #(parameter integer AW = 10, parameter integer OFFSET = 0)(
    input wire clk, input wire [32:0] prog, input wire [AW-1:0] a, output reg [7:0] d);
    (* ramstyle = "M10K, no_rw_check" *) reg [7:0] mem [0:(1<<AW)-1];
    wire [23:0] pa = prog[31:8] - OFFSET[23:0];
    always @(posedge clk) begin
        if (prog[32] && prog[31:8] >= OFFSET && pa < (1<<AW)) mem[pa[AW-1:0]] <= prog[7:0];
        d <= mem[a];
    end
endmodule
// 2^AW words in MLAB banks of 32, written on clk, read without a clock.
module lram_sync #(parameter integer AW = 8, parameter integer DW = 4, parameter [DW-1:0] INIT = 0)(
    input wire clk, input wire we, input wire [AW-1:0] wa, input wire [DW-1:0] wd,
    input wire [AW-1:0] ra, output wire [DW-1:0] rd);
    localparam integer N = 1 << (AW - 5);
    wire [DW*N-1:0] q;
    genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : bank
        (* ramstyle = "MLAB, no_rw_check" *) reg [DW-1:0] mem [0:31];
        integer k;
        initial for (k = 0; k < 32; k = k + 1) mem[k] = INIT;
        always @(posedge clk) if (we && wa[AW-1:5] == g) mem[wa[4:0]] <= wd;
        assign q[DW*g +: DW] = mem[ra[4:0]];
    end endgenerate
    assign rd = q[DW*ra[AW-1:5] +: DW];
endmodule
module prom_sync #(parameter integer OFFSET = 0)(
    input wire clk, input wire [32:0] prog, input wire [7:0] a, output wire [3:0] d);
    reg we = 1'b0;
    reg [11:0] w = 12'd0;                // one clk of download pipeline
    always @(posedge clk) begin
        we <= prog[32] && prog[31:16] == OFFSET[23:8];
        w  <= {prog[15:8], prog[3:0]};
    end
    lram_sync #(8, 4) m(clk, we, w[11:4], w[3:0], a, d);
endmodule
// In simulation the parts read the +ROM image as the simulation cells do
// (a bench may set OFFSET or write image); in synthesis, the modules above.
`ifdef SIMULATION
`define ROM_IMAGE \
    reg [7:0] image [0:SIZE-1]; \
    reg [1023:0] path; \
    initial if ($value$plusargs("ROM=%s", path)) $readmemh(path, image);
`define ROM_BODY(AW, ADDR) \
    `ROM_IMAGE \
    reg [7:0] d; \
    always @(posedge clk) d <= image[OFFSET+ADDR];
`define PROM_BODY(ADDR) \
    `ROM_IMAGE \
    wire [7:0] d = image[OFFSET+ADDR];
`else
`define ROM_BODY(AW, ADDR) \
    wire [7:0] d; \
    rom_sync #(AW, OFFSET) m(clk, prog, ADDR, d);
`define PROM_BODY(ADDR) \
    wire [3:0] d; \
    prom_sync #(OFFSET) m(clk, prog, ADDR, d);
`endif
// The 2708 answers its address and /CS one clk late (the simulation cell
// takes 10 ns for both: a latch clocked with the change takes the old byte).
module ttl_2708(input wire clk, input wire [32:0] prog, input wire p8,p7,p6,p5,p4,p3,p2,p1,p23,p22,p20,
                output wire p9,p10,p11,p13,p14,p15,p16,p17);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 32768;
    `ROM_BODY(10, ({p22,p23,p1,p2,p3,p4,p5,p6,p7,p8}))
    reg cs_n = 1'b1;
    always @(posedge clk) cs_n <= p20;
    assign {p17,p16,p15,p14,p13,p11,p10,p9} = d | {8{cs_n}};
endmodule
// The PROMs answer without a clock, as the simulation cells (gate speed).
module ttl_6300(input wire clk, input wire [32:0] prog, input wire p5,p6,p7,p4,p3,p2,p1,p15,p13,p14,
                output wire p12,p11,p10,p9);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 32768;
    `PROM_BODY(({p15,p1,p2,p3,p4,p7,p6,p5}))
    assign {p9,p10,p11,p12} = d[3:0] | {4{p13 | p14}};
endmodule
module ttl_74S287(input wire clk, input wire [32:0] prog, input wire p5,p6,p7,p4,p3,p2,p1,p15,p13,p14,
                  output wire p12,p11,p10,p9);
    parameter integer OFFSET = 0;
    parameter integer SIZE = 32768;
    `PROM_BODY(({p15,p1,p2,p3,p4,p7,p6,p5}))
    assign {p9,p10,p11,p12} = d[3:0] | {4{p13 | p14}};
endmodule

// ---------------------------------------------------------------- RAMs
// The 2114, 2102 and 2101 are one FPGA memory block (M10K) each, read on clk:
// the data comes one clk after the address. The output switches on and off
// without a clock, though. If it stayed on one clk longer, the display's
// character address would still be on VA4-VA9 (ANDed with the CPU's) when
// /WE falls at the start of a CPU slot, and the RAM would write a wrong cell
// (seen: one character of the title logo damaged).
module ttl_2114(input wire clk, p5,p6,p7,p4,p3,p2,p1,p17,p16,p15,p8,p10,
                input wire p14,p13,p12,p11, output wire p14_o,p13_o,p12_o,p11_o);
    parameter [3:0] INIT = 4'd0;         // power-up contents, as the 2101's INIT
    (* ramstyle = "M10K" *) reg [3:0] mem [0:1023];
    integer k;
    initial for (k = 0; k < 1024; k = k + 1) mem[k] = INIT;
    wire [9:0] a = {p15,p16,p17,p1,p2,p3,p4,p7,p6,p5};
    wire sel = !p8, we = !p10;
    reg [3:0] rd;                        // no power-up value: the block's own register has none
    always @(posedge clk) begin
        if (sel && we) mem[a] <= {p11,p12,p13,p14};
        rd <= mem[a];
    end
    assign {p11_o,p12_o,p13_o,p14_o} = (sel && !we) ? rd : 4'hf;
endmodule
module ttl_2102(input wire clk, p8,p4,p5,p6,p7,p2,p1,p16,p15,p14,p3,p11,p13, output wire p12);
    (* ramstyle = "M10K" *) reg mem [0:1023];
    integer k;
    initial for (k = 0; k < 1024; k = k + 1) mem[k] = 1'b0;
    wire [9:0] a = {p14,p15,p16,p1,p2,p7,p6,p5,p4,p8};
    wire sel = !p13, we = !p3;
    reg rd;
    always @(posedge clk) begin
        if (sel && we) mem[a] <= p11;
        rd <= mem[a];
    end
    assign p12 = sel ? rd : 1'b1;
endmodule
// INIT: the contents at power-up, which a real 2101 does not define
// (scripts/sync_gen.py POWERUP says where another value is used and why).
// TABLE = 1 takes the contents from CONTENTS instead: 4 bits per address,
// address 0 in the lowest bits.
module ttl_2101(input wire clk, p4,p3,p2,p1,p21,p5,p6,p7,p9,p11,p13,p15,p17,p18,p19,p20,
                output wire p10,p12,p14,p16);
    parameter [3:0] INIT = 4'd0;
    parameter integer TABLE = 0;
    parameter [1023:0] CONTENTS = 1024'd0;
    (* ramstyle = "M10K" *) reg [3:0] mem [0:255];
    integer k;
    initial for (k = 0; k < 256; k = k + 1) mem[k] = TABLE != 0 ? CONTENTS[4*k +: 4] : INIT;
    wire [7:0] a = {p7,p6,p5,p21,p1,p2,p3,p4};
    wire sel = !p19 && p17;
    reg [3:0] rd;                        // no power-up value: the block's own register has none
    always @(posedge clk) begin
        if (sel && !p20) mem[a] <= {p15,p13,p11,p9};
        rd <= mem[a];
    end
    assign {p16,p14,p12,p10} = (sel && !p18) ? rd : 4'hf;
endmodule
// 5101 CMOS RAM on the display board (battery backed). The core saves and
// restores it through its second port (nv_*), the NVRAM file. True dual
// port: one always block per port, as Quartus wants it.
module ttl_5101(input wire clk, p4,p3,p2,p1,p21,p5,p6,p7,p9,p11,p13,p15,p17,p18,p19,p20,
                output wire p10,p12,p14,p16,
                input wire [7:0] nv_addr, input wire [3:0] nv_din, input wire nv_we, output reg [3:0] nv_dout);
    parameter [3:0] INIT = 4'd0;         // contents before the first NVRAM load
    wire [7:0] a = {p7,p6,p5,p21,p1,p2,p3,p4};
    wire sel = !p19 && p17;
    wire we  = nv_we | (sel && !p20);
    wire [7:0] wa = nv_we ? nv_addr : a;
    wire [3:0] wd = nv_we ? nv_din : {p15,p13,p11,p9};
    wire [3:0] rd;
    lram_sync #(8, 4, INIT) m(clk, we, wa, wd, a, rd);
    (* ramstyle = "M10K" *) reg [3:0] mem [0:255];   // the same contents, for nv_*
    integer k;
    initial for (k = 0; k < 256; k = k + 1) mem[k] = INIT;
    always @(posedge clk) begin
        if (we) mem[wa] <= wd;
        nv_dout <= mem[nv_addr];
    end
    assign {p16,p14,p12,p10} = (sel && !p18) ? rd : 4'hf;
endmodule

// ---------------------------------------------------------------- CPU board's large parts
// 8035 on the T48 core (as monza/board/monza_cells.v), clocked by clk with
// an enable on each rising edge of XTAL1 (pin 2). The data bus is split:
// pN is the bus as it is, pN_o what the 8035 drives (1 when not driving).
//
// INT_GUARD = 1: NOT ORIGINAL CIRCUITRY (default off). Monza's
// interrupt routine puts port 2 back from R2, but the title logo
// routine has R4 on the port from 8EC to 8F9. An interrupt in between loses the
// byte being written. In simulation that left black lines in the logo; the
// recording shows none, so the board's timing probably avoids it. The guard watches the
// fetch addresses on the pins (ALE, /PSEN, DB, P20-P23) and keeps /INT high from
// the fetch at 8EC to the one at 8FA, about 30 of /INT's 125 machine cycles at
// most, so no interrupt is lost. The fetch at 000 (reset) also ends it.
module ttl_8035(input wire clk, p1,p2,p4,p5,p6,p7,p39,
                output wire p8,p9,p10,p11,p21,p22,p23,p24,p25,
                output wire p27,p28,p29,p30,p31,p32,p33,p34,p35,p36,p37,p38,
                input wire p12,p13,p14,p15,p16,p17,p18,p19,
                output wire p12_o,p13_o,p14_o,p15_o,p16_o,p17_o,p18_o,p19_o);
    parameter integer INT_GUARD = 0;
    reg xtal_l = 1'b0;
    always @(posedge clk) xtal_l <= p2;
    wire xe = p2 && !xtal_l;
    wire xtal3, rd_n, psen_n, wr_n, ale, db_dir, prog_n, dmem_we;
    wire [7:0] db_o, p1_o, p2_o, dmem_a, dmem_d;
    reg  [7:0] ram [0:63];
    reg  [5:0] ram_a = 6'd0;
    integer k;
    initial for (k = 0; k < 64; k = k + 1) ram[k] = 8'd0;
    always @(posedge clk) if (xe) begin
        if (dmem_we) ram[dmem_a[5:0]] <= dmem_d;
        ram_a <= dmem_a[5:0];
    end
    wire [7:0] ram_q = ram[ram_a];
    reg ale_l = 1'b0, psen_l = 1'b1, guard = 1'b0;
    reg [11:0] fetch_a = 12'd0;
    always @(posedge clk) begin
        ale_l <= ale; psen_l <= psen_n;
        if (ale) fetch_a <= {p2_o[3:0], db_o};   // the address at ALE's fall
        if (psen_l && !psen_n) begin
            if (fetch_a == 12'h8EC) guard <= 1'b1;
            else if (fetch_a == 12'h8FA || fetch_a == 12'h000) guard <= 1'b0;
        end
    end
    wire int_n = p6 | ((INT_GUARD != 0) && guard);
    t48_core cpu(
        .xtal_i(clk), .xtal_en_i(xe), .reset_i(p4),
        .t0_i(p1), .int_n_i(int_n), .ea_i(p7), .t1_i(p39),
        .db_i({p19,p18,p17,p16,p15,p14,p13,p12}), .p1_i(p1_o), .p2_i(p2_o),
        .clk_i(clk), .en_clk_i(xtal3), .xtal3_o(xtal3),
        .dmem_data_i(ram_q), .pmem_data_i(8'h00),
        .t0_o(), .t0_dir_o(), .rd_n_o(rd_n), .psen_n_o(psen_n), .wr_n_o(wr_n), .ale_o(ale),
        .db_o(db_o), .db_dir_o(db_dir), .p2_o(p2_o), .p2l_low_imp_o(), .p2h_low_imp_o(),
        .p1_o(p1_o), .p1_low_imp_o(), .prog_n_o(prog_n),
        .dmem_addr_o(dmem_a), .dmem_we_o(dmem_we), .dmem_data_o(dmem_d), .pmem_addr_o());
    assign {p8, p9, p10, p11, p25} = {rd_n, psen_n, wr_n, ale, prog_n};
    assign {p34,p33,p32,p31,p30,p29,p28,p27} = p1_o;
    assign {p38,p37,p36,p35,p24,p23,p22,p21} = p2_o;
    assign {p19_o,p18_o,p17_o,p16_o,p15_o,p14_o,p13_o,p12_o} = db_dir ? db_o : 8'hff;
endmodule

// DP8350 on monza/hdl/monza_dp8350.v, as monza/board/monza_cells.v, with
// the dot clock X1 (pin 22) taken as an enable on its rising edges.
module ttl_8350(input wire clk, p3,p5,p15,p22,p37,
                output wire p2,p4,p6,p7,p8,p9,p10,p13,p14,p18,p23,p24,
                output wire p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36);
    reg x1_l = 1'b0;
    always @(posedge clk) x1_l <= p22;
    wire lcga, lvsr_n, lrc, clc_n, hsync, vsync, vblank, a_oe;
    wire [3:0] lc;
    wire [11:0] a;
    monza_dp8350 crtc(
        .clk(clk), .cen(p22 && !x1_l), .rst_n(p15), .refresh(p3), .ram_addr_en(p37),
        .dot_ce(), .lcga(lcga), .lvsr_n(lvsr_n), .lrc(lrc), .clc_n(clc_n), .lc(lc),
        .hsync(hsync), .vsync(vsync), .vblank(vblank), .a(a), .a_oe(a_oe),
        .hblank(), .vvideo(), .hcnt(), .vcnt());
    assign p23 = p22;
    assign {p2, p4, p10, p13, p14, p18, p24} = {vblank, vsync, clc_n, lrc, hsync, lvsr_n, lcga};
    assign {p6, p7, p8, p9} = lc;
    assign {p25,p26,p27,p28,p29,p30,p31,p32,p33,p34,p35,p36} = a_oe ? a : 12'hfff;
endmodule
