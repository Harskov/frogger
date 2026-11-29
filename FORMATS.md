# Formats

What the code reads and writes, from the traced code and the 23 matched functions (`docs/functions.tsv`). Each
section says what the code shows and what is not known.

## Save data

None. The cartridge is ROM on one linear chip (`config/target.json`), and the code's stores go only to RAM
($0000-$3FFF) and the hardware registers (`xrefs_a52.py`, `ram` and `registers`). No high-score table or setting
survives a power-off.

## Level data

Partly known. The only block the code reads at many offsets is `D_B6ED` (2,320 bytes: `func_A170`, `func_A22D`,
`func_A371`, `func_A3CF`, `func_A41A`, `func_B629`, `func_B6AF`, `func_ABA1`). What the matched `func_A41A` shows:
for the value in $0693 it fills nine rows of screen memory, two lines $60 apart, at the addresses of the row table at
`D_B6ED`+$424; per row the RAM tables $333B, $3327, $3313, $331D and $3331 (the 507 bytes the copy table's entry 12
puts at $3313) give the gap, the run count and the run length, and the runs are copied from the pointers at $33E5 and
$33F7. So a playfield is these per-row run descriptions selected by $0693, not a stored screen image. Whether $0693
is a level number, and what the runs draw, is not known yet.

## Asset formats

- The copy table `D_A066` ($A066, 64 bytes), read by `func_A000`: three little-endian source addresses (entries 0-2
  each start from their own; later entries continue where the previous copy ended), then 14 destination words at +6
  and 14 length words at +$22. Each entry copies length+1 bytes. Entry 0 does not advance its source, so it fills
  $0100-$3FFF with one byte. A zero length word ends the table.
- What the table copies: 360 bytes from the BIOS at $F870 to $1C70 (entry 1); 76 bytes from $BB8D to $0700, the
  address `func_A0A6` gives the display-list shadow SDLSTL/SDLSTH (entry 2); 10 bytes to the interrupt vectors at $0200
  (entry 6); and smaller runs to $179A, $17B2, $17BD, $1C08, $1EA0, $2018, $2230, $22E7, $3313 and $0BA0.
- Graphics: player-missile graphics at PMBASE $24 with single-line resolution (the DMA shadow $0007 set to $3E by
  `func_A0A6`), so players 0 to 3 are the pages $2400-$2700. A 22-byte player image is stored in two halves,
  `D_B6ED`+$18A and $3072, read backward (`func_A371`, `func_B6AF`); five 21-byte frames for players 0 and 1 are
  pointed to by the tables at `D_B6ED`+$261 and +$26B (`func_A22D`). The character set base is rewritten per display
  list interrupt (CHBASE: $2000 in `func_A6DD`; `func_A814` too). The screen lines are 40 bytes wide as far as
  `func_B5CC` and `func_B5F3` show (their second row is 40 bytes on); the character shapes are not known yet.

## Evidence

- `func_A000`'s copy loop and the table's words: `config/atari5200-ca65/entries.json` (the vector entries' reasons),
  `docs/ARCHITECTURE.md`.
- The stores and registers: the matched source of `func_A0A6`, `func_A6DD` and `func_A41A` in `src/code_A0A6.s`.
- The row fill, the player images and the shapes: the matched source `src/code_A0A6.s` (`func_A41A`, `func_A22D`,
  `func_A371`, `func_B6AF`, `func_B5CC`, `func_B5F3`).
