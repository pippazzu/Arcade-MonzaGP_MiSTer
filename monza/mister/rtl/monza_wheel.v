// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP for MiSTer: the steering wheel. Not original circuitry: the logic
// board takes two pulse lines (MC40 VOLANTE and MC41, low = a pulse), one for
// each way; what makes the pulses in the cabinet is not drawn, and the wheel's
// real pulse rate is not known. Here a spinner, the mouse or the joystick's
// left and right stand in for it. Written after this project's Monaco GP
// wheel (monacogp_wheel.v), with the same MiSTer-devel spinner.sv.
//
// Each count is one pulse: low for half a picture line, at most one every
// two lines. Wheel speed (OSD):
//
//   speed  OSD     joystick pulses/picture  pulses per mouse or spinner count
//   0      Normal  2                        1
//   1      +1      3                        2
//   2      +2      4                        3
//   3      +3      6                        4
//   4      -1      1                        1/2
//
// Normal is the MAME driver's rate, chosen by hand.
module monza_wheel(
    input            clk,
    input            reset,
    input            line,        // one clock per picture line
    input      [2:0] speed,
    input            left,        // joystick, active high
    input            right,
    input      [8:0] spinner,     // hps_io spinner_0: toggle, signed count
    input     [24:0] ps2_mouse,   // hps_io ps2_mouse
    output reg       left_n = 1'b1,   // a low pulse a step, on the upright screen's left
    output reg       right_n = 1'b1
);
    reg [8:0] period;             // lines a joystick step (312 lines a picture)
    reg [3:0] scale;              // halves of a pulse a count
    always @(*) case (speed)
        3'd1:    {period, scale} = {9'd104, 4'd4};
        3'd2:    {period, scale} = {9'd78,  4'd6};
        3'd3:    {period, scale} = {9'd52,  4'd8};
        3'd4:    {period, scale} = {9'd312, 4'd1};
        default: {period, scale} = {9'd156, 4'd2};
    endcase

    reg [8:0] lcnt = 9'd0;
    reg       strobe = 1'b0;
    always @(posedge clk) begin
        strobe <= 1'b0;
        if (line) begin
            if (lcnt >= period - 9'd1) begin
                lcnt   <= 9'd0;
                strobe <= 1'b1;
            end else lcnt <= lcnt + 9'd1;
        end
    end

    // A signed count times scale, limited to -64..64 halves
    function [7:0] scaled(input [7:0] c, input [3:0] s);
        reg signed [12:0] p;
        begin
            p = $signed(c) * $signed({1'b0, s});
            scaled = p > 13'sd64 ? 8'd64 : p < -13'sd64 ? 8'hC0 : p[7:0];
        end
    endfunction

    // spinner.sv's output is its count divided by 4; here one output step is
    // half a pulse, so a joystick step of 8 is one pulse.
    wire [7:0] pos_sj, pos_m;
    spinner #(.INC_NORMAL(8), .INC_FAST(8), .INC_SPINNER(4)) u_spin_joy(
        .clk(clk), .reset(reset), .minus(left), .plus(right), .fast(1'b0), .strobe(strobe),
        .spin_in({spinner[8], scaled(spinner[7:0], scale)}), .spin_out(pos_sj));
    wire [8:0] mdx = {ps2_mouse[4], ps2_mouse[15:8]};
    wire [7:0] mdx_lim = (mdx[8] && mdx < 9'h1C0) ? 8'hC0 : (!mdx[8] && mdx > 9'd64) ? 8'd64 : mdx[7:0];
    spinner #(.INC_NORMAL(0), .INC_FAST(0), .INC_SPINNER(4)) u_spin_mouse(
        .clk(clk), .reset(reset), .minus(1'b0), .plus(1'b0), .fast(1'b0), .strobe(1'b0),
        .spin_in({ps2_mouse[24], scaled(mdx_lim, scale)}), .spin_out(pos_m));

    // Follow the count, a pulse at a time; both wrap at 128 pulses
    wire [7:0] target = pos_sj + pos_m;
    reg  [6:0] pos  = 7'd0;
    wire [6:0] diff = target[7:1] - pos;
    always @(posedge clk) begin
        if (reset) begin
            pos <= 7'd0;
            {left_n, right_n} <= 2'b11;
        end else if (line) begin
            if (!left_n || !right_n) {left_n, right_n} <= 2'b11;
            else if (!diff[6] && diff > 7'd32) pos <= target[7:1] - 7'd32;   // too far behind: drop the rest
            else if (diff[6] && diff < 7'h60)  pos <= target[7:1] + 7'd32;
            else if (diff != 7'd0) begin
                pos <= diff[6] ? pos - 7'd1 : pos + 7'd1;
                left_n  <= ~diff[6];
                right_n <= diff[6];
            end
        end
    end
endmodule
