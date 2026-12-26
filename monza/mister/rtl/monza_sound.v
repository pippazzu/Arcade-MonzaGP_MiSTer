// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP: the join between the CPU board's sound latch and the sound board.
//
// The sound board is Monaco GP's: cores/monacogp/hdl/jtmonacogp_sound.v and
// the jtmonacogp_snd_* modules, unchanged. Monza's own drawing of the board differs in some parts
// (docs/trace/SOUND_COMPARE_1.md and _2.md); none of that is applied.
//
// EVERYTHING IN THIS FILE IS A STAND-IN, NOT ORIGINAL CIRCUITRY. No drawing
// shows which latch output goes to which sound-board pad, and the CPU drawing
// has one 8-bit latch where the program writes two bytes a frame. What each
// choice rests on is written beside it; monza/mister/README.md has the
// evidence and the comparison with the recording.
//
// STAND-IN 1, two registers. The program writes a first byte and, a few
// microseconds later, a second one into the same latch (LATCH-A2, as drawn).
// The first byte always has bit 0 = 0 and the second always bit 0 = 1, in all
// three places that write it (1FF-29C every frame, 302-30A in attract mode,
// 5A5 at power-up). Bit 0 is used here to tell them apart: the only rule
// found that works for all three. The address the program gives (00 and FF)
// works for the first only.
module monza_sound(
    input             clk,          // the boards' clock
    input       [7:0] latch,        // monza_system's sound_latch, LATCH-A2
    input             prom_we,      // D-5's note PROM (Monaco's prm40.ic21), 32 bytes
    input       [4:0] prom_waddr,
    input       [7:0] prom_wdata,
    // the sound board's clock: 48 MHz, what Monaco's modules are designed for
    // (480,000 model steps a second). It does not depend on the picture clock.
    input             clk_snd,
    input             rst_snd,
    // the sound board's own settings, as on Monaco
    input             explo_loud,   // DIP SW. 2 contact 2-15
    input             back_mix,     // DIP SW. 2: back sound into the front mix
    input       [1:0] r109,         // Monaco's OSD option for car 1's R109
    output signed [15:0] snd,       // SOUND OUT
    output signed [15:0] snd_b,     // BACK SOUND OUT
    output            sample,
    output     [15:0] view          // test view: {second, first} byte, sound clock
);
    reg [7:0] first  = 8'h1C;       // attract mode's bytes until the program writes
    reg [7:0] second = 8'hFF;
    always @(posedge clk) if (latch[0]) second <= latch; else first <= latch;

    // Into the sound clock. The bytes change once a frame and each line is used
    // on its own, so two registers a line are enough.
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
    reg [15:0] s1 = 16'hFF1C, s2 = 16'hFF1C;
    always @(posedge clk_snd) begin
        s1 <= {second, first};
        s2 <= s1;
    end
    assign view = s2;
    wire [7:0] a = s2[7:0], b = s2[15:8];

    // ---------------------------------------------------------------- STAND-IN 2
    // Which bit is which input. "Program" = what the bit means in the program
    // (monza/docs/CPU_PROGRAM_SOUND.md, and monza/mister/README.md).
    //
    // First byte, 7, 6, 5: the car's speed, 0 to 7, bit 7 the lowest bit
    //   -> S-ACCE A, B, C. Program, clear; the order is also the pads' order.
    // First byte, 2: low at the two top speeds only -> S-ACCE D, inverted, so the
    //   engine's note goes up there (as drawn low it would drop). GUESS.
    wire [3:0] acce = {~a[2], a[5], a[6], a[7]};
    // First byte, 4: low while the program runs its warning-sign sequence (RAM 20
    //   bit 4, started at 527, from E22 when the low digit of RAM 3B is 3 or 8:
    //   the sign before the narrow bridge) -> /RESCUE CP, the siren. In the
    //   recording a two-tone siren sounds while that sign is on the screen.
    wire rescue_cp_n = a[4];
    // First byte, 3: low after the car runs through the pool on the road (road
    //   tiles 4 and 5, collision code B) -> /NON ROAD & POOL SLIP, the skid.
    wire nonroad_slip_n = a[3];
    // Second byte, 6: low on the loose ground beside the road and on the dotted
    //   slippery road (tiles 0, 1, 2; codes 8, 9, A) -> SLIP ZONE.
    wire slip_n = b[6];
    // Second byte, 4: low in high gear -> SHIFT, which on Monaco is high in high
    //   gear, so inverted.
    wire shift = ~b[4];
    // Second byte, 1: low while crashed -> /S-ACC1, the explosion. The program also
    //   sets it for three frames while it sets up a race; the recording is silent
    //   there (7.6-7.9 s). GUESS: a crash bit that comes together with the start of
    //   the game is not heard; it counts once it has been high in the game.
    reg crash_on = 1'b0;
    always @(posedge clk_snd)
        if (b[7])      crash_on <= 1'b0;   // attract mode
        else if (b[1]) crash_on <= 1'b1;   // in a game, not crashed
    wire s_acc1_n = b[1] | ~crash_on;
    // Second byte, 7 and 5: high in attract mode, low in a game -> /COIN IN and
    //   /GAME. They are always equal, so which is which does not matter.
    wire coin_in_n = b[7];
    wire game_n    = b[5];
    // Second byte, 3: low for a frame when an extra car is won -> HI SCORE, the
    //   tune. Monza's manual calls that sheet BONUS SOUND. GUESS.
    wire hiscore_n = b[3];
    // /F-SOUND (passing cars): no bit of either byte fits. Held low. With it low
    //   the board repeats the two passing cars by itself at high speed, which is
    //   what the recording does. GUESS.
    wire f_sound_n = 1'b0;
    // EX.CP (a beep made of a picture signal on Monaco) and MUTE (tilt): nothing in
    //   the two bytes fits. Both off. Bits 1 and 0 of the first byte and 2 and 0 of
    //   the second never change.
    wire excp    = 1'b0;
    wire mute_in = 1'b0;

    // ------------------------------------------------------------ D-5's PROM
    // one clock of read latency, as Monaco's
    reg  [7:0] prom[0:31];
    wire [4:0] prom_addr;
    reg  [7:0] prom_q;
`ifdef SIMULATION
    integer i;
    reg [1023:0] pf;
    initial begin
        for (i = 0; i < 32; i = i + 1) prom[i] = 8'hFF;
        if ($value$plusargs("D5PROM=%s", pf)) $readmemh(pf, prom);
    end
`endif
    always @(posedge clk) if (prom_we) prom[prom_waddr] <= prom_wdata;
    always @(posedge clk_snd) prom_q <= prom[prom_addr];

    jtmonacogp_sound u_board(
        .clk(clk_snd), .rst(rst_snd), .acce(acce), .s_acc1_n(s_acc1_n), .coin_in_n(coin_in_n),
        .game_n(game_n), .shift(shift), .nonroad_slip_n(nonroad_slip_n), .slip_n(slip_n),
        .excp(excp), .f_sound_n(f_sound_n), .rescue_cp_n(rescue_cp_n),
        .explo_loud(explo_loud), .back_mix(back_mix), .r109(r109),
        .hiscore_n(hiscore_n), .mute_in(mute_in),
        .prom_addr_d5(prom_addr), .prom_data_d5(prom_q),
        .snd(snd), .snd_b(snd_b), .sample(sample),
        .my_car_on(), .shift_a(), .mute(), .explo_t(), .skid_on(), .alarm());
endmodule
