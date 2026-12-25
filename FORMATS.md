# Formats

What the code reads and writes, from the matched source in `src/` (each function's purpose line is in
`docs/functions.tsv`). Each section says what the code shows and what is not known.

## Save data

None. The cartridge is ROM on one linear chip, with no memory of its own. Every direct store in `src/` names a RAM
location of `include/ram.inc` ($0000-$3FFF) or a hardware register of `include/atari5200.inc`, and the ten indirect
stores go through pointers in zero page. No high-score table or setting survives a power-off.

## Level data

Each of the five rounds (`D_0693`, 0 to 4, one more each time the five slots are filled: `docs/ARCHITECTURE.md`, "The
main loop") has its own playfield, and a playfield is a description of runs, not a stored screen image. The copy
table's entry 12 puts 507 bytes from `D_B6ED`+$6F1 at $3313. There five tables of five pointers, one per round, at
$3313, $331D, $3327, $3331 and $333B, each point at nine bytes, one per row in the order of the row address table
(the bottom row first): the length of a run, the length of a different last run (0 for none), the count of runs, the
gap between runs and the first gap. The pointers at $33E5 and $33F7 give each row's codes for its first and second
line, those at $3409 and $341B the last run's. `func_A41A` writes the nine rows from them at the addresses of
`D_B6ED`+$424, two lines $60 apart, puts $0D at an end of some gaps through `func_A5DD` and repeats each line's first 48
bytes after it, as the scroll wraps over 48 characters. What each row holds in each round is the table in
`docs/core.md` ("The rows").

The rest of what a round changes is not in these tables: the slot object's codes by the round's low bit
(`D_B6ED`+$441), the strip's colour by the round ($04FB-$04FF, `gPlayfield3Colour_04FB` to `D_04FF`, from the colours at +$46B) and, from round 2 on,
the two shapes on players 2 and 3 that `D_069E` lets appear. The rows' delays and steps at a game's start are the 18
bytes at +$3F7; four further sets of eight delays at +$44B replace them as the game goes on (`docs/ARCHITECTURE.md`,
"The per-frame handler").

## Asset formats

- The copy table `D_A066` ($A066, 64 bytes), read by `CartridgeStart`: three little-endian source addresses (entries 0-2
  each start from their own; later entries continue where the previous copy ended), then 14 destination words at +6
  and 14 length words at +$22. Each entry copies length+1 bytes. Entry 0 does not advance its source, so it fills
  $0100-$3FFF with one byte. A zero length word ends the table.
- What the table copies: 360 bytes from the BIOS ROM at $F870 to $1C70 (entry 1), which this project does not hold,
  and 13 runs from `D_B6ED` (the table below): the display list to $0700, the address `func_A0A6` gives the
  display-list shadow SDLSTL/SDLSTH; the interrupt vectors to $0200; the words TIME, 1UP and 2UP into the status
  lines; glyphs into the character sets at $1C00 and $2000; the rows' tables to $3313; four bytes to $0BA0.
- Graphics: player-missile graphics at PMBASE $24 with single-line resolution (the DMA shadow $0007 set to $3E by
  `func_A0A6`), so players 0 to 3 are the pages $2400-$2700; a player image is a column of bytes, one a line. Two
  character sets of 128 glyphs of 8 bytes, at $2000 for the slot row and rows 0 to 4 and at $1C00 below (CHBASE,
  written by `DisplayListInterruptHandler1` and `DisplayListInterruptHandler7`). The screen is ANTIC mode 2, 4 and 6 lines from the display list
  (`docs/ARCHITECTURE.md`, "The screen"). What the images and glyphs draw: `docs/ARCHITECTURE.md` ("What the images
  draw") and `docs/core.md` ("What the codes draw").

### The block `D_B6ED`

The 2,320 bytes from $B6ED to the header's last byte $BFFC hold every table of the game. The spans below follow one
another with no gap; an offset is from $B6ED.

| Offset | Bytes | What they hold | Read by |
|---|---|---|---|
| +$000 | 12 | the three tunes' list pointers: channel 1's at +0, +2 and +4, channel 2's at +6, +8 and +$A | `func_A3CF` |
| +$00C | 300 | the tunes' lists, pairs of a frequency and a length (`docs/audio.md`) | `DisplayListInterruptHandler13` |
| +$138 | 282 | the players' images; `func_A0A6` copies them bit-reversed to $3020, and +$18A is the figure's 22 lines at rest | `func_A0A6`, `func_A22D`, `func_A371`, `VerticalBlankDeferredHandler`, `func_B6AF` |
| +$252 | 5 | the lost try's five pauses | `func_A22D` |
| +$257 | 10 | its colours, five for each of the two sequences | `func_A22D` |
| +$261 | 40 | its frame pointers: five for player 0 at +$261 and five for player 1 at +$26B, then the same for the other sequence | `func_A22D` |
| +$289 | 24 | the pointers to the halves of the figure's images, at rest and in the hop (`docs/ARCHITECTURE.md`, "What the images draw") | `VerticalBlankDeferredHandler` |
| +$2A1 | 108 | the turtles' and the diving turtles' glyph pictures: three columns of 36 bytes (+$2A1, +$2C5, +$2E9), six pictures of 6 lines each | `DisplayListInterruptHandler7` |
| +$30D | 8 | the offsets of the dive's eight steps into those columns (0, 6, 12, 18, 24, 30, 12, 6); the turtles take the first three | `DisplayListInterruptHandler7` |
| +$315 | 6 | the bulldozer's tracks, three steps of two bytes | `DisplayListInterruptHandler7` |
| +$31B | 40 | the crocodile's jaws: two steps of 5 lines for each of $01, $02, $09 and $0A | `DisplayListInterruptHandler7` |
| +$343 | 128 | the 8-line shape on players 2 and 3: four frames for each player, facing one way at +$343 and the other at +$383 | `DisplayListInterruptHandler7` |
| +$3C3 | 24 | the option words, 8 codes each: FAST and SLOW with their letters in reverse order, then KEYPAD and JOYSTICK | `VerticalBlankDeferredHandler` |
| +$3DB | 18 | the slot marker: 6 lines for player 3, two shapes of 6 lines for player 2 | `VerticalBlankDeferredHandler` |
| +$3ED | 10 | two tables of five for a channel-4 effect (`docs/audio.md`) | `VerticalBlankDeferredHandler` |
| +$3F7 | 18 | the rows' nine delays and nine steps at a game's start | `func_A170` |
| +$409 | 9 | for each row 0 to 8, the low byte of the place in the display list ($07xx) of its first line's address | `VerticalBlankDeferredHandler` |
| +$412 | 18 | for each row, the low byte (+$412) and the high byte (+$41B) of the address where its first line starts ($1078 for row 0). The scroll moves the line's address one character at a time. An address that moves up to 48 past this start is set back to the start, and one that moves down to the start is set to 48 past it | `VerticalBlankDeferredHandler` |
| +$424 | 18 | the rows' first-line addresses, the bottom row first | `func_A41A` |
| +$436 | 11 | for each band 0 to 10, the low byte of the place in the display list of a line address of that band | `func_B629` |
| +$441 | 2 | the slot object's first codes, $6E and $72 | `VerticalBlankDeferredHandler` |
| +$443 | 8 | the frames of the diving turtles' eight steps (20, 20, 20, 10, 20, 20, 20, 20); the turtles' three steps read +$446 to +$448 (10, 20, 20) | `DisplayListInterruptHandler7` |
| +$44B | 32 | four sets of eight row delays, one chosen at random | `VerticalBlankDeferredHandler` |
| +$46B | 50 | the colours the display list handlers read, copied to $04F1-$0522 each frame; while the BIOS's attract counter ATRACT has its top bit set each is EORed with the clock RTCLOK and ANDed with $F6, which keeps it dim | `VerticalBlankDeferredHandler` |
| +$49D | 3 | no code reads them | |
| +$4A0 | 76 | the display list, to $0700 | `CartridgeStart` (the copy table) |
| +$4EC | 10 | TIME, 1UP and 2UP in the status lines' codes, to $179A, $17B2 and $17BD | `CartridgeStart` |
| +$4F6 | 10 | the interrupt vectors, to $0200 | `CartridgeStart` |
| +$500 | 88 | glyphs $01-$0B of the set at $1C00, to $1C08 | `CartridgeStart` |
| +$558 | 96 | glyphs $54-$5F of the set at $1C00, to $1EA0 | `CartridgeStart` |
| +$5B8 | 48 | glyphs $03-$08 of the set at $2000, to $2018 | `CartridgeStart` |
| +$5E8 | 64 | glyphs $46-$4D of the set at $2000, to $2230 | `CartridgeStart` |
| +$628 | 201 | the last line of glyph $5C and glyphs $5D-$75 of the set at $2000, to $22E7 | `CartridgeStart` |
| +$6F1 | 507 | the rows' tables for the five rounds, to $3313 ("Level data") | `CartridgeStart` |
| +$8EC | 4 | the start values of four channel-4 bytes, to $0BA0 | `CartridgeStart` |
| +$8F0 | 32 | an ASCII line no code reads: `@1983 PARKER BROS`, then two words that read as people's names (judged) | |

The ASCII line's last 21 bytes stand where the header keeps the cartridge's name ($BFE8-$BFFB) and the decade
($BFFC). The $FF at $BFFD marks the cartridge diagnostic, so the BIOS starts it without the title screen that would
show the name.

## Evidence

- `CartridgeStart`'s copy loop and the table's words: `config/atari5200-ca65/entries.json` (the vector entries' reasons),
  `docs/ARCHITECTURE.md`.
- The stores and registers: the matched source of `func_A0A6`, `DisplayListInterruptHandler1` and `func_A41A` in `src/code_A0A6.s`.
- The row fill, the player images and the shapes: the matched source `src/code_A0A6.s` (`func_A41A`, `func_A22D`,
  `func_A371`, `func_B6AF`, `func_B5CC`, `func_B5F3`).
- The block's spans: each `D_B6ED+$<offset>` operand in `src/code_A0A6.s`, and the copy table's sources, which run on
  through `D_B6ED` from +$4A0; the header's bytes: `src/data/D_BFFD.s` and the cartridge header's layout (the name at $BFE8, the decade and year at $BFFC and $BFFD, the
  start vector at $BFFE).
