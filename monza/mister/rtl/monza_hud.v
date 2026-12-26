// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP for MiSTer: score, time and gear drawn over the picture. NOT
// original circuitry: the cabinet shows the numbers on LED digits beside the
// screen (the display board). Written after Monaco GP's overlays
// (jtmonacogp_hud.v, jtmonacogp_panel.v), with the same look and font:
//   top left      the time, 2 digits (the credits, when the program puts them there)
//   top right     the score, 4 digits
//   bottom left   HI or LO, the gear lever
//   Scoreboard button held: a panel with the five high scores, score and time
//
// The numbers are the display board's RAM (5101), read through its second
// port, not its LED outputs: as drawn those latch at one position only and
// always show the same four digits. The RAM holds the value inverted, and its
// address lines are in reverse order. Digit n is CPU address {A7, A3-A0}; the
// positions are those of the project's MAME driver, found by
// playing: thousands, hundreds, tens, units at base + 12, + 4, + 8, + 0.
//
// The picture is turned anticlockwise on the cabinet's monitor: on the upright
// screen (240 wide, 280 tall) a point (u, w) is the raster's x = 279 - w, y = u.
module monza_hud(
    input             clk,
    input             hold,          // the RAM port is in use (NVRAM file): keep the digits
    output      [7:0] nv_addr,
    input       [3:0] nv_dout,       // one clk after nv_addr
    input       [8:0] x,             // 0..279, steady for at least 4 clk
    input       [7:0] y,             // 0..239
    input             show_score, show_gear, show_panel, high_gear,
    // 2 clk after x and y
    output reg        on = 1'b0,
    output reg [23:0] rgb = 24'd0
);
    // ---------------------------------------------------- the digits
    reg [127:0] dig = {128{1'b0}};
    reg   [7:0] cnt = 8'd0;          // a digit every 8 clk
    reg         held = 1'b0;         // the port was away during this digit
    wire  [4:0] n = cnt[7:3];
    assign nv_addr = {n[0], n[1], n[2], n[3], 3'b000, n[4]};
    always @(posedge clk) begin
        cnt  <= cnt + 8'd1;
        held <= hold | (held & cnt[2:0] != 3'd0);
        if (cnt[2:0] == 3'd7 && !hold && !held) dig[{n, 2'b00} +: 4] <= ~nv_dout;
    end
    function [3:0] dsel(input [127:0] d, input [4:0] i); dsel = d[{i, 2'b00} +: 4]; endfunction
    // digit address of group `base`, place 0 (thousands) .. 3 (units)
    function [4:0] place(input [4:0] base, input [1:0] p);
        case (p)
            2'd0: place = base + 5'd12;
            2'd1: place = base + 5'd4;
            2'd2: place = base + 5'd8;
            default: place = base;
        endcase
    endfunction
    localparam [4:0] B_SCORE = 5'd16, B_TIME = 5'd18;

    // ---------------------------------------------------- upright position
    wire [8:0] u = {1'b0, y};
    wire [8:0] w = 9'd279 - x;

    // ---------------------------------------------------- the three small boxes, 8 x 8 a letter
    localparam [8:0] TIME_U = 9'd32,  TIME_W = 9'd32;
    localparam [8:0] SCORE_U = 9'd176, SCORE_W = 9'd32;
    localparam [8:0] GEAR_U = 9'd32,  GEAR_W = 9'd240;
    wire in_time  = show_score && w >= TIME_W  && w < TIME_W + 9'd8  && u >= TIME_U  && u < TIME_U + 9'd16;
    wire in_score = show_score && w >= SCORE_W && w < SCORE_W + 9'd8 && u >= SCORE_U && u < SCORE_U + 9'd32;
    wire in_gear  = show_gear  && w >= GEAR_W  && w < GEAR_W + 9'd8  && u >= GEAR_U  && u < GEAR_U + 9'd16;
    // every box starts on a multiple of 8, less SCORE_U's 16
    wire [1:0] su = u[4:3] - SCORE_U[4:3];

    // ---------------------------------------------------- the panel
    //   1ST dddd ... 5TH dddd, SCORE dddd, TIME dd: red seven-segment digits
    localparam [8:0] U0 = 9'd64, W0 = 9'd68, BW = 9'd112, BH = 9'd144, LH = 9'd19, DU = 9'd56, DP = 9'd12;
    wire in_panel = show_panel && u >= U0 && u < U0 + BW && w >= W0 && w < W0 + BH;
    wire [8:0] bu = u - U0, bw = w - W0;
    reg [2:0] line;
    reg [4:0] lw;
    integer j;
    always @* begin
        line = 3'd7; lw = 5'd0;
        for (j = 0; j < 7; j = j + 1)
            if (bw >= 9'd8 + LH*j[8:0] && bw < 9'd8 + LH*j[8:0] + LH) begin
                line = j[2:0]; lw = bw[4:0] - 5'd8 - LH[4:0]*j[4:0];
            end
    end
    reg [39:0] cap;
    reg  [4:0] base;
    always @* case (line)
        3'd0: {cap, base} = {"1ST  ", 5'd17};
        3'd1: {cap, base} = {"2ND  ", 5'd0};
        3'd2: {cap, base} = {"3RD  ", 5'd2};
        3'd3: {cap, base} = {"4TH  ", 5'd1};
        3'd4: {cap, base} = {"5TH  ", 5'd3};
        3'd5: {cap, base} = {"SCORE", B_SCORE};
        default: {cap, base} = {"TIME ", B_TIME};
    endcase
    wire [8:0] cu = bu - 9'd8;
    wire       in_cap = bu >= 9'd8 && bu < 9'd48 && lw >= 5'd6 && lw < 5'd13 && line != 3'd7;
    wire [4:0] crow = lw - 5'd6;
    wire [8:0] du = bu - DU;
    reg  [1:0] pos;
    reg  [3:0] sx;
    always @* begin
        pos = du < DP ? 2'd0 : du < 9'd24 ? 2'd1 : du < 9'd36 ? 2'd2 : 2'd3;
        sx  = du[3:0] - (pos == 2'd0 ? 4'd0 : pos == 2'd1 ? 4'd12 : pos == 2'd2 ? 4'd8 : 4'd4);   // less 12 pos
    end
    wire       in_dig = bu >= DU && bu < DU + 9'd48 && sx < 4'd8 && line != 3'd7 &&
                        lw >= 5'd2 && lw < 5'd17 && !(line == 3'd6 && !pos[1]);
    wire [4:0] lw2 = lw - 5'd2;
    wire [3:0] sy = lw2[3:0];
    wire [6:0] at = { sy == 4'd7  && sx >= 4'd1 && sx <= 4'd6,      // g
                      sx == 4'd0  && sy >= 4'd1 && sy <= 4'd6,      // f
                      sx == 4'd0  && sy >= 4'd8 && sy <= 4'd13,     // e
                      sy == 4'd14 && sx >= 4'd1 && sx <= 4'd6,      // d
                      sx == 4'd7  && sy >= 4'd8 && sy <= 4'd13,     // c
                      sx == 4'd7  && sy >= 4'd1 && sy <= 4'd6,      // b
                      sy == 4'd0  && sx >= 4'd1 && sx <= 4'd6 };    // a

    // ---------------------------------------------------- stage 1: which letter or digit
    reg        s_box = 1'b0, s_panel = 1'b0, s_text = 1'b0, s_dig = 1'b0, s_num = 1'b0;
    reg  [3:0] s_val = 4'd0;
    reg  [7:0] s_ch = 8'd0;
    reg  [2:0] s_row = 3'd0, s_col = 3'd0;
    reg  [6:0] s_at = 7'd0;
    wire [2:0] ci = cu[5:3];
    always @(posedge clk) begin
        s_panel <= in_panel;
        s_box   <= in_time | in_score | in_gear;
        s_val   <= dsel(dig, in_panel ? place(base, pos) :
                             in_time  ? place(B_TIME, {1'b1, u[3]}) : place(B_SCORE, su));
        s_num   <= !in_panel && !in_gear;
        s_ch    <= in_panel ? cap[(3'd4 - ci)*8 +: 8] :
                   high_gear ? (u[3] ? "I" : "H") : (u[3] ? "O" : "L");
        s_at    <= at;
        s_dig   <= in_dig;
        if (in_panel) begin
            s_text <= in_cap && cu[2:0] < 3'd5;
            s_row  <= crow[2:0];
            s_col  <= cu[2:0];
        end else begin                        // 5 x 7 in the 8 x 8 cell
            s_text <= u[2:0] >= 3'd1 && u[2:0] <= 3'd5 && w[2:0] >= 3'd1;
            s_row  <= w[2:0] - 3'd1;
            s_col  <= u[2:0] - 3'd1;
        end
    end

    // ---------------------------------------------------- stage 2: the pixel
    wire       ink;
    wire [7:0] ch = !s_num ? s_ch : s_val == 4'hf ? " " : s_val > 4'd9 ? "?" : {4'h3, s_val};
    jtmonacogp_font u_font(.ch(ch), .row(s_row), .col(s_col), .pix(ink));
    reg [6:0] seg;                            // g f e d c b a; F is dark, as on a 7447
    always @* case (s_val)
        4'd0: seg = 7'h3f; 4'd1: seg = 7'h06; 4'd2: seg = 7'h5b; 4'd3: seg = 7'h4f;
        4'd4: seg = 7'h66; 4'd5: seg = 7'h6d; 4'd6: seg = 7'h7d; 4'd7: seg = 7'h07;
        4'd8: seg = 7'h7f; 4'd9: seg = 7'h6f; 4'hf: seg = 7'h00;
        default: seg = 7'h40;
    endcase
    always @(posedge clk) begin
        on  <= s_box | s_panel;
        rgb <= s_panel && s_dig && |(s_at & seg) ? 24'hff0000 :
               s_text && ink ? (s_panel ? 24'hcccccc : 24'hffffff) : 24'h000000;
    end
endmodule
