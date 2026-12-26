// SPDX-License-Identifier: GPL-3.0-or-later
// Monza GP logic board, sheet VT (Video & Test), generated from
// monza/board/netlist/sheet_vt.net, beside a behavioural reference written in
// this bench from the trace's "What the wiring settles" section
// (monza/docs/trace/VIDEO_TEST_TRACE.md), not from the netlist. Monza has no
// pin-wired reference, so this checks that the netlist file does what the
// trace says the wiring does; it cannot find a reading the trace got wrong.
//
// STEPS random steps. Each step is one of: random colour and video inputs, a
// write to the colour-attribute RAM (2101), a CPU read of the test latches,
// a test-PROM step (CP DOT, the PROM address, RESET TEST). After each step
// every output of the sheet is compared with the reference:
//   - the 15 open-collector colour drives (1 = off, 0 = pulling its line down);
//   - the 2101's four outputs (to the unmodelled VT-74367-1);
//   - /DB0-/DB7;
//   - DB0-DB5 while the CPU reads, and that they float otherwise.
// The test PROM's contents are the image given with +ROM (OFFSET 0, low
// nibbles); which file is the real PROM is not settled, so any image works.
`timescale 1ns/1ps
`default_nettype none
module tb_board_vt;
    parameter integer STEPS = 20000;
    parameter integer SEED = 20261126;

    // ---- inputs
    reg l25, l49, l50, l17, l24, l51, l19, l26, l52, l18, l16, l22, l23, l21, l20, l27;
    reg pin2, pin7, pin10, pin15, c31, video;
    reg [7:0] sd;                  // the 2101 address, A0..A7 (C36 C40 C35 C34 C33 C20 C21 C22)
    reg ce_n, we_n;                // C41, C27
    reg [7:0] db_drv;              // the CPU's data bus, when it drives it
    reg db_en;                     // the bench drives DB0-DB7
    reg [7:0] cpu_a;
    reg p16, wr_n, rd_n, cs7_n, sync;
    reg cp_dot, bit0, mycar, l45, l38, l40, l41, l42, l43, l49b, reset_n, l54;
    wire [7:0] db;
    assign db = db_en ? db_drv : 8'bzzzzzzzz;

    // ---- outputs
    wire r220_rosso, r100_verde, r100_row3a, r100_rosso, r1k_rosso, r470_verde, r470_row3b;
    wire r3k3_rosso, r1k5_verde, r1k5_row3b, r680_rosso, r470_blu, r3k3_rosso_b, r3k3_verde, r3k3_blu;
    wire [3:0] do_;
    wire [7:0] db_n;

    monza_sheet_vt dut(
        .ICROAD_S287_2_pin10_ROSSO(l25), .ICOC_6300_2_pin12_ROSSO(l49), .ICOC_7432_2_pin3_ROSSO(l50),
        .ICMC_287_pin11_VERDE(l17), .ICROAD_S287_2_pin11_VERDE(l24), .ICOC_6300_2_pin11_VERDE(l51),
        .ICMC_287_pin9_BLU(l19), .ICROAD_S287_2_pin12_BLU(l26), .ICOC_6300_2_pin10_BLU(l52),
        .ICMC_287_pin10_ROSSO(l18), .ICMC_287_pin12_GRIGIO_CHIARO(l16), .ICROAD_7432_b_pin3_GRIGIO_CHIARO(l22),
        .ICROAD_7432_c_pin6_GRIGIO_SCURO(l23), .ICROAD_7432_a_pin8_ROSSO_SCURO(l21), .ICROAD_7432_d_pin3_CELESTE(l20), .ICMC_7408_7_pin8_LUCI(l27),
        .C36_A0(sd[0]), .C40_ICVT_2101_pin3(sd[1]), .C35_ICVT_2101_pin2(sd[2]),
        .C34_ICVT_2101_pin1(sd[3]), .C33_ICVT_2101_pin21(sd[4]), .C20_ICVT_2101_pin5(sd[5]),
        .C21_ICVT_2101_pin6(sd[6]), .C22_A7(sd[7]),
        .C41_ICVT_2101_pin19(ce_n), .C27_ICVT_2101_pin20(we_n),
        .VT_74367_1_PIN2(pin2), .VT_74367_1_PIN7(pin7), .VT_74367_1_PIN10(pin10),
        .VT_74367_1_PIN15(pin15), .C31_PIN9(c31), .C44_VIDEO(video),
        .A15_DB6(db[6]), .A14_DB7(db[7]),
        .A8_CPU_A0(cpu_a[0]), .A7_CPU_A1(cpu_a[1]), .A6_CPU_A2(cpu_a[2]), .A5_CPU_A3(cpu_a[3]),
        .A4_CPU_A4(cpu_a[4]), .A3_CPU_A5(cpu_a[5]), .A2_CPU_A6(cpu_a[6]), .A1_CPU_A7(cpu_a[7]),
        .A24_CPU_P16(p16), .A27_CPU_WR_n(wr_n),
        .C25_CP_DOT(cp_dot), .ICROAD_153_pin7_BIT_0(bit0), .ICMC_153_2_pin7_MYCAR(mycar),
        .ICMC_7408_5_pin6_CS_MYCAR_n(l45), .ICOC_74153_1_pin7_OC_U3(l38),
        .ICROAD_174_pin7_TC4(l40), .ICROAD_174_pin12_TC2(l41),
        .ICROAD_174_pin15_TC1(l42), .ICROAD_174_pin10_TC3(l43), .L49_1_2(l49b),
        .ICROAD_42_pin5_RESET_TEST(reset_n), .ICOC_LS14_1_pin8_L54(l54),
        .A25_R_UP_n(rd_n), .L46_CS7_n(cs7_n), .C45_SYNC(sync),
        .ICVT_7406_1_pin2_R220_ROSSO(r220_rosso), .ICVT_7406_2_pin4_R100_VERDE(r100_verde),
        .ICVT_7406_3_pin6_R100_ROW3A(r100_row3a), .ICVT_7407_1_pin2_R100_ROSSO(r100_rosso),
        .ICVT_7407_2_pin2_R1K_ROSSO(r1k_rosso), .ICVT_7407_3_pin4_R470_VERDE(r470_verde),
        .ICVT_7407_4_pin6_R470_ROW3B(r470_row3b), .ICVT_7407_5_pin8_R3K3_ROSSO(r3k3_rosso),
        .ICVT_7407_6_pin10_R1K5_VERDE(r1k5_verde), .ICVT_7407_7_pin12_R1K5_ROW3B(r1k5_row3b),
        .ICVT_7407_8_pin10_R680_ROSSO(r680_rosso), .ICVT_7407_9_pin12_R470_BLU(r470_blu),
        .ICVT_7407_10_pin4_R3K3_ROSSO_B(r3k3_rosso_b), .ICVT_7407_11_pin6_R3K3_VERDE(r3k3_verde),
        .ICVT_7407_12_pin8_R3K3_BLU(r3k3_blu),
        .ICVT_2101_pin10_VT_74367_1(do_[0]), .ICVT_2101_pin12_VT_74367_1(do_[1]),
        .ICVT_2101_pin14_VT_74367_1(do_[2]), .ICVT_2101_pin16_VT_74367_1(do_[3]),
        .ICVT_74367_2_pin3_DB0(db[0]), .ICVT_74367_2_pin5_DB1(db[1]), .ICVT_74367_2_pin7_DB2(db[2]),
        .ICVT_74367_2_pin11_DB3(db[3]), .ICVT_74367_2_pin13_DB4(db[4]), .ICVT_74367_2_pin9_DB5(db[5]),
        .ICVT_7404_1_pin2_DB0_n(db_n[0]), .ICVT_7404_1_pin4_DB1_n(db_n[1]),
        .ICVT_7404_1_pin6_DB2_n(db_n[2]), .ICVT_7404_1_pin8_DB3_n(db_n[3]),
        .ICVT_7404_2_pin2_DB4_n(db_n[4]), .ICVT_7404_2_pin4_DB5_n(db_n[5]),
        .ICVT_7404_2_pin6_DB6_n(db_n[6]), .ICVT_7404_2_pin8_DB7_n(db_n[7]));

    // ---- reference, from the trace's "What the wiring settles"
    reg [7:0] image [0:8799];
    reg [1023:0] path;
    reg [3:0] ram [0:255];
    reg [3:0] latch;               // the four test latches, DB0..DB3
    reg [3:0] clk_prev;
    integer errors = 0, checks = 0, k, step, seed;
    integer n_write = 0, n_read = 0, n_set = 0, n_clear = 0;
    reg [3:0] seen_low_drive;      // coverage: the attribute drove R, G, B and light grey

    // The PROM's outputs as the latches' clocks see them: floating (high)
    // while /S1 = NOT CP DOT is high.
    function [3:0] prom_clk(input dummy);
        reg [7:0] a;
        begin
            a[0] = bit0;                      // A: [39] BIT 0
            a[1] = mycar | l45;               // B: MYCAR OR [45]
            a[2] = l40; a[3] = l41; a[4] = l42; a[5] = l43;   // C..F: [40]..[43]
            a[6] = l49b;                      // G: [49] "1/2"
            a[7] = (mycar | l45) | l38;       // H
            prom_clk = cp_dot ? image[a][3:0] : 4'b1111;
        end
    endfunction

    task check1(input got_in, input want_in, input [8*24-1:0] what);
        reg got, want;
        begin
            got = got_in;
            want = want_in;
`ifdef SYNC_CELLS
            // the synthesizable cells have no high impedance: off reads high
            if (want === 1'bz) want = 1'b1;
            if (got === 1'bz) got = 1'b1;
`endif
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                if (errors <= 20) $display("FAIL step %0d: %0s = %b, reference %b", step, what, got, want);
            end
        end
    endtask

    task compare;
        reg attr_r, attr_g, attr_b, grey_attr, nvid;
        reg [3:0] want_do;
        begin
            // the attribute only counts while VIDEO is high (N-VID = NOT VIDEO)
            nvid = ~video;
            attr_r = pin2 | nvid; attr_g = pin7 | nvid; attr_b = pin10 | nvid;
            grey_attr = nvid | ~(pin2 & pin7 & pin10);
            // a group's drive pulls down (0) while any of its inputs is low
            check1(r220_rosso,   l25 & l49 & l50 & attr_r, "ROSSO 220R");
            check1(r100_verde,   l17 & l24 & l51 & attr_g, "VERDE 100R");
            check1(r100_row3a,   l19 & l26 & l52 & attr_b, "BLU row 3 100R");
            check1(r100_rosso,   l18, "ROSSO MYCAR 100R");
            check1(r1k_rosso,    l16 & l22 & grey_attr, "GRIGIO CHIARO 1k");
            check1(r470_verde,   l16 & l22 & grey_attr, "GRIGIO CHIARO 470R G");
            check1(r470_row3b,   l16 & l22 & grey_attr, "GRIGIO CHIARO 470R B");
            check1(r3k3_rosso,   l23, "GRIGIO SCURO 3.3k");
            check1(r1k5_verde,   l23, "GRIGIO SCURO 1.5k G");
            check1(r1k5_row3b,   l23, "GRIGIO SCURO 1.5k B");
            check1(r680_rosso,   l21, "ROSSO SCURO 680R");
            check1(r470_blu,     l20, "CELESTE 470R");
            check1(r3k3_rosso_b, l27, "LUCI 3.3k R");
            check1(r3k3_verde,   l27, "LUCI 3.3k G");
            check1(r3k3_blu,     l27, "LUCI 3.3k B");
            // the 2101: outputs always on, selected by C41
            want_do = ce_n ? 4'bzzzz : ram[sd];
            for (k = 0; k < 4; k = k + 1) check1(do_[k], want_do[k], "2101 DO");
            // the inverted data bus, live
            for (k = 0; k < 8; k = k + 1)   // a floating TTL input reads high
                check1(db_n[k], (db[k] === 1'bz) ? 1'b0 : ~db[k], "/DB");
            // the CPU read of the test latches: /RD and /CS7 both low
            if (!rd_n && !cs7_n) begin
                for (k = 0; k < 4; k = k + 1) check1(db[k], latch[k], "DB0-3 test latch");
                check1(db[4], l54, "DB4 from [54]");
                check1(db[5], 1'b1, "DB5 (open input)");
            end else if (!db_en) begin
                for (k = 0; k < 6; k = k + 1) check1(db[k], 1'bz, "DB floats");
            end
            if (video && !ce_n) begin
                if (!r220_rosso) seen_low_drive[0] = 1'b1;
                if (!r100_verde) seen_low_drive[1] = 1'b1;
                if (!r100_row3a) seen_low_drive[2] = 1'b1;
                if (!r1k_rosso)  seen_low_drive[3] = 1'b1;
            end
        end
    endtask

    // the latches follow the PROM after every change of its inputs
    task track_latches;
        reg [3:0] c;
        begin
            c = prom_clk(1'b0);
            if (!reset_n) latch = 4'b0000;
            else for (k = 0; k < 4; k = k + 1)
                if (clk_prev[k] == 1'b0 && c[k] == 1'b1) begin
                    if (!latch[k]) n_set = n_set + 1;
                    latch[k] = 1'b1;
                end
            clk_prev = c;
        end
    endtask

    task settle;
        begin #20; track_latches; #20; compare; end
    endtask

    integer kind;
    initial begin
        if (!$value$plusargs("ROM=%s", path)) $fatal(1, "tb_board_vt: missing +ROM");
        $readmemh(path, image);
        seed = SEED;
        for (k = 0; k < 256; k = k + 1) ram[k] = 4'd0;
        seen_low_drive = 4'b0;
        {l25, l49, l50, l17, l24, l51, l19, l26, l52, l18, l16, l22, l23, l21, l20, l27} = 16'hffff;
        {pin2, pin7, pin10, pin15, c31, video} = 6'b111111;
        sd = 8'd0; ce_n = 1'b1; we_n = 1'b1; db_drv = 8'd0; db_en = 1'b1; cpu_a = 8'd0;
        {p16, wr_n, rd_n, cs7_n, sync} = 5'b11111;
        {cp_dot, bit0, mycar, l45, l38, l40, l41, l42, l43, l49b, l54} = 11'b0;
        // power-up: clear the latches with RESET TEST, as the board would
        reset_n = 1'b0; latch = 4'b0000; clk_prev = 4'b1111;
        step = 0; settle; reset_n = 1'b1; settle;
        for (step = 1; step <= STEPS; step = step + 1) begin
            kind = $unsigned($random(seed)) % 8;
            case (kind)
            0, 1: begin   // colour requests and the text video
                {l25, l49, l50, l17, l24, l51, l19, l26, l52, l18, l16, l22, l23, l21, l20, l27} =
                    $random(seed) | $random(seed);     // mostly high (inactive)
                {pin2, pin7, pin10, pin15, c31, video} = $random(seed);
                sd = $random(seed); ce_n = $random(seed);
                {cpu_a, p16, wr_n, sync} = $random(seed);
                settle;
            end
            2: begin      // write the attribute RAM: address and data first, then /WE
                ce_n = 1'b1; we_n = 1'b1; db_en = 1'b1;
                sd = $random(seed); db_drv = $random(seed); settle;
                ce_n = 1'b0; settle;
                we_n = 1'b0; #20 ram[sd] = ~db_drv[3:0]; #20 compare;
                we_n = 1'b1; settle;
                n_write = n_write + 1;
            end
            3: begin      // the CPU reads the test latches
                db_en = 1'b0; rd_n = 1'b0; cs7_n = 1'b0; l54 = $random(seed);
                {db_drv[7:6]} = $random(seed); settle;
                rd_n = 1'b1; cs7_n = 1'b1; settle;
                db_en = 1'b1; settle;
                n_read = n_read + 1;
            end
            4: begin      // /RD or /CS7 alone: no read
                {rd_n, cs7_n} = ($unsigned($random(seed)) % 2) ? 2'b01 : 2'b10;
                db_en = 1'b0; settle;
                {rd_n, cs7_n} = 2'b11; db_en = 1'b1; settle;
            end
            5, 6: begin   // the test PROM: address, then CP DOT
                {bit0, mycar, l45, l38, l40, l41, l42, l43, l49b} = $random(seed); settle;
                cp_dot = $random(seed); settle;
            end
            7: begin      // RESET TEST, rarely
                if ($unsigned($random(seed)) % 4 == 0) begin
                    reset_n = 1'b0; settle; reset_n = 1'b1; settle;
                    n_clear = n_clear + 1;
                end else begin
                    cp_dot = ~cp_dot; settle;
                end
            end
            endcase
        end
        if (n_write < 100 || n_read < 100 || n_set < 20 || n_clear < 10 || seen_low_drive != 4'b1111) begin
            $display("FAIL tb_board_vt: weak coverage: %0d writes, %0d reads, %0d latch sets, %0d clears, attribute drives %b",
                     n_write, n_read, n_set, n_clear, seen_low_drive);
            errors = errors + 1;
        end
        if (errors) $display("FAIL tb_board_vt: %0d of %0d checks failed", errors, checks);
        else $display("PASS tb_board_vt: %0d checks over %0d steps (%0d RAM writes, %0d latch reads, %0d latch sets, %0d clears)",
                      checks, STEPS, n_write, n_read, n_set, n_clear);
        $finish;
    end
endmodule
