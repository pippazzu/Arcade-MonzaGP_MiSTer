// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP for MiSTer: everything between hps_io and the video and audio
// outputs. The downloads (ROMs, DIP switches, NVRAM), the NVRAM upload, the
// reset, the controls, the picture's blanking, the boards (monza_system.v,
// generated) and the sound (monza_sound.v). Not original circuitry itself.
module monza_top(
    input             clk,          // 43.684211 MHz, 4 x the dot clock
    input             clk_snd,      // 48 MHz, the sound board's
    input             reset,        // reset request: button, OSD, PLLs not locked

    // hps_io downloads and uploads
    input             ioctl_download,
    input             ioctl_upload,
    input      [15:0] ioctl_index,
    input             ioctl_wr,
    input      [26:0] ioctl_addr,
    input      [ 7:0] ioctl_dout,
    output     [ 7:0] ioctl_din,

    // controls, as hps_io gives them
    input      [31:0] joystick_0,
    input      [ 8:0] spinner_0,
    input      [24:0] ps2_mouse,

    // OSD
    input      [ 2:0] wheel_speed,
    input             back_speaker, // the right channel takes BACK SOUND OUT
    input             r109,         // Monaco's "Passing car R109": 1 = 3.3K, 0 = .33K (drawn)

    input             hide_score,   // Show Score & Time: Off
    input             hide_gear,    // Show Gear: Off
    input             rate50,       // Refresh rate: 0 = 48.55 Hz (original), 1 = 50 Hz

    // picture: 280 x 240, 15.6 kHz
    output reg        pxl_cen = 1'b0,
    output reg [ 7:0] red = 8'd0, green = 8'd0, blue = 8'd0,
    output reg        hblank = 1'b1, vblank = 1'b1, hsync = 1'b0, vsync = 1'b0,
    output signed [15:0] snd_left, snd_right
);

///////// Downloads /////////
// Index 0: the ROM image, 18,944 bytes in scripts/monza_roms.py's order, then
// the sound board's note PROM (32 bytes). Index 2: the NVRAM file, the display
// board's 5101, 256 bytes, the low four bits used. Index 254: DIP switches.
localparam [26:0] ROM_SIZE = 27'd18944;

wire rom_dl = ioctl_download && ioctl_index == 16'd0;
wire nv_dl  = ioctl_download && ioctl_index == 16'd2;

reg [32:0] prog = 33'd0;
reg        d5_we = 1'b0;
always @(posedge clk) begin
	prog  <= {rom_dl & ioctl_wr & (ioctl_addr < ROM_SIZE), ioctl_addr[23:0], ioctl_dout};
	d5_we <= rom_dl & ioctl_wr & (ioctl_addr >= ROM_SIZE) & (ioctl_addr < ROM_SIZE + 27'd32);
end
wire [4:0] d5_addr = prog[12:8] - ROM_SIZE[4:0];

reg [7:0] dsw0 = 8'h7F, dsw1 = 8'h00;
always @(posedge clk) if (ioctl_wr && ioctl_download && ioctl_index == 16'd254) begin
	if (ioctl_addr == 27'd0) dsw0 <= ioctl_dout;
	if (ioctl_addr == 27'd1) dsw1 <= ioctl_dout;
end

///////// Reset /////////
reg game_rst = 1'b1;
reg rate_1 = 1'b0, rate_q = 1'b0;     // a new Refresh rate restarts the game
always @(posedge clk) begin
	rate_1   <= rate50;
	rate_q   <= rate_1;
	game_rst <= reset | rom_dl | nv_dl | (rate_1 != rate_q);
end
wire slow = ~rate_q;

reg [1:0] srst = 2'b11;
always @(posedge clk_snd or posedge game_rst)
	if (game_rst) srst <= 2'b11; else srst <= {srst[0], 1'b0};

///////// Controls /////////
// joystick bits (CONF_STR's J1): 0 right, 1 left, 4 Accelerate, 5 Gear,
// 6 Start, 7 Coin, 8 Scoreboard (shows the score panel while held). Start and the accelerator are one line on the board. The
// gear lever stays where it is put: the Gear button changes it.
reg gear = 1'b0, gear_l = 1'b0;     // 1 = high
always @(posedge clk) begin
	gear_l <= joystick_0[5];
	if (game_rst) gear <= 1'b0;
	else if (joystick_0[5] & ~gear_l) gear <= ~gear;
end

wire line;
wire left_n, right_n;
monza_wheel u_wheel(
	.clk       ( clk           ),
	.reset     ( game_rst      ),
	.line      ( line          ),
	.speed     ( wheel_speed   ),
	.left      ( joystick_0[1] ),
	.right     ( joystick_0[0] ),
	.spinner   ( spinner_0     ),
	.ps2_mouse ( ps2_mouse     ),
	.left_n    ( left_n        ),
	.right_n   ( right_n       )
);

///////// The boards /////////
// The score RAM's second port: the NVRAM file's while a file moves, else the overlay's
wire       nv_busy = ioctl_download | ioctl_upload;
wire [7:0] hud_addr;
wire [7:0] r, g, b, latch;
wire [3:0] nv_q;
wire       lrc, vb, dot_ce;
monza_system u_boards(
	.clk         ( clk                ),
	.reset       ( game_rst           ),
	.hold        ( hold               ),
	.stall       ( stall != 2'd0      ),
	.prog        ( prog               ),
	.in_a1_n     ( {~gear, 6'h3F, ~(joystick_0[4] | joystick_0[6])} ),
	.dip_n       ( dsw0[6:0]          ),
	.coin_n      ( {1'b1, ~joystick_0[7], 1'b1} ),
	.steer_dn_n  ( right_n            ),   // moves the car right on the upright screen
	.steer_up_n  ( left_n             ),
	.nv_addr     ( nv_busy ? ioctl_addr[7:0] : hud_addr ),
	.nv_din      ( ioctl_dout[3:0]    ),
	.nv_we       ( ioctl_wr & nv_dl & ~|ioctl_addr[26:8] ),
	.nv_dout     ( nv_q               ),
	.red         ( r                  ),
	.green       ( g                  ),
	.blue        ( b                  ),
	.lrc         ( lrc                ),
	.vblank      ( vb                 ),
	.vsync       (                    ),
	.dot_ce      ( dot_ce             ),
	.sound_latch ( latch              ),
	.segments    (                    ),
	.digit_pos   (                    )
);
assign ioctl_din = {4'd0, nv_q};

///////// Picture /////////
// A line is 700 dots; the Line Rate Clock rises at dot 105 and the picture is
// dots 140-699 of lines 72-311, the line after VBLANK's last. Every layer changes on even
// dots, so one pixel here is two dots: 280 a line, 5.46 MHz.
// Two steps: the board's pixel on the even dot, then the overlay over it on the
// odd dot after, with the syncs and blanking one dot late too.
//
// Syncs for a television (15.6 kHz). NOT ORIGINAL CIRCUITRY: the board's own line
// sync starts where the picture ends and lasts 10 us, its picture sync lasts ten lines.
// Here x runs on over the line's end, 700-804 being the next line's dots 0-104:
//   line      picture 560 dots, 30 dots (2.7 us), sync 50 dots (4.6 us), 60 dots (5.5 us)
//   picture   sync of 3 lines, its start chosen to put the 240 lines in the middle
//
//   Refresh rate  lines  how                                                    line rate
//   48.55 Hz      321    the board's 312 as drawn, then the boards stand still   15.585 kHz
//                        for 9 lines (hold) and for 3 clk in every line (stall)
//   50 Hz         312    as drawn                                               15.601 kHz
reg  [9:0] x_l = 10'd0;
reg        lrc_l = 1'b1, vb_line = 1'b1, vblank_l = 1'b1;
wire       lrc_up = lrc & ~lrc_l;
wire [9:0] x = (lrc_up || x_l == 10'd804) ? 10'd105 : x_l + 10'd1;
assign     line = dot_ce & lrc_up;
reg  [8:0] px = 9'd0;                 // the pixel in step 1: 0..279, 0..239
reg  [7:0] py = 8'd0;
reg [23:0] rgb1 = 24'd0;
reg        hb1 = 1'b1, hs1 = 1'b0, vs1 = 1'b0;
reg  [8:0] vline = 9'd0;              // lines since the picture's end
reg  [1:0] vs_left = 2'd0;
reg  [3:0] hold_left = 4'd0;
reg        held = 1'b0;               // the 9 lines are done for this picture
reg  [1:0] stall = 2'd0;
wire       hold = hold_left != 4'd0;
wire [8:0] vs_at = slow ? 9'd35 : 9'd26;
always @(posedge clk) begin
	if (stall != 2'd0) stall <= stall - 2'd1;
	if (game_rst) begin
		{hold_left, held, stall} <= 7'd0;
	end else if (dot_ce) begin
		if (slow && x == 10'd796) stall <= 2'd3;
		if (x == 10'd720) begin
			if (hold) hold_left <= hold_left - 4'd1;
			else if (!vb) held <= 1'b0;
			else if (slow && !held && vline == 9'd50) {hold_left, held} <= {4'd9, 1'b1};
		end
	end
end
wire       hud_on;
wire [23:0] hud_rgb;
always @(posedge clk) begin
	pxl_cen <= 1'b0;
	if (dot_ce) begin
		x_l   <= x;
		lrc_l <= lrc;
		if (lrc_up) begin
			vb_line  <= vb;
			vblank_l <= vb | vb_line;
			py       <= vblank_l ? 8'd0 : py + 8'd1;
		end
		if (!x[0]) begin
			hb1  <= x < 10'd140 || x >= 10'd700;
			px   <= x[9:1] - 9'd70;
			rgb1 <= {r, g, b};
			hs1  <= x >= 10'd730 && x < 10'd780;
			if (x == 10'd730) begin
				if (!vb) vline <= 9'd0;
				else if (!hold) vline <= vline + 9'd1;
				vs_left <= (vb && !hold && vline == vs_at) ? 2'd3 : vs_left != 2'd0 ? vs_left - 2'd1 : 2'd0;
				vs1     <= (vb && !hold && vline == vs_at) || vs_left > 2'd1;
			end
		end else begin
			pxl_cen <= 1'b1;
			hblank  <= hb1;
			vblank  <= vblank_l;
			hsync   <= hs1;
			vsync   <= vs1;
			{red, green, blue} <= hud_on ? hud_rgb : rgb1;
		end
	end
end

///////// Score, time and gear /////////
// The cabinet's LED digits, drawn over the picture. Not original circuitry.
monza_hud u_hud(
	.clk        ( clk           ),
	.hold       ( nv_busy       ),
	.nv_addr    ( hud_addr      ),
	.nv_dout    ( nv_q          ),
	.x          ( px            ),
	.y          ( py            ),
	.show_score ( ~hide_score   ),
	.show_gear  ( ~hide_gear    ),
	.show_panel ( joystick_0[8] ),
	.high_gear  ( gear          ),
	.on         ( hud_on        ),
	.rgb        ( hud_rgb       )
);

///////// Sound /////////
wire signed [15:0] snd, snd_b;
monza_sound u_sound(
	.clk        ( clk          ),
	.latch      ( latch        ),
	.prom_we    ( d5_we        ),
	.prom_waddr ( d5_addr      ),
	.prom_wdata ( prog[7:0]    ),
	.clk_snd    ( clk_snd      ),
	.rst_snd    ( srst[1]      ),
	.explo_loud ( dsw1[1]      ),
	.back_mix   ( ~dsw1[0]     ),
	.r109       ( {1'b0, r109} ),
	.snd        ( snd          ),
	.snd_b      ( snd_b        ),
	.sample     (              ),
	.view       (              )
);
assign snd_left  = snd;
assign snd_right = back_speaker ? snd_b : snd;

endmodule
