derive_pll_clocks
derive_clock_uncertainty

# core specific constraints
# The sound board's 48 MHz clock has its own PLL and no fixed relation to any
# other clock. sys_top.sdc names the core PLL "pll" only, so cut this one here.
# Crossings: rtl/monza_sound.v (two registers a line), the reset (rtl/monza_top.v),
# and sys/audio_out, which resynchronises the samples itself.
set_clock_groups -exclusive -group [get_clocks { *|pll_snd|pll_snd_inst|altera_pll_i|*[*].*|divclk }]
