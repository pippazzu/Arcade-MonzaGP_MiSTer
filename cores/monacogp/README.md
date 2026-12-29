# Files from the Monaco GP core

From [Arcade-MonacoGP_MiSTer](https://github.com/pippazzu/Arcade-MonacoGP_MiSTer), with the
same paths:

- `hdl/jtmonacogp_sound.v`, `hdl/jtmonacogp_snd_*`: Sega's sound board 96598-P, which
  Monza GP's is a redraw of. Used unchanged; Monza's own differences are not applied.
- `hdl/jtmonacogp_font.v`: the characters of the score overlay.
- `board/ttl_cells.v`: the TTL packages, for the simulations.

Paths in these files' comments, and in Monza's traces, that are not in this repository
(`docs/SOUND_LOGIC.md`, `docs/SHEET_*_LOGIC.md`, `docs/trace/SOUND_*`, `pro/`, `tests/`) are in that one.
