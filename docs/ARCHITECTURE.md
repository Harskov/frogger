# Architecture

Frogger is an 8 KB Atari 5200 cartridge on one linear chip ($A000-$BFFF). Its header marks it a diagnostic cartridge
($FF at $BFFD), so the BIOS starts it at once through the start vector $A000, without its own title screen (the header's
last three bytes, `src/data/D_BFFD.s`). What follows is read from the traced code (`docs/CODE-MAP.md`) and the matched
source in `src/`. Nothing here goes beyond what the code shows; each matched function's purpose line is in `docs/functions.tsv`.

## Boot

`func_A000` (the start vector) clears the hardware registers and zero page, then runs a copy table, `D_A066`. The table
holds three source addresses, then a destination and a length for each of 14 entries, and each entry copies length+1
bytes. Entry 0 fills $0100-$3FFF with one byte. The later entries copy into RAM, among them 76 bytes to $0700 and
10 bytes to the BIOS's interrupt vectors at $0200 (see below). It then falls into `func_A0A6`.

`func_A0A6` builds RAM tables: a bit-reversed byte table at $2980 and a BCD sequence at $3BD0. It turns on player-missile
graphics (GRACTL, PMBASE $24) and points the BIOS's display-list shadow SDLSTL/SDLSTH ($05/$06) at $0700, where the copy
table put 76 bytes. It sets SDMCTL ($07) and SKCTL, calls `func_A170`, enables the keypad interrupt ($40 into POKMSK and
IRQEN) and enters its main loop.

## The main loop

`func_A0A6` loops forever. Each pass calls `func_A22D`, then compares $0693 with $3299. When they differ, it stores the
new value (and counts at $069B when the value is 5 or more) and calls `func_A41A`, which redraws the playfield rows for
that value from the row-address table at `D_B6ED`+$424. What $0693 counts is not known yet; that it selects the
playfield `func_A41A` draws suggests a level or round number, unverified.

`func_A22D` returns at once unless $0689 is set. When it is, it draws five frames into players 0 and 1 with pauses
(`func_A3C5`), counts $069B down and then either exchanges the two state blocks that $0070 and $0072 point at (when
$0074 is set) or resets through `func_A371`, or through `func_A3CF` and `func_B69C` when $069B reaches zero. The
reading "a frog's death, a lives counter, two players' alternating state" fits the code, but no artifact confirms it.

`func_A170` resets the play state (the keypad handler calls it too) and is the routine that enables the display list
and vertical blank interrupts (NMIEN $C0).

## Interrupts

The copy table writes the vector table at $0200 (entry 6, from $BBE3). VIMIRQ and VVBLKI keep the BIOS's own handlers
($FC03, $FCB8). The game installs three of its own (`config/atari5200-ca65/entries.json`):

| Vector | Handler | What the code shows |
|---|---|---|
| VVBLKD $0204 (deferred vertical blank) | `func_ABA1` | 2,566 bytes calling nine functions. It reads TRIG0, CONSOL, RANDOM and the collision registers; writes the player and missile positions, HSCROL and POKEY channel 4; stores to VDSLST; jumps to the BIOS at $FCB2 |
| VDSLST $0206 (display list interrupt) | `func_A6DD` | waits on WSYNC and rewrites the playfield colours, CHBASE and two players' positions, then points the vector at the next handler (below) |
| VKYBDI $0208 (keypad) | `func_A640` | reads KBCODE (STIMER, the write side of the same address, is never written); calls `func_A170`, `func_A3CF`, `func_B61A`, `func_B69C`; toggles $0074, $0699 and $054E on three codes and sets $054F to -4, 4, -3 or 3 on four |

Most of the per-frame work happens in the deferred vertical blank, not in the main loop.

### The per-frame handler

`func_ABA1` is one handler of 1,125 instructions with no call into it from elsewhere. What its parts show, by address:

- **The chain.** It stores `func_A6DD`'s address into VDSLST ($AC63) before any branch can pass it.
- **The rows.** Each of the nine rows has a delay counter at $36F1 onward. When one runs out ($AC72) it reloads from the
  current player's delays (`D_0531` or `D_0561`, through the pointer `D_007A`), plus `D_0699` except for the seventh row. The
  row's step from `D_053A` onward is then added to its scroll byte `D_0080` onward ($ACED), and the row's line address moves
  by a character when the fine scroll leaves 0 to 3. A countdown of 61-frame steps (`D_0694`) replaces the first eight
  delays with one of four sets at $BB38, chosen at random ($ABE3-$AC18). The fourth row's step also moves `D_0696`, the fifth
  band's players 2 and 3 position ($ACCB).
- **The move.** With `D_054E` set the move is the keypad's `D_054F`; otherwise it is read from the stick's two
  potentiometer shadows by the player's controller number: -4 or 4 from the vertical one, -3 or 3 from the horizontal
  ($ADC5-$ADF6). No move is taken while tune 4 plays (`D_069D` set, `D_069C` clear: $AD96).
- **The try.** `D_0691`, set to 120 by `func_A371`, loses one every 16 frames while tries remain ($B1AE); passing 0 sets
  `D_0689`, the lost try `func_A22D` acts on ($B180), as do a test of the collision registers P0PF and P1PF ($B167) and a
  store at $AFE7 after the figure's second player is placed. With 20 left it sets `D_0525` to $30 ($B1CB).
- **The slots.** Through `func_B629` it reads the character at the figure's place ($B010) and loses a try unless it is an
  empty slot's $60. When the first characters of all five slots read the filled $67 ($B0D0), it starts tune 4 through
  `func_A3CF`, sets `D_069D` and adds one to the round counter `D_0693`.
- **The display.** It draws the two players' six-digit numbers through `func_B659` ($B26A), the option words FAST or SLOW and
  JOYSTICK or KEYPAD ($B288), and six bytes into players 2 and 3 at line 38 ($B20E), and leaves through the BIOS at $FCB2.

### The display list interrupt chain

The display list interrupt is not one handler but thirteen, run in turn down the screen. Each stores the low byte of
the next handler's address into VDSLST ($0206), loads the high byte into A and ends in a shared tail that stores it to
VDSLST+1 and returns from the interrupt: `func_A77C` for the handlers from `func_A6DD` to `func_A7D2`, `func_AA37`
for those from `func_A9F1` to `func_AA84` (`func_A814` stores its high byte itself). The order is `func_A6DD` →
`func_A70D` → `func_A73C` → `func_A781` → `func_A7A5` → `func_A7D2` → `func_A814` → `func_A9F1` → `func_AA15` →
`func_AA3C` → `func_AA60` → `func_AA84` → `func_AA9D`. Two short pieces join them: `func_A7D0`, a single branch to
`func_A77C` for `func_A7A5` and `func_A7D2`, whose own branches would not reach it, and `func_AA37`, the copy of
`func_A77C` the lower half uses. The handlers between set a band's horizontal scroll (HSCROL, from $0080-$0088) and its
colours; three of them (`func_A73C`, `func_A7A5`, `func_A7D2`) also move players 2 and 3, and `func_A814` changes the
character set to $1C00 and runs the animation countdowns. The last, `func_AA9D`, stores no vector: after two colours
it plays the sound (below). The vertical blank `func_ABA1` points VDSLST back at `func_A6DD` on every path through it
(at $AC63), so the chain runs once a frame. Every store is recorded in `config/atari5200-ca65/entries.json`.

### Sound

Sound is played from the display list interrupt, once a frame. `func_A3CF` (the audio label) starts a sound: it takes
two pointers from `D_B6ED` by the index in X into $00E0 and $00E2 and sets channels 1 and 2 to pure tone. The last
handler `func_AA9D` then steps both lists: each entry is two bytes, a frequency for AUDF1 or AUDF2 and a length that
`func_AB8E` scales by the factor `func_A3CF` set ($2873: 5, 2 or 4). Unless a length has its top bit set, channel 1's
volume falls by one each call while its count runs from 5 to 2, and channel 2's frequency is cleared below 4. An $FF
frequency on channel 1 ends the sound: $069C and $069A are set, and while $069A is set the handler zeroes AUDC1-AUDC3;
for index 4 it also calls `func_B6DC` and `func_B61A`. An $FF on channel 2 only stops that channel's stepping.

### Player-missile graphics

`func_A0A6` sets PMBASE to $24 and the DMA shadow $0007 to $3E (single-line player-missile resolution), so the players'
pages are $2400, $2500, $2600 and $2700 for players 0 to 3. Players 0 and 1 are drawn by `func_A22D` and `func_A371`
and positioned together (HPOSP0, and HPOSP1 8 to its right); players 2 and 3 get the 22-byte image from `func_B6AF`
(from row $5D) and their positions from the display list interrupt `func_A6DD`.

## Subsystems

- [audio](audio.md) — 1 function(s)
- [core](core.md) — 19 function(s)
- [platform](platform.md) — 19 function(s), the display list interrupt chain among them

## Not known yet

The game's state machine and the meaning of its RAM variables are not known yet: the RAM keeps its systematic names
(`include/ram.inc`) until a script-checked fact names a location. The 2,320-byte block `D_B6ED` holds tables the code
reads at many offsets (the row addresses at +$424, the player images at +$18A and +$261, the 18 bytes at +$3F7); what
the rest of it holds is not known, and no code jumps into it. Of the per-frame handler, what each row carries, which of
its collisions lose a try and what fills a slot are not read in detail yet.
