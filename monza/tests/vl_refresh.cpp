// SPDX-License-Identifier: GPL-3.0-or-later
// Changes Refresh rate the way MiSTer does and reads back MiSTer's own
// measurement of the picture (command 0x23), as Main_MiSTer does.
// Usage: vl_refresh <first rate: 0 = 48.5, 1 = 50> <clocks into the picture> <scandoubler fx>
#include "Vvl_refresh.h"
#include <cstdio>
#include <cstdlib>
double sc_time_stamp() { return 0; }
static Vvl_refresh *t;
static long long now = 0, last_vs = 0, frame = 0;
static int vs = 0, toggles = 0, mode = 0, bad = 0;
static const long long WANT[2] = {899763, 873600};   // clocks a picture: 48.55 and 50 Hz

static void tick() {
	t->clk = 0; t->eval(); t->clk = 1; t->eval(); now++;
	if (t->VGA_VS && !vs) { frame = now - last_vs; last_vs = now; }
	vs = t->VGA_VS;
	if (t->new_vmode != mode) { mode = t->new_vmode; toggles++; }
}
static void run(long long n) { while (n--) tick(); }
static int word(int w) { t->io_din = w; t->io_strobe = 1; tick(); t->io_strobe = 0; tick(); return t->io_dout; }
static void status(int v) {
	t->io_enable = 1; word(0x1e); word(v); for (int i = 0; i < 7; i++) word(0); t->io_enable = 0; run(4);
}
static int measured(int i) {
	int v = 0; t->io_enable = 1; word(0x23); while (i--) v = word(0); t->io_enable = 0; run(4); return v & 0xffff;
}
static void fp(int a, int b) { t->fp_enable = 1; word(a); word(b); t->fp_enable = 0; run(4); }
static void download() {   // any ROM download restarts the game, as at the start
	fp(0x55, 0); fp(0x53, 1); run(20000);
	t->fp_enable = 1; word(0x54); for (int i = 0; i < 64; i++) { word(0xff); run(8); } t->fp_enable = 0; run(8);
	fp(0x53, 0);
}
static void look(const char *when, int rate) {
	long long f = measured(19) | (long long)(measured(20) & 0xff) << 16;
	bool ok = f == WANT[rate] && frame == WANT[rate];
	bad += !ok;
	printf("  %s %s: picture %lld clocks, MiSTer has %lld, notices %d\n", ok ? "ok  " : "FAIL", when, frame, f, toggles);
}
int main(int c, char **v) {
	int rate = atoi(v[1]), fx = atoi(v[3]); long long phase = atoll(v[2]);
	t = new Vvl_refresh;
	run(1000);
	status(rate << 15 | fx << 3);
	run(phase);
	download();
	run(20 * 900000LL);
	look("after the start ", rate);
	int count = measured(1) & 0xff;
	while (!(t->VGA_VS && !vs)) { vs = t->VGA_VS; tick(); if (vs && now == last_vs) break; }
	run(phase);
	toggles = 0; rate ^= 1;
	status(rate << 15 | fx << 3);
	run(20 * 900000LL);
	look("after the change", rate);
	int next = measured(1) & 0xff;
	if (next == count || toggles != 1) { bad++; printf("  FAIL MiSTer was not told once: count %d to %d, notices %d\n", count, next, toggles); }
	return bad != 0;
}
