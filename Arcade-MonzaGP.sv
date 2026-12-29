// SPDX-License-Identifier: GPL-3.0-or-later
//============================================================================
//  Monza GP (Olympia, about 1980) for MiSTer, on Template_MiSTer.
//
//  The boards are monza/sync/monza_system.v, generated from the netlists; the
//  sound board is Monaco GP's, cores/monacogp/hdl, unchanged. This file is
//  Template_MiSTer's emu: hps_io and the OSD, the PLLs, arcade_video,
//  screen_rotate and the audio. Only MiSTer-devel code is used around the game:
//  Template_MiSTer's sys/, unchanged, and the spinner module of the MCR cores
//  (rtl/mister-devel/). Written after this project's Monaco GP shell.
//
//  This program is free software: you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation, either version 3 of the License, or (at your option)
//  any later version. Template_MiSTer's sys/ keeps its own licence (GPL-2.0
//  or later).
//============================================================================

module emu
(
	`include "sys/emu_ports.vh"
);

///////// Ports this core does not use /////////

assign ADC_BUS  = 'Z;
assign USER_OUT = '1;
assign {UART_RTS, UART_TXD, UART_DTR} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;
assign {SDRAM_DQ, SDRAM_A, SDRAM_BA, SDRAM_CLK, SDRAM_CKE, SDRAM_DQML, SDRAM_DQMH, SDRAM_nWE, SDRAM_nCAS, SDRAM_nRAS, SDRAM_nCS} = 'Z;

assign VGA_F1 = 0;
assign VGA_SCALER  = 0;
assign VGA_DISABLE = 0;
assign HDMI_FREEZE = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;
assign FB_FORCE_BLANK = 0;

assign LED_DISK  = 0;
assign LED_POWER = 0;
assign BUTTONS   = 0;

///////// OSD /////////
// Status bits: 2 Rotate screen, 5:3 scandoubler, 13 Show Score & Time, 14 Show Gear (as on Monaco GP), 15 Refresh rate, 18 Back speaker, 19 Passing
// car R109 (0 = .33K as drawn, 1 = 3.3K), 34:32 Wheel speed. The DIP page comes
// from the MRA's <switches> (ioctl index 254).

wire [1:0] ar = status[122:121];

`include "build_id.v"
localparam CONF_STR = {
	"A.MONZAGP;;",
	"-;",
	"O[122:121],Aspect ratio,Original,Full Screen,[ARC1],[ARC2];",
	"O[2],Rotate screen,Yes,No;",
	"O[5:3],Scandoubler Fx,None,HQ2x,CRT 25%,CRT 50%,CRT 75%;",
	"-;",
	"O[15],Refresh rate,48.5Hz (original),50Hz;",
	"-;",
	"O[13],Show Score & Time,On,Off;",
	"O[14],Show Gear,On,Off;",
	"-;",
	"O[18],Back speaker,Off,Right channel;",
	"O[19],Passing car R109,.33K (drawn),3.3K;",
	"O[34:32],Wheel speed,Normal,+1,+2,+3,-1;",
	"-;",
	"DIP;",
	"-;",
	"R[0],Reset;",
	"J1,Accelerate,Gear,Start,Coin,Scoreboard;",
	"jn,A,B,Start,Select,Y;",
	"V,v",`BUILD_DATE
};

wire         forced_scandoubler;
wire         direct_video;
wire   [1:0] buttons;
wire [127:0] status;
wire  [24:0] ps2_mouse;
wire  [21:0] gamma_bus;

wire         ioctl_download;
wire         ioctl_upload;
wire  [15:0] ioctl_index;
wire         ioctl_wr;
wire  [26:0] ioctl_addr;
wire   [7:0] ioctl_dout;
wire   [7:0] ioctl_din;

wire  [31:0] joystick_0;
wire   [8:0] spinner_0;

wire         video_rotated;
reg          new_vmode = 0;
wire         pxl_cen, hbl, vbl, hs, vs;
wire   [7:0] red, green, blue;
wire signed [15:0] snd_left, snd_right;
wire         no_rotate = status[2] | direct_video;

hps_io #(.CONF_STR(CONF_STR)) hps_io
(
	.clk_sys(clk_sys),
	.HPS_BUS(HPS_BUS),
	.EXT_BUS(),
	.gamma_bus(gamma_bus),

	.forced_scandoubler(forced_scandoubler),
	.direct_video(direct_video),
	.video_rotated(video_rotated),
	.new_vmode(new_vmode),

	.buttons(buttons),
	.status(status),
	.status_menumask(16'd0),

	.ioctl_download(ioctl_download),
	.ioctl_upload(ioctl_upload),
	.ioctl_index(ioctl_index),
	.ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr),
	.ioctl_dout(ioctl_dout),
	.ioctl_upload_req(1'b0),   // the NVRAM file is saved from the OSD
	.ioctl_din(ioctl_din),
	.ioctl_wait(1'b0),

	.joystick_0(joystick_0),
	.spinner_0(spinner_0),
	.ps2_mouse(ps2_mouse)
);

///////// Clocks /////////
// clk_sys is 4 x the dot clock: 50 MHz x 83 / 95 = 43.684211 MHz. A line is 700 dots, 15.6 kHz,
// at both Refresh rate settings (rtl/monza_top.v, Picture). clk_snd is the sound board's, 48 MHz: what
// Monaco's sound modules are designed for, whatever the picture clock.

wire clk_sys, pll_locked;
pll pll
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(clk_sys),
	.locked(pll_locked)
);

wire clk_snd, pll_snd_locked;
pll_snd pll_snd
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(clk_snd),
	.locked(pll_snd_locked)
);

monza_top u_top(
	.clk            ( clk_sys        ),
	.clk_snd        ( clk_snd        ),
	.reset          ( RESET | status[0] | buttons[1] | ~pll_locked | ~pll_snd_locked ),
	.ioctl_download ( ioctl_download ),
	.ioctl_upload   ( ioctl_upload   ),
	.ioctl_index    ( ioctl_index    ),
	.ioctl_wr       ( ioctl_wr       ),
	.ioctl_addr     ( ioctl_addr     ),
	.ioctl_dout     ( ioctl_dout     ),
	.ioctl_din      ( ioctl_din      ),
	.joystick_0     ( joystick_0     ),
	.spinner_0      ( spinner_0      ),
	.ps2_mouse      ( ps2_mouse      ),
	.wheel_speed    ( status[34:32]  ),
	.back_speaker   ( status[18]     ),
	.r109           ( status[19]     ),
	.hide_score     ( status[13]     ),
	.hide_gear      ( status[14]     ),
	.rate50         ( status[15]     ),
	.pxl_cen        ( pxl_cen        ),
	.red            ( red            ),
	.green          ( green          ),
	.blue           ( blue           ),
	.hblank         ( hbl            ),
	.vblank         ( vbl            ),
	.hsync          ( hs             ),
	.vsync          ( vs             ),
	.snd_left       ( snd_left       ),
	.snd_right      ( snd_right      )
);

///////// Video /////////
// 280 x 240, 8 bits a colour. The cabinet's picture is upright when this one is
// turned anticlockwise; screen_rotate does that for HDMI.

assign VIDEO_ARX = (!ar) ? (no_rotate ? 12'd4 : 12'd3) : (ar - 1'd1);
assign VIDEO_ARY = (!ar) ? (no_rotate ? 12'd3 : 12'd4) : 12'd0;

wire [2:0] fx = status[5:3];

arcade_video #(.WIDTH(280), .DW(24)) arcade_video
(
	.*,
	.clk_video ( clk_sys    ),
	.ce_pix    ( pxl_cen    ),
	.RGB_in    ( {red, green, blue} ),
	.HBlank    ( hbl        ),
	.VBlank    ( vbl        ),
	.HSync     ( hs         ),
	.VSync     ( vs         )
);

screen_rotate screen_rotate
(
	.*,
	.rotate_ccw ( 1'b1      ),
	.no_rotate  ( no_rotate ),
	.flip       ( 1'b0      )
);

// Both refresh rates have the same 280 x 240 pixels, so MiSTer does not see the
// change by itself: new_vmode makes it measure the picture again. The game
// restarts with the new rate and the picture in progress is cut short, so wait
// for the second vertical sync, when a whole picture at the new rate has passed.
always @(posedge clk_sys) begin
	reg       rate = 0, old_vs = 0;
	reg [1:0] wait_vs = 0;

	rate   <= status[15];
	old_vs <= VGA_VS;
	if (rate != status[15]) wait_vs <= 2'd2;
	else if (VGA_VS && !old_vs && wait_vs != 2'd0) begin
		wait_vs <= wait_vs - 2'd1;
		if (wait_vs == 2'd1) new_vmode <= ~new_vmode;
	end
end

///////// Audio /////////
// Signed 16-bit stereo

assign AUDIO_S   = 1'b1;
assign AUDIO_L   = snd_left;
assign AUDIO_R   = snd_right;
assign AUDIO_MIX = 2'd0;

assign LED_USER = ioctl_download | ioctl_upload;

endmodule
