// SPDX-License-Identifier: GPL-3.0-or-later
// National DP8350 CRT controller, as strapped on the Monza GP C.P.U. & I/O
// board (monza/docs/trace/CPU_IO_TRACE.md, CRTC table, PDF page 6).
//
// Source: National Semiconductor, "DP8350 Series CRT Controllers", 1986
// National Interface Databook, section 4, book pages 4-8 to 4-26 (PDF pages
// 477-495 of bitsavers' 1986_National_Interface_Databook.pdf). Page
// references below are "book page (PDF page)".
//
// Strapping from the trace:
//   pin 3  Refresh Control   ground  -> f0 (Table II, 4-13 (482)); still a port
//   pin 5  Full/Half Row     +5      -> full-page addressing (4-14 (483));
//                                       half-row mode is not modelled
//   pin 11 Address Mode      open    -> parameter ADDR_MODE (uncertain, below)
//   pins 1, 38, 39 Register Select B / Load / Select A: not drawn, so no
//          register is ever loaded from outside (Table I, 4-12 (481)): the
//          Top-Of-Page register stays at 0 after reset, the Row Start
//          register is loaded only by internal control.
//   pin 15 /Reset            power-on RC (22 k, 1 uF)
//   pin 37 RAM Address Enable driven by board logic -> port ram_addr_en
//   pins 12, 14, 16, 19 (Line Buffer Recirculate, Horizontal Sync, Line
//          Buffer Clock, Cursor Enable) are not drawn. Horizontal sync is
//          modelled anyway (the issue asks for it); the other three are not.
//
// Timing: the standard DP8350 mask, Table VI "Characteristic Format",
// 4-24 (493), and Figures 18-21, 4-25 (494) and 4-26 (495). The board
// prints no crystal and no mask suffix, so every format item is a
// parameter with the standard-mask value as default; a custom mask
// (Table V, 4-15 (484)) would change them.
//
// Clocking: one clk with a dot-rate clock enable (cen). The DP8350's own
// oscillator (X1/X2, Figure 6, 4-15 (484)) is outside the model; the dot
// frequency (Table IV, 4-15 (484): 10.92 MHz for the standard DP8350, Table
// VI item 19) is the parameter DOT_HZ and is set by whatever drives cen.
// dot_ce is the Dot Rate Clock output (pin 23) in clock-enable form: one
// pulse per dot, at the rising edge of the real output (4-11 (480): "All
// CRTC output logic transitions are synchronous with the rising edge of the
// Dot Rate Clock output").
//
// Outputs are decoded from registered counters. hblank, vvideo, hcnt and
// vcnt are model conveniences, not DP8350 pins.
module monza_dp8350 #(
    parameter integer DOT_HZ        = 10_920_000, // Table IV / Table VI item 19; documentation only
    parameter integer DOTS_PER_CHAR = 7,   // Table VI item 3
    parameter integer LINES_PER_ROW = 10,  // Table VI item 4
    parameter integer CHARS_VIDEO   = 80,  // Table VI item 5
    parameter integer ROWS          = 24,  // Table VI item 6
    parameter integer CHARS_TOTAL   = 100, // Table VI item 14
    parameter integer F1_VBLANK     = 20,  // Table VI item 11, f1 = 60 Hz
    parameter integer F0_VBLANK     = 72,  // Table VI item 11, f0 = 50 Hz
    parameter integer F1_VS_DELAY   = 4,   // Table VI item 9, f1
    parameter integer F0_VS_DELAY   = 30,  // Table VI item 9, f0
    parameter integer F1_VS_WIDTH   = 10,  // Table VI item 10, f1
    parameter integer F0_VS_WIDTH   = 10,  // Table VI item 10, f0
    parameter integer HS_DELAY      = 0,   // Table VI item 17 (character times)
    parameter integer HS_WIDTH      = 43,  // Table VI item 18 (character times)
    parameter integer VB_STOP       = 1,   // Table VI item 21 (scan lines)
    parameter         HS_ACTIVE     = 1'b1,// Table VI item 26
    parameter         VS_ACTIVE     = 1'b0,// Table VI item 27
    parameter         VB_ACTIVE     = 1'b1,// Table VI item 28
    // Line Rate Clock low time: 15 character times from the start of
    // horizontal blanking, Figure 19, 4-25 (494). Not a Table VI item.
    parameter integer LRC_WIDTH     = 15,
    // The address counter is preset from the Row Start Register "3 character
    // times before the next video scan line" (4-12 (481)); Figure 4, 4-13
    // (482), puts the preset interval "A" one character, and the RSR load one
    // character before that. Read from the figure: probable to +-1 character.
    parameter integer PRESET_LEAD   = 3,
    // Address Mode, pin 11, is not drawn on the board. The datasheet (Table
    // III, 4-14 (483)) defines 1 = addressing coincident with the line
    // counter, 0 = advanced by one scan line, but does not say how an open
    // pin reads. 1 is assumed (an open TTL-compatible input usually reads
    // high): UNCERTAIN.
    parameter         ADDR_MODE     = 1'b1
)(
    input             clk,
    input             cen,          // dot-rate clock enable
    input             rst_n,        // pin 15 /Reset
    input             refresh,      // pin 3 Refresh Control: 0 = f0, 1 = f1 (Table II)
    input             ram_addr_en,  // pin 37 RAM Address Enable: 1 = outputs driven
    output            dot_ce,       // pin 23 Dot Rate Clock (as a clock enable)
    output            lcga,         // pin 24 Latch Character Generator Address
    output            lvsr_n,       // pin 18 /Load Video Shift Register
    output            lrc,          // pin 13 Line Rate Clock
    output            clc_n,        // pin 10 /Clear Line Counter
    output reg  [3:0] lc,           // pins 9..6 LC0..LC3
    output            hsync,        // pin 14 Horizontal Sync (not drawn on the board)
    output            vsync,        // pin 4 Vertical Sync
    output            vblank,       // pin 2 Vertical Blanking
    output     [11:0] a,            // pins 36..25 A0..A11
    output            a_oe,         // A0..A11 driven (else TRI-STATE, input mode)
    // model only
    output            hblank,       // horizontal blanking interval (Figure 19)
    output            vvideo,       // video scan lines (Figure 20/21)
    output reg  [6:0] hcnt,         // character slot in the scan line, 0 = blanking start
    output reg  [8:0] vcnt          // scan line in the frame, 0 = vertical blanking start
);
    localparam integer V_CHAR  = CHARS_TOTAL - CHARS_VIDEO;    // first video slot (Figure 19: 20)
    localparam integer V_LINES = ROWS * LINES_PER_ROW;         // Table VI item 7
    localparam integer ADV     = ADDR_MODE ? 0 : 1;

    wire [8:0] vb_lines = refresh ? F1_VBLANK   : F0_VBLANK;
    wire [8:0] vs_delay = refresh ? F1_VS_DELAY : F0_VS_DELAY;
    wire [8:0] vs_width = refresh ? F1_VS_WIDTH : F0_VS_WIDTH;
    wire [8:0] total    = vb_lines + V_LINES;                   // Table VI item 12

    reg  [3:0]  dot;
    reg  [11:0] cnt;   // address counter
    reg  [11:0] rsr;   // Row Start Register; Top-Of-Page register is constant 0

    // Line counter (4-11 (480)): counts the scan lines of a row, changes at
    // the Line Rate Clock falling edge. During vertical blanking the count
    // runs from the blanking start and is resynchronised so that the last
    // LINES_PER_ROW blanking lines are a full row (0..9) before video. The
    // datasheet says only that "the next to the last row during vertical
    // blanking will exhibit an invalid line count": the exact count in that
    // short row (here lines 60-61 of 72 count 0, 1) is UNCERTAIN.
    wire [8:0] vcnt_nx  = (vcnt == total - 9'd1) ? 9'd0 : vcnt + 9'd1;
    wire [3:0] lc_nx    = (vcnt_nx == 9'd0 || vcnt_nx == vb_lines - LINES_PER_ROW) ? 4'd0 :
                          (lc == LINES_PER_ROW - 1) ? 4'd0 : lc + 4'd1;

    // Addressed scan lines (Table III, Figure 5, 4-14 (483)): coincident
    // with the video lines when ADDR_MODE = 1, one line earlier when 0.
    wire addressed  = (vcnt >= vb_lines - ADV) && (vcnt < total - ADV);
    wire first_line = ADDR_MODE ? (lc == 4'd0) : (lc == LINES_PER_ROW - 1);
    wire top_row    = (vcnt == vb_lines - ADV);

    always @(posedge clk) begin
        if (!rst_n) begin
            // "Internal logic is set at the beginning of vertical blanking,
            // and the Top-Of-Page Register and the Cursor Register are loaded
            // with address zero" (4-14 (483)). Operation halts while low.
            dot  <= 4'd0;
            hcnt <= 7'd0;
            vcnt <= 9'd0;
            lc   <= 4'd0;
            cnt  <= 12'd0;
            rsr  <= 12'd0;
        end else if (cen) begin
            dot <= (dot == DOTS_PER_CHAR - 1) ? 4'd0 : dot + 4'd1;
            if (dot == DOTS_PER_CHAR - 1) begin
                if (hcnt == CHARS_TOTAL - 1) begin
                    hcnt <= 7'd0;
                    vcnt <= vcnt_nx;
                    lc   <= lc_nx;
                end else
                    hcnt <= hcnt + 7'd1;
            end
            // The address outputs change one dot into the character, at the
            // falling edge of Latch Character Generator Address (Figure 18).
            if (dot == 4'd0) begin
                // Row Start Register: loaded on the first addressed scan line
                // of each row, from Top-Of-Page (0) for the first row, else
                // from the counter, which holds the last address + 1
                // (4-12 (481), Figure 4).
                if (hcnt == V_CHAR - PRESET_LEAD - 1 && addressed && first_line)
                    rsr <= top_row ? 12'd0 : cnt;
                // Preset from the RSR on every addressed scan line; inhibited
                // during vertical blanking, where the count simply continues
                // (4-12 (481)).
                if (hcnt == V_CHAR - PRESET_LEAD && addressed)
                    cnt <= rsr;
                // Increment so that the address of video character c is on
                // the bus two character times before it (4-11 (480),
                // Figure 18): 80 increments, ending at the last address + 1,
                // held through horizontal blanking (4-11/4-12 (480/481)).
                else if (hcnt >= V_CHAR - 1 && hcnt <= CHARS_TOTAL - 2)
                    cnt <= cnt + 12'd1;
            end
        end
    end

    assign dot_ce = cen;
    assign hblank = hcnt < V_CHAR;
    assign vvideo = vcnt >= vb_lines;
    // Character rate pulse, high for the first dot of every character,
    // always active (4-11 (480), Figure 18).
    assign lcga   = dot == 4'd0;
    // Low for the last dot of the character before each video character
    // (Figure 18: the pulse ending at the start of character X loads X).
    // Only on video lines (4-11 (480)). Which slot carries the first pulse
    // is read from Figure 18 (probable).
    assign lvsr_n = ~(vvideo && dot == DOTS_PER_CHAR - 1 &&
                      hcnt >= V_CHAR - 1 && hcnt <= CHARS_TOTAL - 2);
    // Falls at the start of horizontal blanking (4-11 (480)), low for
    // LRC_WIDTH characters (Figure 19).
    assign lrc    = ~(hcnt < LRC_WIDTH);
    // Same pulse as the Line Rate Clock, on the first scan line of every row
    // only (4-11 (480), Figure 19).
    assign clc_n  = ~(hcnt < LRC_WIDTH && lc == 4'd0);
    assign hsync  = (hcnt >= HS_DELAY && hcnt < HS_DELAY + HS_WIDTH) ? HS_ACTIVE : ~HS_ACTIVE;
    // Vertical outputs change at the start of a scan line (horizontal
    // blanking start). Figures 20/21: blanking from the end of the last video
    // line until VB_STOP lines before video; sync VS_DELAY lines after the
    // blanking start, VS_WIDTH lines wide.
    assign vsync  = (vcnt >= vs_delay && vcnt < vs_delay + vs_width) ? VS_ACTIVE : ~VS_ACTIVE;
    assign vblank = (vcnt < vb_lines - VB_STOP) ? VB_ACTIVE : ~VB_ACTIVE;
    assign a      = cnt;
    assign a_oe   = ram_addr_en;   // 4-12 (481): low = TRI-STATE input mode
endmodule
