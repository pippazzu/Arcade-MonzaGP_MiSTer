// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP logic board, sheet ROAD, generated from
// monza/board/netlist/sheet_road.net, beside a behavioural reference written
// in this bench from the trace's "What the wiring settles" and "Behaviour"
// sections (monza/docs/trace/ROAD_TRACE.md), not from the netlist. Monza has
// no pin-wired reference, so this checks that the netlist does what the
// trace says the wiring does; it cannot find a reading the trace got wrong.
//
// The bench runs LINES lines of DOTS dots. CP DOT is its clock; CP ENDRIGA
// is low for the first two dots of each line (the 74161s load while it is
// low, the 74191s count when it rises). Between lines, with CP ENDRIGA high,
// it makes random CPU writes through the 7442 (inputs A, B, C, the [46]/[47]
// terminals) with random /DB, and changes BLN VERT and BLANK ([4]). Half way
// through each dot every output is compared with the reference:
//   the seven colour lines, BIT 0, TC1'-TC4' ([39]-[43]), [1], 1/2 V ([44]),
//   map bits [5], [6], [15], and the strobes [35], [56], [57].
// The as-drawn readings the reference follows: ROAD-191-2's D/U and the tile
// PROM's A3 float high (U1); the decoder's A, B, C are inputs (U3); [4] is an
// input (U2). The 2708s answer 10 ns after their address (ttl_cells.v), so a
// latch clocked from the counter takes the byte from before the count, as
// the trace says.
// ROM contents: the synthetic image, each ROM and PROM at its own offset
// (no Monza ROM file is matched to a socket yet).
`timescale 1ns/1ps
`default_nettype none
module tb_board_road;
    parameter integer LINES = 3000;
    parameter integer DOTS = 96;
    parameter integer SEED = 20261127;
    localparam integer T = 100;    // dot period, ns

    reg cp_dot = 1'b0, endriga = 1'b1, bln = 1'b1, blank = 1'b0;
    reg [7:0] dbn = 8'hff;
    reg [2:0] abc = 3'd7;
    reg t46 = 1'b1, t47 = 1'b1;    // the decoder's enable terminals, D = [47] OR [46]

    wire rosso, verde, blu, gchiaro, gscuro, rscuro, celeste, bit0;
    wire tc4d, tc2d, tc1d, tc3d, reset_n, bln_n, halfv, map5, map6, d15, s56, s57;

    monza_sheet_road dut(
        .ICVT_7404_1_pin2_DB0_n(dbn[0]), .ICVT_7404_1_pin4_DB1_n(dbn[1]),
        .ICVT_7404_1_pin6_DB2_n(dbn[2]), .ICVT_7404_1_pin8_DB3_n(dbn[3]),
        .ICVT_7404_2_pin2_DB4_n(dbn[4]), .ICVT_7404_2_pin4_DB5_n(dbn[5]),
        .ICVT_7404_2_pin6_DB6_n(dbn[6]), .ICVT_7404_2_pin8_DB7_n(dbn[7]),
        .ICVT_7404_3_pin10_CP_DOT(cp_dot), .L46_CS7_n(t46), .C26_CP_ENDRIGA(endriga),
        .C30_BLN_VERT(bln), .ICMC_7410_6_pin8_BLANK(blank),
        .ROAD_U3_A(abc[0]), .ROAD_U3_B(abc[1]), .ROAD_U3_C(abc[2]), .L47_W_UP_n(t47),
        .ICROAD_S287_2_pin10_ROSSO(rosso), .ICROAD_S287_2_pin11_VERDE(verde),
        .ICROAD_S287_2_pin12_BLU(blu), .ICROAD_7432_b_pin3_GRIGIO_CHIARO(gchiaro),
        .ICROAD_7432_c_pin6_GRIGIO_SCURO(gscuro), .ICROAD_7432_a_pin8_ROSSO_SCURO(rscuro),
        .ICROAD_7432_d_pin3_CELESTE(celeste), .ICROAD_153_pin7_BIT_0(bit0),
        .ICROAD_174_pin7_TC4(tc4d), .ICROAD_174_pin12_TC2(tc2d), .ICROAD_174_pin15_TC1(tc1d),
        .ICROAD_174_pin10_TC3(tc3d), .ICROAD_42_pin5_RESET_TEST(reset_n),
        .ICROAD_7404_a_pin12_SYN_Q(bln_n), .ICROAD_107_pin3_HALF_V(halfv),
        .ICROAD_374_1_pin12_BUIO(map5), .ICROAD_374_1_pin15_ACCENDE_FARI(map6),
        .ICROAD_7432_e_pin8_L15(d15), .ICROAD_42_pin6_L56(s56), .ICROAD_42_pin7_L57(s57));

    // Each ROM at its own place in the image (bench choice)
    localparam integer ROM0 = 0, MAP = 4096, TILE = 5120, COLOUR = 5376;
    defparam dut.icroad_2708_1.OFFSET = ROM0;
    defparam dut.icroad_2708_2.OFFSET = ROM0 + 1024;
    defparam dut.icroad_2708_3.OFFSET = ROM0 + 2048;
    defparam dut.icroad_2708_4.OFFSET = ROM0 + 3072;
    defparam dut.icroad_2708_5.OFFSET = MAP;
    defparam dut.icroad_s287_1.OFFSET = TILE;
    defparam dut.icroad_s287_2.OFFSET = COLOUR;

    // ---- reference state (all parts power up at 0, as the cells do)
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    reg [7:0] v = 0, c = 0;        // vertical road counter; the 1/2 V line count
    reg hv = 0;                    // 1/2 V
    reg [15:0] h = 0;              // horizontal road counter
    reg [7:0] llo = 0, lhi = 0;    // ROAD-374-2, -3
    reg [7:0] m = 0;               // map latch
    reg [7:0] p = 0;               // pixel-byte latch
    reg [4:0] dly = 0;             // ROAD-174: {SEL3', TC4', TC3', TC2', TC1'}

    function [3:0] tile(input dummy);   // TC4..TC1 from the tile-code PROM
        reg [7:0] a;
        begin
            a = {m[3:0], 1'b1, v[7:5]};   // A7..A4 map nibble, A3 floats high (U1), A2..A0 v7..v5
            tile = image[TILE + a][3:0];
        end
    endfunction
    function [7:0] road_byte(input dummy);
        reg [3:0] tc;
        reg [9:0] a;
        begin
            tc = tile(1'b0);
            a = {tc[1], tc[0], h[4:2], v[4:0]};   // A9 TC2, A8 TC1, A7..A5 h4..h2, A4..A0 v4..v0
            road_byte = image[ROM0 + 1024 * {tc[3], tc[2]} + a];   // 74139 1Y0..1Y3 by TC4, TC3
        end
    endfunction

    // the decoder's outputs while it is driven; {D, C, B, A}
    wire [3:0] dec = {t47 | t46, abc};
    wire y0 = dec == 0, y1 = dec == 1;

    // CPU writes: the 74191 loads follow /DB while the strobe is low
    always @* if (y0) v = dbn;
    always @* if (y1) begin c = dbn; hv = 1'b0; end
    reg y2_l = 0, y3_l = 0;
    always @(dec) begin
        if (y2_l && dec != 2) llo = dbn;    // 374 clocked by the rising strobe
        if (y3_l && dec != 3) lhi = dbn;
        y2_l = (dec == 2); y3_l = (dec == 3);
    end

    // the 74191s count at the end of CP ENDRIGA, while BLN VERT is low
    always @(posedge endriga) if (!bln) begin
        if (hv ? v[3:0] == 4'h0 : v[3:0] == 4'hf) v[7:4] = v[7:4] - 4'd1;   // 191-2 counts down (U1)
        v[3:0] = hv ? v[3:0] - 4'd1 : v[3:0] + 4'd1;
        if (c == 8'hff) hv = 1'b1;                                         // overflow sets 1/2 V
        c = c + 8'd1;
    end

    // every dot: the 74161s load (CP ENDRIGA low) or count; the latches on /h1, /h4
    always @(posedge cp_dot) begin : dot_edge
        reg [15:0] hn;
        hn = endriga ? h + 16'd1 : {lhi, llo};
        if (h[1] && !hn[1]) begin
            p = road_byte(1'b0);
            dly = {tile(1'b0) >> 2 != 2'd3, tile(1'b0)};   // SEL3 = 139 1Y3, low for ROM 4
        end
        if (h[4] && !hn[4]) m = image[MAP + {lhi[7], h[13:5]}];
        h = hn;
    end

    // ---- comparison
    integer errors = 0, checks = 0, step = 0, k, line, dot, seed;
    integer n_hv = 0, n_down = 0, n_colours = 0, n_writes = 0;
    reg [31:0] colours_seen = 0;   // {ROSSO, VERDE, BLU, bit 1, BIT 0} seen with the PROM on
    task check1(input got, input want, input [8*20-1:0] what);
        reg g;
        begin
            g = (got === 1'bz) ? 1'b1 : got;   // a pulled-up or floating line reads high
            checks = checks + 1;
            if (g !== want) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL line %0d dot %0d: %0s = %b, reference %b", line, dot, what, got, want);
            end
        end
    endtask
    task compare;
        reg [1:0] pix;
        reg b0, b1, x, s3, y20, y21, y22, y23;
        reg [7:0] ca;
        reg [3:0] o;
        begin
            pix = {p[7 - h[1:0]], p[3 - h[1:0]]};   // 1Y takes O4..O1, 2Y O8..O5, for h = 0..3
            b0 = pix[0]; b1 = pix[1];
            x = v[3] & v[4];
            s3 = dly[4];
            {y23, y22, y21, y20} = s3 ? 4'hf : ~(4'd1 << {dly[1], dly[0]});   // LS139 by TC2', TC1'
            // H ground, G = X AND NOT(2Y0 AND 2Y1), F TC3', E TC1', D TC2', C TC4', B bit 1, A BIT 0
            ca = {1'b0, x & ~(y20 & y21), dly[2], dly[0], dly[1], dly[3], b1, b0};
            o = blank ? 4'hf : image[COLOUR + ca][3:0];   // /S2 high: outputs off, pulled up
            check1(blu, o[0], "BLU [26]");
            check1(verde, o[1], "VERDE [24]");
            check1(rosso, o[2], "ROSSO [25]");
            check1(gchiaro, b0 | o[3], "GRIGIO CHIARO [22]");
            check1(gscuro, b1 | o[3], "GRIGIO SCURO [23]");
            check1(rscuro, y23 | b0, "ROSSO SCURO [21]");
            check1(celeste, blank | ~(lhi[7] & (y22 & y23) & (x | (y20 & y21))), "+CELESTE [20]");
            check1(bit0, b0, "BIT 0 [39]");
            check1(tc4d, dly[3], "TC4' [40]");
            check1(tc2d, dly[1], "TC2' [41]");
            check1(tc1d, dly[0], "TC1' [42]");
            check1(tc3d, dly[2], "TC3' [43]");
            check1(bln_n, ~bln, "[1]");
            check1(halfv, hv, "1/2 V [44]");
            check1(map5, m[4], "[5]");
            check1(map6, m[5], "[6]");
            check1(d15, t47 | t46, "[15]");
            check1(reset_n, dec != 4, "RESET TEST [35]");
            check1(s56, dec != 5, "[56]");
            check1(s57, dec != 6, "[57]");
            if (!blank) colours_seen[{o[2:0], b1, b0}] = 1'b1;
        end
    endtask

    integer w, nw;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "tb_board_road: missing +ROM");
        $readmemh(path, image);
        seed = SEED;
        #(T);
        for (line = 0; line < LINES; line = line + 1) begin
            // between lines, CP ENDRIGA high: CPU writes and control changes
            nw = ($unsigned($random(seed)) % 4 == 0) ? 1 + $unsigned($random(seed)) % 2 : 0;
            for (w = 0; w < nw; w = w + 1) begin
                // address and data first, then the enable; at the end the enable first
                dbn = $random(seed); abc = $random(seed); #5;
                {t47, t46} = ($unsigned($random(seed)) % 4 == 0) ? $random(seed) : 2'b00; #5;
                dot = -1; compare;
                {t47, t46} = 2'b11; #5;
                n_writes = n_writes + 1;
            end
            bln = ($unsigned($random(seed)) % 8 == 0);   // vertical blanking now and then
            if ($unsigned($random(seed)) % 16 == 0) blank = ~blank;
            #5;
            for (dot = 0; dot < DOTS; dot = dot + 1) begin
                if (dot == 0) endriga = 1'b0;
                if (dot == 2) endriga = 1'b1;
                if (dot == 2 && !bln) begin
                    if (hv) n_down = n_down + 1;
                end
                #(T/4) cp_dot = 1'b1;
                #(T/4);
                compare;
                #(T/4) cp_dot = 1'b0;
                #(T/4);
            end
            if (hv) n_hv = n_hv + 1;
        end
        for (k = 0; k < 32; k = k + 1) n_colours = n_colours + colours_seen[k];
        if (n_writes < 300 || n_down < 50 || n_colours < 24) begin
            $display("FAIL tb_board_road: weak coverage: %0d writes, %0d down-counted lines, %0d colour cases",
                     n_writes, n_down, n_colours);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_road: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_road: %0d checks over %0d lines (%0d CPU writes, %0d lines counted down after 1/2 V, %0d of 32 colour-and-pixel cases)",
                      checks, LINES, n_writes, n_down, n_colours);
        $finish;
    end
endmodule
