# Monza GP for MiSTer

The core for Monza GP (Olympia, 1981), on MiSTer-devel's Template_MiSTer
framework. The Quartus project is in the top folder. `sys/` is unchanged; its revision is in `TEMPLATE_REVISION`.

## Files

| File | What it is |
|---|---|
| `Arcade-MonzaGP.sv` | `emu`: hps_io and the OSD, the two PLLs, `arcade_video`, `screen_rotate`, audio |
| `rtl/monza_top.v` | Downloads, reset, controls, blanking and syncs, the boards, the sound |
| `rtl/monza_hud.v` | Score, time, gear and the score panel, drawn over the picture. Not original circuitry |
| `rtl/monza_wheel.v` | The wheel's two pulse lines from a spinner, the mouse or the joystick. Not original circuitry |
| `rtl/monza_sound.v` | The join between the CPU board's sound latch and the sound board. Not original circuitry |
| `rtl/pll*`, `rtl/pll_snd*` | 43.684211 MHz for the boards, 48 MHz for the sound |
| `rtl/t48/` | The 8035 core, Arnim Laeuger's T48, with its licence |
| `rtl/mister-devel/spinner.sv` | Unchanged from the MCR cores |

The boards are `monza/sync/` (generated; do not edit by hand). The sound board is
Monaco GP's, `cores/monacogp/hdl/`, compiled in place and unchanged. The MRAs, with the ROM
order, the switches and the NVRAM, are in `releases/`.

## The two sets

| MRA | Title logo | Zips needed |
|---|---|---|
| `Monza GP.mra`, set 1 | MONZA G.P. | `monzagp.zip`, `monacogp.zip` |
| `Monza GP (set 2).mra` | OLYMPIA | the same, and `monzagpa.zip` unless `monzagp.zip` is merged |

They use the same RBF and differ in two character ROMs. MAME's set 2 also has its own
road PROM file, `6300.2`, but that is a copy of `6300.6` and gives wrong scenery, so both MRAs
use set 1's `74s287.2`, with six suspect bytes replaced (`scripts/monza_roms.py`, PATCHES).
`monacogp.zip` supplies the sound board's note PROM: Monza's is not dumped.

## Picture and clock

The refresh rate measured on a recording of a real board is 48.553 pictures a second. As
drawn, a picture is 700 x 312 dots, which gives 15.15 kHz lines at that rate, with a line sync of
10 us directly after the picture. A television expects about 15.6 kHz and a 4.7 us sync, so the
core makes its own syncs and keeps the line rate at 15.6 kHz:

| | 48.5Hz (original), the default | 50Hz | Television, 625 lines |
|---|---|---|---|
| Pictures a second | 48.551 | 50.005 | 50 |
| Line rate | 15.585 kHz | 15.601 kHz | 15.625 kHz |
| Lines a picture | 321 | 312 | 312.5 |
| Front porch | 2.7 us | 2.7 us | 1.65 us |
| Line sync | 4.6 us | 4.6 us | 4.7 us |
| Picture sync | 3 lines | 3 lines | 2.5 lines |
| Game speed | original | 3% faster | |

At the original rate the boards run their 312 lines as drawn and then stand still for nine blank
lines. The boards' clock is one PLL, 50 MHz x 83 / 95 = 43.684211 MHz, four times the dot
clock. The sound has its own 48 MHz PLL, so its pitch does not depend on the picture.

The analog output is the board's own picture, unrotated: a CRT has to be turned 90 degrees anticlockwise (its top
edge to the left). Rotate screen acts on HDMI only.

On HDMI, MiSTer repeats pictures when its output runs at 60 Hz, and the motion stutters. For even
motion the output has to follow the core (`vsync_adjust` in `MiSTer.ini`).

## Controls and menu

Buttons: Accelerate, Gear, Start, Coin, Scoreboard. The wheel is a spinner, the mouse or
left/right; a stick mapped to left/right steers at one fixed speed, not by how far it is pushed. Hold Scoreboard to see the five high scores, the score and the time, which the cabinet
shows on LED digits. The menu also has Show Score & Time, Show Gear, Refresh rate, Wheel speed, Back speaker
and Passing car R109. High scores are written to the SD card with the menu's save entry.

## Building

Quartus 17.0.2 Lite. Build from a copy; editing here during a run corrupts the `.qsf`:

    d=build/mister; mkdir -p $d
    cp -r Arcade-MonzaGP.* files.qip rtl sys monza cores $d/
    cd $d && quartus_sh --flow compile Arcade-MonzaGP

The build of 29 December 2026, seed 2: 40,826 of 41,910 ALMs (97%), 379 of 553 M10K, 107 of 112 DSP.
Smallest slacks over all four timing corners (`quartus_sta --multicorner=on`): setup 0.474, hold 0.108, recovery 4.110,
removal 0.409 ns. The chip is nearly full, so the result depends on the seed (`SEED` in the `.qsf`); 1 and 3 also pass
with this source. After a change, try other seeds until every slack is positive.

## Sound: which bit drives what

**All of this is a stand-in.** No drawing shows the wiring, and the CPU drawing has
one latch where the program writes two bytes a frame. Bit 0 tells the bytes apart
(0 in the first, 1 in the second).

| Byte.bit | Sound board input | Why | Sure? |
|---|---|---|---|
| 1st 7, 6, 5 | S-ACCE A, B, C | The car's speed, 0-7 | Clear in the program; order as the pads |
| 1st 2, inverted | S-ACCE D | Low at the two top speeds only. Of the three readings simulated, only this one gives passing cars that repeat at speed | Guess, with support |
| 1st 4 | /RESCUE CP, siren | Low during the bridge warning sign; the recording has a two-tone siren with the sign on the screen | Good support |
| 1st 3 | /NON ROAD & POOL SLIP, skid | Road tiles 4 and 5, collision code B | Program only |
| 2nd 6 | SLIP ZONE | Road tiles 0, 1, 2, codes 8, 9, A | Program only |
| 2nd 4, inverted | SHIFT | Low in high gear | Clear in the program |
| 2nd 1 | /S-ACC1, explosion | Low while crashed. Not passed on until it has been high once in the game: the program also sets it for three frames as a race starts, and the recording is silent there | Clear; a burst in the recording. The start rule is a guess |
| 2nd 7 and 5 | /COIN IN, /GAME | 1 in attract mode, 0 in a game, always equal | Clear |
| 2nd 3 | HI SCORE, the tune | One-frame pulse when an extra car is won | Good support |
| none | /F-SOUND held low | No bit fits; held low, passing cars repeat by themselves | Guess |
| none | EX.CP, MUTE off | No bit fits | Guess |

Simulated with Monaco's unchanged modules, against the recording
(youtube.com/watch?v=sO_pX4Ki2PY):

| Sound | Simulated | Recording |
|---|---|---|
| Siren | 703 / 656 Hz, changing about every 0.3 s; loud about 2 s after the bit goes low, and gone about 2 s after it ends | 949 / 883 Hz, changing about every 0.3 s |
| Passing cars at top speed | repeat every 1.76 s | repeat about every 2.1 s |
| Tune | starts on the one-frame pulse, about 3.5 s, then dies away | about 9 s |
| Explosion | noise burst while the bit is low | a burst at the crash |
| Skid | about 2.8-3.2 kHz while the bit is low | not identified |
| Slip zone | about 1.2-1.3 kHz while the bit is low | not identified |

The siren's two notes have the same ratio (1.07) and the same rate in both; Monza's
are about 35% higher. The tune's length and the passing cars' period differ too.
These are left as they are: the sound board is meant to be Monaco GP's. Monza's
drawing differs in places (`monza/docs/trace/SOUND_COMPARE_1.md`, `_2.md`). The engine's
pitch was not compared note by note. D-5's note PROM is Monaco's; Monza's is not dumped.

## Checks

All in simulation, except the last one:

- **Video timing**, measured on `monza_top`'s outputs: the table above. The pictures and the sound byte are the same at both
  refresh rates as when the boards run without the pauses: 561 of 561 pictures of a race, 41 of 41 from power-up.
- **Against a MAME driver** written for this project (not in the repository): night 311 of 311 pictures equal, blue road 211 of 211, bridge 451 of 451, a
  race without steering 1199 of 1201 (two pictures with one line drawn early). With steering they part: a wheel
  pulse that meets the program's own write to the car's position is gated here (MC-153-1, as drawn), and
  simply added in the driver.
- **Board benches**: `python scripts/run_tests.py`.
- **Refresh rate change**: `python scripts/test_refresh.py` (Verilator): MiSTer measures the picture again.
- **MRAs**: each builds an 18,976-byte image, equal to `scripts/monza_roms.py --set 1` or `--set 2` followed by the note PROM.
- **On a MiSTer**: the build of 24 December 2026 has been played, on HDMI at 1080p and on a CRT TV at both refresh rates.

## Behaviour that looks like a fault

- **The car leaves one side and comes back on the other.** As drawn: its position is 8 bits, the second counter's
  carry and borrow go nowhere, and the program never reads the position.
- **The accelerator is on/off**, also on an analog trigger. The program reads one bit for the pedal (connector A1, pad 1):
  the speed goes up while it is pressed and down while it is released.
- **The car starts on the green strip** right of the road, as in the recording.
- **The game's time** counts down every 1.124 s, as in the recording. On the board a trimmer sets it.

The title logo is complete, as in the recording, but the core needs help for it. If the picture interrupt comes while the
program writes a logo byte, that byte is lost, and in simulation this left gaps in the logo. The recording shows none, so
the interrupt probably comes at another moment on the board (the CPU's clock here is partly a stand-in). `INT_GUARD` in
`monza/sync/ttl_cells_sync.v` holds the interrupt until the byte is written. Not original circuitry.

**Not confirmed:** the picture on an arcade monitor; the wheel's pulse rate against a real cabinet.
