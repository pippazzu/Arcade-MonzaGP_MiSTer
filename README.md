# Monza GP (Olympia, 1981) for MiSTer

MiSTer FPGA core for Olympia's Monza GP (1981), an Italian game based on SEGA's Monaco GP. Built from the schematics, traced pin by pin, and checked against the only known recording of a working board.

An Intel 8035 CPU replaces part of Monaco GP's TTL logic. The rest is still TTL, and the sound board is a redraw of SEGA's.

## Installation

- `releases/Monza GP.mra` goes in `_Arcade`. This is set 1, with the MONZA G.P. title logo.
- `releases/_alternatives/_Monza GP/Monza GP (set 2).mra` goes in `_Arcade/_alternatives/_Monza GP`. This is set 2, with the OLYMPIA title logo. The game is the same.
- The newest `releases/Arcade-MonzaGP_*.rbf` goes in `_Arcade/cores`. Delete any older `MonzaGP_*.rbf` there, or MiSTer loads that one.

ROMs are not included. Please provide your own, from MAME's romset:

- `monzagp.zip`, and `monzagpa.zip` for set 2 if your set is not merged.
- `monacogp.zip`: Monza GP's note PROM is not dumped, so Monaco GP's is used.

## Controls

| Cabinet | MiSTer |
|---|---|
| Steering wheel | Spinner (preferred), mouse, or left/right |
| Accelerator, also starts the game | A or Start |
| Gear lever | B, a toggle |
| Coin | Select |
| LED score panel | Hold Y |

The accelerator is a single switch on the original board, so an analog trigger works as on/off.

## Settings

- **Refresh rate:** 48.5Hz (default) is the speed of the board in the recording; the schematics do not give the clock. 50Hz runs the game 3% faster, for displays that do not accept 48.5Hz.
- **Show Score & Time, Show Gear:** the cabinet shows score, time and high scores on external LEDs. This core draws them over the picture.
- **Wheel speed:** how far the car moves for each step of the spinner, the mouse or left/right.
- **Back speaker:** "Right channel" plays the sounds from behind the player on the right.
- **Passing car R109:** the resistor that sets how much a passing car's sound is modulated. Default is .33K, as drawn.
- **Switches:** coin credits and difficulty, from the board, and two switches of the sound board.

High scores are kept if you save them from the menu.

## Display

Both refresh rates have 15.6 kHz lines and standard sync lengths, for consumer TVs. Both were tested on a CRT TV.

On HDMI at 60 Hz, MiSTer repeats some pictures and the motion stutters. For smooth motion, the output has to follow the core. Add this to `MiSTer.ini`:

    [MONZAGP]
    video_mode=9
    vsync_adjust=2

This outputs 1080p at the core's own refresh rate. If your display does not accept 48.5Hz, set Refresh rate to 50Hz in the menu.

## Differences from the original

- **Sound:** Monaco GP's sound board is used unchanged. On the recording, the siren is about 35% higher and the tune is longer.
- **Sound wiring:** no drawing shows how the CPU board connects to the sound board. The connections were worked out from the program and the recording.
- **Road PROM:** six bytes look like a bad dump and were replaced.
- **Overlays:** score, time, gear and the LED panel are not part of the original picture.

Unreadable or missing parts of the drawings have stand-ins, marked in the source. The main ones are listed in [monza/README.md](monza/README.md).

## Documentation

- [docs/MISTER.md](docs/MISTER.md): the core, video timing, sound connections, build and checks.
- [monza/README.md](monza/README.md): the board transcription and its sources. The schematics themselves are not included.
- [docs/NET_NAMES.md](docs/NET_NAMES.md): the netlist format and wire names.

## Building

Template_MiSTer, Quartus 17.0: see [docs/MISTER.md](docs/MISTER.md#building). The FPGA is 97% full, so timing depends on the fitter seed. Tests: `python scripts/run_tests.py`, with Icarus Verilog.

## Credits

Thanks to [Vernimark](https://www.vernimark.com/arcades/videogioco/monza-gp/) for the original board recording.

Uses Template_MiSTer by Sorgelig, the T48 CPU core by Arnim Laeuger, and the sound board of [Arcade-MonacoGP_MiSTer](https://github.com/pippazzu/Arcade-MonacoGP_MiSTer). This core is licensed under GPLv3.

Vibecoded.
