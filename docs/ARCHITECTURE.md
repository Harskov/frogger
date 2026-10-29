# Architecture

Frogger is an 8 KB Atari 5200 cartridge on one linear chip ($A000-$BFFF). Its header marks it a diagnostic cartridge
($FF at $BFFD), so the BIOS starts it at once through the start vector $A000, without its own title screen (`DOSSIER.md`).
What follows is read from the traced code (`docs/CODE-MAP.md`, the cross references). No function is matched yet, and
nothing here goes beyond what the code shows.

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
new value (and counts at $069B when the value is 5 or more) and calls `func_A41A`. What $0693 counts is not known yet.

## Interrupts

The copy table writes the vector table at $0200 (entry 6, from $BBE3). VIMIRQ and VVBLKI keep the BIOS's own handlers
($FC03, $FCB8). The game installs three of its own (`config/atari5200-ca65/entries.json`):

| Vector | Handler | What the code shows |
|---|---|---|
| VVBLKD $0204 (deferred vertical blank) | `func_ABA1` | 2,566 bytes calling nine functions. It reads TRIG0, CONSOL, RANDOM and the collision registers; writes the player and missile positions, HSCROL and POKEY channel 4; stores to VDSLST; jumps to the BIOS at $FCB2 |
| VDSLST $0206 (display list interrupt) | `func_A6DD` | waits on WSYNC and rewrites the playfield colours, CHBASE and two players' positions; it and `func_A77C` write VDSLST ($0206/$0207) |
| VKYBDI $0208 (keypad) | `func_A640` | reads KBCODE and STIMER; calls `func_A170`, `func_A3CF`, `func_B61A`, `func_B69C` |

Most of the per-frame work happens in the deferred vertical blank, not in the main loop.

## Subsystems

- [audio](audio.md) — 1 function(s)
- [core](core.md) — 17 function(s)
- [platform](platform.md) — 6 function(s)

## Not known yet

The game's state machine and the meaning of its RAM variables are not known yet. Nor is what the 1,056-byte block
`D_A781` and the 2,320-byte block `D_B6ED` hold (graphics, tables or text). The code reads `D_B6ED` at many offsets,
and no code jumps through either block.
