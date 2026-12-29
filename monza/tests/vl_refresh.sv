// SPDX-License-Identifier: GPL-3.0-or-later
// The MiSTer shell (emu, with the real hps_io, arcade_video and screen_rotate)
// for vl_refresh.cpp. The PLLs pass the clock through; the sound board and
// the spinner are left out: none has a part in the picture's timing. Simulation only.
module pll(input refclk, input rst, output outclk_0, output locked);
	assign outclk_0 = refclk;
	assign locked   = 1'b1;
endmodule
module pll_snd(input refclk, input rst, output outclk_0, output locked);
	assign outclk_0 = 1'b0;
	assign locked   = 1'b1;
endmodule
module monza_sound(
	input clk, input [7:0] latch, input prom_we, input [4:0] prom_waddr, input [7:0] prom_wdata,
	input clk_snd, rst_snd, explo_loud, back_mix, input [1:0] r109,
	output signed [15:0] snd, snd_b, output sample, output [15:0] view);
	assign snd = 0, snd_b = 0, sample = 0, view = 0;
endmodule
module spinner #(parameter INC_NORMAL = 0, INC_FAST = 0, INC_SPINNER = 0)(
	input clk, reset, minus, plus, fast, strobe, input [8:0] spin_in, output [7:0] spin_out);
	assign spin_out = 0;
endmodule

module vl_refresh(
	input         clk,
	input  [15:0] io_din,
	input         io_strobe, io_enable, fp_enable,
	output [15:0] io_dout,
	output        CE_PIXEL, VGA_HS, VGA_VS, VGA_DE, new_vmode
);
	wire [45:0] HPS_BUS;
	// The picture as sys_top hands it to hps_io for measuring; the 100 MHz clock is clk here.
	assign HPS_BUS[45:38] = {1'b0, 1'b0, clk, clk, CE_PIXEL, VGA_DE, VGA_HS, VGA_VS};
	assign HPS_BUS[35:33] = {fp_enable, io_enable, io_strobe};
	assign HPS_BUS[31:16] = io_din;
	assign io_dout = HPS_BUS[15:0];
	emu emu(.CLK_50M(clk), .RESET(1'b0), .HPS_BUS(HPS_BUS), .CE_PIXEL(CE_PIXEL),
		.VGA_HS(VGA_HS), .VGA_VS(VGA_VS), .VGA_DE(VGA_DE));
	assign new_vmode = emu.new_vmode;
endmodule
