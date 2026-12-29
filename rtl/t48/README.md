# T48 microcontroller core

`t48_core.v` is Arnim Laeuger's T48 (VHDL, opencores.org), converted to Verilog by its users; copied
unchanged from jtcores commit 4e225b7be272bf2bdd752e7319675ef68af446a7 (`modules/jtframe/hdl/cpu/t48/`),
where the VHDL sources are beside it. It is third-party code, not part of the JTFRAME framework. sha256
of the file as copied: `8e8cb0a18e6f99c6da4ec258280294008ba1488c829d453846f24562d1010125`.

**One change since (2026-12-23), marked CHANGED in the file:** `DA A` now adds 0x60 when the high
nibble is above 9 *or the carry is set*, and keeps a carry that was already set (decoder.vhd lines
955-966, `n2559_o`/`n2561_o`). This is what the 8048 manual describes and what MAME does. As released,
DA ignored the carry, so a BCD add that wrapped past 0xFF (0x80 + 0x80) lost its carry: Monza GP adds
speed x 10 to the score each frame, and at the two top speeds the score stopped going up.

Its licence:

```
T48 Microcontroller Core

$Id: t48_core.vhd 302 2021-01-24 13:22:57Z arniml $

Copyright (c) 2004, 2005, Arnim Laeuger (arniml@opencores.org)

All rights reserved

Redistribution and use in source and synthezised forms, with or without
modification, are permitted provided that the following conditions are met:

Redistributions of source code must retain the above copyright notice,
this list of conditions and the following disclaimer.

Redistributions in synthesized form must reproduce the above copyright
notice, this list of conditions and the following disclaimer in the
documentation and/or other materials provided with the distribution.

Neither the name of the author nor the names of other contributors may
be used to endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.

Please report bugs to the author, but before you do so, please
make sure that this is not a derivative work and that
you have the latest version of this file.

The latest version of this file can be found at:
     http://www.opencores.org/cvsweb.shtml/t48/
```
