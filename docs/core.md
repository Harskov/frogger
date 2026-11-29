# core

The functions that touch no audio or display register: called from the main loop, the vertical blank and the keypad
handler, and the short pieces of the display list interrupt chain. What each does is its purpose line in
`docs/functions.tsv`. This page records how they connect (the cross references) and what the matched code shows;
`func_A371`, which positions players 0 and 1, is on the platform page.

The groups the code shows:

- Drawing the playfield: `func_A41A` with its helpers `func_A5DD`, `func_A62A` and `func_A62D` fills nine rows of
  screen memory for the round in `D_0693` and repeats each line's first 48 bytes after it ("The rows", below).
  `func_B5CC` and `func_B5F3` draw a slot filled (codes $67-$6D) and empty ($60-$65), on the slot row's two lines 40
  bytes apart; `func_B61A` draws the five empty slots, and `func_A22D` picks one of the two shapes per slot by whether
  the slot holds $67.
- The players' images: `func_A371` clears players 0 and 1 and places them at row $CD; `func_B6AF` copies the same
  22-byte image (`D_B6ED`+$18A and $3072) into players 2 and 3; `func_A22D` draws five frames into players 0 and 1.
- Reading the screen: `func_B5A7` and `func_B629` take a row's line address from page $07, where `func_A0A6` puts the
  display list, and read the byte at (position - offset - the row's fine scroll) / 4 in it (the offset $19, or
  `D_3BC2` for `func_B629`). `func_B629` returns with Z set when the byte is $00 or $0D; the per-frame handler uses it
  for the slot test (offset $31, comparing with $60) and for the lost-try test of bands 1 to 5 (offset $19), both in
  `ARCHITECTURE.md`.
- The score and the resets: `func_B659` writes a player's score, the three decimal bytes at +$0C to +$0E of a state
  block, as six digits. `func_B69C` ends a game: it clears the tries `D_069B`, each block's saved tries (`D_0600`,
  `D_0620`) and `D_0078`, sets `D_0070` back to the first block and calls `func_A371`. `func_B6DC` resets the move
  input: the keypad's move `D_054F`, the hop's step count `D_0552`, the count of frames the trigger has been up
  (`D_052E`), and `D_0530`, which it sets so that the stick's next move waits for a new press of the trigger.

## The rows

`func_A41A` draws the nine rows from the bottom up (its counter `D_0FF7` runs 8 to 0 over the address table at
`D_B6ED`+$424, which lists the bottom row first). Rows are numbered here 0 to 8 from the top, the order of their scroll
bytes `D_0080`-`D_0088`. Each is two lines of 48 characters: a first gap, then runs with gaps between, their counts and
lengths taken per round from the tables at `D_3313`-`D_333B`. A gap is $00. In rows 0 to 4 `func_A5DD` puts the
code $0D at one end of each gap after the first; `func_B629` treats it as $00, and nothing writes a glyph for it.
Rows 0 to 4 are shown with the character set at $2000 and rows 5 to 8 with the set at $1C00 (`func_A6DD`,
`func_A814`), so the same code can be a different glyph in the two halves.

| Row | Band | Step | A run's codes, first line over second | Runs in rounds 0 to 4 |
|---|---|---|---|---|
| 0 | 1 | 1 | $46 $47 $48... $49 over $4A $4B $4C... $4D, 10 long; last, from round 1, an 8-long shape $5A-$5F $01 $02 over $03-$0A | 3, 2, 2, 1, 0; from round 1 also the shape |
| 1 | 2 | -1 | groups of triples $4E $4F $50 over $51 $52 $53; the last group is triples $54 $55 $56 over $57 $58 $59 | 2, 3, 3, 3, 2 groups (of 4 triples in round 0, then 2), and the last |
| 2 | 3 | 1 | $46-$4D as row 0, 18 long | 2, 1, 1, 1, 1 |
| 3 | 4 | 1 | $46-$4D as row 0, 8 long | 4, 3, 3, 3, 2 |
| 4 | 5 | -1 | groups of three triples $4E-$53; the last group is three triples $54-$59 | 2, 2, 2, 1, 1 groups, and the last |
| 5 | 7 | -1 | $5A $5B $5C over $5D $5E $5F | 4, 4, 4, 5, 5 |
| 6 | 8 | 1 or 2 | $05 $06 $07 over $08 $09 $0A | 1, 2, 2, 3, 4 |
| 7 | 9 | -1 | $5A-$5F as row 5 | 4, 4, 4, 4, 4 |
| 8 | 10 | 1 | $54 $55 $56 over $57 $58 $59 | 4, 4, 5, 5, 6 |

What the per-frame handler does with them (`ARCHITECTURE.md`, "The per-frame handler"): rows 0 to 4 carry the figure,
and the character under it decides the try: a gap loses it, the codes $46-$53 and $03-$0A and $5A-$5F are safe, $01
and $02 (the end of row 0's shape, two glyphs `func_A814` animates) lose it, and $54-$59 loses it only in the one
animation step of eight that leaves the shape empty. In rows 5 to 8 no character is read: a try is lost when players
0 or 1 collide with playfield colours 0 to 2. `func_A814` animates $4E-$53 (three steps) and $54-$59 (eight) in the
upper set and four glyphs of row 8's shape in the lower one.

## Functions

- `func_A22D`: called each pass of the main loop (`func_A0A6`); calls `func_A371`, `func_A3C5`, `func_A3CF`,
  `func_B5CC`, `func_B5F3`, `func_B69C`; reads `D_B6ED`.
- `func_A3C5`: called from `func_A22D`; 10 bytes.
- `func_A41A`: called from `func_A0A6` (when $0693 changes) and `func_A170`; calls `func_A5DD`, `func_A62A`; writes
  RAM from $3313 upward, where the copy table's entry 12 puts 507 bytes.
- `func_A5DD`, `func_A62D`, `func_A62A`: the chain `func_A41A` → `func_A5DD` → `func_A62D`, and `func_A62A`
  (3 bytes) from `func_A41A`; they share $0FF9 and $0FFA.
- `func_A77C`: 5 bytes, the shared tail of the first six display list interrupt handlers (`func_A6DD` to
  `func_A7D2`); writes $0207, the high byte of VDSLST, and returns from the interrupt. Its label's evidence ("it
  touches no audio or display register") is in `docs/functions.tsv`.
- `func_A7D0`: 2 bytes, a branch to `func_A77C`: `func_A7A5` falls into it, and `func_A7D2` branches to it because
  `func_A77C` is 152 bytes behind its own branch, past a branch's reach.
- `func_AA37`: 5 bytes, the same tail for handlers 8 to 12 (`func_A9F1` to `func_AA84`), out of `func_A77C`'s range.
- `func_AB8E`: 19 bytes, called only from `func_AA9D`; returns A plus A/2 times $2873, probably a sound's note length
  scaled for that sound (unverified).
- `func_B5A7`, `func_B629`, `func_B659`: called only from the vertical blank `func_ABA1`.
- `func_B5CC`, `func_B5F3`: called from `func_A22D` and `func_ABA1` (`func_B5F3` also from `func_B61A`).
- `func_B61A`: called from `func_A0A6`, `func_A640` and `func_AA9D`; calls `func_B5F3`.
- `func_B69C`: called from `func_A22D` and `func_A640`; calls `func_A371`.
- `func_B6AF`: called from `func_A170`; reads `D_B6ED`.
- `func_B6DC`: called from `func_A170`, `func_A371`, `func_AA9D`, `func_ABA1`.

## Evidence

- The callers and callees: the `jsr`, `jmp` and branch operands in `src/code_A0A6.s`, `src/code_B6DC.s` and
  `src/code_A000.s`.
- The label: no audio or display register in the function's own code (`a52.py names labels`, `docs/functions.tsv`).
- The rows: `func_A41A`'s loop over `D_0FF7` and the tables it reads; the display list the copy table puts at $0700,
  two lines per row, whose address operands `func_B629` finds through `D_B6ED`+$436; the 18 bytes at `D_B6ED`+$3F7,
  nine delays and nine steps (1, -1, 1, 1, -1, -1, 1, -1, 1), which `func_A170` copies to `D_0531`.
